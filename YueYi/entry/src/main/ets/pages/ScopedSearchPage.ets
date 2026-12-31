import { Heritage, HeritageEvent } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

interface ScopedShopItem {
  name: string;
  category: string;
  price: string;
}

@Component
export struct ScopedSearchPage {
  @Prop scope: string = 'mall';
  @Prop heritage: Heritage[] = [];
  @Prop followedIds: number[] = [];
  @Prop category: string = '全部';
  @Prop events: HeritageEvent[] = [];
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State query: string = '';
  private shopItems: ScopedShopItem[] = [
    { name: '广彩瓷盘 · 成品', category: '成品', price: '¥168' },
    { name: '广绣团扇 · 成品', category: '成品', price: '¥128' },
    { name: '佛山狮头摆件 · 成品', category: '成品', price: '¥198' },
    { name: '香云纱围巾 · 成品', category: '成品', price: '¥238' },
    { name: '广绣绣绷 · 半成品', category: '半成品', price: '¥68' },
    { name: '狮头扎作 · 半成品', category: '半成品', price: '¥98' },
    { name: '灰塑小样 · 半成品', category: '半成品', price: '¥48' },
    { name: '木雕粗坯 · 半成品', category: '半成品', price: '¥58' },
    { name: '广绣绣绷 + 绷架', category: '工具共享', price: '押金 ¥50' },
    { name: '拉坯机', category: '工具共享', price: '押金 ¥100' },
    { name: '木雕雕刻刀套装', category: '工具共享', price: '押金 ¥80' },
    { name: '狮头扎作工具', category: '工具共享', price: '押金 ¥60' },
    { name: '灰塑批刀套装', category: '工具共享', price: '押金 ¥40' },
    { name: '广彩瓷绘制材料包', category: '材料', price: '价格咨询' },
    { name: '广绣入门绣绷材料包', category: '材料', price: '价格咨询' },
    { name: '佛山狮头扎作材料包', category: '材料', price: '价格咨询' },
    { name: '香云纱面料', category: '材料', price: '价格咨询' }
  ];
  onBack: () => void = () => {};
  onOpenHeritage: (item: Heritage) => void = (item: Heritage) => {};
  onOpenEvent: (item: HeritageEvent) => void = (item: HeritageEvent) => {};
  onAgent: () => void = () => {};

  private followedHeritage(): Heritage[] {
    return this.heritage.filter((item: Heritage) =>
      this.followedIds.indexOf(item.id) >= 0);
  }

  private visibleHeritage(): Heritage[] {
    const q = this.query.trim();
    const list = this.followedHeritage();
    if (q.length === 0) {
      return list;
    }
    return list.filter((item: Heritage) =>
      item.title.indexOf(q) >= 0 || item.region.indexOf(q) >= 0 ||
      item.category.indexOf(q) >= 0);
  }

  private visibleEvents(): HeritageEvent[] {
    const q = this.query.trim();
    if (q.length === 0) {
      return this.events;
    }
    return this.events.filter((item: HeritageEvent) =>
      item.title.indexOf(q) >= 0 || item.address.indexOf(q) >= 0);
  }

  private visibleShopItems(): ScopedShopItem[] {
    const q = this.query.trim();
    return this.shopItems.filter((item: ScopedShopItem) => {
      const categoryMatch = this.category === '全部' || item.category === this.category;
      const queryMatch = q.length === 0 || item.name.indexOf(q) >= 0 || item.category.indexOf(q) >= 0;
      return categoryMatch && queryMatch;
    });
  }

  @Builder
  heritageRow(item: Heritage) {
    Row({ space: 10 }) {
      Image($rawfile(item.cover))
        .width(62).height(54)
        .borderRadius(10)
        .objectFit(ImageFit.Cover)
      Column({ space: 3 }) {
        Text(item.title)
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Text(item.region + ' · ' + item.category)
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('90%')
    .padding(10)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 8 })
    .onClick(() => this.onOpenHeritage(item))
  }

  @Builder
  eventRow(item: HeritageEvent) {
    Row({ space: 10 }) {
      Image($rawfile(item.cover))
        .width(62).height(54)
        .borderRadius(10)
        .objectFit(ImageFit.Cover)
      Column({ space: 3 }) {
        Text(item.title)
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Text(item.startDate + ' · ' + item.address)
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('购票')
        .fontSize(fs(10, this.fontScale))
        .fontColor('#FFFDF8')
        .backgroundColor(Palette.cinnabar)
        .padding({ left: 10, right: 10, top: 5, bottom: 5 })
        .borderRadius(13)
    }
    .width('90%')
    .padding(10)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 8 })
    .onClick(() => this.onOpenEvent(item))
  }

  @Builder
  shopRow(item: ScopedShopItem) {
    Row() {
      Column({ space: 3 }) {
        Text(item.name)
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Text(item.category)
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text(item.price)
        .fontSize(fs(12, this.fontScale))
        .fontColor(Palette.cinnabar)
    }
    .width('90%')
    .padding(14)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 8 })
  }

  build() {
    Column() {
      AppHeader({
        showSearch: true, showBack: true, showAccount: false, searchText: '',
        searchPlaceholder: this.scope === 'follow' ? '搜索我的关注' : '搜索商品、工具、材料',
        onBack: () => this.onBack(),
        onSearch: (value: string) => { this.query = value; },
        onAgent: () => this.onAgent()
      })

      Scroll() {
        Column({ space: 0 }) {
          Column({ space: 4 }) {
            Text(this.scope === 'follow' ? '搜索我的关注' : '搜索商城')
              .fontSize(fs(25, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text(this.scope === 'follow'
              ? '只搜索你已关注的非遗'
              : (this.category === '全部'
                ? '购票、成品、半成品、工具共享和材料'
                : (this.category === '购票'
                  ? '当前只搜购票活动'
                  : '当前只搜「' + this.category + '」')))
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 14, bottom: 14 })

          if (this.scope === 'follow') {
            if (this.visibleHeritage().length === 0) {
              Text(this.followedIds.length === 0 ? '还没有关注，先去推荐页关注几项。' : '没有找到相关关注')
                .fontSize(fs(13, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding({ top: 60 })
            } else {
              ForEach(this.visibleHeritage(), (item: Heritage) => {
                this.heritageRow(item)
              }, (item: Heritage) => item.id.toString())
            }
          } else if (this.category === '购票') {
            ForEach(this.visibleEvents(), (item: HeritageEvent) => {
              this.eventRow(item)
            }, (item: HeritageEvent) => item.id.toString())
            if (this.visibleEvents().length === 0) {
              Text('没有找到相关购票活动')
                .fontSize(fs(13, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding({ top: 60 })
            }
          } else {
            ForEach(this.visibleShopItems(), (item: ScopedShopItem) => {
              this.shopRow(item)
            }, (item: ScopedShopItem) => item.category + item.name)
            if (this.visibleShopItems().length === 0) {
              Text('没有找到相关商品或工具')
                .fontSize(fs(13, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .width('100%')
                .textAlign(TextAlign.Center)
                .padding({ top: 60 })
            }
          }
          Blank().height(120)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
