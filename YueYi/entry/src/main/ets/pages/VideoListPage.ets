import { Heritage } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, shortText, subColor } from '../common/Theme';

@Component
export struct VideoListPage {
  @Prop heritage: Heritage[] = [];
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  onBack: () => void = () => {};
  onOpenHeritage: (item: Heritage) => void = (item: Heritage) => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onLogin: () => void = () => {};
  onAgent: () => void = () => {};

  @Builder
  videoCard(item: Heritage) {
    Column({ space: 6 }) {
      Stack({ alignContent: Alignment.BottomStart }) {
        Image($rawfile(item.cover))
          .width('100%').height(122)
          .objectFit(ImageFit.Cover)
        Row({ space: 4 }) {
          Circle().width(18).height(18).fill('#B3000000')
          Text('▶').fontSize(7).fontColor('#FFFDF8')
        }
        .padding({ left: 6, right: 6, top: 4, bottom: 4 })
        .backgroundColor('#66000000')
        .borderRadius(10)
        .margin(7)
      }
      .width('100%').height(122)
      .borderRadius(12)
      .clip(true)
      Text(item.title)
        .fontSize(fs(13, this.fontScale))
        .fontWeight(FontWeight.Medium)
        .fontColor(inkColor(this.darkMode))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
      Row() {
        Text(item.region + ' · ' + item.duration)
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
        Blank()
        Text(item.category)
          .fontSize(fs(9, this.fontScale))
          .fontColor(Palette.cinnabar)
      }
      .width('100%')
    }
    .width('100%')
    .padding(8)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .onClick(() => this.onOpenHeritage(item))
  }

  build() {
    Column() {
      AppHeader({
        showSearch: true, showBack: true, searchText: '',
        onBack: () => this.onBack(),
        onSearch: (keyword: string) => this.onSearch(keyword),
        onLogin: () => this.onLogin(),
        onAgent: () => this.onAgent()
      })
      Row() {
        Column({ space: 4 }) {
          Text('非遗学习视频')
            .fontSize(fs(25, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Text('从一门手艺，读懂岭南')
            .fontSize(fs(11, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text(this.heritage.length.toString() + ' 个视频')
          .fontSize(fs(10, this.fontScale))
          .fontColor(Palette.cinnabar)
          .backgroundColor(this.darkMode ? '#2A3530' : '#F5E8E2')
          .padding({ left: 9, right: 9, top: 5, bottom: 5 })
          .borderRadius(11)
      }
      .width('90%')
      .padding({ top: 8, bottom: 12 })

      Grid() {
        ForEach(this.heritage, (item: Heritage) => {
          GridItem() {
            this.videoCard(item)
          }
        }, (item: Heritage) => item.id.toString())
      }
      .columnsTemplate('1fr 1fr')
      .columnsGap(10)
      .rowsGap(10)
      .width('90%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .padding({ bottom: 18 })
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
