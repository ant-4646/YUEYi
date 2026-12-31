import { AppDatabase } from '../data/AppDatabase';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct PersonalInfoPage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('avatar') avatar: string = 'images/avatars/guest.png';
  @StorageLink('nickname') nickname: string = '粤遗新朋友';
  @State editingName: boolean = false;
  @State nameDraft: string = '';
  onBack: () => void = () => {};

  aboutToAppear(): void {
    this.nameDraft = this.nickname;
  }

  private async pickAvatar(): Promise<void> {
    try {
      const picker = new photoAccessHelper.PhotoViewPicker();
      const result = await picker.select({
        MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      });
      if (result.photoUris.length === 0) {
        return;
      }
      const uri = result.photoUris[0];
      this.avatar = uri;
      AppStorage.setOrCreate('avatar', uri);
      const userId = AppStorage.get<number>('userId') ?? 0;
      await AppDatabase.updateUserAvatar(userId, uri);
      this.getUIContext().getPromptAction().showToast({ message: '头像已更新', duration: 1500 });
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({ message: '选择头像失败', duration: 1800 });
    }
  }

  private async saveName(): Promise<void> {
    const name = this.nameDraft.trim();
    if (name.length === 0) {
      this.getUIContext().getPromptAction().showToast({ message: '名字不能为空', duration: 1500 });
      return;
    }
    this.nickname = name;
    AppStorage.setOrCreate('nickname', name);
    this.editingName = false;
    this.getUIContext().getPromptAction().showToast({ message: '名字已更新', duration: 1500 });
  }

  @Builder
  row(label: string, value: string, arrow: boolean, onClick: () => void) {
    Row() {
      Text(label)
        .fontSize(fs(15, this.fontScale))
        .fontColor(inkColor(this.darkMode))
      Blank()
      if (value.length > 0) {
        Text(value)
          .fontSize(fs(12, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .maxLines(1)
          .constraintSize({ maxWidth: '55%' })
      }
      if (arrow) {
        Text('›')
          .fontSize(20)
          .fontColor(subColor(this.darkMode))
          .margin({ left: 6 })
      }
    }
    .width('100%')
    .height(52)
    .padding({ left: 18, right: 14 })
    .backgroundColor(cardBg(this.darkMode))
    .onClick(onClick)
  }

  build() {
    Column() {
      AppHeader({
        showSearch: false, showBack: true, searchText: '',
        onBack: () => this.onBack(),
        onSearch: (keyword: string) => {},
        onAgent: () => {}
      })
      Scroll() {
        Column({ space: 8 }) {
          Row() {
            Text('头像')
              .fontSize(fs(15, this.fontScale))
              .fontColor(inkColor(this.darkMode))
            Blank()
            Image(this.avatar.indexOf('images/') === 0 ? $rawfile(this.avatar) : this.avatar)
              .width(56).height(56)
              .borderRadius(8)
              .objectFit(ImageFit.Cover)
            Text('›')
              .fontSize(20)
              .fontColor(subColor(this.darkMode))
              .margin({ left: 6 })
          }
          .width('100%').height(76)
          .padding({ left: 18, right: 14 })
          .backgroundColor(cardBg(this.darkMode))
          .onClick(() => this.pickAvatar())

          if (this.editingName) {
            Column({ space: 8 }) {
              TextInput({ text: this.nameDraft, placeholder: '输入名字' })
                .height(44).width('100%')
                .fontSize(fs(14, this.fontScale))
                .onChange((value: string) => { this.nameDraft = value; })
              Row({ space: 10 }) {
                Button('取消')
                  .layoutWeight(1).height(38)
                  .fontColor(subColor(this.darkMode))
                  .backgroundColor(this.darkMode ? '#24302A' : '#EDE5D6')
                  .onClick(() => { this.editingName = false; })
                Button('保存')
                  .layoutWeight(1).height(38)
                  .fontColor('#FFFDF8')
                  .backgroundColor(Palette.cinnabar)
                  .onClick(() => this.saveName())
              }
              .width('100%')
            }
            .width('100%')
            .padding(14)
            .backgroundColor(cardBg(this.darkMode))
          } else {
            this.row('名字', this.nickname, true, () => {
              this.nameDraft = this.nickname;
              this.editingName = true;
            })
          }

          this.row('粤遗号', 'yueyi_' + (AppStorage.get<number>('userId') ?? 0), false, () => {})
          this.row('手机号', '未绑定', true, () => {
            this.getUIContext().getPromptAction().showToast({
              message: '手机号绑定即将开放', duration: 1600
            });
          })
          this.row('性别', '未设置', true, () => {
            this.getUIContext().getPromptAction().showToast({
              message: '性别设置即将开放', duration: 1600
            });
          })
          this.row('地区', '广东 · 广州', true, () => {
            this.getUIContext().getPromptAction().showToast({
              message: '地区设置即将开放', duration: 1600
            });
          })
          this.row('个性签名', '点击设置', true, () => {
            this.getUIContext().getPromptAction().showToast({
              message: '个性签名即将开放', duration: 1600
            });
          })
          this.row('我的地址', '', true, () => {
            this.getUIContext().getPromptAction().showToast({
              message: '地址管理即将开放', duration: 1600
            });
          })
          this.row('更多', '', true, () => {
            this.getUIContext().getPromptAction().showToast({
              message: '更多资料即将开放', duration: 1600
            });
          })
          Blank().height(40)
        }
        .width('90%')
        .padding({ top: 8 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
