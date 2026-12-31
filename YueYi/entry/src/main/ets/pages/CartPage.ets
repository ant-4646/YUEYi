import { AppDatabase } from '../data/AppDatabase';
import { CartApiService, BackendCartItem } from '../service/CartApiService';
import { CartItem } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct CartPage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('backendToken') backendToken: string = '';
  @State items: BackendCartItem[] = [];
  @State localItems: CartItem[] = [];
  @State usingBackend: boolean = false;
  @State loading: boolean = true;
  onBack: () => void = () => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onAgent: () => void = () => {};

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    this.loading = true;
    this.items = [];
    this.usingBackend = false;
    if (this.backendToken.length > 0) {
      try {
        const response = await CartApiService.list(this.backendToken);
        this.items = response.items;
        this.usingBackend = true;
      } catch (err) {
        this.usingBackend = false;
      }
    }
    try {
      this.localItems = await AppDatabase.getCart();
    } catch (err) {
      this.localItems = [];
    }
    this.loading = false;
  }

  private total(): number {
    if (this.usingBackend) {
      let sum = 0;
      for (let i = 0; i < this.items.length; i++) {
        sum += this.items[i].subtotal;
      }
      return sum;
    }
    return 0;
  }

  private async removeBackend(id: number): Promise<void> {
    try {
      await CartApiService.remove(this.backendToken, id);
      await this.load();
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({ message: '删除失败', duration: 1500 });
    }
  }

  private async removeLocal(id: number): Promise<void> {
    try {
      await AppDatabase.removeFromCart(id);
      this.localItems = await AppDatabase.getCart();
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({ message: '删除失败', duration: 1500 });
    }
  }

  @Builder
  backendRow(item: BackendCartItem) {
    Row({ space: 10 }) {
      Image($rawfile(item.cover.length > 0 ? item.cover : 'images/icons/cart_line.png'))
        .width(64).height(56)
        .objectFit(ImageFit.Cover)
        .borderRadius(8)
      Column({ space: 4 }) {
        Text(item.name)
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
          .maxLines(2)
        Text('数量 ' + item.quantity.toString() + ' · ' + item.category)
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
        Text('¥' + (item.subtotal / 100).toFixed(0))
          .fontSize(fs(12, this.fontScale))
          .fontColor(Palette.cinnabar)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('移除')
        .fontSize(fs(10, this.fontScale))
        .fontColor(Palette.cinnabar)
        .padding(8)
        .onClick(() => this.removeBackend(item.id))
    }
    .width('90%')
    .padding(10)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 8 })
  }

  @Builder
  localRow(item: CartItem) {
    Row({ space: 10 }) {
      Image($rawfile(item.cover))
        .width(64).height(56)
        .objectFit(ImageFit.Cover)
        .borderRadius(8)
      Column({ space: 4 }) {
        Text(item.name)
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Text('数量 ' + item.quantity.toString() + ' · 价格以工坊报价为准')
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('移除')
        .fontSize(fs(10, this.fontScale))
        .fontColor(Palette.cinnabar)
        .padding(8)
        .onClick(() => this.removeLocal(item.id))
    }
    .width('90%')
    .padding(10)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 8 })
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
            Text('购物车')
              .fontSize(fs(27, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text(this.usingBackend ? '我的购物车' : '材料包由工坊报价，平台不代收款项')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 14, bottom: 18 })

          if (!this.loading && this.items.length === 0 && this.localItems.length === 0) {
            Column({ space: 8 }) {
              Image($rawfile('images/icons/cart_line.png')).width(48).height(48)
              Text('购物车是空的')
                .fontSize(fs(17, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor(inkColor(this.darkMode))
              Text('在商品详情页点“加入购物车”，物品会出现在这里。')
                .fontSize(fs(10, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .textAlign(TextAlign.Center)
            }
            .width('100%')
            .padding({ top: 30, bottom: 30 })
          } else if (this.usingBackend) {
            ForEach(this.items, (item: BackendCartItem) => {
              this.backendRow(item)
            }, (item: BackendCartItem) => item.id.toString())
          }
          if (this.localItems.length > 0) {
            if (this.items.length > 0) {
              Text('本机购物车')
                .fontSize(fs(12, this.fontScale))
                .fontColor(subColor(this.darkMode))
            }
            ForEach(this.localItems, (item: CartItem) => {
              this.localRow(item)
            }, (item: CartItem) => 'local-' + item.id.toString())
          }

          if (this.usingBackend && this.items.length > 0) {
            Text('合计 ¥' + (this.total() / 100).toFixed(0))
              .fontSize(fs(14, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(Palette.cinnabar)
              .width('90%')
              .textAlign(TextAlign.End)
              .padding({ top: 6, bottom: 20 })
          }
          Text('提交后请联系工坊确认价格与付款方式，平台不代收材料费。')
            .fontSize(fs(10, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .width('90%')
            .lineHeight(fs(18, this.fontScale))
            .padding({ top: 10, bottom: 20 })
          Blank().height(80)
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
