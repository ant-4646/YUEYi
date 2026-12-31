import { AppDatabase } from '../data/AppDatabase';
import { ChatGroup, Friend } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct FriendsPage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('userId') userId: number = 0;
  @State friends: Friend[] = [];
  @State loading: boolean = true;
  onBack: () => void = () => {};
  onOpenChat: (group: ChatGroup) => void = (group: ChatGroup) => {};

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    this.loading = true;
    try {
      this.friends = await AppDatabase.getFriends(this.userId);
    } catch (err) {
      this.friends = [];
    }
    this.loading = false;
  }

  private async openChat(item: Friend): Promise<void> {
    try {
      const groupId = await AppDatabase.findOrCreatePrivateChat(item.friendName);
      const group = await AppDatabase.getChatGroupById(groupId);
      if (group !== null) {
        this.onOpenChat(group);
      }
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({
        message: '打开会话失败', duration: 1600
      });
    }
  }

  build() {
    Column() {
      AppHeader({
        showSearch: false, showBack: true, searchText: '',
        onBack: () => this.onBack(),
        onSearch: (keyword: string) => {},
        onAgent: () => {}
      })
      Scroll() {
        Column({ space: 8 }) {
          Row() {
            Text('好友')
              .fontSize(fs(20, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
            Blank()
            Text(this.friends.length.toString() + ' 位')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
          }
          .width('100%')
          .padding({ top: 0, bottom: 2 })

          if (!this.loading && this.friends.length === 0) {
            Text('还没有好友，去搜索人加一个吧')
              .fontSize(fs(12, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
              .padding({ top: 40 })
              .textAlign(TextAlign.Center)
          }

          ForEach(this.friends, (item: Friend) => {
            Row({ space: 10 }) {
              Image(item.avatar.indexOf('images/') === 0 ? $rawfile(item.avatar) : item.avatar)
                .width(44).height(44).borderRadius(22)
              Column({ space: 3 }) {
                Text(item.friendName)
                  .fontSize(fs(14, this.fontScale))
                  .fontWeight(FontWeight.Bold)
                  .fontColor(inkColor(this.darkMode))
                Text('点击发消息')
                  .fontSize(fs(10, this.fontScale))
                  .fontColor(subColor(this.darkMode))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Text('›')
                .fontSize(20)
                .fontColor(subColor(this.darkMode))
            }
            .width('100%')
            .padding(12)
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(14)
            .border({ width: 1, color: lineColor(this.darkMode) })
            .onClick(() => this.openChat(item))
          }, (item: Friend) => item.id.toString())

          Blank().height(40)
        }
        .width('90%')
        .padding({ top: 0 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
