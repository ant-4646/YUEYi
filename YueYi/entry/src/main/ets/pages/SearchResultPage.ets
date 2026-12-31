import { AppDatabase } from '../data/AppDatabase';
import { Heritage, HeritageEvent, MapPlace, Workshop } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, shortText, subColor } from '../common/Theme';

@Component
export struct SearchResultPage {
  @Prop keyword: string = '';
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State currentKeyword: string = '';
  @State workshops: Workshop[] = [];
  @State heritage: Heritage[] = [];
  @State places: MapPlace[] = [];
  @State events: HeritageEvent[] = [];
  @State loading: boolean = true;
  @StorageLink('searchHistory') history: string[] = [];
  private hotTitles: string[] = ['广绣', '醒狮', '非遗市集', '香云纱', '糖画', '广彩'];
  onBack: () => void = () => {};
  onOpenMap: (name: string, address: string, lat: number, lng: number) => void =
    (name: string, address: string, lat: number, lng: number) => {};
  onSubmit: () => void = () => {};
  onLogin: () => void = () => {};
  onAgent: () => void = () => {};
  onOpenHeritage: (item: Heritage) => void = (item: Heritage) => {};
  onOpenEvent: (item: HeritageEvent) => void = (item: HeritageEvent) => {};

  aboutToAppear(): void {
    this.currentKeyword = this.keyword.trim();
    if (this.currentKeyword.length === 0) {
      this.loading = false;
      return;
    }
    this.search(this.currentKeyword);
  }

  private useKeyword(keyword: string): void {
    this.currentKeyword = keyword;
    this.search(keyword);
  }

  private remember(keyword: string): void {
    const value = keyword.trim();
    if (value.length === 0) {
      return;
    }
    const next: string[] = [value];
    for (let i = 0; i < this.history.length; i++) {
      if (this.history[i] !== value && next.length < 6) {
        next.push(this.history[i]);
      }
    }
    this.history = next;
  }

  private clearHistory(): void {
    this.history = [];
  }

  private async search(keyword: string): Promise<void> {
    const k = keyword.trim();
    if (k.length === 0) {
      this.workshops = [];
      this.heritage = [];
      this.places = [];
      this.events = [];
      this.loading = false;
      return;
    }
    this.loading = true;
    try {
      const allWorkshops = await AppDatabase.getWorkshops();
      const allHeritage = await AppDatabase.getHeritage();
      const allPlaces = await AppDatabase.getMapPlaces();
      const allEvents = await AppDatabase.getEvents();
      this.workshops = allWorkshops.filter((item: Workshop) =>
        item.name.indexOf(k) >= 0 || item.address.indexOf(k) >= 0);
      this.heritage = allHeritage.filter((item: Heritage) =>
        item.title.indexOf(k) >= 0 || item.category.indexOf(k) >= 0 || item.region.indexOf(k) >= 0);
      this.places = allPlaces.filter((item: MapPlace) =>
        item.name.indexOf(k) >= 0 || item.address.indexOf(k) >= 0);
      this.events = allEvents.filter((item: HeritageEvent) =>
        item.title.indexOf(k) >= 0 || item.category.indexOf(k) >= 0 ||
        item.address.indexOf(k) >= 0 || item.recurrenceText.indexOf(k) >= 0);
      this.remember(k);
    } catch (err) {
      console.error('search failed');
    }
    this.loading = false;
  }

  private titleOf(item: Workshop): string {
    return item.name;
  }

  @Builder
  resultCard(item: Workshop) {
    Column({ space: 0 }) {
      Image($rawfile(item.cover))
        .width('100%').height(188)
        .objectFit(ImageFit.Cover)
      Column({ space: 8 }) {
        Row() {
          Text(this.titleOf(item))
            .fontSize(fs(24, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Blank()
          Text('非遗收录')
            .fontSize(fs(10, this.fontScale))
            .fontColor(Palette.cinnabar)
            .backgroundColor(this.darkMode ? '#2A3530' : '#F5E8E2')
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(9)
        }
        .width('100%')
        Text(shortText(item.intro, 48))
          .fontSize(fs(13, this.fontScale))
          .lineHeight(fs(22, this.fontScale))
          .fontColor(subColor(this.darkMode))
        Row({ space: 7 }) {
          Text('地址')
            .fontSize(fs(10, this.fontScale))
            .fontColor(Palette.gold)
          Text(item.address)
            .fontSize(fs(12, this.fontScale))
            .fontColor(inkColor(this.darkMode))
            .layoutWeight(1)
          Text('地图  ›')
            .fontSize(fs(11, this.fontScale))
            .fontColor(Palette.cinnabar)
        }
        .width('100%')
        .padding({ top: 10, bottom: 10 })
        .border({ width: { top: 1 }, color: lineColor(this.darkMode) })
        .onClick(() => this.onOpenMap(this.titleOf(item), item.address, item.lat, item.lng))
      }
      .alignItems(HorizontalAlign.Start)
      .padding(16)
    }
    .width('100%')
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(22)
    .clip(true)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 14 })
  }

  private hasResults(): boolean {
    return this.workshops.length + this.events.length + this.places.length + this.heritage.length > 0;
  }

  @Builder
  contributeLine(center: boolean) {
    Text('找到一处非遗的地点？快来补充，让明珠不再蒙尘。')
      .fontSize(fs(center ? 15 : 13, this.fontScale))
      .fontWeight(center ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(Palette.cinnabar)
      .textAlign(TextAlign.Center)
      .lineHeight(fs(center ? 26 : 22, this.fontScale))
      .decoration({ type: TextDecorationType.Underline, color: Palette.cinnabar })
      .width('100%')
      .padding({ left: 20, right: 20 })
      .onClick(() => this.onSubmit())
  }

  @Builder
  emptyState() {
    Column() {
      this.contributeLine(true)
    }
    .width('100%')
    .padding({ top: 160, left: 20, right: 20 })
  }

  @Builder
  groupTitle(title: string) {
    Text(title)
      .fontSize(fs(15, this.fontScale))
      .fontWeight(FontWeight.Bold)
      .fontColor(inkColor(this.darkMode))
      .width('100%')
      .padding({ top: 16, bottom: 8 })
  }

  @Builder
  eventRow(item: HeritageEvent) {
    Row({ space: 10 }) {
      Image($rawfile(item.cover))
        .width(66).height(58)
        .borderRadius(10)
        .objectFit(ImageFit.Cover)
      Column({ space: 3 }) {
        Text(item.title)
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Medium)
          .fontColor(inkColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(item.startDate + ' · ' + item.recurrenceText)
          .fontSize(fs(9, this.fontScale))
          .fontColor(Palette.cinnabar)
          .maxLines(1)
        Text(item.address)
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .onClick(() => this.onOpenEvent(item))
      Text('地图 ›')
        .fontSize(fs(10, this.fontScale))
        .fontColor(Palette.cinnabar)
        .onClick(() => this.onOpenMap(item.title, item.address, item.lat, item.lng))
    }
    .width('100%')
    .padding(10)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 8 })
  }

  @Builder
  placeRow(item: MapPlace) {
    Row({ space: 10 }) {
      Column({ space: 3 }) {
        Text(item.name)
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Medium)
          .fontColor(inkColor(this.darkMode))
        Text(item.address)
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('地图 ›')
        .fontSize(fs(10, this.fontScale))
        .fontColor(Palette.cinnabar)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 8 })
    .onClick(() => this.onOpenMap(item.name, item.address, item.lat, item.lng))
  }

  @Builder
  keywordChip(keyword: string) {
    Text(keyword)
      .fontSize(fs(12, this.fontScale))
      .fontColor(inkColor(this.darkMode))
      .backgroundColor(cardBg(this.darkMode))
      .border({ width: 1, color: lineColor(this.darkMode) })
      .borderRadius(16)
      .padding({ left: 14, right: 14, top: 8, bottom: 8 })
      .margin({ right: 8, bottom: 8 })
      .onClick(() => this.useKeyword(keyword))
  }

  @Builder
  searchLanding() {
    Column({ space: 0 }) {
      Row() {
        Text('热点标题')
          .fontSize(fs(18, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Blank()
        Text('大家都在看')
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .width('100%')
      .padding({ top: 8, bottom: 12 })

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(this.hotTitles, (item: string) => {
          this.keywordChip(item)
        }, (item: string) => item)
      }
      .width('100%')

      Row() {
        Text('搜索历史')
          .fontSize(fs(18, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Blank()
        if (this.history.length > 0) {
          Text('清空')
            .fontSize(fs(11, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .onClick(() => this.clearHistory())
        }
      }
      .width('100%')
      .padding({ top: 22, bottom: 12 })

      if (this.history.length > 0) {
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.history, (item: string) => {
            this.keywordChip(item)
          }, (item: string) => item)
        }
        .width('100%')
      } else {
        Text('还没有搜索历史，点上面的热词试试。')
          .fontSize(fs(11, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .width('100%')
          .padding({ top: 4, bottom: 12 })
      }

      Column({ space: 4 }) {
        Text('也可以直接输入')
          .fontSize(fs(12, this.fontScale))
          .fontColor(Palette.cinnabar)
        Text('搜非遗项目、工坊、活动或地点，比如“广绣”“醒狮”“市集”。')
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .lineHeight(fs(18, this.fontScale))
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .padding(14)
      .backgroundColor(cardBg(this.darkMode))
      .borderRadius(14)
      .border({ width: 1, color: lineColor(this.darkMode) })
      .margin({ top: 16 })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 4 })
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        AppHeader({
          showSearch: true, showBack: true, searchText: this.currentKeyword,
          onBack: () => this.onBack(),
          onSearch: (value: string) => {
            this.currentKeyword = value;
            this.search(value);
          },
          onLogin: () => this.onLogin(),
          onAgent: () => this.onAgent()
        })

        if (this.currentKeyword.trim().length === 0) {
          Column() {
            this.contributeLine(false)
          }
          .width('100%')
          .padding({ top: 6, bottom: 8 })
        }

        Scroll() {
          Column({ space: 0 }) {
            if (this.currentKeyword.trim().length === 0) {
              this.searchLanding()
            } else {
            if (!this.loading && !this.hasResults()) {
              this.emptyState()
            } else {
            Row() {
              Column({ space: 3 }) {
                Text('搜索结果')
                  .fontSize(fs(12, this.fontScale))
                  .fontColor(subColor(this.darkMode))
                Text(this.currentKeyword.length > 0 ? '“' + this.currentKeyword + '”' : '全部非遗')
                  .fontSize(fs(22, this.fontScale))
                  .fontWeight(FontWeight.Bold)
                  .fontColor(inkColor(this.darkMode))
              }
              .alignItems(HorizontalAlign.Start)
              Blank()
              Text((this.workshops.length + this.events.length + this.places.length +
                this.heritage.length) + ' 条结果')
                .fontSize(fs(11, this.fontScale))
                .fontColor(Palette.cinnabar)
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 8, bottom: 14 })

            if (this.loading) {
              Text('正在寻找…')
                .fontSize(fs(13, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .margin({ top: 50 })
            } else {
              if (this.workshops.length > 0) {
                ForEach(this.workshops, (item: Workshop) => {
                  this.resultCard(item)
                }, (item: Workshop) => item.id.toString())
              }

              if (this.events.length > 0) {
                this.groupTitle('相关活动')
                ForEach(this.events, (item: HeritageEvent) => {
                  this.eventRow(item)
                }, (item: HeritageEvent) => item.id.toString())
              }

              if (this.places.length > 0) {
                this.groupTitle('相关地点')
                ForEach(this.places, (item: MapPlace) => {
                  this.placeRow(item)
                }, (item: MapPlace) => item.id.toString())
              }

              if (this.heritage.length > 0) {
                this.groupTitle('相关非遗')
                ForEach(this.heritage.slice(0, 6), (item: Heritage) => {
                  Row({ space: 8 }) {
                    Text(item.title + ' · ' + item.region)
                      .fontSize(fs(12, this.fontScale))
                      .fontColor(Palette.cinnabar)
                      .layoutWeight(1)
                      .onClick(() => this.onOpenHeritage(item))
                    Text('地图 ›')
                      .fontSize(fs(10, this.fontScale))
                      .fontColor(Palette.cinnabar)
                      .onClick(() => this.onOpenMap(item.title, item.address, item.lat, item.lng))
                  }
                  .width('100%')
                  .padding({ top: 10, bottom: 10 })
                  .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })
                }, (item: Heritage) => item.id.toString())
              }

            }
            }
            }
            Blank().height(130)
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
    .width('100%').height('100%')
  }
}
