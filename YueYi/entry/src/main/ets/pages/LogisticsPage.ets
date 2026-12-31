import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct LogisticsPage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  onBack: () => void = () => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onAgent: () => void = () => {};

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
            Text('物流')
              .fontSize(fs(27, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text('材料包发货后，这里会显示快递单号')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 14, bottom: 18 })

          Column({ space: 8 }) {
            Image($rawfile('images/icons/truck_line.png')).width(48).height(48)
            Text('暂无物流信息')
              .fontSize(fs(17, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
            Text('预约材料包或领取活动物料后，发货信息会出现在这里。')
              .fontSize(fs(10, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .textAlign(TextAlign.Center)
          }
          .width('90%')
          .padding({ top: 28, bottom: 28, left: 18, right: 18 })
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(18)
          .border({ width: 1, color: lineColor(this.darkMode) })

          Row({ space: 8 }) {
            Text('提示')
              .fontSize(fs(9, this.fontScale))
              .fontColor(Palette.green)
              .border({ width: 1, color: Palette.green })
              .padding({ left: 7, right: 7, top: 2, bottom: 2 })
            Text('快递信息由主办方或工坊填写，平台不代收运费。')
              .fontSize(fs(10, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .layoutWeight(1)
          }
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
