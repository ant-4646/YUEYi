import { Palette, fs, inkColor, cardBg, subColor } from '../common/Theme';

@Component
struct TabItem {
  @Prop label: string = '';
  @Prop iconOn: string = '';
  @Prop iconOff: string = '';
  @Prop active: boolean = false;
  @Prop dot: boolean = false;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  onTap: () => void = () => {};

  build() {
    Column({ space: 4 }) {
      Stack({ alignContent: Alignment.TopEnd }) {
        Image($rawfile(this.active ? this.iconOn : this.iconOff))
          .width(23).height(23)
        if (this.dot) {
          Circle()
            .width(8).height(8)
            .fill(Palette.cinnabar)
            .margin({ top: -1, right: -2 })
        }
      }
      Text(this.label)
        .fontSize(fs(10.5, this.fontScale))
        .fontColor(this.active ? Palette.cinnabar : subColor(this.darkMode))
        .fontWeight(this.active ? FontWeight.Medium : FontWeight.Normal)
    }
    .width('20%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => this.onTap())
  }
}

@Component
export struct AppTabBar {
  @Prop active: number = 0;
  @Prop homeLabel: string = '';
  @Prop messageDot: boolean = false;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('language') language: string = 'zh-CN';
  onTab: (index: number) => void = (index: number) => {};
  onCamera: () => void = () => {};

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Row() {
        TabItem({
          label: this.homeLabel.length > 0 ? this.homeLabel :
            (this.language === 'en' ? 'Home' : '首页'),
          iconOn: 'images/icons/home_on.png', iconOff: 'images/icons/home_off.png',
          active: this.active === 0,
          onTap: () => this.onTab(0)
        })
        TabItem({
          label: this.language === 'en' ? 'Map' : '地图',
          iconOn: 'images/icons/map_on.png', iconOff: 'images/icons/map_off.png',
          active: this.active === 1,
          onTap: () => this.onTab(1)
        })
        Column({ space: 3 }) {
          Stack() {
            Circle()
              .width(46).height(46)
              .fill(Palette.cinnabar)
            Image($rawfile('images/icons/camera.png'))
              .width(26).height(26)
          }
          .width(52).height(52)
          .focusable(false)
          .hoverEffect(HoverEffect.None)
          .onClick(() => this.onCamera())
          Text(this.language === 'en' ? 'Check in' : '打卡')
            .fontSize(fs(10.5, this.fontScale))
            .fontColor(Palette.cinnabar)
            .fontWeight(FontWeight.Medium)
        }
        .width('20%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .focusable(false)
        .hoverEffect(HoverEffect.None)
        .backgroundColor(Color.Transparent)
        TabItem({
          label: this.language === 'en' ? 'Messages' : '消息',
          iconOn: 'images/icons/chat_on.png', iconOff: 'images/icons/chat_off.png',
          active: this.active === 3,
          dot: this.messageDot,
          onTap: () => this.onTab(3)
        })
        TabItem({
          label: this.language === 'en' ? 'Me' : '我的',
          iconOn: 'images/icons/user_on.png', iconOff: 'images/icons/user_off.png',
          active: this.active === 4,
          onTap: () => this.onTab(4)
        })
      }
      .width('100%')
      .height(86)
      .alignItems(VerticalAlign.Center)

    }
    .width('100%')
    .height(92)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(0)
    .border({ width: { top: 1 }, color: this.darkMode ? '#33403A' : '#E7DDCD' })
    .margin({ left: 0, right: 0, bottom: 0 })
  }
}
