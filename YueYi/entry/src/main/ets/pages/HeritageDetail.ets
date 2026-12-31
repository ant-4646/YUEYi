import { CommentItem, Heritage } from '../model/Models';
import { AppDatabase } from '../data/AppDatabase';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, formatDate, inkColor, lineColor, pageBg, subColor } from '../common/Theme';
import { SpeechService } from '../service/SpeechService';

@Component
export struct HeritageDetail {
  @Prop item: Heritage = {
    id: 0, title: '', category: '', region: '', isLocal: false, cover: '', video: '',
    duration: '', materialName: '', purchaseUrl: '', intro: '', story: '', storyTitle: '',
    address: '', lat: 0, lng: 0, sort: 0
  };
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('nickname') nickname: string = '未登录';
  @StorageLink('avatar') avatar: string = 'images/avatars/a1.png';
  @StorageLink('ttsEnabled') ttsEnabled: boolean = true;
  @State tab: number = 0;
  @State comments: CommentItem[] = [];
  @State commentText: string = '';
  @State speaking: boolean = false;
  onBack: () => void = () => {};
  onNeedLogin: () => void = () => {};
  onOpenMap: (item: Heritage) => void = (item: Heritage) => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onAgent: () => void = () => {};

  aboutToAppear(): void {
    this.loadComments();
    SpeechService.setStateListener((value: boolean) => {
      this.speaking = value;
    });
  }

  aboutToDisappear(): void {
    SpeechService.stop();
    SpeechService.setStateListener((value: boolean) => {});
  }

  private async loadComments(): Promise<void> {
    try {
      this.comments = await AppDatabase.getComments(this.item.id);
    } catch (err) {
      console.error('load comments failed');
    }
  }

  private showToast(message: string): void {
    this.getUIContext().getPromptAction().showToast({ message: message, duration: 2200 });
  }

  private async addToCart(): Promise<void> {
    try {
      await AppDatabase.addToCart(this.item.id, this.item.materialName, this.item.cover);
      this.showToast('已加入购物车');
    } catch (err) {
      this.showToast('加入购物车失败');
    }
  }

  private speakPage(): void {
    if (!this.ttsEnabled) {
      this.showToast('请先在设置中开启语音播报');
      return;
    }
    if (this.speaking) {
      SpeechService.stop();
      return;
    }
    const text = `${this.item.title}。${this.item.intro}。${this.item.story}`;
    SpeechService.speak(text).then((ok: boolean) => {
      if (!ok) {
        this.showToast('语音播报暂不可用，请检查设备语音服务');
      }
    });
  }

  private async submitComment(): Promise<void> {
    if (!this.isLoggedIn) {
      this.onNeedLogin();
      return;
    }
    const content = this.commentText.trim();
    if (content.length === 0) {
      return;
    }
    await AppDatabase.addComment(this.item.id, this.nickname, this.avatar, content);
    this.commentText = '';
    await this.loadComments();
    this.showToast('评论已发布');
  }

  @Builder
  tabButton(label: string, index: number) {
    Column({ space: 5 }) {
      Text(label)
        .fontSize(fs(13, this.fontScale))
        .fontWeight(this.tab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.tab === index ? Palette.cinnabar : subColor(this.darkMode))
      Rect()
        .width(this.tab === index ? 24 : 0).height(3)
        .radius(2)
        .fill(Palette.cinnabar)
    }
    .layoutWeight(1)
    .onClick(() => { this.tab = index; })
  }

  @Builder
  introTab() {
    Column({ space: 14 }) {
      Row() {
        Text('工艺简介')
          .fontSize(fs(20, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Blank()
        Row({ space: 5 }) {
          Image($rawfile('images/icons/speaker.png')).width(16).height(16)
          Text(this.speaking ? '停止朗读' : '朗读本页')
            .fontSize(fs(11, this.fontScale))
            .fontColor(Palette.cinnabar)
        }
        .padding({ left: 9, right: 9, top: 6, bottom: 6 })
        .backgroundColor(this.darkMode ? '#2A3530' : '#F5E8E2')
        .borderRadius(14)
        .onClick(() => this.speakPage())
      }
      .width('100%')

      Text(this.item.intro)
        .fontSize(fs(15, this.fontScale))
        .lineHeight(fs(27, this.fontScale))
        .fontColor(inkColor(this.darkMode))

      Row({ space: 8 }) {
        Text(this.item.category)
          .fontSize(fs(10, this.fontScale))
          .fontColor(Palette.cinnabar)
          .backgroundColor(this.darkMode ? '#2A3530' : '#F5E8E2')
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(9)
        Text(this.item.region)
          .fontSize(fs(10, this.fontScale))
          .fontColor(Palette.green)
          .backgroundColor(this.darkMode ? '#24302A' : '#E5EDE6')
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(9)
        Text(this.item.isLocal ? '地方类' : '工艺类')
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .border({ width: 1, color: lineColor(this.darkMode) })
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(9)
      }

      if (this.item.purchaseUrl.length > 0) {
        Row({ space: 10 }) {
          Column({ space: 3 }) {
            Text(this.item.materialName + '的材料包')
              .fontSize(fs(13, this.fontScale))
              .fontWeight(FontWeight.Medium)
              .fontColor(inkColor(this.darkMode))
            Text('点击查看购买链接')
              .fontSize(fs(10, this.fontScale))
              .fontColor(subColor(this.darkMode))
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          Text('加入购物车')
            .fontSize(fs(11, this.fontScale))
            .fontColor('#FFFDF8')
            .backgroundColor(Palette.cinnabar)
            .padding({ left: 9, right: 9, top: 6, bottom: 6 })
            .borderRadius(10)
            .onClick(() => this.addToCart())
          Text('去看看 ›')
            .fontSize(fs(10, this.fontScale))
            .fontColor(Palette.cinnabar)
            .onClick(() => {
              this.showToast('演示链接：' + this.item.purchaseUrl);
            })
        }
        .width('100%')
        .padding(13)
        .backgroundColor(this.darkMode ? '#2A2B24' : '#FBF4E7')
        .borderRadius(14)
        .border({ width: 1, color: this.darkMode ? '#4A4638' : '#EADCC2' })
      }

      Row({ space: 10 }) {
        Column({ space: 3 }) {
          Text('所在地点')
            .fontSize(fs(11, this.fontScale))
            .fontColor(subColor(this.darkMode))
          Text(this.item.address)
            .fontSize(fs(13, this.fontScale))
            .fontColor(inkColor(this.darkMode))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text('地图  ›')
          .fontSize(fs(12, this.fontScale))
          .fontColor(Palette.cinnabar)
      }
      .width('100%')
      .padding({ top: 13, bottom: 13 })
      .border({ width: { top: 1, bottom: 1 }, color: lineColor(this.darkMode) })
      .onClick(() => this.onOpenMap(this.item))
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(16)
  }

  @Builder
  storyTab() {
    Column({ space: 12 }) {
      Text(this.item.storyTitle.length > 0 ? this.item.storyTitle : '岭南故事')
        .fontSize(fs(21, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(inkColor(this.darkMode))
      Text(this.item.story)
        .fontSize(fs(15, this.fontScale))
        .lineHeight(fs(28, this.fontScale))
        .fontColor(inkColor(this.darkMode))
      if (this.item.isLocal) {
        Column({ space: 6 }) {
          Text('建筑与地方')
            .fontSize(fs(13, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(Palette.green)
          Text('这类非遗与地方空间紧密相连。看建筑的材料、屋脊、街巷和生活方式，往往比看单个展品更能理解它为什么在这里诞生。')
            .fontSize(fs(13, this.fontScale))
            .lineHeight(fs(24, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
        .padding(12)
        .backgroundColor(this.darkMode ? '#24302A' : '#EDF3EE')
        .borderRadius(12)
      }
      Row({ space: 6 }) {
        Text('小粤提示')
          .fontSize(fs(10, this.fontScale))
          .fontColor(Palette.gold)
        Text('可以点“朗读本页”，听完整段故事。')
          .fontSize(fs(11, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .padding(16)
  }

  @Builder
  commentTab() {
    Column({ space: 12 }) {
      if (this.comments.length === 0) {
        Column({ space: 6 }) {
          Text('还没有评论')
            .fontSize(fs(15, this.fontScale))
            .fontColor(inkColor(this.darkMode))
          Text('说说你看到的非遗细节吧')
            .fontSize(fs(11, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        .width('100%').padding({ top: 30, bottom: 20 })
      }
      ForEach(this.comments, (comment: CommentItem) => {
        Row({ space: 10 }) {
          Image($rawfile(comment.avatar))
            .width(32).height(32).borderRadius(16)
          Column({ space: 4 }) {
            Row() {
              Text(comment.userName)
                .fontSize(fs(12, this.fontScale))
                .fontWeight(FontWeight.Medium)
                .fontColor(inkColor(this.darkMode))
              Blank()
              Text(formatDate(comment.createdAt))
                .fontSize(fs(9, this.fontScale))
                .fontColor(subColor(this.darkMode))
            }
            .width('100%')
            Text(comment.content)
              .fontSize(fs(13, this.fontScale))
              .lineHeight(fs(21, this.fontScale))
              .fontColor(inkColor(this.darkMode))
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .alignItems(VerticalAlign.Top)
        .width('100%')
        .padding({ top: 10, bottom: 10 })
        .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })
      }, (comment: CommentItem) => comment.id.toString())

      Row({ space: 8 }) {
        TextInput({ placeholder: this.isLoggedIn ? '写下你的感受…' : '登录后参与评论', text: this.commentText })
          .layoutWeight(1)
          .height(42)
          .fontSize(fs(12, this.fontScale))
          .fontColor(inkColor(this.darkMode))
          .placeholderColor(subColor(this.darkMode))
          .backgroundColor(this.darkMode ? '#24302A' : '#F2EBDD')
          .borderRadius(21)
          .onChange((value: string) => { this.commentText = value; })
        Button('发送')
          .height(40)
          .fontSize(fs(12, this.fontScale))
          .fontColor('#FFFDF8')
          .backgroundColor(Palette.cinnabar)
          .borderRadius(20)
          .onClick(() => { this.submitComment(); })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
  }

  build() {
    Column() {
      AppHeader({
        showSearch: true, showBack: true, searchText: '',
        onBack: () => this.onBack(),
        onSearch: (keyword: string) => this.onSearch(keyword),
        onLogin: () => {},
        onAgent: () => this.onAgent()
      })
      Scroll() {
        Column() {
          Stack({ alignContent: Alignment.BottomStart }) {
            Video({
              src: $rawfile(this.item.video),
              previewUri: $rawfile(this.item.cover)
            })
              .width('100%').height(220)
              .objectFit(ImageFit.Cover)
              .controls(true)
              .autoPlay(false)
            Row({ space: 8 }) {
              Text(this.item.category)
                .fontSize(fs(10, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor('#99B5462F')
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .borderRadius(9)
              Text(this.item.duration)
                .fontSize(fs(10, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor('#66000000')
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .borderRadius(9)
            }
            .padding(12)
          }
          .width('100%').height(220)
          .backgroundColor('#000000')

          Column({ space: 5 }) {
            Text(this.item.title)
              .fontSize(fs(25, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
            Text(this.item.region + ' · ' + this.item.category + ' · ' + (this.item.isLocal ? '地方非遗' : '传统工艺'))
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding({ left: 20, right: 20, top: 16, bottom: 12 })

          Row() {
            this.tabButton('非遗工艺简介', 0)
            this.tabButton('故事', 1)
            this.tabButton('评论区', 2)
          }
          .width('100%')
          .padding({ left: 8, right: 8 })
          .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })

          if (this.tab === 0) {
            this.introTab()
          } else if (this.tab === 1) {
            this.storyTab()
          } else {
            this.commentTab()
          }
          Blank().height(40)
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
