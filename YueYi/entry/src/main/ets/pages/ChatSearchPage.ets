import { ChatGroup } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

interface ChatPerson {
  name: string;
  note: string;
  avatar: string;
}

@Component
export struct ChatSearchPage {
  @Prop groups: ChatGroup[] = [];
  @Prop initialKeyword: string = '';
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State query: string = '';
  private people: ChatPerson[] = [
    { name: '陈伯', note: '广彩研习组', avatar: 'images/avatars/a1.png' },
    { name: '林小姐', note: '永庆坊非遗群', avatar: 'images/avatars/a2.png' },
    { name: '木雕阿明', note: '潮州木雕交流', avatar: 'images/avatars/a2.png' },
    { name: '阿粤', note: '永庆坊非遗群', avatar: 'images/avatars/a3.png' },
    { name: '景区小粤', note: '景区群聊助手', avatar: 'images/avatars/a3.png' }
  ];
  onBack: () => void = () => {};
  onOpenGroup: (group: ChatGroup) => void = (group: ChatGroup) => {};
  onAgent: () => void = () => {};
  onAddFriend: (name: string) => void = (name: string) => {};

  aboutToAppear(): void {
    this.query = this.initialKeyword;
  }

  private filteredGroups(): ChatGroup[] {
    const q = this.query.trim();
    if (q.length === 0) {
      return this.groups;
    }
    return this.groups.filter((item: ChatGroup) =>
      item.name.indexOf(q) >= 0 || item.lastMessage.indexOf(q) >= 0);
  }

  private filteredPeople(): ChatPerson[] {
    const q = this.query.trim();
    if (q.length === 0) {
      return this.people;
    }
    return this.people.filter((item: ChatPerson) =>
      item.name.indexOf(q) >= 0 || item.note.indexOf(q) >= 0);
  }

  @Builder
  groupRow(item: ChatGroup) {
    Row({ space: 12 }) {
      Image($rawfile(item.cover))
        .width(46).height(46)
        .borderRadius(8)
      Column({ space: 4 }) {
        Text(item.name)
          .fontSize(fs(15, this.fontScale))
          .fontWeight(FontWeight.Medium)
          .fontColor(inkColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(item.lastMessage)
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text(item.memberCount.toString() + ' 人')
        .fontSize(fs(9, this.fontScale))
        .fontColor(Palette.gold)
    }
    .width('90%')
    .padding(12)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 8 })
    .onClick(() => this.onOpenGroup(item))
  }

  @Builder
  personRow(item: ChatPerson) {
    Row({ space: 12 }) {
      Image($rawfile(item.avatar))
        .width(44).height(44)
        .borderRadius(22)
      Column({ space: 3 }) {
        Text(item.name)
          .fontSize(fs(15, this.fontScale))
          .fontColor(inkColor(this.darkMode))
        Text(item.note)
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('发消息')
        .fontSize(fs(10, this.fontScale))
        .fontColor(Palette.cinnabar)
    }
    .width('90%')
    .padding(12)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 8 })
    .onClick(() => this.onAddFriend(item.name))
  }

  build() {
    Column() {
      AppHeader({
        showSearch: true, showBack: true, searchText: '', showAccount: false,
        searchPlaceholder: '搜索群聊或人',
        onBack: () => this.onBack(),
        onSearch: (value: string) => { this.query = value; },
        onAgent: () => this.onAgent()
      })

      Scroll() {
        Column({ space: 0 }) {
          Column({ space: 4 }) {
            Text(this.query.trim().length > 0 ? '搜索结果' : '搜索群聊或人')
              .fontSize(fs(25, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text(this.query.trim().length > 0
              ? '“' + this.query + '”'
              : '只搜索小组和成员，不搜索非遗内容')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 14, bottom: 14 })

          if (this.filteredGroups().length > 0) {
            Text('群聊')
              .fontSize(fs(16, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('90%')
              .padding({ top: 6, bottom: 8 })
            Column() {
              ForEach(this.filteredGroups(), (item: ChatGroup) => {
                this.groupRow(item)
              }, (item: ChatGroup) => item.id.toString())
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
          }

          if (this.filteredPeople().length > 0) {
            Text('人')
              .fontSize(fs(16, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('90%')
              .padding({ top: 10, bottom: 8 })
            Column() {
              ForEach(this.filteredPeople(), (item: ChatPerson) => {
                this.personRow(item)
              }, (item: ChatPerson) => item.name)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
          }

          if (this.filteredGroups().length === 0 && this.filteredPeople().length === 0) {
            Text('没找到相关群聊或人')
              .fontSize(fs(15, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 60 })
          }
          Blank().height(120)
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
