import { Palette, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct AppHeader {
  @Prop showSearch: boolean = true;
  @Prop showBack: boolean = false;
  @Prop searchText: string = '';
  @Prop pageTitle: string = '';
  @Prop transparent: boolean = false;
  @Prop showAccount: boolean = true;
  @Prop tapToOpenSearch: boolean = false;
  @Prop searchPlaceholder: string = '';
  @Prop showMallFilter: boolean = false;
  @Prop mallFilter: number = 0;
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('nickname') nickname: string = '未登录';
  @StorageLink('avatar') avatar: string = 'images/avatars/guest.png';
  @StorageLink('language') language: string = 'zh-CN';
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State typed: string = '';
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onOpenSearch: () => void = () => {};
  onLogin: () => void = () => {};
  onBack: () => void = () => {};
  onAgent: () => void = () => {};
  onMallFilter: (index: number) => void = (index: number) => {};

  aboutToAppear(): void {
    // The search box is input only; it never echoes the previous page's keyword, address or title.
    this.typed = '';
  }

  build() {
    Row({ space: 8 }) {
      if (this.showBack) {
        Button() {
          Image($rawfile('images/icons/back.png'))
            .width(21).height(21)
            .fillColor(inkColor(this.darkMode))
        }
        .width(38).height(38)
        .backgroundColor(Color.Transparent)
        .borderRadius(19)
        .onClick(() => this.onBack())
      }

      if (this.showMallFilter) {
        Row({ space: 8 }) {
          Select([
            { value: '全部' },
            { value: '购票' },
            { value: '成品' },
            { value: '半成品' },
            { value: '工具共享' },
            { value: '材料' }
          ])
            .selected(this.mallFilter)
            .value(['全部', '购票', '成品', '半成品', '工具共享', '材料'][this.mallFilter])
            .width(92)
            .height(38)
            .font({ size: fs(11, this.fontScale) })
            .fontColor(inkColor(this.darkMode))
            .selectedOptionFontColor(Palette.cinnabar)
            .backgroundColor(this.darkMode ? '#24302A' : '#EFE7D8')
            .borderRadius(19)
            .border({ width: 1, color: this.darkMode ? '#3A4A42' : '#E0D6C5' })
            .onSelect((index: number) => this.onMallFilter(index))
          Row() {
            Image($rawfile('images/icons/search.png'))
              .width(16).height(16)
              .margin({ left: 10, right: 5 })
            Text(this.searchPlaceholder.length > 0 ? this.searchPlaceholder : '搜索商品或工具')
              .layoutWeight(1)
              .fontSize(fs(12, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .layoutWeight(1)
          .height(38)
          .backgroundColor(this.darkMode ? '#24302A' : '#EFE7D8')
          .borderRadius(19)
          .border({ width: 1, color: this.darkMode ? '#3A4A42' : '#E0D6C5' })
          .onClick(() => this.onOpenSearch())
        }
        .layoutWeight(1)
      } else if (this.showSearch) {
        if (this.tapToOpenSearch) {
          Row() {
            Image($rawfile('images/icons/search.png'))
              .width(18).height(18)
              .margin({ left: 13, right: 6 })
            Text(this.searchPlaceholder.length > 0 ? this.searchPlaceholder :
              (this.language === 'en' ? 'Search heritage' : '非遗搜索'))
              .layoutWeight(1)
              .height(40)
              .fontSize(fs(14, this.fontScale))
              .fontColor(subColor(this.darkMode))
            Text(this.language === 'en' ? 'Search' : '搜索')
              .fontSize(fs(12, this.fontScale))
              .fontColor(Palette.cinnabar)
              .fontWeight(FontWeight.Medium)
              .textAlign(TextAlign.Center)
              .height(30)
              .padding({ left: 10, right: 10 })
              .margin({ right: 4, left: 3 })
              .backgroundColor(this.darkMode ? '#2A3530' : '#F5E8E2')
          }
          .height(42)
          .layoutWeight(1)
          .backgroundColor(this.darkMode ? '#24302A' : '#EFE7D8')
          .borderRadius(21)
          .border({ width: 1, color: this.darkMode ? '#3A4A42' : '#E0D6C5' })
          .onClick(() => this.onOpenSearch())
        } else {
          Row() {
            Image($rawfile('images/icons/search.png'))
              .width(18).height(18)
              .margin({ left: 13, right: 6 })
              .onClick(() => this.onSearch(this.typed))
            TextInput({
              placeholder: this.searchPlaceholder.length > 0 ? this.searchPlaceholder :
                (this.language === 'en' ? 'Search heritage' : '非遗搜索'),
              text: this.typed
            })
              .layoutWeight(1)
              .height(40)
              .fontSize(fs(14, this.fontScale))
              .fontColor(inkColor(this.darkMode))
              .placeholderColor(subColor(this.darkMode))
              .backgroundColor(Color.Transparent)
              .caretColor(Palette.cinnabar)
              .enterKeyType(EnterKeyType.Search)
              .onChange((value: string) => { this.typed = value; })
              .onSubmit(() => this.onSearch(this.typed))
            Text(this.language === 'en' ? 'Search' : '搜索')
              .fontSize(fs(12, this.fontScale))
              .fontColor(Palette.cinnabar)
              .fontWeight(FontWeight.Medium)
              .textAlign(TextAlign.Center)
              .height(30)
              .padding({ left: 10, right: 10 })
              .margin({ right: 4, left: 3 })
              .backgroundColor(this.darkMode ? '#2A3530' : '#F5E8E2')
              .borderRadius(0)
              .onClick(() => this.onSearch(this.typed))
          }
          .height(42)
          .layoutWeight(1)
          .backgroundColor(this.transparent
            ? (this.darkMode ? '#D91C2420' : '#E6FFFDF8')
            : (this.darkMode ? '#24302A' : '#EFE7D8'))
          .borderRadius(21)
          .border({ width: 1, color: this.darkMode ? '#3A4A42' : '#E0D6C5' })
        }
      } else {
        Text(this.pageTitle)
          .fontSize(fs(20, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
      }

      if (this.showAccount) {
        if (this.isLoggedIn) {
          Row({ space: 6 }) {
            Image($rawfile(this.avatar))
              .width(34).height(34)
              .borderRadius(17)
              .border({ width: 1.5, color: Palette.gold })
            Text(this.nickname)
              .fontSize(fs(12, this.fontScale))
              .fontColor(inkColor(this.darkMode))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .constraintSize({ maxWidth: 52 })
          }
          .onClick(() => this.onLogin())
        } else {
          Text(this.language === 'en' ? 'Log in' : '登录')
            .fontSize(fs(14, this.fontScale))
            .fontColor(Palette.cinnabar)
            .fontWeight(FontWeight.Medium)
            .padding({ left: 8, right: 8, top: 8, bottom: 8 })
            .onClick(() => this.onLogin())
        }
      }
    }
    .width('100%')
    .height(62)
    .padding({ left: 20, right: 20 })
    .backgroundColor(this.transparent ? Color.Transparent : pageBg(this.darkMode))
  }
}
