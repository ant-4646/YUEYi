import { ChatGroup } from '../model/Models';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, shortText, subColor } from '../common/Theme';

@Component
export struct MessagesPage {
  @Prop groups: ChatGroup[] = [];
  @Prop pendingCount: number = 0;
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State segment: number = 0;
  onOpenGroup: (group: ChatGroup) => void = (group: ChatGroup) => {};
  onOpenAgent: () => void = () => {};
  onLogin: () => void = () => {};
  onCreateGroup: (name: string, type: string, reason: string) => void =
    (name: string, type: string, reason: string) => {};
  onOpenFriends: () => void = () => {};
  onOpenPeople: () => void = () => {};
  onOpenFriendRequests: () => void = () => {};
  onOpenCreateGroup: () => void = () => {};

  private filtered(): ChatGroup[] {
    return this.groups.filter((item: ChatGroup) =>
      this.segment === 0 ? item.type === '自建组' : item.type === '景区群聊');
  }

  @Builder
  groupCard(item: ChatGroup) {
    Row({ space: 12 }) {
      Stack({ alignContent: Alignment.BottomEnd }) {
        Image($rawfile(item.cover))
          .width(48).height(48)
          .borderRadius(8)
        if (this.segment === 1) {
          Text('景')
            .fontSize(8)
            .fontColor('#FFFDF8')
            .backgroundColor(Palette.green)
            .width(17).height(17)
            .borderRadius(9)
            .textAlign(TextAlign.Center)
        }
      }
      Column({ space: 4 }) {
        Row() {
          Text(item.name)
            .fontSize(fs(16, this.fontScale))
            .fontWeight(FontWeight.Normal)
            .fontColor(inkColor(this.darkMode))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Blank()
          Text(item.lastTime)
            .fontSize(fs(10, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        .width('100%')
        Text(shortText(item.lastMessage, 26))
          .fontSize(fs(12, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .height(72)
    .padding({ left: 20, right: 20 })
    .backgroundColor(cardBg(this.darkMode))
    .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })
    .onClick(() => this.onOpenGroup(item))
  }

  @Builder
  segmentItem(label: string, index: number) {
    Column() {
      Text(label)
        .fontSize(fs(13, this.fontScale))
        .fontWeight(this.segment === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.segment === index ? '#FFFDF8' : subColor(this.darkMode))
    }
    .height('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.segment === index ? Palette.cinnabar : Color.Transparent)
    .borderRadius(999)
    .onClick(() => { this.segment = index; })
  }

  @Builder
  actionChip(label: string, accent: boolean, dot: boolean, onTap: () => void) {
    Stack({ alignContent: Alignment.TopEnd }) {
      Text(label)
        .fontSize(fs(12, this.fontScale))
        .fontColor(accent ? Palette.cinnabar : subColor(this.darkMode))
        .fontWeight(accent ? FontWeight.Medium : FontWeight.Normal)
        .padding({ left: 14, right: 14, top: 8, bottom: 8 })
        .backgroundColor(this.darkMode ? '#24302A' : '#F1E9DB')
        .borderRadius(999)
        .border({ width: 1, color: accent ? '#66B5462F' : lineColor(this.darkMode) })
      if (dot) {
        Circle()
          .width(7).height(7)
          .fill(Palette.cinnabar)
          .margin({ top: 2, right: 4 })
      }
    }
    .onClick(() => onTap())
  }

  build() {
    Column() {
      Row() {
        Column({ space: 3 }) {
          Text('消息')
            .fontSize(fs(27, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Text('和同好聊手艺，和景区聊见闻')
            .fontSize(fs(11, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 12 })

      if (!this.isLoggedIn) {
        Column({ space: 12 }) {
          Image($rawfile('images/xiaoyue.png')).width(68).height(68)
          Text('登录后查看群聊')
            .fontSize(fs(18, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Text('登录后同步自建组、景区群聊和消息')
            .fontSize(fs(11, this.fontScale))
            .fontColor(subColor(this.darkMode))
          Text('登录 / 注册')
            .fontSize(fs(14, this.fontScale))
            .fontColor('#FFFDF8')
            .fontWeight(FontWeight.Medium)
            .backgroundColor(Palette.cinnabar)
            .padding({ left: 26, right: 26, top: 11, bottom: 11 })
            .borderRadius(22)
            .margin({ top: 4 })
            .onClick(() => this.onLogin())
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .padding({ bottom: 60 })
      } else {
      Row({ space: 4 }) {
        this.segmentItem('自建组', 0)
        this.segmentItem('景区群聊', 1)
      }
      .width('100%')
      .height(40)
      .padding(4)
      .backgroundColor(this.darkMode ? '#1B211E' : '#EDE5D6')
      .borderRadius(999)
      .margin({ left: 20, right: 20, bottom: 12 })

      Row({ space: 8 }) {
        this.actionChip('好友', false, false, () => this.onOpenFriends())
        this.actionChip('新的朋友', false, this.pendingCount > 0, () => this.onOpenFriendRequests())
        Blank()
        this.actionChip('＋ 新建', true, false, () => {
          if (!this.isLoggedIn) {
            this.onLogin();
            return;
          }
          this.onOpenCreateGroup();
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 12 })

      Scroll() {
        Column() {
          if (this.filtered().length === 0) {
            Column({ space: 6 }) {
              Image($rawfile('images/xiaoyue.png')).width(56).height(56).opacity(0.55)
              Text(this.segment === 0 ? '还没有自建组' : '附近还没有景区群聊')
                .fontSize(fs(15, this.fontScale))
                .fontColor(inkColor(this.darkMode))
              Text(this.segment === 0 ? '新建一个，约同好一起做手艺' : '去地图看看景区和工坊')
                .fontSize(fs(11, this.fontScale))
                .fontColor(subColor(this.darkMode))
            }
            .width('100%')
            .padding({ top: 48 })
          }
          ForEach(this.filtered(), (item: ChatGroup) => {
            this.groupCard(item)
          }, (item: ChatGroup) => item.id.toString())

          Blank().height(104)
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
      }
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
