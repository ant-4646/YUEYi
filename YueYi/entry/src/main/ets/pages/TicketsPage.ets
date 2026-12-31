import { AppDatabase } from '../data/AppDatabase';
import { EventTicket, HeritageEvent } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { BackendTicket, TicketApiService } from '../service/TicketApiService';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct TicketsPage {
  @StorageLink('userId') userId: number = 0;
  @StorageLink('backendToken') backendToken: string = '';
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State tickets: EventTicket[] = [];
  @State events: HeritageEvent[] = [];
  @State loading: boolean = true;
  @State selectedAmount: number = 0;
  onBack: () => void = () => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onAgent: () => void = () => {};

  aboutToAppear(): void {
    this.load();
  }

  private toTicket(item: BackendTicket): EventTicket {
    const created = Date.parse(item.createdAt);
    return {
      id: item.id,
      userId: this.userId,
      eventId: item.eventId,
      eventTitle: item.eventTitle,
      eventDate: item.eventDate,
      address: item.address,
      amount: item.amount,
      code: item.code,
      status: item.status,
      createdAt: Number.isNaN(created) ? Date.now() : created
    };
  }

  private async load(): Promise<void> {
    try {
      this.events = await AppDatabase.getEvents();
    } catch (err) {
      this.events = [];
    }
    if (this.backendToken.length > 0) {
      try {
        const remote = await TicketApiService.list(this.backendToken);
        this.tickets = remote.map((item: BackendTicket) => this.toTicket(item));
        this.loading = false;
        return;
      } catch (err) {
        // Fall back to the local database when the backend is down, so booked tickets remain visible offline
      }
    }
    try {
      this.tickets = await AppDatabase.getTickets(this.userId);
    } catch (err) {
      this.tickets = [];
    }
    this.loading = false;
  }

  private hasTicket(eventId: number): boolean {
    for (let i = 0; i < this.tickets.length; i++) {
      if (this.tickets[i].eventId === eventId) {
        return true;
      }
    }
    return false;
  }

  private async book(event: HeritageEvent): Promise<void> {
    if (this.hasTicket(event.id)) {
      this.getUIContext().getPromptAction().showToast({
        message: '这个活动已经预约过了', duration: 1800
      });
      return;
    }
    try {
      if (this.backendToken.length > 0) {
        await TicketApiService.create(this.backendToken, event.id, this.selectedAmount);
        await this.load();
        this.getUIContext().getPromptAction().showToast({
          message: '预约成功，入场码已生成', duration: 2000
        });
        return;
      }
      const added = await AppDatabase.addTicket(this.userId, event, this.selectedAmount);
      if (!added) {
        this.getUIContext().getPromptAction().showToast({ message: '这个活动已经预约过了', duration: 1800 });
        this.tickets = await AppDatabase.getTickets(this.userId);
        return;
      }
      this.tickets = await AppDatabase.getTickets(this.userId);
      this.getUIContext().getPromptAction().showToast({
        message: '预约成功，入场码已生成', duration: 2000
      });
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({
        message: '预约失败，请稍后再试', duration: 1800
      });
    }
  }

  private moneyText(amount: number): string {
    return amount <= 0 ? '免费' : '¥' + amount.toString();
  }

  @Builder
  ticketCard(item: EventTicket) {
    Column({ space: 8 }) {
      Row() {
        Text(item.eventTitle)
          .fontSize(fs(17, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Blank()
        Text(item.status)
          .fontSize(fs(9, this.fontScale))
          .fontColor(Palette.green)
          .border({ width: 1, color: Palette.green })
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
      }
      .width('100%')
      Text(item.eventDate + ' · ' + item.address)
        .fontSize(fs(10, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
      Row() {
        Text('门票金额')
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
        Blank()
        Text(this.moneyText(item.amount))
          .fontSize(fs(16, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(item.amount > 0 ? Palette.cinnabar : Palette.green)
      }
      .width('100%')
      Column({ space: 4 }) {
        Text('入场码')
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
        Text(item.code)
          .fontSize(fs(25, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(Palette.cinnabar)
          .letterSpacing(2)
      }
      .width('100%')
      .padding({ top: 12, bottom: 10 })
      .border({ width: { top: 1 }, color: lineColor(this.darkMode) })
    }
    .width('90%')
    .padding(16)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(18)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 10 })
  }

  @Builder
  eventRow(item: HeritageEvent) {
    Row({ space: 10 }) {
      Image($rawfile(item.cover))
        .width(64).height(56)
        .objectFit(ImageFit.Cover)
      Column({ space: 4 }) {
        Text(item.title)
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Text(item.startDate + ' · ' + item.address)
          .fontSize(fs(9, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text(this.hasTicket(item.id) ? '已预约' : '预约')
        .fontSize(fs(11, this.fontScale))
        .fontColor(this.hasTicket(item.id) ? subColor(this.darkMode) : '#FFFDF8')
        .backgroundColor(this.hasTicket(item.id) ? (this.darkMode ? '#24302A' : '#EDE5D6') : Palette.cinnabar)
        .padding({ left: 14, right: 14, top: 7, bottom: 7 })
        .onClick(() => this.book(item))
    }
    .width('90%')
    .padding(10)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(14)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 8 })
  }

  build() {
    Column() {
      AppHeader({
        showSearch: true, showBack: true, searchText: '',
        onBack: () => this.onBack(),
        onSearch: (keyword: string) => this.onSearch(keyword),
        onAgent: () => this.onAgent()
      })
      Scroll() {
        Column({ space: 0 }) {
          Column({ space: 4 }) {
            Text('我的门票')
              .fontSize(fs(27, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text('预约活动后，入场码会出现在这里')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 14, bottom: 18 })

          if (!this.loading && this.tickets.length === 0) {
            Column({ space: 8 }) {
              Image($rawfile('images/icons/ticket_line.png')).width(48).height(48)
              Text('还没有门票')
                .fontSize(fs(17, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor(inkColor(this.darkMode))
              Text('可以在下面预约近期非遗活动。')
                .fontSize(fs(11, this.fontScale))
                .fontColor(subColor(this.darkMode))
            }
            .width('100%')
            .padding({ top: 20, bottom: 24 })
          } else {
            Column() {
              ForEach(this.tickets, (item: EventTicket) => {
                this.ticketCard(item)
              }, (item: EventTicket) => item.id.toString())
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
          }

          Column({ space: 8 }) {
            Text('门票金额')
              .fontSize(fs(12, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
            Row({ space: 8 }) {
              Text('免费')
                .fontSize(fs(12, this.fontScale))
                .fontColor(this.selectedAmount === 0 ? '#FFFDF8' : subColor(this.darkMode))
                .backgroundColor(this.selectedAmount === 0 ? Palette.green : (this.darkMode ? '#24302A' : '#EDE5D6'))
                .padding({ left: 20, right: 20, top: 8, bottom: 8 })
                .onClick(() => { this.selectedAmount = 0; })
              Text('¥30')
                .fontSize(fs(12, this.fontScale))
                .fontColor(this.selectedAmount === 30 ? '#FFFDF8' : subColor(this.darkMode))
                .backgroundColor(this.selectedAmount === 30 ? Palette.cinnabar : (this.darkMode ? '#24302A' : '#EDE5D6'))
                .padding({ left: 20, right: 20, top: 8, bottom: 8 })
                .onClick(() => { this.selectedAmount = 30; })
              Text('¥50')
                .fontSize(fs(12, this.fontScale))
                .fontColor(this.selectedAmount === 50 ? '#FFFDF8' : subColor(this.darkMode))
                .backgroundColor(this.selectedAmount === 50 ? Palette.cinnabar : (this.darkMode ? '#24302A' : '#EDE5D6'))
                .padding({ left: 20, right: 20, top: 8, bottom: 8 })
                .onClick(() => { this.selectedAmount = 50; })
            }
            .width('100%')
          }
          .width('90%')
          .padding({ top: 12 })

          Text('可预约活动')
            .fontSize(fs(17, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
            .width('90%')
            .margin({ top: 12, bottom: 10 })
          Column() {
            ForEach(this.events, (item: HeritageEvent) => {
              this.eventRow(item)
            }, (item: HeritageEvent) => item.id.toString())
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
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
