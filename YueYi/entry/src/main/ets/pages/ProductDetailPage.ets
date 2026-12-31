import { AppDatabase } from '../data/AppDatabase';
import { CartApiService } from '../service/CartApiService';
import { ProductItem } from '../model/Models';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct ProductDetailPage {
  @Prop product: ProductItem = { id: 0, title: '', subtitle: '', cover: '', price: '' };
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State quantity: number = 1;
  @StorageLink('backendToken') backendToken: string = '';
  @State adding: boolean = false;
  onBack: () => void = () => {};
  onOpenCart: () => void = () => {};
  onAgent: () => void = () => {};
  onNeedLogin: () => void = () => {};

  private priceText(): string {
    return this.product.price.length > 0 ? this.product.price : '价格咨询';
  }

  private async addToCart(): Promise<void> {
    if (this.adding) {
      return;
    }
    this.adding = true;
    try {
      if (this.backendToken.length > 0) {
        await CartApiService.add(this.backendToken, this.product.id, 1);
      } else {
        await AppDatabase.addToCart(this.product.id, this.product.title, this.product.cover);
      }
      this.getUIContext().getPromptAction().showToast({
        message: '已加入购物车：' + this.product.title, duration: 1800
      });
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({
        message: '加入购物车失败', duration: 1800
      });
    }
    this.adding = false;
  }

  private async buyNow(): Promise<void> {
    await this.addToCart();
    this.onOpenCart();
  }

  @Builder
  serviceRow(icon: string, title: string, desc: string) {
    Row({ space: 10 }) {
      Text(icon)
        .fontSize(fs(15, this.fontScale))
        .width(28).textAlign(TextAlign.Center)
      Column({ space: 2 }) {
        Text(title)
          .fontSize(fs(12, this.fontScale))
          .fontWeight(FontWeight.Medium)
          .fontColor(inkColor(this.darkMode))
        Text(desc)
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 7, bottom: 7 })
  }

  @Builder
  specRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(fs(10, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width(54)
      Text(value)
        .fontSize(fs(11, this.fontScale))
        .fontColor(inkColor(this.darkMode))
        .layoutWeight(1)
      Text('›')
        .fontSize(fs(16, this.fontScale))
        .fontColor(subColor(this.darkMode))
    }
    .width('100%')
    .padding({ top: 9, bottom: 9 })
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Scroll() {
        Column({ space: 0 }) {
          Stack({ alignContent: Alignment.TopStart }) {
            Image($rawfile(this.product.cover))
              .width('100%').height(390)
              .objectFit(ImageFit.Cover)
            Row() {
              Text('‹')
                .fontSize(30)
                .fontColor('#FFFDF8')
                .width(40).height(40)
                .textAlign(TextAlign.Center)
                .backgroundColor('#66000000')
                .borderRadius(20)
                .onClick(() => this.onBack())
              Blank()
              Text('↗')
                .fontSize(18)
                .fontColor('#FFFDF8')
                .width(40).height(40)
                .textAlign(TextAlign.Center)
                .backgroundColor('#66000000')
                .borderRadius(20)
                .margin({ right: 8 })
                .onClick(() => {
                  this.getUIContext().getPromptAction().showToast({
                    message: '演示版暂不支持分享', duration: 1600
                  });
                })
              Text('⋯')
                .fontSize(18)
                .fontColor('#FFFDF8')
                .width(40).height(40)
                .textAlign(TextAlign.Center)
                .backgroundColor('#66000000')
                .borderRadius(20)
                .onClick(() => this.onAgent())
            }
            .width('100%')
            .padding({ left: 12, right: 12, top: 12 })
            Text('图集 1 / 1')
              .fontSize(fs(9, this.fontScale))
              .fontColor('#FFFDF8')
              .backgroundColor('#66000000')
              .padding({ left: 9, right: 9, top: 4, bottom: 4 })
              .borderRadius(10)
              .position({ x: '75%', y: 344 })
          }
          .width('100%').height(390)

          Column({ space: 0 }) {
            Row() {
              Text('¥')
                .fontSize(fs(14, this.fontScale))
                .fontColor('#FFFDF8')
              Text(this.priceText().replace('¥', ''))
                .fontSize(fs(34, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFDF8')
              Blank()
              Column({ space: 2 }) {
                Text('工坊直发')
                  .fontSize(fs(10, this.fontScale))
                  .fontColor('#FFFDF8')
                Text('已售 1')
                  .fontSize(fs(9, this.fontScale))
                  .fontColor('#DDFFFDF8')
              }
              .alignItems(HorizontalAlign.End)
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 16, bottom: 12 })
            Text('价格由工坊报价，平台不代收材料费')
              .fontSize(fs(9, this.fontScale))
              .fontColor('#DDFFFDF8')
              .width('100%')
              .padding({ left: 20, right: 20, bottom: 12 })
          }
          .width('100%')
          .backgroundColor(Palette.cinnabar)

          Column({ space: 0 }) {
            this.serviceRow('✓', '正品保障', '工坊直发，支持到店自提')
            Divider().color(lineColor(this.darkMode)).margin({ left: 38 })
            this.serviceRow('↺', '7 天可退', '未使用、不影响二次销售')
            Divider().color(lineColor(this.darkMode)).margin({ left: 38 })
            this.serviceRow('♡', '公益支持', '购买即支持非遗工坊')
          }
          .width('100%')
          .padding({ left: 14, right: 14, top: 4, bottom: 4 })
          .backgroundColor(this.darkMode ? '#24302A' : '#FBF5EA')

          Column({ space: 0 }) {
            Text(this.product.title)
              .fontSize(fs(18, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
              .margin({ top: 14, bottom: 5 })
            Text(this.product.subtitle)
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
              .margin({ bottom: 12 })

            Divider().color(lineColor(this.darkMode))

            Row() {
              Text('已选')
                .fontSize(fs(11, this.fontScale))
                .fontColor(subColor(this.darkMode))
              Text('1 件')
                .fontSize(fs(11, this.fontScale))
                .fontColor(inkColor(this.darkMode))
                .margin({ left: 10 })
              Blank()
              Text('－')
                .fontSize(fs(15, this.fontScale))
                .fontColor(this.quantity <= 1 ? subColor(this.darkMode) : inkColor(this.darkMode))
                .width(30).height(28).textAlign(TextAlign.Center)
                .onClick(() => {
                  if (this.quantity > 1) {
                    this.quantity--;
                  }
                })
              Text(this.quantity.toString())
                .fontSize(fs(12, this.fontScale))
                .fontColor(inkColor(this.darkMode))
                .width(26).textAlign(TextAlign.Center)
              Text('＋')
                .fontSize(fs(15, this.fontScale))
                .fontColor(inkColor(this.darkMode))
                .width(30).height(28).textAlign(TextAlign.Center)
                .onClick(() => { this.quantity++; })
            }
            .width('100%')
            .padding({ top: 10, bottom: 10 })

            Divider().color(lineColor(this.darkMode))

            this.specRow('送至', '广东省广州市 · 工坊发货')
            this.specRow('运费', '包邮')
            this.specRow('说明', '手工制品，颜色和纹理略有差异')
          }
          .width('90%')
          .alignItems(HorizontalAlign.Start)
          .padding({ left: 4, right: 4, bottom: 14 })

          Column({ space: 6 }) {
            Text('作品说明')
              .fontSize(fs(16, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text('由非遗工坊手工制作。每一件都有细微差异，介意者请谨慎购买。')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .lineHeight(fs(19, this.fontScale))
              .width('100%')
            Text('购买后由工坊直接发货，平台不收取材料费，也不提供支付担保。')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .lineHeight(fs(19, this.fontScale))
              .width('100%')
            Text('支持到店自提；如需刻字、定制尺寸，请先联系工坊。')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .lineHeight(fs(19, this.fontScale))
              .width('100%')
          }
          .width('90%')
          .padding({ top: 14, bottom: 110 })

          Blank().height(90)
        }
        .width('100%')
      }
      .width('100%').height('100%')
      .scrollBar(BarState.Off)

      Row() {
        Column({ space: 2 }) {
          Text('店铺').fontSize(fs(10, this.fontScale)).fontColor(subColor(this.darkMode))
        }
        .width(48).onClick(() => this.onAgent())
        Column({ space: 2 }) {
          Text('客服').fontSize(fs(10, this.fontScale)).fontColor(subColor(this.darkMode))
        }
        .width(48).onClick(() => this.onAgent())
        Column({ space: 2 }) {
          Text('购物车').fontSize(fs(10, this.fontScale)).fontColor(subColor(this.darkMode))
        }
        .width(56).onClick(() => this.onOpenCart())

        Text('加入购物车')
          .fontSize(fs(12, this.fontScale))
          .fontColor(Palette.cinnabar)
          .backgroundColor(this.darkMode ? '#3A2A24' : '#FBE9DF')
          .height(42)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .borderRadius(21)
          .margin({ left: 4, right: 4 })
          .onClick(() => this.addToCart())

        Text('立即购买')
          .fontSize(fs(12, this.fontScale))
          .fontColor('#FFFDF8')
          .backgroundColor(Palette.cinnabar)
          .height(42)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .borderRadius(21)
          .margin({ left: 4, right: 4 })
          .onClick(() => this.buyNow())
      }
      .width('100%')
      .padding({ left: 8, right: 12, top: 8, bottom: 12 })
      .backgroundColor(cardBg(this.darkMode))
      .border({ width: { top: 1 }, color: lineColor(this.darkMode) })
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
