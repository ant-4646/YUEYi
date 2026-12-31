import { HeritageEvent } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct EventDetail {
  @Prop event: HeritageEvent = {
    id: 0, heritageId: 0, title: '', category: '', cover: '',
    startDate: '', endDate: '', timeType: '', recurrenceText: '',
    address: '', lat: 0, lng: 0, organizer: '', booking: '', description: ''
  };
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('notifyEnabled') notifyEnabled: boolean = true;
  @State remindOn: boolean = false;
  onBack: () => void = () => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onAgent: () => void = () => {};
  onOpenMap: (name: string, address: string, lat: number, lng: number) => void =
    (name: string, address: string, lat: number, lng: number) => {};

  private status(): string {
    const now = Date.now();
    const start = new Date(this.event.startDate + 'T00:00:00').getTime();
    const end = new Date(this.event.endDate + 'T23:59:59').getTime();
    if (now < start) {
      return '即将开始';
    }
    if (now <= end) {
      return '进行中';
    }
    return '已结束';
  }

  private statusColor(): string {
    const status = this.status();
    if (status === '进行中') {
      return Palette.green;
    }
    if (status === '已结束') {
      return subColor(this.darkMode);
    }
    return Palette.cinnabar;
  }

  private dateText(): string {
    const start = this.event.startDate.replace(/-/g, '.');
    const end = this.event.endDate.replace(/-/g, '.');
    return start === end ? start : start + ' - ' + end;
  }

  private toggleRemind(): void {
    if (!this.notifyEnabled) {
      this.getUIContext().getPromptAction().showToast({
        message: '请先到“我的”开启信息提醒',
        duration: 1800
      });
      return;
    }
    this.remindOn = !this.remindOn;
    this.getUIContext().getPromptAction().showToast({
      message: this.remindOn ? '已设置提醒，活动开始前会在消息里提示您' : '已取消提醒',
      duration: 1800
    });
  }

  @Builder
  infoRow(label: string, value: string) {
    Row({ space: 10 }) {
      Text(label)
        .fontSize(fs(10, this.fontScale))
        .fontColor(Palette.gold)
        .width(52)
      Text(value)
        .fontSize(fs(12, this.fontScale))
        .fontColor(inkColor(this.darkMode))
        .layoutWeight(1)
        .lineHeight(fs(19, this.fontScale))
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding({ top: 7, bottom: 7 })
    .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })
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
          Image($rawfile(this.event.cover))
            .width('100%').height(220)
            .objectFit(ImageFit.Cover)

          Column({ space: 5 }) {
            Row({ space: 8 }) {
              Text('活动时间')
                .fontSize(fs(10, this.fontScale))
                .fontColor(Palette.cinnabar)
                .width(52)
              Text(this.dateText() + ' · ' + this.event.timeType)
                .fontSize(fs(12, this.fontScale))
                .fontWeight(FontWeight.Medium)
                .fontColor(inkColor(this.darkMode))
                .layoutWeight(1)
            }
            .width('100%')
            Row({ space: 8 }) {
              Text('活动地点')
                .fontSize(fs(10, this.fontScale))
                .fontColor(Palette.cinnabar)
                .width(52)
              Text(this.event.address)
                .fontSize(fs(11, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 16, bottom: 12 })
          .backgroundColor(this.darkMode ? '#2A211D' : '#FBF0E8')
          .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })

          Column({ space: 10 }) {
            Row({ space: 6 }) {
              Text(this.event.category)
                .fontSize(fs(10, this.fontScale))
                .fontColor(Palette.cinnabar)
                .backgroundColor(this.darkMode ? '#2A3530' : '#F5E8E2')
                .padding({ left: 9, right: 9, top: 4, bottom: 4 })
                .borderRadius(10)
              Text(this.status())
                .fontSize(fs(10, this.fontScale))
                .fontColor(this.statusColor())
                .border({ width: 1, color: this.statusColor() })
                .padding({ left: 9, right: 9, top: 4, bottom: 4 })
                .borderRadius(10)
              Blank()
            }
            .width('100%')

            Text(this.event.title)
              .fontSize(fs(26, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')

            Text(this.event.recurrenceText)
              .fontSize(fs(12, this.fontScale))
              .fontColor(Palette.green)
              .width('100%')

            Column() {
              this.infoRow('时间', this.dateText() + ' · ' + this.event.timeType)
              this.infoRow('地址', this.event.address)
              this.infoRow('主办', this.event.organizer)
              this.infoRow('报名', this.event.booking)
            }
            .width('100%')
            .padding({ left: 14, right: 14, top: 4, bottom: 4 })
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(16)
            .border({ width: 1, color: lineColor(this.darkMode) })

            Text('活动介绍')
              .fontSize(fs(17, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
              .margin({ top: 8 })

            Text(this.event.description)
              .fontSize(fs(14, this.fontScale))
              .fontColor(inkColor(this.darkMode))
              .lineHeight(fs(25, this.fontScale))
              .width('100%')

            Row({ space: 10 }) {
              Text(this.remindOn ? '已设提醒' : '提醒我')
                .fontSize(fs(13, this.fontScale))
                .fontColor(this.remindOn ? '#FFFDF8' : Palette.cinnabar)
                .backgroundColor(this.remindOn ? Palette.green : (this.darkMode ? '#2A3530' : '#F5E8E2'))
                .padding({ left: 20, right: 20, top: 11, bottom: 11 })
                .borderRadius(22)
                .onClick(() => this.toggleRemind())
              Text('地图看看')
                .fontSize(fs(13, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor(Palette.cinnabar)
                .padding({ left: 20, right: 20, top: 11, bottom: 11 })
                .borderRadius(22)
                .onClick(() => this.onOpenMap(this.event.title, this.event.address,
                  this.event.lat, this.event.lng))
            }
            .width('100%')
            .margin({ top: 6, bottom: 30 })
          }
          .width('90%')
          .alignItems(HorizontalAlign.Start)
          .margin({ top: 16 })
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
