import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct AmountPage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  onBack: () => void = () => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onAgent: () => void = () => {};

  @Builder
  amountRow(label: string, value: string, highlight: boolean) {
    Row() {
      Text(label)
        .fontSize(fs(13, this.fontScale))
        .fontColor(inkColor(this.darkMode))
      Blank()
      Text(value)
        .fontSize(fs(15, this.fontScale))
        .fontWeight(highlight ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(highlight ? Palette.cinnabar : subColor(this.darkMode))
    }
    .width('100%')
    .height(52)
    .padding({ left: 14, right: 14 })
    .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })
  }

  build() {
    Column() {
      AppHeader({
        showSearch: true, showBack: true, searchText: '', onBack: () => this.onBack(),
        onSearch: (keyword: string) => this.onSearch(keyword),
        onAgent: () => this.onAgent()
      })
      Scroll() {
        Column({ space: 0 }) {
          Column({ space: 4 }) {
            Text('我的金额')
              .fontSize(fs(27, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text('材料包、活动等费用记录')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 14, bottom: 16 })

          Column({ space: 4 }) {
            Text('账户余额')
              .fontSize(fs(10, this.fontScale))
              .fontColor(subColor(this.darkMode))
            Text('¥0.00')
              .fontSize(fs(36, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
          }
          .width('90%')
          .padding(18)
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(18)
          .border({ width: 1, color: lineColor(this.darkMode) })
          .margin({ bottom: 14 })

          Column() {
            this.amountRow('待支付', '¥0.00', true)
            this.amountRow('已支付', '¥0.00', false)
            this.amountRow('退款', '¥0.00', false)
          }
          .width('90%')
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(18)
          .border({ width: 1, color: lineColor(this.darkMode) })

          Text('公益课程和活动不收费；材料包按成本价，由主办方统一收款。')
            .fontSize(fs(10, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .width('90%')
            .padding({ top: 14 })
          Blank().height(120)
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
