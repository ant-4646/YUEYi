import { AppToggle } from '../components/AppToggle';
import { AppDatabase } from '../data/AppDatabase';
import { AppSettings, createDefaultSettings } from '../model/Models';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct SettingsPage {
  @Prop onboarding: boolean = false;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('aiEnabled') aiEnabled: boolean = true;
  @StorageLink('ttsEnabled') ttsEnabled: boolean = true;
  @StorageLink('settingsDone') settingsDone: boolean = false;
  @StorageLink('userId') userId: number = 0;
  @StorageLink('language') language: string = 'zh-CN';
  @StorageLink('notifyEnabled') notifyEnabled: boolean = true;
  @StorageLink('careMode') careMode: boolean = false;
  onBack: () => void = () => {};
  onDone: () => void = () => {};

  private persist(): void {
    const settings: AppSettings = createDefaultSettings();
    settings.userId = this.userId;
    settings.fontScale = this.fontScale;
    settings.darkMode = this.darkMode;
    settings.aiEnabled = this.aiEnabled;
    settings.ttsEnabled = this.ttsEnabled;
    settings.settingsDone = this.settingsDone;
    settings.language = this.language;
    settings.notifyEnabled = this.notifyEnabled;
    settings.careMode = this.careMode;
    AppDatabase.saveSettings(this.userId, settings).catch(() => {});
  }

  private setFont(scale: number): void {
    this.fontScale = scale;
    this.persist();
  }

  private toggleDark(value: boolean): void {
    this.darkMode = value;
    this.persist();
  }

  private toggleAi(value: boolean): void {
    this.aiEnabled = value;
    this.persist();
  }

  private toggleTts(value: boolean): void {
    this.ttsEnabled = value;
    this.persist();
  }

  private finish(): void {
    this.settingsDone = true;
    this.persist();
    this.onDone();
  }

  @Builder
  topBar() {
    Row() {
      if (!this.onboarding) {
        Text('‹')
          .fontSize(30)
          .fontColor(inkColor(this.darkMode))
          .width(40)
          .onClick(() => this.onBack())
        Text('设置')
          .fontSize(fs(20, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
      } else {
        Column({ space: 3 }) {
          Text('让粤遗更适合您')
            .fontSize(fs(24, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Text('第 1 步 / 共 1 步 · 可以随时在设置里修改')
            .fontSize(fs(10, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        .alignItems(HorizontalAlign.Start)
      }
      Blank()
      if (this.onboarding) {
        Text('跳过')
          .fontSize(fs(12, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .onClick(() => this.finish())
      }
    }
    .width('100%')
    .height(68)
    .padding({ left: 20, right: 20 })
  }

  @Builder
  fontRow(label: string, scale: number) {
    Text(label)
      .fontSize(fs(12, this.fontScale))
      .fontColor(this.fontScale === scale ? '#FFFDF8' : inkColor(this.darkMode))
      .fontWeight(this.fontScale === scale ? FontWeight.Bold : FontWeight.Normal)
      .textAlign(TextAlign.Center)
      .layoutWeight(1)
      .height(38)
      .backgroundColor(this.fontScale === scale
        ? Palette.cinnabar
        : (this.darkMode ? '#24302A' : '#F2EBDD'))
      .borderRadius(10)
      .onClick(() => this.setFont(scale))
  }

  @Builder
  previewBox() {
    Column({ space: 8 }) {
      Row({ space: 6 }) {
        Image($rawfile('images/icons/search.png')).width(15).height(15)
        Text('非遗搜索')
          .fontSize(fs(12, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .width('100%')
      .height(36)
      .padding({ left: 10 })
      .backgroundColor(this.darkMode ? '#111614' : '#F1E9DB')
      .borderRadius(18)
      Text('广彩瓷烧制技艺')
        .fontSize(fs(21, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(inkColor(this.darkMode))
      Text('广州织金彩瓷，色彩绚丽，是岭南传统工艺的代表。')
        .fontSize(fs(13, this.fontScale))
        .lineHeight(fs(22, this.fontScale))
        .fontColor(subColor(this.darkMode))
      Text('朗读本页')
        .fontSize(fs(11, this.fontScale))
        .fontColor(Palette.cinnabar)
        .border({ width: 1, color: Palette.cinnabar })
        .borderRadius(12)
        .padding({ left: 10, right: 10, top: 5, bottom: 5 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(14)
    .backgroundColor(this.darkMode ? '#1C2420' : '#FFFDF8')
    .borderRadius(16)
    .border({ width: 1, color: lineColor(this.darkMode) })
  }

  build() {
    Column() {
      this.topBar()
      Scroll() {
        Column({ space: 14 }) {
          Column({ space: 10 }) {
            Row() {
              Text('字体大小')
                .fontSize(fs(15, this.fontScale))
                .fontWeight(FontWeight.Medium)
                .fontColor(inkColor(this.darkMode))
              Blank()
              Text(this.fontScale <= 1 ? '标准' : (this.fontScale <= 1.125 ? '大' : (this.fontScale <= 1.25 ? '特大' : '超特大')))
                .fontSize(fs(10, this.fontScale))
                .fontColor(Palette.cinnabar)
            }
            .width('100%')
            Row({ space: 6 }) {
              this.fontRow('标准', 1.0)
              this.fontRow('大', 1.125)
              this.fontRow('特大', 1.25)
              this.fontRow('超特大', 1.375)
            }
            .width('100%')
            Text('实时预览')
              .fontSize(fs(10, this.fontScale))
              .fontColor(subColor(this.darkMode))
            this.previewBox()
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(14)
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(18)
          .border({ width: 1, color: lineColor(this.darkMode) })

          Row() {
            Column({ space: 3 }) {
              Text('夜间模式')
                .fontSize(fs(15, this.fontScale))
                .fontWeight(FontWeight.Medium)
                .fontColor(inkColor(this.darkMode))
              Text(this.darkMode ? '已开启 · 深墨配色' : '已关闭 · 宣纸配色')
                .fontSize(fs(10, this.fontScale))
                .fontColor(subColor(this.darkMode))
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            AppToggle({ checked: this.darkMode, onChange: (value: boolean) => this.toggleDark(value) })
          }
          .width('100%')
          .padding(14)
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(18)
          .border({ width: 1, color: lineColor(this.darkMode) })

          if (!this.onboarding) {
            Column({ space: 12 }) {
              Row() {
                Column({ space: 3 }) {
                  Text('启用人工智能')
                    .fontSize(fs(15, this.fontScale))
                    .fontWeight(FontWeight.Medium)
                    .fontColor(inkColor(this.darkMode))
                  Text('允许小粤在本应用内语音引导和操作')
                    .fontSize(fs(10, this.fontScale))
                    .fontColor(subColor(this.darkMode))
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                AppToggle({ checked: this.aiEnabled, onChange: (value: boolean) => this.toggleAi(value) })
              }
              .width('100%')

              Text('小粤只能操作粤遗 App，不会替您登录、加购、下单或付款。')
                .fontSize(fs(10, this.fontScale))
                .fontColor(this.darkMode ? '#A8D0B8' : Palette.green)
                .backgroundColor(this.darkMode ? '#24302A' : '#EDF3EE')
                .padding(10)
                .borderRadius(10)
                .width('100%')
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
            .padding(14)
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(18)
            .border({ width: 1, color: lineColor(this.darkMode) })
          }

          if (this.onboarding) {
            Row({ space: 10 }) {
              Text('使用标准设置')
                .fontSize(fs(12, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
                .height(48)
                .border({ width: 1, color: lineColor(this.darkMode) })
                .borderRadius(24)
                .onClick(() => {
                  this.fontScale = 1.0;
                  this.darkMode = false;
                  this.finish();
                })
              Text('完成，进入粤遗')
                .fontSize(fs(13, this.fontScale))
                .fontColor('#FFFDF8')
                .fontWeight(FontWeight.Medium)
                .layoutWeight(1.4)
                .textAlign(TextAlign.Center)
                .height(48)
                .backgroundColor(Palette.cinnabar)
                .borderRadius(24)
                .onClick(() => this.finish())
            }
            .width('100%')
            .margin({ top: 4, bottom: 20 })
          } else {
            Text('设置会自动保存')
              .fontSize(fs(10, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 8, bottom: 20 })
          }
        }
        .width('90%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
