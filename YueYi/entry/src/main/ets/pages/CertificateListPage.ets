import { AppDatabase } from '../data/AppDatabase';
import { CertificateStatus, Course, LearningRecord } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

interface CertificateItem {
  title: string;
  course: string;
  date: string;
}

@Component
export struct CertificateListPage {
  @StorageLink('userId') userId: number = 0;
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('certificateReady') certificateReady: boolean = false;
  @StorageLink('certificateProgress') certificateProgress: number = 0;
  @State status: CertificateStatus = {
    progress: 0, learningDone: false, assignmentStatus: 'none', ready: false
  };
  @State records: LearningRecord[] = [];
  @State courses: Course[] = [];
  @State loading: boolean = true;
  onBack: () => void = () => {};
  onOpenDetail: (title: string, course: string, date: string) => void =
    (title: string, course: string, date: string) => {};
  onOpenProgress: () => void = () => {};
  onNeedLogin: () => void = () => {};
  onAgent: () => void = () => {};

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.courses = await AppDatabase.getCourses();
      if (this.isLoggedIn && this.userId > 0) {
        this.records = await AppDatabase.getLearningRecords(this.userId);
        this.status = await AppDatabase.getCertificateStatus(this.userId);
      }
    } catch (err) {
      this.records = [];
    }
    this.certificateReady = this.status.ready;
    this.certificateProgress = this.status.progress;
    this.loading = false;
  }

  private dateText(timestamp: number): string {
    const d = new Date(timestamp > 0 ? timestamp : Date.now());
    const month = (d.getMonth() + 1).toString().padStart(2, '0');
    const day = d.getDate().toString().padStart(2, '0');
    return d.getFullYear().toString() + '.' + month + '.' + day;
  }

  private items(): CertificateItem[] {
    const list: CertificateItem[] = [];
    for (let i = 0; i < this.records.length; i++) {
      const record = this.records[i];
      if (record.totalSeconds < 300 && record.completedLessons.split(',').length < 3) {
        continue;
      }
      let courseTitle = '';
      for (let j = 0; j < this.courses.length; j++) {
        if (this.courses[j].id === record.courseId) {
          courseTitle = this.courses[j].title;
          break;
        }
      }
      if (courseTitle.length > 0) {
        list.push({
          title: courseTitle + ' · 非遗工艺证书',
          course: courseTitle,
          date: this.dateText(record.updatedAt)
        });
      }
    }
    if (list.length === 0 && this.status.ready) {
      list.push({
        title: '非遗工艺证书',
        course: '广东非遗公益课程',
        date: this.dateText(Date.now())
      });
    }
    return list;
  }

  @Builder
  lockedCard() {
    Column({ space: 10 }) {
      Row({ space: 12 }) {
        Stack({ alignContent: Alignment.Center }) {
          Image($rawfile('images/icons/certificate.svg')).width(26).height(26).opacity(0.5)
        }
        .width(42).height(42)
        .backgroundColor('#D9D4CA')
        .borderRadius(10)
        Column({ space: 3 }) {
          Text('非遗学习纪念证书')
            .fontSize(fs(16, this.fontScale))
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F1F1F')
          Text('学习中 · 完成后解锁')
            .fontSize(fs(11, this.fontScale))
            .fontColor('#4A4A4A')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text(this.status.progress.toString() + '%')
          .fontSize(fs(15, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F1F1F')
      }
      .width('100%')
      Progress({ value: this.status.progress, total: 100, type: ProgressType.Linear })
        .width('100%')
        .height(8)
        .color(Palette.cinnabar)
        .backgroundColor('#D8D2C6')
      Text('完成学习、提交课程作业并审核通过后解锁')
        .fontSize(fs(10, this.fontScale))
        .fontColor('#4A4A4A')
        .width('100%')
    }
    .width('90%')
    .padding(14)
    .backgroundColor('#F1EEE7')
    .border({ width: 1, color: '#CFC8BA' })
    .borderRadius(12)
    .margin({ bottom: 10 })
    .onClick(() => this.onOpenProgress())
  }

  @Builder
  certificateCard(item: CertificateItem) {
    Row({ space: 12 }) {
      Stack({ alignContent: Alignment.Center }) {
        Image($rawfile('images/icons/certificate.svg')).width(28).height(28)
      }
      .width(46).height(46)
      .backgroundColor(this.darkMode ? '#2A3530' : '#F4E8D8')
      .borderRadius(10)
      Column({ space: 4 }) {
        Text(item.title)
          .fontSize(fs(15, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text('毕业日期：' + item.date)
          .fontSize(fs(10, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      Text('›')
        .fontSize(fs(20, this.fontScale))
        .fontColor(subColor(this.darkMode))
    }
    .width('90%')
    .padding(14)
    .backgroundColor(cardBg(this.darkMode))
    .border({ width: 1, color: lineColor(this.darkMode) })
    .borderRadius(12)
    .margin({ bottom: 10 })
    .onClick(() => this.onOpenDetail(item.title, item.course, item.date))
  }

  build() {
    Column() {
      AppHeader({
        showSearch: false, showBack: true, showAccount: false, pageTitle: '我的证书',
        onBack: () => this.onBack(),
        onAgent: () => this.onAgent()
      })

      Scroll() {
        Column({ space: 0 }) {
          Column({ space: 4 }) {
            Text('我的证书')
              .fontSize(fs(26, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text(this.status.ready ? '已解锁 ' + this.items().length.toString() + ' 张证书' :
              '证书列表 · 完成学习后解锁')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
          }
          .width('90%')
          .padding({ top: 18, bottom: 14 })

          if (!this.isLoggedIn) {
            Column({ space: 8 }) {
              Text('登录后查看证书列表')
                .fontSize(fs(15, this.fontScale))
                .fontColor('#1F1F1F')
              Text('去登录')
                .fontSize(fs(12, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor(Palette.cinnabar)
                .padding({ left: 18, right: 18, top: 8, bottom: 8 })
                .borderRadius(16)
                .onClick(() => this.onNeedLogin())
            }
            .padding({ top: 40 })
          } else if (!this.status.ready) {
            this.lockedCard()
          } else {
            ForEach(this.items(), (item: CertificateItem) => {
              this.certificateCard(item)
            }, (item: CertificateItem) => item.title + item.date)
          }
          Blank().height(90)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
