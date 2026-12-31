import { Palette, fs, inkColor, pageBg, subColor } from '../common/Theme';

@Component
export struct SubmitSuccessPage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  onDone: () => void = () => {};

  build() {
    Column() {
      Blank()
      Stack({ alignContent: Alignment.Center }) {
        Circle()
          .width(104).height(104)
          .fill(this.darkMode ? '#24302A' : '#EDF3EE')
        Text('✓')
          .fontSize(48)
          .fontColor(Palette.green)
      }
      Text('提交成功')
        .fontSize(fs(27, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(inkColor(this.darkMode))
        .margin({ top: 22 })
      Text('您的提交将在七天内审核，\n会有专人与您交接。')
        .fontSize(fs(15, this.fontScale))
        .lineHeight(fs(26, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .textAlign(TextAlign.Center)
        .margin({ top: 12 })
      Text('感谢您为广东非遗补充一条线索')
        .fontSize(fs(11, this.fontScale))
        .fontColor(Palette.gold)
        .margin({ top: 16 })
      Blank()
      Text('回到首页')
        .fontSize(fs(14, this.fontScale))
        .fontColor('#FFFDF8')
        .textAlign(TextAlign.Center)
        .width('82%').height(48)
        .backgroundColor(Palette.cinnabar)
        .borderRadius(24)
        .margin({ bottom: 30 })
        .onClick(() => this.onDone())
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
