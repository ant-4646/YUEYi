import { AppDatabase } from '../data/AppDatabase';
import { FriendRequest } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct FriendRequestsPage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('userId') userId: number = 0;
  @StorageLink('nickname') nickname: string = '';
  @State requests: FriendRequest[] = [];
  @State loading: boolean = true;
  @State query: string = '';
  @State sending: boolean = false;
  onBack: () => void = () => {};

  aboutToAppear(): void {
    this.load();
  }

  private async sendRequest(): Promise<void> {
    const name = this.query.trim();
    if (name.length === 0) {
      this.getUIContext().getPromptAction().showToast({
        message: '请输入对方昵称', duration: 1600
      });
      return;
    }
    this.sending = true;
    try {
      await AppDatabase.sendFriendRequest(this.userId,
        this.nickname.length > 0 ? this.nickname : '粤遗用户', name, '你好，我想加你为好友');
      this.query = '';
      this.getUIContext().getPromptAction().showToast({
        message: '好友申请已发送给 ' + name, duration: 2200
      });
      await this.load();
    } catch (err) {
      const code = (err as Error).message;
      let text = '发送失败，请重试';
      if (code === 'self') {
        text = '不能添加自己为好友';
      } else if (code === 'pending') {
        text = '已经申请过，等待对方通过';
      } else if (code === 'friend') {
        text = '你们已经是好友了';
      }
      this.getUIContext().getPromptAction().showToast({ message: text, duration: 2200 });
    }
    this.sending = false;
  }

  private async load(): Promise<void> {
    this.loading = true;
    try {
      this.requests = await AppDatabase.getIncomingRequests(this.userId);
    } catch (err) {
      this.requests = [];
    }
    this.loading = false;
  }

  private async respond(item: FriendRequest, accept: boolean): Promise<void> {
    try {
      await AppDatabase.respondFriendRequest(item.id, accept, this.userId,
        this.nickname.length > 0 ? this.nickname : '粤遗用户');
      await this.load();
      this.getUIContext().getPromptAction().showToast({
        message: accept ? ('已添加 ' + item.fromName + ' 为好友') : '已忽略该申请',
        duration: 2000
      });
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({
        message: '操作失败，请重试', duration: 1800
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
          Text('新的朋友')
            .fontSize(fs(20, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
            .width('100%')
            .padding({ top: 0, bottom: 2 })

          Row({ space: 8 }) {
            TextInput({ text: this.query, placeholder: '输入对方昵称，添加好友' })
              .layoutWeight(1).height(44)
              .fontSize(fs(12, this.fontScale))
              .backgroundColor(cardBg(this.darkMode))
              .borderRadius(12)
              .onChange((value: string) => { this.query = value; })
            Button(this.sending ? '发送中' : '添加')
              .height(44).width(78)
              .fontSize(fs(13, this.fontScale))
              .fontColor('#FFFDF8')
              .backgroundColor(Palette.cinnabar)
              .borderRadius(12)
              .enabled(!this.sending)
              .onClick(() => this.sendRequest())
          }
          .width('100%')
          .margin({ bottom: 4 })

          if (!this.loading && this.requests.length === 0) {
            Text('暂时没有好友申请')
              .fontSize(fs(12, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
              .padding({ top: 40 })
              .textAlign(TextAlign.Center)
          }

          ForEach(this.requests, (item: FriendRequest) => {
            Column({ space: 8 }) {
              Row({ space: 10 }) {
                Image($rawfile('images/avatars/a1.png'))
                  .width(44).height(44).borderRadius(22)
                Column({ space: 3 }) {
                  Text(item.fromName)
                    .fontSize(fs(14, this.fontScale))
                    .fontWeight(FontWeight.Bold)
                    .fontColor(inkColor(this.darkMode))
                  Text(item.message.length > 0 ? item.message : '请求添加你为好友')
                    .fontSize(fs(10, this.fontScale))
                    .fontColor(subColor(this.darkMode))
                    .maxLines(2)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              Row({ space: 8 }) {
                Blank()
                Text('忽略')
                  .fontSize(fs(11, this.fontScale))
                  .fontColor(subColor(this.darkMode))
                  .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                  .backgroundColor(this.darkMode ? '#24302A' : '#EDE5D6')
                  .borderRadius(15)
                  .onClick(() => this.respond(item, false))
                Text('通过')
                  .fontSize(fs(11, this.fontScale))
                  .fontColor('#FFFDF8')
                  .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                  .backgroundColor(Palette.cinnabar)
                  .borderRadius(15)
                  .onClick(() => this.respond(item, true))
              }
              .width('100%')
            }
            .width('100%')
            .padding(12)
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(14)
            .border({ width: 1, color: lineColor(this.darkMode) })
          }, (item: FriendRequest) => item.id.toString())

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
