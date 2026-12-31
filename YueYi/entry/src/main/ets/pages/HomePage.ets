import { Banner, Course, Heritage, HeritageEvent, ProductItem, Workshop } from '../model/Models';
import { AppDatabase } from '../data/AppDatabase';
import { CartApiService } from '../service/CartApiService';
import { Metrics, Palette, Type, cardBg, fs, inkColor, lineColor, pageBg, shortText, softBg, subColor } from '../common/Theme';

interface SharedTool {
  id: number;
  name: string;
  workshop: string;
  deposit: string;
  status: string;
  note: string;
}

interface ChallengeItem {
  id: string;
  title: string;
  subtitle: string;
  tag: string;
}

@Component
export struct HomePage {
  @Prop heritage: Heritage[] = [];
  @Prop banners: Banner[] = [];
  @Prop workshops: Workshop[] = [];
  @Prop events: HeritageEvent[] = [];
  @Prop courses: Course[] = [];
  onOpenProduct: (item: ProductItem) => void = (item: ProductItem) => {};
  onOpenTicketDetail: (item: HeritageEvent) => void = (item: HeritageEvent) => {};
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('backendToken') backendToken: string = '';
  @Link homeTab: number;
  @State toolFilter: number = 0;
  @State playMakeMode: number = 0;
  @Link mallFilter: number;
  @Link followedIds: number[];
  private shopFilters: string[] = ['全部', '购票', '成品', '半成品', '工具共享', '材料'];
  private finishedProducts: ProductItem[] = [
    { id: 1, title: '广彩瓷盘 · 成品', subtitle: '手绘描金，工坊烧制', cover: 'images/covers/guangcai.png', price: '¥168' },
    { id: 2, title: '广绣团扇 · 成品', subtitle: '手工绣制，含扇架', cover: 'images/covers/guangxiu.png', price: '¥128' }
  ];
  private semiProducts: ProductItem[] = [
    { id: 3, title: '广绣绣绷 · 半成品', subtitle: '已绷布，附线稿和针法', cover: 'images/covers/guangxiu.png', price: '¥68' },
    { id: 4, title: '狮头扎作 · 半成品', subtitle: '骨架已扎好，自己裱纸', cover: 'images/covers/lionhead.png', price: '¥98' }
  ];
  private sharedTools: SharedTool[] = [
    { id: 5, name: '广绣绣绷 + 绷架', workshop: '广绣传承工坊', deposit: '押金 ¥50', status: '可借', note: '含绷布、绣针，适合入门小件' },
    { id: 6, name: '拉坯机', workshop: '南风古灶陶艺工坊', deposit: '押金 ¥100', status: '需预约', note: '需工坊现场指导，按小时借用' }
  ];
  @State doneChallenges: string[] = [];
  private challenges: ChallengeItem[] = [
    { id: 'sugar', title: '3 分钟画一条糖画线', subtitle: '跟着线条走，不求像，只求稳', tag: '动手' },
    { id: 'pattern', title: '拍一张身边的非遗纹样', subtitle: '窗花、砖雕、衣角都可以', tag: '观察' },
    { id: 'opera', title: '学一句粤剧念白', subtitle: '听一句，跟着念一句', tag: '声音' }
  ];
  private dramaChallenge: ChallengeItem = {
    id: 'drama', title: '跟着短剧做一件珐琅小物', subtitle: '看 30 秒，再动手试一次', tag: 'AI 短剧'
  };
  private columns: number[] = [0, 1, 2, 3, 4];
  private rows: number[] = [0, 1, 2];
  private scroller: Scroller = new Scroller();
  private swiperController: SwiperController = new SwiperController();
  private carouselTimer: number = -1;
  onOpenHeritage: (item: Heritage) => void = (item: Heritage) => {};
  onOpenMap: (item: Workshop) => void = (item: Workshop) => {};
  onOpenVideos: () => void = () => {};
  onOpenEvent: (item: HeritageEvent) => void = (item: HeritageEvent) => {};
  onOpenCourse: (item: Course) => void = (item: Course) => {};
  onOpenMicro: () => void = () => {};
  onOpenSubmit: () => void = () => {};
  onPhoneHelp: () => void = () => {};
  onOpenTickets: () => void = () => {};
  onOpenCart: () => void = () => {};
  onOpenTools: () => void = () => {};
  onOpenVideoMode: () => void = () => {};
  onNeedLogin: () => void = () => {};

  aboutToAppear(): void {
    setTimeout(() => {
      this.scroller.scrollTo({ xOffset: 0, yOffset: 0 });
    }, 80);
    this.carouselTimer = setInterval(() => {
      if (this.banners.length > 1) {
        this.swiperController.showNext();
      }
    }, 5000);
  }

  aboutToDisappear(): void {
    if (this.carouselTimer >= 0) {
      clearInterval(this.carouselTimer);
      this.carouselTimer = -1;
    }
  }

  private isChallengeDone(id: string): boolean {
    return this.doneChallenges.indexOf(id) >= 0;
  }

  private completeChallenge(item: ChallengeItem): void {
    if (this.isChallengeDone(item.id)) {
      return;
    }
    this.doneChallenges = [...this.doneChallenges, item.id];
    this.getUIContext().getPromptAction().showToast({
      message: '打卡成功：' + item.title + '，今日徽章 +1',
      duration: 2400
    });
  }

  private playDrama(): void {
    this.getUIContext().getPromptAction().showToast({
      message: 'AI 短剧《蓝韵新生》30 秒概念片：演示版暂未接入视频源',
      duration: 2800
    });
  }

  private watchQa(): void {
    this.getUIContext().getPromptAction().showToast({
      message: '陈师傅：机器压得出形状，压不出狮头的神态，所以关键部位还是手工扎。',
      duration: 3200
    });
  }

  private askQa(): void {
    this.getUIContext().getPromptAction().showToast({
      message: '问题已记下：会在“佛山狮头交流组”里请陈师傅回答。',
      duration: 2600
    });
  }

  private findHeritage(id: number): Heritage {
    for (let i = 0; i < this.heritage.length; i++) {
      if (this.heritage[i].id === id) {
        return this.heritage[i];
      }
    }
    return this.heritage.length > 0 ? this.heritage[0] : {
      id: 0, title: '', category: '', region: '', isLocal: false, cover: '', video: '',
      duration: '', materialName: '', purchaseUrl: '', intro: '', story: '', storyTitle: '',
      address: '', lat: 0, lng: 0, sort: 0
    };
  }

  @Builder
  playMakeCard(mode: number, title: string, subtitle: string, badge: string) {
    Column({ space: 4 }) {
      Row() {
        Text(badge)
          .fontSize(fs(9, this.fontScale))
          .fontColor(mode === this.playMakeMode ? '#FFFDF8' : Palette.cinnabar)
          .padding({ left: 7, right: 7, top: 3, bottom: 3 })
          .backgroundColor(mode === this.playMakeMode ? '#66B5462F' : '#14B5462F')
          .borderRadius(8)
        Blank()
        Text(mode === this.playMakeMode ? '●' : '○')
          .fontSize(fs(10, this.fontScale))
          .fontColor(mode === this.playMakeMode ? Palette.gold : subColor(this.darkMode))
      }
      .width('100%')
      Text(title)
        .fontSize(fs(17, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(inkColor(this.darkMode))
        .width('100%')
      Text(subtitle)
        .fontSize(fs(9, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .maxLines(2)
        .width('100%')
    }
    .layoutWeight(1)
    .padding(12)
    .height(92)
    .alignItems(HorizontalAlign.Start)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(mode === this.playMakeMode ? '#FFF4E8' : cardBg(this.darkMode))
    .borderRadius(16)
    .border({ width: 1, color: mode === this.playMakeMode ? '#66B5462F' : lineColor(this.darkMode) })
    .onClick(() => { this.playMakeMode = mode; })
  }

  @Builder
  microExperienceCard() {
    Row({ space: 10 }) {
      Stack({ alignContent: Alignment.Center }) {
        Text('影')
          .fontSize(fs(20, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor('#F0DCC5')
      }
      .width(54)
      .height(54)
      .borderRadius(14)
      .backgroundColor('#2A1D14')

      Column({ space: 4 }) {
        Row({ space: 5 }) {
          Text('手势皮影')
            .fontSize(fs(13, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Text('现在就玩')
            .fontSize(fs(8, this.fontScale))
            .fontColor(Palette.cinnabar)
            .padding({ left: 5, right: 5, top: 2, bottom: 2 })
            .backgroundColor('#14B5462F')
            .borderRadius(6)
        }
        Text('开摄像头，用手掌操控皮影；没摄像头也能键盘演出')
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .maxLines(2)
          .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('›')
        .fontSize(fs(18, this.fontScale))
        .fontColor(Palette.gold)
    }
    .width('90%')
    .padding(12)
    .margin({ top: 8, bottom: 6 })
    .backgroundColor(this.darkMode ? '#1E1712' : '#FFF7EC')
    .borderRadius(16)
    .border({ width: 1, color: this.darkMode ? '#3A2C22' : '#E8D6C4' })
    .onClick(() => this.onOpenMicro())
  }

  @Builder
  microPlayCard(item: Course) {
    Column({ space: 5 }) {
      Image($rawfile(item.cover))
        .width('100%').height(82)
        .objectFit(ImageFit.Cover)
        .borderRadius(12)
      Row({ space: 5 }) {
        Text('15 分钟')
          .fontSize(fs(8, this.fontScale))
          .fontColor(Palette.cinnabar)
          .padding({ left: 5, right: 5, top: 2, bottom: 2 })
          .backgroundColor('#14B5462F')
          .borderRadius(6)
        Text('¥9.9 起')
          .fontSize(fs(8, this.fontScale))
          .fontColor(Palette.gold)
      }
      .width('100%')
      Text(item.title)
        .fontSize(fs(12, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(inkColor(this.darkMode))
        .maxLines(2)
        .width('100%')
      Text(item.lecturer + ' · 先玩一下')
        .fontSize(fs(8, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
        .maxLines(1)
    }
    .width(132)
    .padding(8)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .onClick(() => this.onOpenCourse(item))
  }

  @Builder
  makeTierCard(title: string, subtitle: string, price: string, filter: number, tool: boolean) {
    Column({ space: 5 }) {
      Text(price)
        .fontSize(fs(17, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(tool ? Palette.gold : Palette.cinnabar)
        .width('100%')
      Text(title)
        .fontSize(fs(12, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(inkColor(this.darkMode))
        .width('100%')
      Text(subtitle)
        .fontSize(fs(8, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .maxLines(2)
        .width('100%')
    }
    .width(132)
    .padding(10)
    .height(100)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .onClick(() => {
      if (tool) {
        this.onOpenTools();
      } else {
        this.mallFilter = filter;
        this.homeTab = 2;
      }
    })
  }

  @Builder
  sectionHeader(title: string, more: boolean) {
    Row() {
      Text(title)
        .fontSize(fs(Type.title, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(inkColor(this.darkMode))
        .letterSpacing(0.3)
      Blank()
      if (more) {
        Row({ space: 2 }) {
          Text('全部')
            .fontSize(fs(Type.caption, this.fontScale))
            .fontColor(Palette.cinnabar)
          Text('›')
            .fontSize(fs(Type.caption + 2, this.fontScale))
            .fontColor(Palette.cinnabar)
        }
        .padding({ top: 8, bottom: 8 })
        .onClick(() => this.onOpenVideos())
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 28, bottom: 12 })
  }

  @Builder
  videoEntry() {
    Row({ space: 12 }) {
      Stack({ alignContent: Alignment.Center }) {
        Circle()
          .width(36).height(36)
          .fill(Palette.cinnabar)
        Text('▶')
          .fontSize(12)
          .fontColor('#FFFDF8')
      }
      .width(36).height(36)
      Column({ space: 2 }) {
        Text('非遗短视频')
          .fontSize(fs(Type.body, this.fontScale))
          .fontWeight(FontWeight.Medium)
          .fontColor(inkColor(this.darkMode))
        Text('竖屏连播 · 看老师傅怎么做')
          .fontSize(fs(Type.micro + 0.5, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('›')
        .fontSize(18)
        .fontColor(subColor(this.darkMode))
    }
    .width('90%')
    .height(60)
    .padding({ left: 14, right: 14 })
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(16)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 4 })
    .onClick(() => this.onOpenVideoMode())
  }

  @Builder
  segmentTabs() {
    Row({ space: 4 }) {
      this.segmentItem('推荐', 0)
      this.segmentItem('我的关注', 1)
      this.segmentItem('商城', 2)
    }
    .width('100%')
    .height(40)
    .padding(4)
    .backgroundColor(softBg(this.darkMode))
    .borderRadius(Metrics.radiusPill)
    .margin({ left: 20, right: 20, top: 6, bottom: 16 })
  }

  @Builder
  segmentItem(label: string, index: number) {
    Column() {
      Text(label)
        .fontSize(fs(Type.body, this.fontScale))
        .fontWeight(this.homeTab === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.homeTab === index ? '#FFFDF8' : subColor(this.darkMode))
    }
    .height('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.homeTab === index ? Palette.cinnabar : Color.Transparent)
    .borderRadius(Metrics.radiusPill)
    .onClick(() => { this.homeTab = index; })
  }

  @Builder
  learningCard(item: Heritage) {
    Image($rawfile(item.cover))
      .width(226).height(160)
      .objectFit(ImageFit.Cover)
      .borderRadius(18)
      .margin({ right: 10 })
      .onClick(() => this.onOpenHeritage(item))
  }

  @Builder
  videoCard(item: Heritage) {
    Column({ space: 5 }) {
      Stack({ alignContent: Alignment.Center }) {
        Image($rawfile(item.cover))
          .width('100%').height(72)
          .objectFit(ImageFit.Cover)
          .borderRadius(10)
        Circle()
          .width(25).height(25)
          .fill('#B3000000')
        Text('▶')
          .fontSize(10).fontColor(Color.White)
      }
      .width('100%').height(72)
      Text(item.title)
        .width('100%')
        .fontSize(fs(11, this.fontScale))
        .fontColor(inkColor(this.darkMode))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width(104)
    .onClick(() => this.onOpenHeritage(item))
  }

  @Builder
  bannerItem(item: Banner) {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Image($rawfile(item.cover))
        .width('100%').height(176)
        .objectFit(ImageFit.Cover)
    }
    .width('100%').height(176)
    .borderRadius(22)
    .clip(true)
    .onClick(() => this.onOpenHeritage(this.findHeritage(item.heritageId)))
  }

  @Builder
  challengeCard(item: ChallengeItem, wide: boolean) {
    Column({ space: 7 }) {
      Row() {
        Text(item.tag)
          .fontSize(fs(9, this.fontScale))
          .fontColor(Palette.green)
          .backgroundColor(this.darkMode ? '#24302A' : '#E5EDE6')
          .padding({ left: 7, right: 7, top: 2, bottom: 2 })
          .borderRadius(8)
        Blank()
        Text(this.isChallengeDone(item.id) ? '已完成' : '今日 +1')
          .fontSize(fs(9, this.fontScale))
          .fontColor(this.isChallengeDone(item.id) ? Palette.green : Palette.cinnabar)
      }
      .width('100%')
      Text(item.title)
        .fontSize(fs(16, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(inkColor(this.darkMode))
        .width('100%')
      Text(item.subtitle)
        .fontSize(fs(10, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
      Text(this.isChallengeDone(item.id) ? '已完成 · 徽章 +1' : '参与  ›')
        .fontSize(fs(11, this.fontScale))
        .fontColor(this.isChallengeDone(item.id) ? Palette.green : Palette.cinnabar)
        .width('100%')
    }
    .width(wide ? '92%' : 210)
    .padding(14)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(16)
    .border({ width: 1, color: this.isChallengeDone(item.id) ? Palette.green : lineColor(this.darkMode) })
    .margin({ bottom: 9 })
    .onClick(() => this.completeChallenge(item))
  }

  @Builder
  dramaCard() {
    Column({ space: 8 }) {
      Row() {
        Text('AI 短剧')
          .fontSize(fs(9, this.fontScale))
          .fontColor('#FFFDF8')
          .backgroundColor(Palette.cinnabar)
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(9)
        Text('30 秒')
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .margin({ left: 6 })
        Blank()
        Text('蓝韵新生')
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .width('100%')
      Text('一个年轻人，跟着一只珐琅瓶回到十三行')
        .fontSize(fs(21, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(inkColor(this.darkMode))
        .width('100%')
      Text('先看一段，再动手做一件。')
        .fontSize(fs(11, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
      Row({ space: 10 }) {
        Text('看短剧')
          .fontSize(fs(12, this.fontScale))
          .fontColor(Palette.cinnabar)
          .border({ width: 1, color: Palette.cinnabar })
          .padding({ left: 14, right: 14, top: 7, bottom: 7 })
          .borderRadius(16)
          .onClick(() => this.playDrama())
        Text(this.isChallengeDone('drama') ? '已参与' : '我也试试')
          .fontSize(fs(12, this.fontScale))
          .fontColor('#FFFDF8')
          .backgroundColor(this.isChallengeDone('drama') ? Palette.green : Palette.cinnabar)
          .padding({ left: 20, right: 20, top: 8, bottom: 8 })
          .borderRadius(16)
          .onClick(() => this.completeChallenge(this.dramaChallenge))
      }
      .width('100%')
    }
    .width('90%')
    .padding(16)
    .backgroundColor(this.darkMode ? '#2A2B24' : '#FBF4E7')
    .borderRadius(18)
    .border({ width: 1, color: this.darkMode ? '#4A4638' : '#EADCC2' })
    .margin({ bottom: 14 })
  }

  @Builder
  qaCard() {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Image($rawfile('images/avatars/a2.png'))
          .width(30).height(30)
          .borderRadius(15)
        Column({ space: 2 }) {
          Text('传承人快问快答')
            .fontSize(fs(10, this.fontScale))
            .fontColor(Palette.cinnabar)
          Text('佛山狮头扎作 · 陈师傅')
            .fontSize(fs(9, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text('15 秒')
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .width('100%')
      Text('醒狮头为什么一定要手工扎？')
        .fontSize(fs(20, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(inkColor(this.darkMode))
        .width('100%')
      Text('机器压得出形状，压不出神态。')
        .fontSize(fs(11, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
      Row({ space: 10 }) {
        Text('看回答')
          .fontSize(fs(12, this.fontScale))
          .fontColor(Palette.cinnabar)
          .border({ width: 1, color: Palette.cinnabar })
          .padding({ left: 14, right: 14, top: 7, bottom: 7 })
          .borderRadius(16)
          .onClick(() => this.watchQa())
        Text('我也想问')
          .fontSize(fs(12, this.fontScale))
          .fontColor('#FFFDF8')
          .backgroundColor(Palette.green)
          .padding({ left: 20, right: 20, top: 8, bottom: 8 })
          .borderRadius(16)
          .onClick(() => this.askQa())
      }
      .width('100%')
    }
    .width('90%')
    .padding(16)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(18)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 14 })
  }

  @Builder
  systemLearningEntry() {
    Row({ space: 12 }) {
      Image($rawfile('images/icons/book_line.png'))
        .width(34).height(34)
        .padding(6)
        .backgroundColor(this.darkMode ? '#24302A' : '#E5EDE6')
        .borderRadius(10)
      Column({ space: 3 }) {
        Text('系统学习')
          .fontSize(fs(15, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Text('想深入，再看课程、图文和门类')
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('进入  ›')
        .fontSize(fs(11, this.fontScale))
        .fontColor(Palette.cinnabar)
    }
    .width('90%')
    .padding(14)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(16)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 14 })
    .onClick(() => this.onOpenVideos())
  }

  @Builder
  playTab() {
    Column({ space: 0 }) {
      Row() {
        Column({ space: 5 }) {
          Text('玩 / 造')
            .fontSize(fs(25, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Text('今天动手，才算真的看见')
            .fontSize(fs(13, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Text('今日 ' + this.doneChallenges.length.toString() + ' / 4')
          .fontSize(fs(11, this.fontScale))
          .fontColor(Palette.cinnabar)
          .border({ width: 1, color: '#55B5462F' })
          .borderRadius(12)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 12 })

      Row() {
        Text('短剧与短视频')
          .fontSize(fs(18, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Blank()
        Text('看完就试试')
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .width('100%').padding({ left: 20, right: 20, bottom: 10 })

      this.dramaCard()
      this.qaCard()

      Row() {
        Text('今日挑战')
          .fontSize(fs(18, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Blank()
        Text('完成得徽章')
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .width('100%').padding({ left: 20, right: 20, top: 2, bottom: 10 })

      ForEach(this.challenges, (item: ChallengeItem) => {
        this.challengeCard(item, true)
      }, (item: ChallengeItem) => item.id)

      this.systemLearningEntry()

      Row() {
        Text('从一门手艺开始')
          .fontSize(fs(18, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Blank()
        Text('全部  ›')
          .fontSize(fs(12, this.fontScale))
          .fontColor(Palette.cinnabar)
          .onClick(() => this.onOpenVideos())
      }
      .width('100%').padding({ left: 20, right: 20, top: 4, bottom: 10 })

      ForEach(this.heritage.slice(0, 3), (item: Heritage) => {
        Row({ space: 12 }) {
          Image($rawfile(item.cover))
            .width(94).height(72)
            .borderRadius(12)
            .objectFit(ImageFit.Cover)
          Column({ space: 4 }) {
            Text(item.title)
              .fontSize(fs(15, this.fontScale))
              .fontWeight(FontWeight.Medium)
              .fontColor(inkColor(this.darkMode))
            Text(shortText(item.intro, 30))
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('90%')
        .padding(10)
        .backgroundColor(cardBg(this.darkMode))
        .borderRadius(16)
        .border({ width: 1, color: lineColor(this.darkMode) })
        .margin({ bottom: 10 })
        .onClick(() => this.onOpenHeritage(item))
      }, (item: Heritage) => item.id.toString())

      Row() {
        Text('按门类浏览')
          .fontSize(fs(18, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Blank()
        Text('全部  ›')
          .fontSize(fs(12, this.fontScale))
          .fontColor(Palette.cinnabar)
          .onClick(() => this.onOpenVideos())
      }
      .width('100%').padding({ left: 20, right: 20, top: 12, bottom: 10 })

      Grid() {
        ForEach(['传统技艺', '传统美术', '传统表演', '建筑遗产'], (cat: string) => {
          GridItem() {
            Column({ space: 4 }) {
              Text(cat.substring(0, 2))
                .fontSize(fs(21, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor(Palette.cinnabar)
              Text(cat)
                .fontSize(fs(11, this.fontScale))
                .fontColor(inkColor(this.darkMode))
            }
            .width('100%').height(74)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(14)
            .border({ width: 1, color: lineColor(this.darkMode) })
            .onClick(() => {
              if (this.heritage.length > 0) {
                this.onOpenHeritage(this.heritage[0]);
              }
            })
          }
        }, (cat: string) => cat)
      }
      .columnsTemplate('1fr 1fr')
      .columnsGap(10).rowsGap(10)
      .padding({ left: 20, right: 20 })
      .height(158)
      .margin({ bottom: 110 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  private isFollowed(id: number): boolean {
    return this.followedIds.indexOf(id) >= 0;
  }

  private toggleFollow(id: number): void {
    if (this.isFollowed(id)) {
      this.followedIds = this.followedIds.filter((value: number) => value !== id);
      this.getUIContext().getPromptAction().showToast({ message: '已取消关注', duration: 1600 });
    } else {
      this.followedIds = [...this.followedIds, id];
      this.getUIContext().getPromptAction().showToast({ message: '已关注，会优先推荐', duration: 1800 });
    }
  }

  @Builder
  followRow(item: Heritage) {
    Row({ space: 10 }) {
      Image($rawfile(item.cover))
        .width(66).height(56)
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
      Text(this.isFollowed(item.id) ? '已关注' : '关注')
        .fontSize(fs(10, this.fontScale))
        .fontColor(this.isFollowed(item.id) ? subColor(this.darkMode) : '#FFFDF8')
        .backgroundColor(this.isFollowed(item.id)
          ? (this.darkMode ? '#24302A' : '#EDE5D6') : Palette.cinnabar)
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .borderRadius(14)
        .onClick(() => this.toggleFollow(item.id))
    }
    .width('90%')
    .padding(10)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: this.isFollowed(item.id) ? Palette.cinnabar : lineColor(this.darkMode) })
    .margin({ bottom: 8 })
    .onClick(() => this.onOpenHeritage(item))
  }

  @Builder
  followTab() {
    Column({ space: 0 }) {
      Column({ space: 4 }) {
        Text('我的关注')
          .fontSize(fs(25, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
          .width('100%')
        Text('关注后，相关非遗会优先出现在推荐里')
          .fontSize(fs(11, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .width('100%')
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 14 })

      if (this.followedIds.length > 0) {
        Text('已关注 ' + this.followedIds.length.toString() + ' 项')
          .fontSize(fs(13, this.fontScale))
          .fontColor(Palette.cinnabar)
          .width('90%')
          .padding({ bottom: 8 })
      } else {
        Text('还没有关注，点下面的“关注”试试。')
          .fontSize(fs(11, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .width('90%')
          .padding({ bottom: 8 })
      }

      Text('推荐关注')
        .fontSize(fs(17, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(inkColor(this.darkMode))
        .width('90%')
        .padding({ top: 6, bottom: 8 })

      ForEach(this.heritage.slice(0, 8), (item: Heritage) => {
        this.followRow(item)
      }, (item: Heritage) => item.id.toString())
      Blank().height(110)
    }
    .width('100%')
  }

  private materialItems(): Heritage[] {
    return this.heritage.filter((item: Heritage) => item.materialName.length > 0);
  }

  private async addMaterial(item: Heritage): Promise<void> {
    try {
      await AppDatabase.addToCart(item.id, item.materialName, item.cover);
      this.getUIContext().getPromptAction().showToast({
        message: '已加入购物车：' + item.materialName,
        duration: 2000
      });
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({
        message: '加入购物车失败', duration: 1800
      });
    }
  }

  @Builder
  ticketTab() {
    Column({ space: 0 }) {
      Row() {
        Column({ space: 4 }) {
          Text('购票')
            .fontSize(fs(25, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Text('活动入场、非遗市集和展演')
            .fontSize(fs(12, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text('我的门票  ›')
          .fontSize(fs(11, this.fontScale))
          .fontColor(Palette.cinnabar)
          .onClick(() => this.onOpenTickets())
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 14 })

      if (this.events.length === 0) {
        Text('近期还没有可购票活动')
          .fontSize(fs(14, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 60 })
      } else {
        ForEach(this.events, (item: HeritageEvent) => {
          Row({ space: 12 }) {
            Image($rawfile(item.cover))
              .width(88).height(74)
              .borderRadius(12)
              .objectFit(ImageFit.Cover)
            Column({ space: 4 }) {
              Text(item.title)
                .fontSize(fs(15, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor(inkColor(this.darkMode))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(item.startDate + ' · ' + item.recurrenceText)
                .fontSize(fs(10, this.fontScale))
                .fontColor(Palette.cinnabar)
              Text(item.address)
                .fontSize(fs(9, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Text('购票  ›')
              .fontSize(fs(12, this.fontScale))
              .fontColor('#FFFDF8')
              .backgroundColor(Palette.cinnabar)
              .padding({ left: 13, right: 13, top: 8, bottom: 8 })
              .borderRadius(16)
              .onClick(() => this.onOpenTickets())
          }
          .width('90%')
          .padding(12)
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(16)
          .border({ width: 1, color: lineColor(this.darkMode) })
          .margin({ bottom: 10 })
        }, (item: HeritageEvent) => item.id.toString())
      }

      Column({ space: 5 }) {
        Text('购票说明')
          .fontSize(fs(12, this.fontScale))
          .fontWeight(FontWeight.Medium)
          .fontColor(inkColor(this.darkMode))
        Text('公益课程和活动不收费；部分手作体验、材料包和展演按主办方定价。')
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .lineHeight(fs(18, this.fontScale))
      }
      .alignItems(HorizontalAlign.Start)
      .width('90%')
      .padding(14)
      .backgroundColor(this.darkMode ? '#24302A' : '#EDF3EE')
      .borderRadius(14)
      .margin({ top: 8, bottom: 110 })
    }
    .width('100%')
  }

  private async addProduct(item: ProductItem): Promise<void> {
    if (this.backendToken.length > 0) {
      try {
        await CartApiService.add(this.backendToken, item.id, 1);
        this.getUIContext().getPromptAction().showToast({
          message: '已加入购物车：' + item.title, duration: 2000
        });
        return;
      } catch (err) {
        // Fall back to the local demo cart when the backend is unavailable.
      }
    }
    try {
      await AppDatabase.addToCart(item.id, item.title, item.cover);
      this.getUIContext().getPromptAction().showToast({
        message: '已加入购物车：' + item.title, duration: 2000
      });
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({
        message: '加入购物车失败', duration: 1800
      });
    }
  }

  @Builder
  productGrid(items: ProductItem[]) {
    Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
      ForEach(items, (item: ProductItem) => {
        Column({ space: 0 }) {
          Image($rawfile(item.cover))
            .width('100%').height(108)
            .objectFit(ImageFit.Cover)
          Column({ space: 4 }) {
            Text(item.title)
              .fontSize(fs(13, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .maxLines(2)
            Text(item.subtitle)
              .fontSize(fs(9, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .maxLines(1)
            Row() {
              Text(item.price)
                .fontSize(fs(12, this.fontScale))
                .fontColor(Palette.cinnabar)
                .fontWeight(FontWeight.Medium)
              Blank()
              Text('加购')
                .fontSize(fs(10, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor(Palette.cinnabar)
                .padding({ left: 9, right: 9, top: 5, bottom: 5 })
                .borderRadius(12)
                .onClick(() => this.addProduct(item))
            }
            .width('100%')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(10)
        }
        .width('48%')
        .backgroundColor(cardBg(this.darkMode))
        .borderRadius(14)
        .clip(true)
        .border({ width: 1, color: lineColor(this.darkMode) })
        .margin({ bottom: 10 })
        .onClick(() => this.onOpenProduct(item))
      }, (item: ProductItem) => item.id.toString())
    }
    .width('90%')
  }

  @Builder
  ticketSection() {
    Column({ space: 0 }) {
      Row() {
        Text('购票活动')
          .fontSize(fs(17, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Blank()
        Text('我的门票  ›')
          .fontSize(fs(10, this.fontScale))
          .fontColor(Palette.cinnabar)
          .onClick(() => this.onOpenTickets())
      }
      .width('90%')
      .padding({ bottom: 8 })

      ForEach(this.events.slice(0, 2), (item: HeritageEvent) => {
        Row({ space: 10 }) {
          Image($rawfile(item.cover))
            .width(70).height(58)
            .borderRadius(10)
            .objectFit(ImageFit.Cover)
          Column({ space: 3 }) {
            Text(item.title)
              .fontSize(fs(13, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .maxLines(1)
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
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .borderRadius(14)
            .onClick(() => this.onOpenTicketDetail(item))
        }
        .width('90%')
        .padding(10)
        .backgroundColor(cardBg(this.darkMode))
        .borderRadius(14)
        .border({ width: 1, color: lineColor(this.darkMode) })
        .margin({ bottom: 8 })
        .onClick(() => this.onOpenTicketDetail(item))
      }, (item: HeritageEvent) => item.id.toString())
    }
    .width('100%')
  }

  @Builder
  materialGrid() {
    Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
      ForEach(this.materialItems(), (item: Heritage) => {
        Column({ space: 0 }) {
          Image($rawfile(item.cover))
            .width('100%').height(108)
            .objectFit(ImageFit.Cover)
          Column({ space: 4 }) {
            Text(item.materialName)
              .fontSize(fs(13, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .maxLines(2)
            Text(item.title)
              .fontSize(fs(9, this.fontScale))
              .fontColor(subColor(this.darkMode))
            Row() {
              Text('价格咨询')
                .fontSize(fs(10, this.fontScale))
                .fontColor(Palette.cinnabar)
              Blank()
              Text('加购')
                .fontSize(fs(10, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor(Palette.cinnabar)
                .padding({ left: 9, right: 9, top: 5, bottom: 5 })
                .borderRadius(12)
                .onClick(() => this.addMaterial(item))
            }
            .width('100%')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(10)
        }
        .width('48%')
        .backgroundColor(cardBg(this.darkMode))
        .borderRadius(14)
        .clip(true)
        .border({ width: 1, color: lineColor(this.darkMode) })
        .margin({ bottom: 10 })
      }, (item: Heritage) => item.id.toString())
    }
    .width('90%')
  }

  @Builder
  mallSectionTitle(title: string) {
    Text(title)
      .fontSize(fs(17, this.fontScale))
      .fontWeight(FontWeight.Bold)
      .fontColor(inkColor(this.darkMode))
      .width('90%')
      .padding({ top: 8, bottom: 8 })
  }

  @Builder
  mallTab() {
    Column({ space: 0 }) {
      Row({ space: 10 }) {
        Column({ space: 4 }) {
          Text('商城')
            .fontSize(fs(25, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Text('购票、成品、半成品、工具和材料')
            .fontSize(fs(11, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 12 })

      Row() {
        Blank()
        Text('购物车  ›')
          .fontSize(fs(11, this.fontScale))
          .fontColor(Palette.cinnabar)
          .onClick(() => this.onOpenCart())
      }
      .width('90%')
      .padding({ bottom: 8 })

      if (this.mallFilter === 0 || this.mallFilter === 1 ||
        this.mallFilter === 2 || this.mallFilter === 3 ||
        this.mallFilter === 4 || this.mallFilter === 5) {
        if ((this.mallFilter === 0 || this.mallFilter === 1) && this.events.length > 0) {
          this.ticketSection()
        }

        if (this.mallFilter === 0 || this.mallFilter === 2) {
          this.mallSectionTitle('成品')
          this.productGrid(this.finishedProducts)
        }

        if (this.mallFilter === 0 || this.mallFilter === 3) {
          this.mallSectionTitle('半成品')
          this.productGrid(this.semiProducts)
        }

        if (this.mallFilter === 0 || this.mallFilter === 4) {
          this.mallSectionTitle('工具共享')
          ForEach(this.visibleTools(), (item: SharedTool) => {
            this.toolCard(item)
          }, (item: SharedTool) => item.id.toString())
        }

        if (this.mallFilter === 0 || this.mallFilter === 5) {
          this.mallSectionTitle('材料')
          this.materialGrid()
        }
      }

      Text('成品、半成品和材料由工坊报价；工具押金由工坊收取。')
        .fontSize(fs(10, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('90%')
        .padding({ top: 4, bottom: 110 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  private visibleTools(): SharedTool[] {
    if (this.toolFilter === 1) {
      return this.sharedTools.filter((item: SharedTool) => item.status === '可借');
    }
    if (this.toolFilter === 2) {
      return this.sharedTools.filter((item: SharedTool) => item.status === '需预约');
    }
    return this.sharedTools;
  }

  private applyTool(item: SharedTool): void {
    if (!this.isLoggedIn) {
      this.onNeedLogin();
      return;
    }
    this.getUIContext().getPromptAction().showToast({
      message: '借用申请已提交：' + item.name + '，工坊会联系您',
      duration: 2600
    });
  }

  @Builder
  toolFilterChip(label: string, value: number) {
    Text(label)
      .fontSize(fs(11, this.fontScale))
      .fontColor(this.toolFilter === value ? '#FFFDF8' : subColor(this.darkMode))
      .backgroundColor(this.toolFilter === value ? Palette.green : (this.darkMode ? '#24302A' : '#EDE5D6'))
      .padding({ left: 14, right: 14, top: 7, bottom: 7 })
      .borderRadius(16)
      .margin({ right: 8 })
      .onClick(() => { this.toolFilter = value; })
  }

  @Builder
  toolCard(item: SharedTool) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Image($rawfile('images/icons/tool_line.png')).width(28).height(28)
        Text(item.name)
          .fontSize(fs(15, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
          .layoutWeight(1)
        Text(item.status)
          .fontSize(fs(9, this.fontScale))
          .fontColor(item.status === '可借' ? Palette.green : Palette.cinnabar)
          .border({ width: 1, color: item.status === '可借' ? Palette.green : Palette.cinnabar })
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
      }
      .width('100%')
      Text(item.workshop)
        .fontSize(fs(10, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
      Text(item.note)
        .fontSize(fs(10, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
      Row() {
        Text(item.deposit)
          .fontSize(fs(12, this.fontScale))
          .fontWeight(FontWeight.Medium)
          .fontColor(Palette.cinnabar)
        Blank()
        Text('申请借用  ›')
          .fontSize(fs(11, this.fontScale))
          .fontColor('#FFFDF8')
          .backgroundColor(Palette.cinnabar)
          .padding({ left: 14, right: 14, top: 8, bottom: 8 })
          .borderRadius(16)
          .onClick(() => this.applyTool(item))
      }
      .width('100%')
    }
    .width('90%')
    .padding(14)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(16)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 10 })
  }

  @Builder
  toolShareTab() {
    Column({ space: 0 }) {
      Column({ space: 4 }) {
        Text('工具共享')
          .fontSize(fs(25, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
          .width('100%')
        Text('不用先买一套，先借来试试')
          .fontSize(fs(12, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .width('100%')
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 12 })

      Row() {
        this.toolFilterChip('全部', 0)
        this.toolFilterChip('可借', 1)
        this.toolFilterChip('需预约', 2)
      }
      .width('90%')
      .padding({ bottom: 12 })

      ForEach(this.visibleTools(), (item: SharedTool) => {
        this.toolCard(item)
      }, (item: SharedTool) => item.id.toString())

      Column({ space: 5 }) {
        Text('借用说明')
          .fontSize(fs(12, this.fontScale))
          .fontWeight(FontWeight.Medium)
          .fontColor(inkColor(this.darkMode))
        Text('押金由工坊收取，归还后退还；平台不代收押金，也不收工具租金。')
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .lineHeight(fs(18, this.fontScale))
      }
      .alignItems(HorizontalAlign.Start)
      .width('90%')
      .padding(14)
      .backgroundColor(this.darkMode ? '#24302A' : '#EDF3EE')
      .borderRadius(14)
      Blank().height(110)
    }
    .width('100%')
  }

  private eventStatus(item: HeritageEvent): string {
    const now = Date.now();
    const start = new Date(item.startDate + 'T00:00:00').getTime();
    const end = new Date(item.endDate + 'T23:59:59').getTime();
    if (now < start) {
      return '即将开始';
    }
    if (now <= end) {
      return '进行中';
    }
    return '往期';
  }

  private eventDate(item: HeritageEvent): string {
    return item.startDate.replace(/-/g, '.');
  }

  @Builder
  eventCard(item: HeritageEvent) {
    Column({ space: 0 }) {
      Stack({ alignContent: Alignment.TopEnd }) {
        Image($rawfile(item.cover))
          .width('100%').height(104)
          .objectFit(ImageFit.Cover)
        Text(this.eventStatus(item))
          .fontSize(fs(9, this.fontScale))
          .fontColor('#FFFDF8')
          .backgroundColor(this.eventStatus(item) === '进行中' ? Palette.green : Palette.cinnabar)
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(9)
          .margin({ top: 8, right: 8 })
      }
      Column({ space: 4 }) {
        Text(item.title)
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.eventDate(item) + ' · ' + item.recurrenceText)
          .fontSize(fs(9, this.fontScale))
          .fontColor(Palette.cinnabar)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(item.address)
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .padding(10)
    }
    .width(224)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(16)
    .clip(true)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .onClick(() => this.onOpenEvent(item))
  }

  @Builder
  courseCard(item: Course) {
    Column({ space: 0 }) {
      Image($rawfile(item.cover))
        .width('100%').height(96)
        .objectFit(ImageFit.Cover)
      Column({ space: 4 }) {
        Text(item.title)
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(item.subtitle)
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(item.lessonCount.toString() + ' 节 · 约 ' +
          item.totalMinutes.toString() + ' 分钟')
          .fontSize(fs(9, this.fontScale))
          .fontColor(Palette.cinnabar)
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .padding(10)
    }
    .width(224)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(16)
    .clip(true)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .onClick(() => this.onOpenCourse(item))
  }

  @State stickyPlay: boolean = false;

  @Builder
  stickyPlayBar() {
    if (this.stickyPlay) {
      Column() {
        Row({ space: 10 }) {
          this.playMakeCard(0, '玩一下', '15 分钟，先试手感', '轻体验')
          this.playMakeCard(1, '造一件', '材料 / 半成品 / 成品', '动手做')
        }
        .width('90%')
      }
      .width('100%')
      .padding({ top: 8, bottom: 8 })
      .backgroundColor(pageBg(this.darkMode))
      .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })
    }
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll(this.scroller) {
      Column() {
        this.segmentTabs()
        if (this.homeTab === 0) {
          this.videoEntry()
        }

        if (this.homeTab === 0) {
          Swiper(this.swiperController) {
            ForEach(this.banners, (item: Banner) => {
              this.bannerItem(item)
            }, (item: Banner) => item.id.toString())
          }
          .width('90%')
          .height(176)
          .autoPlay(false)
          .loop(true)
          .indicator(true)
          .displayCount(1)
          .margin({ bottom: 4 })

          Row({ space: 10 }) {
            this.playMakeCard(0, '玩一下', '15 分钟，先试手感', '轻体验')
            this.playMakeCard(1, '造一件', '材料 / 半成品 / 成品', '动手做')
          }
          .width('90%')
          .margin({ top: 8, bottom: 2 })

          if (this.playMakeMode === 0) {
            this.sectionHeader('15 分钟玩一下', false)
            this.microExperienceCard()
            Scroll() {
              Row({ space: 10 }) {
                ForEach(this.courses.slice(0, 3), (item: Course) => {
                  this.microPlayCard(item)
                }, (item: Course) => item.id.toString())
              }
              .padding({ left: 20, right: 20 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%').margin({ bottom: 2 })

            this.sectionHeader('今天玩什么', false)
            Scroll() {
              Row({ space: 10 }) {
                ForEach(this.challenges, (item: ChallengeItem) => {
                  this.challengeCard(item, false)
                }, (item: ChallengeItem) => item.id)
              }
              .padding({ left: 20, right: 20 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
          } else {
            this.sectionHeader('按投入选一种', false)
            Scroll() {
              Row({ space: 10 }) {
                this.makeTierCard('材料包', '先试手感，小样也够玩', '¥9.9 起', 5, false)
                this.makeTierCard('半成品', '骨架/绣绷已备好，降低失败率', '¥68 起', 3, false)
                this.makeTierCard('成品', '做不完也能带走一件', '¥128 起', 2, false)
                this.makeTierCard('工具租借', '押金可退，不用先买一套', '押金 ¥50 起', 4, true)
              }
              .padding({ left: 20, right: 20 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%').margin({ bottom: 2 })

            Text('先玩 15 分钟，再决定买材料还是直接带走成品。')
              .fontSize(fs(9, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('90%')
              .padding({ top: 4, bottom: 8 })
          }

          this.dramaCard()

          if (this.events.length > 0) {
            this.sectionHeader('近期非遗活动', false)
            Scroll() {
              Row({ space: 10 }) {
                ForEach(this.events.slice(0, 4), (item: HeritageEvent) => {
                  this.eventCard(item)
                }, (item: HeritageEvent) => item.id.toString())
              }
              .padding({ left: 20, right: 20 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
            .margin({ bottom: 2 })
          }

          if (this.courses.length > 0) {
            this.sectionHeader('非遗公益课程', false)
            Scroll() {
              Row({ space: 10 }) {
                ForEach(this.courses, (item: Course) => {
                  this.courseCard(item)
                }, (item: Course) => item.id.toString())
              }
              .padding({ left: 20, right: 20 })
            }
            .scrollable(ScrollDirection.Horizontal)
            .scrollBar(BarState.Off)
            .width('100%')
            .margin({ bottom: 2 })
          }

          this.sectionHeader('非遗学习区', false)
          Scroll() {
            Row() {
              ForEach(this.heritage.slice(0, 4), (item: Heritage) => {
                this.learningCard(item)
              }, (item: Heritage) => item.id.toString())
            }
            .padding({ left: 20, right: 20 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')

          this.sectionHeader('学习视频专区', true)
          Scroll() {
            Row({ space: 8 }) {
              ForEach(this.columns, (col: number) => {
                Column({ space: 8 }) {
                  ForEach(this.rows, (row: number) => {
                    if (this.heritage.length > col * 3 + row) {
                      this.videoCard(this.heritage[col * 3 + row])
                    }
                  }, (row: number) => `${col}-${row}`)
                }
                .width(104)
              }, (col: number) => col.toString())
            }
            .padding({ left: 20, right: 20 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')

          Row({ space: 8 }) {
            Rect().width(4).height(18).radius(2).fill(Palette.gold)
            Text('附近非遗')
              .fontSize(fs(19, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
            Blank()
            Text('去地图  ›')
              .fontSize(fs(12, this.fontScale))
              .fontColor(Palette.cinnabar)
          }
          .width('100%').padding({ left: 20, right: 20, top: 24, bottom: 10 })

          ForEach(this.workshops, (item: Workshop) => {
            Row({ space: 12 }) {
              Image($rawfile(item.cover))
                .width(84).height(72)
                .borderRadius(12)
                .objectFit(ImageFit.Cover)
              Column({ space: 4 }) {
                Text(item.name)
                  .fontSize(fs(15, this.fontScale))
                  .fontWeight(FontWeight.Bold)
                  .fontColor(inkColor(this.darkMode))
                Text(item.address)
                  .fontSize(fs(10, this.fontScale))
                  .fontColor(subColor(this.darkMode))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text('查看地图  ›')
                  .fontSize(fs(10, this.fontScale))
                  .fontColor(Palette.cinnabar)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('90%')
            .padding(10)
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(15)
            .border({ width: 1, color: lineColor(this.darkMode) })
            .margin({ bottom: 8 })
            .onClick(() => this.onOpenMap(item))
          }, (item: Workshop) => item.id.toString())

          Blank().height(110)
        } else if (this.homeTab === 1) {
          this.followTab()
        } else {
          this.mallTab()
        }
      }
      .width('100%')
    }
    .scrollBar(BarState.Off)
    .align(Alignment.Top)
    .width('100%')
    .height('100%')
    .backgroundColor(pageBg(this.darkMode))
    .onScroll(() => {
      const offset = this.scroller.currentOffset().yOffset;
      const next = offset > 200;
      if (next !== this.stickyPlay) {
        this.stickyPlay = next;
      }
    })

      if (this.stickyPlay) {
        this.stickyPlayBar()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
