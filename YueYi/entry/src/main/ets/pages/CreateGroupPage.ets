import { ChatGroup } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct CreateGroupPage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @State name: string = '';
  @State groupType: string = '自建组';
  @State reason: string = '';
  @State error: string = '';
  @State submitting: boolean = false;
  onBack: () => void = () => {};
  onCreated: (name: string, type: string, reason: string) => void =
    (name: string, type: string, reason: string) => {};
  onNeedLogin: () => void = () => {};

  private submit(): void {
    if (!this.isLoggedIn) {
      this.onNeedLogin();
      return;
    }
    const groupName = this.name.trim();
    if (groupName.length < 2) {
      this.error = '群名至少 2 个字';
      return;
    }
    if (this.reason.trim().length < 4) {
      this.error = '请填写建群理由';
      return;
    }
    this.error = '';
    this.submitting = true;
    this.onCreated(groupName, this.groupType, this.reason.trim());
  }

  @Builder
  typeChip(label: string) {
    Text(label)
      .fontSize(fs(11, this.fontScale))
      .fontColor(this.groupType === label ? '#FFFDF8' : subColor(this.darkMode))
      .backgroundColor(this.groupType === label
        ? Palette.green : (this.darkMode ? '#24302A' : '#EDE5D6'))
      .padding({ left: 14, right: 14, top: 7, bottom: 7 })
      .borderRadius(16)
      .margin({ right: 8 })
      .onClick(() => { this.groupType = label; })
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
        Column({ space: 14 }) {
          Text('新建群聊')
            .fontSize(fs(24, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
            .width('100%')

          Column({ space: 6 }) {
            Text('群名')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
            TextInput({ text: this.name, placeholder: '给群聊起个名字' })
              .height(44).width('100%')
              .fontSize(fs(13, this.fontScale))
              .backgroundColor(cardBg(this.darkMode))
              .borderRadius(12)
              .onChange((value: string) => { this.name = value; })
          }
          .width('100%')

          Column({ space: 6 }) {
            Text('性质')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
            Row() {
              this.typeChip('自建组')
              this.typeChip('兴趣组')
              this.typeChip('工坊组')
            }
            .width('100%')
          }
          .width('100%')

          Column({ space: 6 }) {
            Text('建群理由')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
            TextArea({ text: this.reason, placeholder: '为什么建这个群？比如：一起学广绣' })
              .height(96).width('100%')
              .fontSize(fs(13, this.fontScale))
              .backgroundColor(cardBg(this.darkMode))
              .borderRadius(12)
              .onChange((value: string) => { this.reason = value; })
          }
          .width('100%')

          if (this.error.length > 0) {
            Text(this.error)
              .fontSize(fs(11, this.fontScale))
              .fontColor(Palette.cinnabar)
              .width('100%')
          }

          Button(this.submitting ? '创建中...' : '创建群聊')
            .width('100%').height(46)
            .fontSize(fs(14, this.fontScale))
            .fontColor('#FFFDF8')
            .backgroundColor(Palette.cinnabar)
            .borderRadius(23)
            .enabled(!this.submitting)
            .onClick(() => this.submit())

          Text('创建后可在「自建组」里找到，点进去即可聊天。')
            .fontSize(fs(9, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .width('100%')
            .textAlign(TextAlign.Center)
          Blank().height(40)
        }
        .width('90%')
        .padding({ top: 8 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
