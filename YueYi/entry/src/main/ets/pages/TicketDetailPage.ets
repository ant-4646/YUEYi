import { AppDatabase } from '../data/AppDatabase';
import { HeritageEvent } from '../model/Models';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct TicketDetailPage {
  @Prop event: HeritageEvent = {
    id: 0, heritageId: 0, title: '', category: '', cover: '',
    startDate: '', endDate: '', timeType: '', recurrenceText: '',
    address: '', lat: 0, lng: 0, organizer: '', booking: '', description: ''
  };
  @StorageLink('userId') userId: number = 0;
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State selectedAmount: number = 0;
  @State booking: boolean = false;
  onBack: () => void = () => {};
  onNeedLogin: () => void = () => {};
  onBooked: () => void = () => {};
  onOpenTickets: () => void = () => {};
  onAgent: () => void = () => {};

  private dateText(): string {
    const start = this.event.startDate.replace(/-/g, '.');
    const end = this.event.endDate.replace(/-/g, '.');
    return start === end ? start : start + ' - ' + end;
  }

  private moneyText(amount: number): string {
    return amount <= 0 ? '免费' : '¥' + amount.toString();
  }

  private async book(): Promise<void> {
    if (!this.isLoggedIn) {
      this.onNeedLogin();
      return;
    }
    if (this.booking) {
      return;
    }
    this.booking = true;
    try {
      const added = await AppDatabase.addTicket(this.userId, this.event, this.selectedAmount);
      if (!added) {
        this.getUIContext().getPromptAction().showToast({ message: '这个活动已经预约过了', duration: 1800 });
        this.booking = false;
        return;
      }
      this.getUIContext().getPromptAction().showToast({
        message: '预约成功，入场码已生成', duration: 2000
      });
      this.onBooked();
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({
        message: '预约失败，请稍后再试', duration: 1800
      });
    }
    this.booking = false;
  }

  @Builder
  infoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(fs(10, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width(48)
      Text(value)
        .fontSize(fs(11, this.fontScale))
        .fontColor(inkColor(this.darkMode))
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
  }

  @Builder
  amountChip(amount: number) {
    Text(this.moneyText(amount))
      .fontSize(fs(13, this.fontScale))
      .fontWeight(this.selectedAmount === amount ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(this.selectedAmount === amount ? '#FFFDF8' : Palette.cinnabar)
      .backgroundColor(this.selectedAmount === amount ? Palette.cinnabar :
        (this.darkMode ? '#2A3530' : '#F7EAE4'))
      .border({ width: 1, color: Palette.cinnabar })
      .padding({ left: 22, right: 22, top: 9, bottom: 9 })
      .borderRadius(18)
      .onClick(() => { this.selectedAmount = amount; })
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Scroll() {
        Column({ space: 0 }) {
          Stack({ alignContent: Alignment.TopStart }) {
            Image($rawfile(this.event.cover))
              .width('100%').height(220)
              .objectFit(ImageFit.Cover)
            Row() {
              Text('‹')
                .fontSize(30)
                .fontColor('#FFFDF8')
                .width(40).height(40)
                .textAlign(TextAlign.Center)
                .backgroundColor('#66000000')
                .borderRadius(20)
                .onClick(() => this.onBack())
              Blank()
              Text('⋯')
                .fontSize(18)
                .fontColor('#FFFDF8')
                .width(40).height(40)
                .textAlign(TextAlign.Center)
                .backgroundColor('#66000000')
                .borderRadius(20)
                .onClick(() => this.onAgent())
            }
            .width('100%')
            .padding({ left: 12, right: 12, top: 12 })
          }
          .width('100%').height(220)

          Column({ space: 6 }) {
            Text(this.event.category)
              .fontSize(fs(11, this.fontScale))
              .fontWeight(FontWeight.Medium)
              .fontColor(this.darkMode ? '#E8AA98' : Palette.cinnabar)
            Text(this.event.title)
              .fontSize(fs(25, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            if (this.event.description.length > 0) {
              Text(this.event.description)
                .fontSize(fs(13, this.fontScale))
                .lineHeight(fs(21, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .width('100%')
            }
          }
          .alignItems(HorizontalAlign.Start)
          .width('90%')
          .padding({ top: 16, bottom: 14 })

          Column({ space: 2 }) {
            this.infoRow('时间', this.dateText() + (this.event.timeType.length > 0 ? ' · ' + this.event.timeType : ''))
            this.infoRow('地点', this.event.address)
            this.infoRow('入场', this.event.booking.length > 0 ? this.event.booking : '请向主办方确认')
            if (this.event.organizer.length > 0) {
              this.infoRow('主办', this.event.organizer)
            }
          }
          .width('90%')
          .padding(14)
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(16)
          .border({ width: 1, color: lineColor(this.darkMode) })

          Column({ space: 0 }) {
            Text('演示票价')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
              .margin({ top: 12, bottom: 8 })
            Row({ space: 8 }) {
              this.amountChip(0)
              this.amountChip(30)
              this.amountChip(50)
            }
            .width('100%')
            .margin({ bottom: 12 })

            Text('演示预约不收款。入场安排以主办方为准。')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
          }
          .width('90%')
          .alignItems(HorizontalAlign.Start)
          .padding({ top: 8, bottom: 14 })

          Blank().height(90)
        }
        .width('100%')
      }
      .width('100%').height('100%')
      .scrollBar(BarState.Off)

      Row() {
        Column({ space: 2 }) {
          Text('客服').fontSize(fs(10, this.fontScale)).fontColor(subColor(this.darkMode))
        }
        .width(56).onClick(() => this.onAgent())
        Column({ space: 2 }) {
          Text('我的门票').fontSize(fs(10, this.fontScale)).fontColor(subColor(this.darkMode))
        }
        .width(70).onClick(() => this.onOpenTickets())
        Text(this.booking ? '预约中…' : '预约体验')
          .fontSize(fs(13, this.fontScale))
          .fontColor('#FFFDF8')
          .backgroundColor(this.isLoggedIn ? Palette.cinnabar : Palette.green)
          .height(44)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .borderRadius(22)
          .margin({ left: 8, right: 8 })
          .enabled(!this.booking)
          .onClick(() => this.book())
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 8, bottom: 12 })
      .backgroundColor(cardBg(this.darkMode))
      .border({ width: { top: 1 }, color: lineColor(this.darkMode) })
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
