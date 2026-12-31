import { cameraPicker } from '@kit.CameraKit';
import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { AppDatabase } from '../data/AppDatabase';
import { MapPlace, Workshop } from '../model/Models';
import { Palette, fs, inkColor, lineColor, subColor } from '../common/Theme';

@Component
export struct CameraPage {
  @Prop workshops: Workshop[] = [];
  @Prop places: MapPlace[] = [];
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @State step: number = 0;
  @State mediaUri: string = '';
  /** 0 = photo, 1 = video */
  @State mediaMode: number = 0;
  @State caption: string = '';
  @State selectedName: string = '广彩瓷艺工坊';
  @State selectedAddress: string = '广州市荔湾区恩宁路99号';
  @State selectedLat: number = 23.116;
  @State selectedLng: number = 113.238;
  @State flashOn: boolean = false;
  @State busy: boolean = false;
  @State pressing: boolean = false;
  private pressTimer: number = -1;
  private longPressFired: boolean = false;
  onClose: () => void = () => {};
  onNeedLogin: () => void = () => {};
  onPublished: (name: string, caption: string, media: string, mediaType: string) => void =
    (name: string, caption: string, media: string, mediaType: string) => {};

  @State cameraError: string = '';
  private autoOpened: boolean = false;

  aboutToAppear(): void {
    if (this.workshops.length > 0) {
      this.selectedName = this.workshops[0].name;
      this.selectedAddress = this.workshops[0].address;
      this.selectedLat = this.workshops[0].lat;
      this.selectedLng = this.workshops[0].lng;
    }
    // Opening this page should immediately launch the system camera.
    setTimeout(() => {
      if (!this.autoOpened && this.step === 0) {
        this.autoOpened = true;
        this.capture(false);
      }
    }, 300);
  }

  /** Short tap = photo. Long press = video. */
  private onShutterDown(): void {
    if (this.busy) {
      return;
    }
    this.pressing = true;
    this.longPressFired = false;
    clearTimeout(this.pressTimer);
    this.pressTimer = setTimeout(() => {
      if (!this.pressing || this.longPressFired) {
        return;
      }
      this.longPressFired = true;
      this.mediaMode = 1;
      this.capture(true);
    }, 320);
  }

  private onShutterUp(): void {
    this.pressing = false;
    clearTimeout(this.pressTimer);
    if (this.longPressFired) {
      // The video recorder was already opened by the long-press timer.
      return;
    }
    this.mediaMode = 0;
    this.capture(false);
  }

  private onShutterCancel(): void {
    this.pressing = false;
    clearTimeout(this.pressTimer);
  }

  /**
   * CAMERA / MICROPHONE are user_grant permissions: declaring them in
   * module.json5 is not enough, the app must ask the user at runtime.
   */
  private async ensurePermissions(isVideo: boolean): Promise<boolean> {
    const permissions: Permissions[] = ['ohos.permission.CAMERA'];
    if (isVideo) {
      permissions.push('ohos.permission.MICROPHONE');
    }
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const manager = abilityAccessCtrl.createAtManager();
      const result = await manager.requestPermissionsFromUser(context, permissions);
      for (let i = 0; i < result.authResults.length; i++) {
        if (result.authResults[i] !== 0) {
          this.cameraError = '请在系统设置中允许粤遗使用相机' +
            (isVideo ? '和麦克风' : '');
          return false;
        }
      }
      return true;
    } catch (err) {
      this.cameraError = '权限申请失败，请在系统设置中手动授权';
      return false;
    }
  }

  private async capture(isVideo: boolean): Promise<void> {
    if (this.busy) {
      return;
    }
    this.busy = true;
    this.mediaMode = isVideo ? 1 : 0;
    const allowed = await this.ensurePermissions(isVideo);
    if (!allowed) {
      this.busy = false;
      return;
    }
    this.cameraError = '';
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      // PickerProfile.cameraPosition is read-only in the current SDK;
      // assigning it throws "Cannot assign to read only property" and the
      // camera never opens. Use the default profile instead.
      const profile = new cameraPicker.PickerProfile();
      const types: cameraPicker.PickerMediaType[] = isVideo
        ? [cameraPicker.PickerMediaType.VIDEO]
        : [cameraPicker.PickerMediaType.PHOTO];
      const result = await cameraPicker.pick(context, types, profile);
      // The picker resolves to undefined when nothing was captured
      // (cancel, or an emulator without a camera).
      if (result === undefined || result === null || !result.resultUri) {
        this.busy = false;
        this.cameraError = '未获取到拍摄结果：相机暂时不可用，或已取消';
        return;
      }
      this.mediaUri = result.resultUri;
      this.cameraError = '';
      this.step = 1;
    } catch (err) {
      const detail = JSON.stringify(err).toLowerCase();
      // User cancelled the system camera: stay on the shutter screen.
      if (detail.indexOf('cancel') >= 0 || detail.indexOf('user cancel') >= 0) {
        this.busy = false;
        return;
      }
      // Surface the real reason instead of guessing.
      const code = (err as BusinessError).code;
      const msg = (err as BusinessError).message;
      this.cameraError = '相机调用失败 ' + (code !== undefined ? code.toString() : '') +
        (msg !== undefined ? '：' + msg : '');
    }
    this.busy = false;
  }

  private async publish(): Promise<void> {
    const isVideo = this.mediaMode === 1;
    if (this.caption.trim().length === 0) {
      this.caption = isVideo
        ? '今天在' + this.selectedName + '拍了一段。'
        : '今天在' + this.selectedName + '打卡。';
    }
    try {
      await AppDatabase.addCheckIn(this.selectedName, this.mediaUri, this.caption,
        this.selectedAddress, this.selectedLat, this.selectedLng);
      this.onPublished(this.selectedName, this.caption, this.mediaUri,
        isVideo ? 'video' : 'photo');
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({
        message: '发布失败，请稍后再试', duration: 2000
      });
    }
  }

  private selectPoi(item: Workshop): void {
    this.selectedName = item.name;
    this.selectedAddress = item.address;
    this.selectedLat = item.lat;
    this.selectedLng = item.lng;
  }

  @Builder
  cameraPreview() {
    Stack({ alignContent: Alignment.Bottom }) {
      Image($rawfile('images/camera_preview.png'))
        .width('100%').height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.96)
      Column()
        .width('100%').height('100%')
        .linearGradient({ angle: 180, colors: [['#CC0B0D0C', 0.0], ['#000B0D0C', 0.45], ['#CC0B0D0C', 1.0]] })

      Column({ space: 12 }) {
        Row({ space: 7 }) {
          Circle().width(6).height(6).fill(Palette.cyan)
          Text('正在打卡：' + this.selectedName)
            .fontSize(fs(11, this.fontScale))
            .fontColor('#FFFDF8')
        }
        .padding({ left: 12, right: 12, top: 7, bottom: 7 })
        .backgroundColor('#66000000')
        .borderRadius(16)

        Stack() {
          Text(this.pressing ? '松手拍视频' : '拍照')
            .fontSize(fs(this.pressing ? 12 : 15, this.fontScale))
            .fontColor('#2B2A25')
            .fontWeight(FontWeight.Bold)
        }
        .width(78).height(78)
        .backgroundColor('#FFFDF8')
        .borderRadius(39)
        .border({ width: 5, color: this.pressing ? '#99C0392B' : '#66FFFDF8' })
        .onTouch((event: TouchEvent) => {
          if (event.type === TouchType.Down) {
            this.onShutterDown();
          } else if (event.type === TouchType.Up) {
            this.onShutterUp();
          } else if (event.type === TouchType.Cancel) {
            this.onShutterCancel();
          }
        })

        Text('轻点拍照 · 长按拍视频')
          .fontSize(fs(10, this.fontScale))
          .fontColor('#E8E0D0')
          .textAlign(TextAlign.Center)

        if (this.cameraError.length > 0) {
          Text(this.cameraError)
            .fontSize(fs(10, this.fontScale))
            .fontColor('#F0C9A8')
            .textAlign(TextAlign.Center)
            .padding({ left: 24, right: 24 })
        }

        Row({ space: 10 }) {
          Text('重新打开相机')
            .fontSize(fs(11, this.fontScale))
            .fontColor('#FFFDF8')
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .border({ width: 1, color: '#66FFFDF8' })
            .borderRadius(16)
            .onClick(() => this.capture(false))
          Text('使用示例素材')
            .fontSize(fs(11, this.fontScale))
            .fontColor('#E8E0D0')
            .padding({ left: 14, right: 14, top: 7, bottom: 7 })
            .backgroundColor('#33FFFFFF')
            .borderRadius(16)
            .onClick(() => {
              this.mediaUri = 'images/camera_preview.png';
              this.mediaMode = 0;
              this.step = 1;
            })
        }
      }
      .margin({ bottom: 32 })
    }
    .width('100%').height('100%')
  }

  @Builder
  confirmView() {
    Column() {
      Row() {
        Text('‹')
          .fontSize(28)
          .fontColor('#FFFDF8')
          .padding(12)
          .onClick(() => { this.step = 0; })
        Text('发布打卡')
          .fontSize(fs(18, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFDF8')
          .layoutWeight(1)
        Text('发布')
          .fontSize(fs(13, this.fontScale))
          .fontColor(Palette.cinnabar)
          .padding(12)
          .onClick(() => this.publish())
      }
      .width('100%').height(56).padding({ left: 8, right: 8 })

      Scroll() {
        Column({ space: 14 }) {
          if (this.mediaMode === 1) {
            Video({ src: this.mediaUri.length > 0 && this.mediaUri.indexOf('video/') !== 0
              ? this.mediaUri : $rawfile('video/heritage.mp4') })
              .width('100%').height(360)
              .objectFit(ImageFit.Cover)
              .controls(true)
              .autoPlay(false)
              .borderRadius(16)
          } else {
            Image($rawfile(this.mediaUri.length > 0 ? this.mediaUri : 'images/camera_preview.png'))
              .width('100%').height(360)
              .objectFit(ImageFit.Cover)
              .borderRadius(16)
          }

          Text(this.mediaMode === 1 ? '视频已录制' : '照片已拍摄')
            .fontSize(fs(11, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .width('100%')

          Text('打卡地点')
            .fontSize(fs(12, this.fontScale))
            .fontColor('#E8E0D0')
            .width('100%')
          Scroll() {
            Row({ space: 8 }) {
              ForEach(this.workshops, (item: Workshop) => {
                Text(item.name)
                  .fontSize(fs(11, this.fontScale))
                  .fontColor(this.selectedName === item.name ? '#FFFDF8' : '#E8E0D0')
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .backgroundColor(this.selectedName === item.name ? Palette.cinnabar : '#33FFFFFF')
                  .borderRadius(14)
                  .onClick(() => this.selectPoi(item))
              }, (item: Workshop) => item.id.toString())
            }
            .padding({ left: 2, right: 2 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')

          TextArea({ placeholder: this.mediaMode === 1 ? '写一句视频配文…' : '写一句打卡配文…', text: this.caption })
            .width('100%').height(76)
            .fontSize(fs(13, this.fontScale))
            .fontColor('#FFFDF8')
            .backgroundColor('#33FFFFFF')
            .borderRadius(12)
            .onChange((value: string) => { this.caption = value; })

          Text(this.mediaMode === 1
            ? '发布后，视频会出现在地图打卡点和推荐流'
            : '发布后，照片会出现在地图的打卡点位上')
            .fontSize(fs(9, this.fontScale))
            .fontColor('#AFA99B')
            .width('100%')
          Blank().height(60)
        }
        .width('90%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%').height('100%')
    .backgroundColor('#0B0D0C')
  }

  build() {
    Column() {
      if (this.step === 0) {
        Row() {
          Text('×')
            .fontSize(25)
            .fontColor('#FFFDF8')
            .padding(12)
            .onClick(() => this.onClose())
          Text(this.mediaMode === 1 ? '拍摄打卡' : '拍照打卡')
            .fontSize(fs(16, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFDF8')
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          Text('⚡')
            .fontSize(18)
            .fontColor(this.flashOn ? Palette.gold : '#AFA99B')
            .padding(12)
            .onClick(() => { this.flashOn = !this.flashOn; })
        }
        .width('100%').height(56)

        this.cameraPreview()
      } else {
        this.confirmView()
      }
    }
    .width('100%').height('100%')
    .backgroundColor('#0B0D0C')
  }
}
