import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';
import { TapGuard } from '../common/TapGuard';
import { Course, Workshop } from '../model/Models';
import { CallRequestItem, WorkshopApiService } from '../service/WorkshopApiService';

/**
 * Workshop owner console.
 *
 * Demo stage: there is no workshop account system yet, so you switch between
 * workshops. In production each workshop signs in with its phone number and sees
 * only its own data.
 * Supports: the masked workshop profile, incoming call requests (including the
 * user's number), marking a request as called back, and related courses.
 */
@Component
export struct WorkshopOwnerPage {
  @Prop workshops: Workshop[] = [];
  @Prop courses: Course[] = [];
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State selectedId: number = 0;
  @State requests: CallRequestItem[] = [];
  @State loading: boolean = false;
  @State tip: string = '';
  onBack: () => void = () => {};
  onAgent: () => void = () => {};

  aboutToAppear(): void {
    if (this.selectedId === 0 && this.workshops.length > 0) {
      this.selectedId = this.workshops[0].id;
    }
    this.load();
  }

  private current(): Workshop | undefined {
    for (let i = 0; i < this.workshops.length; i++) {
      if (this.workshops[i].id === this.selectedId) {
        return this.workshops[i];
      }
    }
    return this.workshops.length > 0 ? this.workshops[0] : undefined;
  }

  private currentName(): string {
    const w = this.current();
    return w !== undefined ? w.name : '';
  }

  private currentContact(): string {
    const w = this.current();
    return w !== undefined ? w.contactName : '';
  }

  private currentPhoneMasked(): string {
    const w = this.current();
    return w !== undefined ? w.phoneMasked : '';
  }

  private currentAddress(): string {
    const w = this.current();
    return w !== undefined ? w.address : '';
  }

  private currentIntro(): string {
    const w = this.current();
    return w !== undefined ? w.intro : '';
  }

  private currentOnline(): string {
    const w = this.current();
    return w !== undefined ? w.online : '';
  }

  private relatedCourses(): Course[] {
    const w = this.current();
    if (w === undefined) {
      return [];
    }
    return this.courses.filter((c: Course) => c.heritageId === w.heritageId);
  }

  private pendingCount(): number {
    let n = 0;
    for (let i = 0; i < this.requests.length; i++) {
      if (this.requests[i].status !== 'done') {
        n++;
      }
    }
    return n;
  }

  private async load(): Promise<void> {
    if (this.selectedId === 0) {
      this.requests = [];
      return;
    }
    this.loading = true;
    this.requests = await WorkshopApiService.callRequests(this.selectedId);
    this.loading = false;
  }

  private async choose(item: Workshop): Promise<void> {
    if (this.selectedId === item.id) {
      return;
    }
    this.selectedId = item.id;
    this.tip = '';
    await this.load();
    TapGuard.speakOnly('已切换到' + item.name);
  }

  private async markDone(item: CallRequestItem): Promise<void> {
    const ok = await WorkshopApiService.markCallDone(this.selectedId, item.id);
    if (ok) {
      this.tip = '已标记回电，' + item.userPhone;
      TapGuard.speakOnly('已标记回电，' + item.userPhone);
      await this.load();
    } else {
      this.tip = '操作失败，请检查后端是否启动';
      TapGuard.speakOnly('操作失败，请检查后端是否启动');
    }
  }

  private statusText(status: string): string {
    return status === 'done' ? '已回电' : '待回电';
  }

  private timeText(iso: string): string {
    if (iso.length >= 16) {
      return iso.substring(0, 10) + ' ' + iso.substring(11, 16);
    }
    return iso;
  }

  @Builder
  workshopChip(item: Workshop) {
    Text(item.name)
      .fontSize(fs(11, this.fontScale))
      .fontWeight(this.selectedId === item.id ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(this.selectedId === item.id ? '#FFFDF8' : inkColor(this.darkMode))
      .backgroundColor(this.selectedId === item.id ? Palette.cinnabar : cardBg(this.darkMode))
      .border({ width: 1, color: this.selectedId === item.id ? Palette.cinnabar : lineColor(this.darkMode) })
      .padding({ left: 12, right: 12, top: 7, bottom: 7 })
      .borderRadius(16)
      .onClick(() => TapGuard.handle('切换到' + item.name, () => { this.choose(item); }))
  }

  build() {
    Column() {
      AppHeader({
        showSearch: false, showBack: true, showAccount: false, pageTitle: '工坊主工作台',
        onBack: () => this.onBack(),
        onAgent: () => this.onAgent()
      })

      Scroll() {
        Column({ space: 12 }) {
          Text('演示：暂未接入工坊账号体系，按工坊切换查看；正式版由工坊绑定手机号登录，只看到自己的数据。')
            .fontSize(fs(10, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .width('90%')
            .lineHeight(fs(16, this.fontScale))
            .padding(10)
            .backgroundColor(this.darkMode ? '#E3D29C' : Palette.paperDeep)
            .borderRadius(10)

          Scroll() {
            Row({ space: 8 }) {
              ForEach(this.workshops, (item: Workshop) => {
                this.workshopChip(item)
              }, (item: Workshop) => item.id.toString())
            }
            .padding({ left: 20, right: 20 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')

          // My workshop
          Column({ space: 6 }) {
            Row() {
              Text('我的工坊')
                .fontSize(fs(14, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor(inkColor(this.darkMode))
              Blank()
              Text('脱敏展示')
                .fontSize(fs(9, this.fontScale))
                .fontColor(subColor(this.darkMode))
            }
            .width('100%')
            Text(this.currentName())
              .fontSize(fs(18, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text('联系人：' + this.currentContact() + '　电话：' + this.currentPhoneMasked())
              .fontSize(fs(11, this.fontScale))
              .fontColor(Palette.green)
              .width('100%')
            Text(this.currentAddress())
              .fontSize(fs(10, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
            Text(this.currentIntro())
              .fontSize(fs(10, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
              .lineHeight(fs(16, this.fontScale))
            if (this.currentOnline().length > 0) {
              Text('线上：' + this.currentOnline())
                .fontSize(fs(10, this.fontScale))
                .fontColor(Palette.green)
                .width('100%')
                .lineHeight(fs(16, this.fontScale))
            }
          }
          .width('90%')
          .padding(14)
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(16)
          .border({ width: 1, color: lineColor(this.darkMode) })

          // Call-back requests
          Column({ space: 8 }) {
            Row() {
              Text('用户回电请求')
                .fontSize(fs(14, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor(inkColor(this.darkMode))
              Blank()
              Text(this.pendingCount().toString() + ' 条待回电 / 共 ' + this.requests.length.toString() + ' 条')
                .fontSize(fs(9, this.fontScale))
                .fontColor(this.pendingCount() > 0 ? Palette.cinnabar : subColor(this.darkMode))
            }
            .width('100%')

            if (this.loading) {
              Text('正在加载…')
                .fontSize(fs(11, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .width('100%')
                .padding(10)
            } else if (this.requests.length === 0) {
              Text('暂无回电请求。用户在 App 里点「联系工坊 → 请求拨打」后会出现在这里。')
                .fontSize(fs(10, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .width('100%')
                .lineHeight(fs(16, this.fontScale))
                .padding(10)
            } else {
              ForEach(this.requests, (item: CallRequestItem) => {
                Column({ space: 6 }) {
                  Row() {
                    Text('回电号码：' + item.userPhone)
                      .fontSize(fs(13, this.fontScale))
                      .fontWeight(FontWeight.Medium)
                      .fontColor(inkColor(this.darkMode))
                      .layoutWeight(1)
                    Text(this.statusText(item.status))
                      .fontSize(fs(10, this.fontScale))
                      .fontColor(item.status === 'done' ? Palette.green : Palette.cinnabar)
                      .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                      .backgroundColor(item.status === 'done' ? (this.darkMode ? '#E3D29C' : Palette.greenSoft)
                        : (this.darkMode ? '#EADCB4' : Palette.cinnabarSoft))
                      .borderRadius(8)
                  }
                  .width('100%')
                  .onClick(() => TapGuard.speakOnly(item.userPhone + '，' + this.statusText(item.status) + '，' + this.timeText(item.createdAt)))

                  Text('提交时间：' + this.timeText(item.createdAt))
                    .fontSize(fs(9, this.fontScale))
                    .fontColor(subColor(this.darkMode))
                    .width('100%')

                  if (item.note.length > 0) {
                    Text('备注：' + item.note)
                      .fontSize(fs(10, this.fontScale))
                      .fontColor(subColor(this.darkMode))
                      .width('100%')
                  }

                  if (item.status !== 'done') {
                    Button('标记已回电')
                      .fontSize(fs(11, this.fontScale))
                      .height(34)
                      .width('100%')
                      .fontColor('#FFFDF8')
                      .backgroundColor(Palette.cinnabar)
                      .onClick(() => TapGuard.handle('标记已回电，' + item.userPhone, () => { this.markDone(item); }))
                  }
                }
                .width('100%')
                .padding(10)
                .backgroundColor(this.darkMode ? '#E3D29C' : Palette.paperDeep)
                .borderRadius(12)
              }, (item: CallRequestItem) => item.id.toString())
            }

            if (this.tip.length > 0) {
              Text(this.tip)
                .fontSize(fs(10, this.fontScale))
                .fontColor(Palette.green)
                .width('100%')
                .onClick(() => TapGuard.speakOnly(this.tip))
            }
          }
          .width('90%')
          .padding(14)
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(16)
          .border({ width: 1, color: lineColor(this.darkMode) })

          // Related courses
          Column({ space: 6 }) {
            Text('我的关联课程')
              .fontSize(fs(14, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            if (this.relatedCourses().length === 0) {
              Text('暂无关联课程')
                .fontSize(fs(10, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .width('100%')
            } else {
              ForEach(this.relatedCourses(), (course: Course) => {
                Row() {
                  Text(course.title)
                    .fontSize(fs(12, this.fontScale))
                    .fontColor(inkColor(this.darkMode))
                    .layoutWeight(1)
                  Text(course.lessonCount.toString() + ' 节 · 约 ' + course.totalMinutes.toString() + ' 分钟')
                    .fontSize(fs(9, this.fontScale))
                    .fontColor(subColor(this.darkMode))
                }
                .width('100%')
                .padding({ top: 4, bottom: 4 })
              }, (course: Course) => course.id.toString())
            }
          }
          .width('90%')
          .padding(14)
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(16)
          .border({ width: 1, color: lineColor(this.darkMode) })

          Text('说明：App 不展示您的手机号，用户只能通过「请求拨打」留下回电号码；您在这里看到号码并回电。')
            .fontSize(fs(9, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .width('90%')
            .lineHeight(fs(15, this.fontScale))
            .padding({ bottom: 30 })

          Blank().height(60)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 8 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
