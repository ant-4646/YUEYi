import { AppDatabase } from '../data/AppDatabase';
import { CreatorApiService } from '../service/CreatorApiService';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct CreatorCenterPage {
  @StorageLink('userId') userId: number = 0;
  @StorageLink('phone') phone: string = '';
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('creatorStatus') creatorStatus: string = 'none';
  @State intro: string = '';
  @State loading: boolean = true;
  @State backendConnected: boolean = false;
  onBack: () => void = () => {};
  onAgent: () => void = () => {};
  onNeedLogin: () => void = () => {};
  onOpenCamera: () => void = () => {};

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    if (!this.isLoggedIn || this.userId <= 0) {
      this.loading = false;
      return;
    }
    try {
      this.creatorStatus = await CreatorApiService.getStatus(this.phone);
      this.backendConnected = true;
    } catch (err) {
      this.backendConnected = false;
      try {
        this.creatorStatus = await AppDatabase.getCreatorStatus(this.userId);
      } catch (localErr) {
        this.creatorStatus = 'none';
      }
    }
    AppStorage.setOrCreate('creatorStatus', this.creatorStatus);
    this.loading = false;
  }

  private async refreshFromBackend(): Promise<void> {
    try {
      this.creatorStatus = await CreatorApiService.getStatus(this.phone);
      this.backendConnected = true;
      AppStorage.setOrCreate('creatorStatus', this.creatorStatus);
      this.getUIContext().getPromptAction().showToast({
        message: this.creatorStatus === 'approved' ? '审核已通过，创作者中心已开放' : '当前状态已刷新',
        duration: 2000
      });
    } catch (err) {
      this.backendConnected = false;
      this.getUIContext().getPromptAction().showToast({
        message: '服务未连接，请确认 FastAPI 已启动', duration: 2400
      });
    }
  }

  private async apply(): Promise<void> {
    if (this.intro.trim().length < 10) {
      this.getUIContext().getPromptAction().showToast({
        message: '请至少写 10 个字介绍你的创作方向', duration: 2200
      });
      return;
    }
    try {
      this.creatorStatus = await CreatorApiService.apply(this.phone, this.intro.trim());
      this.backendConnected = true;
      AppStorage.setOrCreate('creatorStatus', this.creatorStatus);
      this.getUIContext().getPromptAction().showToast({
        message: '申请已提交，等待服务审核', duration: 2200
      });
    } catch (err) {
      this.backendConnected = false;
      this.getUIContext().getPromptAction().showToast({
        message: '提交失败：服务未连接或 Key 未配置', duration: 2400
      });
    }
  }

  private statusText(): string {
    if (this.creatorStatus === 'approved') {
      return '已开放';
    }
    if (this.creatorStatus === 'pending') {
      return '审核中';
    }
    if (this.creatorStatus === 'rejected') {
      return '未通过';
    }
    return '未开放';
  }

  @Builder
  ruleRow(title: string, desc: string) {
    Column({ space: 3 }) {
      Text(title)
        .fontSize(fs(13, this.fontScale))
        .fontWeight(FontWeight.Medium)
        .fontColor(inkColor(this.darkMode))
      Text(desc)
        .fontSize(fs(10, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .lineHeight(fs(17, this.fontScale))
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding({ top: 8, bottom: 8 })
  }

  build() {
    Column() {
      AppHeader({
        showSearch: false, showBack: true, showAccount: false, pageTitle: '创作者中心',
        onBack: () => this.onBack(),
        onAgent: () => this.onAgent()
      })

      Scroll() {
        Column({ space: 0 }) {
          Column({ space: 8 }) {
            Image($rawfile('images/icons/creator.svg'))
              .width(58).height(58)
              .opacity(this.creatorStatus === 'approved' ? 1 : 0.45)
            Text(this.creatorStatus === 'approved' ? '创作者中心' : '创作者中心未开放')
              .fontSize(fs(24, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
            Text('当前状态：' + this.statusText())
              .fontSize(fs(12, this.fontScale))
              .fontColor(this.creatorStatus === 'approved' ? Palette.green : subColor(this.darkMode))
            Text(this.backendConnected ? '已连接服务审核系统' : '服务未连接：请启动 FastAPI 后刷新')
              .fontSize(fs(9, this.fontScale))
              .fontColor(this.backendConnected ? Palette.green : Palette.cinnabar)
          }
          .width('100%')
          .padding({ top: 28, bottom: 18 })

          if (!this.isLoggedIn) {
            Column({ space: 8 }) {
              Text('登录后申请创作者中心')
                .fontSize(fs(14, this.fontScale))
                .fontColor(inkColor(this.darkMode))
              Text('去登录')
                .fontSize(fs(12, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor(Palette.cinnabar)
                .padding({ left: 20, right: 20, top: 9, bottom: 9 })
                .borderRadius(18)
                .onClick(() => this.onNeedLogin())
            }
            .padding({ top: 30 })
          } else if (this.creatorStatus === 'approved') {
            Row({ space: 10 }) {
              Column({ space: 4 }) {
                Text('0')
                  .fontSize(fs(24, this.fontScale))
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Palette.cinnabar)
                Text('已发布作品').fontSize(fs(10, this.fontScale)).fontColor(subColor(this.darkMode))
              }
              .layoutWeight(1)
              .padding(14)
              .backgroundColor(cardBg(this.darkMode))
              .borderRadius(12)
              Column({ space: 4 }) {
                Text('0')
                  .fontSize(fs(24, this.fontScale))
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Palette.cinnabar)
                Text('关注者').fontSize(fs(10, this.fontScale)).fontColor(subColor(this.darkMode))
              }
              .layoutWeight(1)
              .padding(14)
              .backgroundColor(cardBg(this.darkMode))
              .borderRadius(12)
            }
            .width('90%')
            .margin({ bottom: 10 })

            Column({ space: 4 }) {
              this.ruleRow('发布作品', '可以发布非遗短视频、图文和活动记录。')
              this.ruleRow('内容要求', '尊重传承人，注明拍摄地点和作品来源。')
              this.ruleRow('审核机制', '作品先审后发，违规内容会被下架。')
            }
            .width('90%')
            .padding(14)
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(12)
            .border({ width: 1, color: lineColor(this.darkMode) })

            Row({ space: 10 }) {
              Text('刷新状态')
                .fontSize(fs(11, this.fontScale))
                .fontColor('#4A4A4A')
                .border({ width: 1, color: '#8A8A8A' })
                .padding({ left: 20, right: 20, top: 8, bottom: 8 })
                .borderRadius(16)
                .onClick(() => this.refreshFromBackend())
              Text('发布一条作品')
                .fontSize(fs(13, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor(Palette.cinnabar)
                .padding({ left: 24, right: 24, top: 11, bottom: 11 })
                .borderRadius(22)
                .onClick(() => this.onOpenCamera())
            }
            .margin({ top: 18 })
          } else if (this.creatorStatus === 'pending') {
            Column({ space: 10 }) {
              Text('申请已提交')
                .fontSize(fs(18, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor(inkColor(this.darkMode))
              Text('服务正在审核你的创作方向，通过后创作者中心会自动开放。')
                .fontSize(fs(11, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .lineHeight(fs(19, this.fontScale))
              Text('刷新审核状态')
                .fontSize(fs(12, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor(Palette.green)
                .padding({ left: 20, right: 20, top: 9, bottom: 9 })
                .borderRadius(18)
                .onClick(() => this.refreshFromBackend())
            }
            .width('90%')
            .padding(18)
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(14)
            .border({ width: 1, color: lineColor(this.darkMode) })
          } else {
            Column({ space: 10 }) {
              Text('申请成为创作者')
                .fontSize(fs(17, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor(inkColor(this.darkMode))
                .width('100%')
              Text('写下你想创作的非遗方向，提交后由服务审核。')
                .fontSize(fs(11, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .width('100%')
              TextArea({ placeholder: '例如：我想拍广绣针法和绣娘的一天', text: this.intro })
                .width('100%')
                .height(100)
                .fontSize(fs(12, this.fontScale))
                .backgroundColor(this.darkMode ? '#24302A' : '#F1E9DB')
                .borderRadius(10)
                .onChange((value: string) => { this.intro = value; })
              Text('提交申请')
                .fontSize(fs(13, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor(Palette.cinnabar)
                .padding({ left: 26, right: 26, top: 10, bottom: 10 })
                .borderRadius(20)
                .onClick(() => this.apply())
            }
            .width('90%')
            .padding(16)
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(14)
            .border({ width: 1, color: lineColor(this.darkMode) })
          }

          Blank().height(50)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
