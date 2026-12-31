import { AppDatabase } from '../data/AppDatabase';
import { ToolApplication } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

interface ToolItem {
  id: number;
  name: string;
  workshop: string;
  deposit: string;
  status: string;
  note: string;
}

@Component
export struct ToolSharePage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('userId') userId: number = 0;
  @StorageLink('nickname') nickname: string = '';
  @State filter: number = 0;
  @State showForm: boolean = false;
  @State selected: ToolItem = {
    id: 0, name: '', workshop: '', deposit: '', status: '', note: ''
  };
  @State applicant: string = '';
  @State phone: string = '';
  @State startDate: string = '';
  @State days: string = '1';
  @State needMail: boolean = false;
  @State address: string = '';
  @State note: string = '';
  @State error: string = '';
  @State submitting: boolean = false;
  @State applications: ToolApplication[] = [];
  private tools: ToolItem[] = [
    { id: 1, name: '广绣绣绷 + 绷架', workshop: '广绣传承工坊', deposit: '押金 ¥50', status: '可借', note: '含绷布、绣针，适合入门小件' },
    { id: 2, name: '拉坯机', workshop: '南风古灶陶艺工坊', deposit: '押金 ¥100', status: '需预约', note: '需工坊现场指导，按小时借用' },
    { id: 3, name: '木雕雕刻刀套装', workshop: '潮州木雕艺术馆', deposit: '押金 ¥80', status: '可借', note: '含平刀、圆刀、三角刀各一把' },
    { id: 4, name: '狮头扎作工具', workshop: '佛山狮头扎作工坊', deposit: '押金 ¥60', status: '可借', note: '竹篾、扎线、剪刀，需现场教学' },
    { id: 5, name: '灰塑批刀套装', workshop: '陈家祠灰塑工作室', deposit: '押金 ¥40', status: '需预约', note: '含批刀、抹刀，适合小样体验' }
  ];
  onBack: () => void = () => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onAgent: () => void = () => {};
  onNeedLogin: () => void = () => {};

  aboutToAppear(): void {
    this.applicant = this.nickname.length > 0 && this.nickname !== '未登录' ? this.nickname : '';
    this.loadApplications();
  }

  private async loadApplications(): Promise<void> {
    if (this.userId <= 0) {
      this.applications = [];
      return;
    }
    try {
      this.applications = await AppDatabase.getToolApplications(this.userId);
    } catch (err) {
      this.applications = [];
    }
  }

  private visibleTools(): ToolItem[] {
    if (this.filter === 1) {
      return this.tools.filter((item: ToolItem) => item.status === '可借');
    }
    if (this.filter === 2) {
      return this.tools.filter((item: ToolItem) => item.status === '需预约');
    }
    return this.tools;
  }

  private openApply(item: ToolItem): void {
    if (!this.isLoggedIn) {
      this.onNeedLogin();
      return;
    }
    this.selected = item;
    this.note = '';
    this.error = '';
    this.showForm = true;
  }

  private async submit(): Promise<void> {
    if (this.applicant.trim().length < 2) {
      this.error = '请填写借用人姓名';
      return;
    }
    if (this.phone.trim().length < 6) {
      this.error = '请填写联系电话';
      return;
    }
    if (this.startDate.trim().length < 4) {
      this.error = '请填写借用日期，例如 2026.12.20';
      return;
    }
    const dayCount = Number(this.days);
    if (isNaN(dayCount) || dayCount < 1 || dayCount > 30) {
      this.error = '借用天数需为 1–30 天';
      return;
    }
    if (this.needMail && this.address.trim().length < 5) {
      this.error = '选择邮递时，收件地址为必填';
      return;
    }
    this.submitting = true;
    this.error = '';
    try {
      await AppDatabase.addToolApplication(
        this.userId, this.selected.id, this.selected.name, this.selected.workshop,
        this.selected.deposit, this.applicant.trim(), this.phone.trim(),
        this.startDate.trim(), dayCount, this.needMail ? 1 : 0,
        this.needMail ? this.address.trim() : '', this.note.trim()
      );
      this.showForm = false;
      await this.loadApplications();
      this.getUIContext().getPromptAction().showToast({
        message: '申请已提交，工坊确认后会联系你', duration: 2400
      });
    } catch (err) {
      this.error = '提交失败，请稍后重试';
    }
    this.submitting = false;
  }

  @Builder
  filterChip(label: string, value: number) {
    Text(label)
      .fontSize(fs(11, this.fontScale))
      .fontColor(this.filter === value ? '#FFFDF8' : subColor(this.darkMode))
      .backgroundColor(this.filter === value ? Palette.green : (this.darkMode ? '#24302A' : '#EDE5D6'))
      .padding({ left: 14, right: 14, top: 7, bottom: 7 })
      .borderRadius(16)
      .margin({ right: 8 })
      .onClick(() => { this.filter = value; })
  }

  @Builder
  field(label: string, placeholder: string, value: string, onChange: (v: string) => void,
    numeric: boolean) {
    Column({ space: 4 }) {
      Text(label)
        .fontSize(fs(10, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
      TextInput({ text: value, placeholder: placeholder })
        .height(40).width('100%')
        .fontSize(fs(11, this.fontScale))
        .type(numeric ? InputType.Number : InputType.Normal)
        .backgroundColor(this.darkMode ? '#24302A' : '#F6EFE4')
        .borderRadius(10)
        .onChange((v: string) => onChange(v))
    }
    .width('100%')
  }

  @Builder
  applicationForm() {
    Column({ space: 10 }) {
      Row() {
        Text('申请借用 · ' + this.selected.name)
          .fontSize(fs(15, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
          .layoutWeight(1)
        Text('关闭')
          .fontSize(fs(11, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .onClick(() => { this.showForm = false; })
      }
      .width('100%')
      Text(this.selected.workshop + ' · ' + this.selected.deposit)
        .fontSize(fs(9, this.fontScale))
        .fontColor(Palette.cinnabar)
        .width('100%')
      Row({ space: 8 }) {
        Column({ space: 4 }) {
          this.field('借用人', '姓名', this.applicant,
            (v: string) => { this.applicant = v; }, false)
        }.layoutWeight(1)
        Column({ space: 4 }) {
          this.field('电话', '手机号', this.phone,
            (v: string) => { this.phone = v; }, true)
        }.layoutWeight(1)
      }.width('100%')
      Row({ space: 8 }) {
        Column({ space: 4 }) {
          this.field('借用日期', '2026.12.20', this.startDate,
            (v: string) => { this.startDate = v; }, false)
        }.layoutWeight(2)
        Column({ space: 4 }) {
          this.field('天数', '1', this.days,
            (v: string) => { this.days = v; }, true)
        }.layoutWeight(1)
      }.width('100%')
      Row() {
        Text('需要邮递')
          .fontSize(fs(11, this.fontScale))
          .fontColor(inkColor(this.darkMode))
        Blank()
        Toggle({ type: ToggleType.Switch, isOn: this.needMail })
          .selectedColor(Palette.cinnabar)
          .onChange((value: boolean) => { this.needMail = value; })
      }
      .width('100%')

      if (this.needMail) {
        this.field('收件地址（必填）', '省市区 + 详细地址', this.address,
          (v: string) => { this.address = v; }, false)
      }

      this.field('备注（可选）', '用途、取件时间等', this.note,
        (v: string) => { this.note = v; }, false)
      if (this.error.length > 0) {
        Text(this.error).fontSize(fs(10, this.fontScale)).fontColor(Palette.cinnabar).width('100%')
      }
      Button(this.submitting ? '提交中...' : '提交申请')
        .width('100%').height(40)
        .fontSize(fs(12, this.fontScale))
        .fontColor('#FFFDF8')
        .backgroundColor(Palette.cinnabar)
        .borderRadius(20)
        .enabled(!this.submitting)
        .onClick(() => this.submit())
      Text('押金由工坊收取，归还后退还；平台不代收。')
        .fontSize(fs(8, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
    }
    .width('90%')
    .padding(14)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(16)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 12 })
  }

  @Builder
  toolCard(item: ToolItem) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Image($rawfile('images/icons/tool_line.png')).width(30).height(30)
        Text(item.name)
          .fontSize(fs(16, this.fontScale))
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
          .onClick(() => this.openApply(item))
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

  build() {
    Column() {
      AppHeader({
        showSearch: true, showBack: true, searchText: '', showAccount: false,
        searchPlaceholder: '搜索工具或工坊',
        onBack: () => this.onBack(),
        onSearch: (keyword: string) => this.onSearch(keyword),
        onAgent: () => this.onAgent()
      })
      Scroll() {
        Column({ space: 0 }) {
          Column({ space: 4 }) {
            Text('工具共享')
              .fontSize(fs(27, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text('不用先买一套，先借来试试；押金由工坊收取，归还后退还')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 14, bottom: 14 })

          Row() {
            this.filterChip('全部', 0)
            this.filterChip('可借', 1)
            this.filterChip('需预约', 2)
          }
          .width('90%')
          .padding({ bottom: 12 })

          if (this.showForm) {
            this.applicationForm()
          }

          ForEach(this.visibleTools(), (item: ToolItem) => {
            this.toolCard(item)
          }, (item: ToolItem) => item.id.toString())

          if (this.applications.length > 0) {
            Text('我的借用申请')
              .fontSize(fs(16, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('90%')
              .margin({ top: 4, bottom: 8 })
            ForEach(this.applications, (item: ToolApplication) => {
              Column({ space: 4 }) {
                Row() {
                  Text(item.toolName)
                    .fontSize(fs(13, this.fontScale))
                    .fontWeight(FontWeight.Bold)
                    .fontColor(inkColor(this.darkMode))
                    .layoutWeight(1)
                  Text(item.status)
                    .fontSize(fs(9, this.fontScale))
                    .fontColor(Palette.cinnabar)
                }
                Text(item.startDate + ' · ' + item.days.toString() + ' 天 · ' + item.workshop)
                  .fontSize(fs(9, this.fontScale))
                  .fontColor(subColor(this.darkMode))
                  .width('100%')
              }
              .width('90%')
              .padding(12)
              .backgroundColor(cardBg(this.darkMode))
              .borderRadius(12)
              .border({ width: 1, color: lineColor(this.darkMode) })
              .margin({ bottom: 7 })
            }, (item: ToolApplication) => item.id.toString())
          }

          Column({ space: 5 }) {
            Text('借用说明')
              .fontSize(fs(12, this.fontScale))
              .fontWeight(FontWeight.Medium)
              .fontColor(inkColor(this.darkMode))
            Text('提交后由工坊确认库存与取件时间；押金由工坊收取，归还后退还；平台不代收押金，也不收工具租金。')
              .fontSize(fs(10, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .lineHeight(fs(18, this.fontScale))
          }
          .alignItems(HorizontalAlign.Start)
          .width('90%')
          .padding(14)
          .backgroundColor(this.darkMode ? '#24302A' : '#EDF3EE')
          .borderRadius(14)
          Blank().height(100)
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
