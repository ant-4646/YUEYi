import { ChatGroup, ChatMessage } from '../model/Models';
import { AppDatabase } from '../data/AppDatabase';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, formatTime, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct ChatRoomPage {
  @Prop group: ChatGroup = {
    id: 0, name: '', type: '', cover: '', memberCount: 0, lastMessage: '', lastTime: ''
  };
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('nickname') nickname: string = '游客';
  @StorageLink('avatar') avatar: string = 'images/avatars/a1.png';
  @State messages: ChatMessage[] = [];
  @State input: string = '';
  @State cooldownRemain: number = 0;
  private recent: number[] = [];
  private cooldownTimer: number = -1;
  private scroller: Scroller = new Scroller();
  onBack: () => void = () => {};
  onAgent: () => void = () => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};

  aboutToAppear(): void {
    this.load();
  }

  aboutToDisappear(): void {
    if (this.cooldownTimer >= 0) {
      clearInterval(this.cooldownTimer);
      this.cooldownTimer = -1;
    }
  }

  private async load(): Promise<void> {
    this.messages = await AppDatabase.getChatMessages(this.group.id);
    this.scrollToBottom();
  }

  private scrollToBottom(): void {
    setTimeout(() => {
      if (this.messages.length > 0) {
        this.scroller.scrollToIndex(this.messages.length - 1);
      }
    }, 120);
  }

  private startCooldown(): void {
    this.cooldownRemain = 5;
    if (this.cooldownTimer >= 0) {
      clearInterval(this.cooldownTimer);
    }
    this.cooldownTimer = setInterval(() => {
      this.cooldownRemain -= 1;
      if (this.cooldownRemain <= 0) {
        this.cooldownRemain = 0;
        if (this.cooldownTimer >= 0) {
          clearInterval(this.cooldownTimer);
          this.cooldownTimer = -1;
        }
      }
    }, 1000);
  }

  private async send(): Promise<void> {
    if (this.cooldownRemain > 0) {
      return;
    }
    const content = this.input.trim();
    if (content.length === 0) {
      return;
    }
    const now = Date.now();
    this.recent = this.recent.filter((value: number) => now - value < 3000);
    if (this.recent.length >= 2) {
      this.input = '';
      this.startCooldown();
      return;
    }
    this.recent.push(now);
    await AppDatabase.addChatMessage(this.group.id, this.nickname, this.avatar, content);
    const message: ChatMessage = {
      id: now, groupId: this.group.id, userName: this.nickname, avatar: this.avatar,
      content: content, createdAt: now, isMine: true
    };
    this.messages = [...this.messages, message];
    this.input = '';
    this.scrollToBottom();
  }

  @Builder
  messageBubble(item: ChatMessage) {
    Row({ space: 8 }) {
      if (!item.isMine) {
        Image($rawfile(item.avatar))
          .width(32).height(32).borderRadius(16)
      }
      Column({ space: 3 }) {
        if (!item.isMine) {
          Text(item.userName)
            .fontSize(fs(10, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        Text(item.content)
          .fontSize(fs(14, this.fontScale))
          .lineHeight(fs(21, this.fontScale))
          .fontColor(item.isMine ? '#FFFDF8' : inkColor(this.darkMode))
          .backgroundColor(item.isMine ? Palette.cinnabar : cardBg(this.darkMode))
          .border({ width: item.isMine ? 0 : 1, color: lineColor(this.darkMode) })
          .borderRadius(item.isMine
            ? { topLeft: 16, topRight: 4, bottomLeft: 16, bottomRight: 16 }
            : { topLeft: 4, topRight: 16, bottomLeft: 16, bottomRight: 16 })
          .padding(10)
        Text(formatTime(item.createdAt))
          .fontSize(fs(8, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .alignItems(item.isMine ? HorizontalAlign.End : HorizontalAlign.Start)
      .constraintSize({ maxWidth: '72%' })
      if (item.isMine) {
        Image($rawfile(item.avatar))
          .width(32).height(32).borderRadius(16)
      }
    }
    .width('100%')
    .justifyContent(item.isMine ? FlexAlign.End : FlexAlign.Start)
    .alignItems(VerticalAlign.Top)
    .padding({ left: 14, right: 14, top: 5, bottom: 5 })
  }

  build() {
    Column() {
      AppHeader({
        showSearch: false, showBack: true, pageTitle: this.group.name,
        onBack: () => this.onBack(),
        onSearch: (keyword: string) => this.onSearch(keyword),
        onLogin: () => {},
        onAgent: () => this.onAgent()
      })
      Row({ space: 6 }) {
        Text(this.group.type)
          .fontSize(fs(9, this.fontScale))
          .fontColor(Palette.green)
          .backgroundColor(this.darkMode ? '#24302A' : '#E5EDE6')
          .padding({ left: 7, right: 7, top: 3, bottom: 3 })
          .borderRadius(8)
        Text(this.group.memberCount.toString() + ' 人')
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
        Blank()
        Text('3 秒内最多发 2 条 · 冷却 5 秒')
          .fontSize(fs(9, this.fontScale))
          .fontColor(Palette.cinnabar)
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 6, bottom: 6 })

      List({ scroller: this.scroller }) {
        ForEach(this.messages, (item: ChatMessage) => {
          ListItem() {
            this.messageBubble(item)
          }
        }, (item: ChatMessage) => item.id.toString())
        ListItem() {
          Text('小粤在旁边陪着您，需要读消息可以点右上角。')
            .fontSize(fs(9, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .textAlign(TextAlign.Center)
            .width('100%')
            .padding({ top: 12, bottom: 12 })
        }
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      Row({ space: 8 }) {
        TextInput({ placeholder: '说点什么…', text: this.input })
          .layoutWeight(1)
          .height(44)
          .fontSize(fs(13, this.fontScale))
          .fontColor(inkColor(this.darkMode))
          .placeholderColor(subColor(this.darkMode))
          .backgroundColor(this.darkMode ? '#24302A' : '#F0E8D9')
          .borderRadius(22)
          .onChange((value: string) => { this.input = value; })
        Button(this.cooldownRemain > 0 ? this.cooldownRemain.toString() + 's' : '发送')
          .height(42)
          .width(this.cooldownRemain > 0 ? 56 : 58)
          .fontSize(fs(12, this.fontScale))
          .fontColor(this.cooldownRemain > 0 ? '#8F8B82' : '#FFFDF8')
          .backgroundColor(this.cooldownRemain > 0 ? '#FFFFFF' : Palette.cinnabar)
          .borderRadius(21)
          .border({ width: 1, color: this.cooldownRemain > 0 ? '#DDD6C9' : Palette.cinnabar })
          .enabled(this.cooldownRemain === 0)
          .onClick(() => { this.send(); })
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 8, bottom: 10 })
      .backgroundColor(pageBg(this.darkMode))
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
