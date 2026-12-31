import { AppDatabase } from '../data/AppDatabase';
import { Course, LearningRecord } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct LearningArchive {
  @StorageLink('userId') userId: number = 0;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State courses: Course[] = [];
  @State records: LearningRecord[] = [];
  @State loading: boolean = true;
  onBack: () => void = () => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onAgent: () => void = () => {};
  onOpenCourse: (course: Course) => void = (course: Course) => {};

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.courses = await AppDatabase.getCourses();
      this.records = await AppDatabase.getLearningRecords(this.userId);
    } catch (err) {
      this.records = [];
    }
    this.loading = false;
  }

  private courseOf(id: number): Course {
    for (let i = 0; i < this.courses.length; i++) {
      if (this.courses[i].id === id) {
        return this.courses[i];
      }
    }
    return {
      id: 0, heritageId: 0, title: '', subtitle: '', cover: '', lecturer: '',
      level: '', lessonCount: 0, totalMinutes: 0, intro: ''
    };
  }

  private completedCount(record: LearningRecord): number {
    return record.completedLessons.length === 0 ? 0 : record.completedLessons.split(',').length;
  }

  private totalMinutes(): number {
    let seconds = 0;
    for (let i = 0; i < this.records.length; i++) {
      seconds += this.records[i].totalSeconds;
    }
    return Math.round(seconds / 60);
  }

  private dateText(timestamp: number): string {
    const date = new Date(timestamp);
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return date.getFullYear() + '.' + month + '.' + day;
  }

  @Builder
  recordCard(record: LearningRecord) {
    Column({ space: 8 }) {
      Row({ space: 10 }) {
        Image($rawfile(this.courseOf(record.courseId).cover))
          .width(72).height(64)
          .borderRadius(10)
          .objectFit(ImageFit.Cover)
        Column({ space: 4 }) {
          Text(this.courseOf(record.courseId).title)
            .fontSize(fs(15, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.courseOf(record.courseId).lecturer + ' · ' +
            this.completedCount(record).toString() + ' / ' +
            this.courseOf(record.courseId).lessonCount.toString() + ' 节看过')
            .fontSize(fs(10, this.fontScale))
            .fontColor(Palette.green)
          Text('最近学习：' + this.dateText(record.updatedAt))
            .fontSize(fs(9, this.fontScale))
            .fontColor(subColor(this.darkMode))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text('继续 ›')
          .fontSize(fs(10, this.fontScale))
          .fontColor(Palette.cinnabar)
      }
      .width('100%')
      .onClick(() => this.onOpenCourse(this.courseOf(record.courseId)))

      Text('只记录看过哪些章节，不做考试、不发证书、不公开排名。')
        .fontSize(fs(9, this.fontScale))
        .fontColor(subColor(this.darkMode))
        .width('100%')
    }
    .width('90%')
    .padding(14)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(18)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .margin({ bottom: 10 })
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
          Column({ space: 6 }) {
            Text('学习档案')
              .fontSize(fs(27, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text('只给自己看的学习记录，不排名、不考证')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
            Row({ space: 18 }) {
              Column({ space: 2 }) {
                Text(this.records.length.toString())
                  .fontSize(fs(24, this.fontScale))
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Palette.cinnabar)
                Text('门课程')
                  .fontSize(fs(9, this.fontScale))
                  .fontColor(subColor(this.darkMode))
              }
              .alignItems(HorizontalAlign.Start)
              Column({ space: 2 }) {
                Text(this.totalMinutes().toString())
                  .fontSize(fs(24, this.fontScale))
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Palette.green)
                Text('分钟')
                  .fontSize(fs(9, this.fontScale))
                  .fontColor(subColor(this.darkMode))
              }
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .margin({ top: 8 })
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 14, bottom: 18 })

          if (this.loading) {
            Text('正在翻阅档案…')
              .fontSize(fs(12, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .margin({ top: 40 })
          } else if (this.records.length === 0) {
            Column({ space: 8 }) {
              Image($rawfile('images/icons/book_line.png')).width(48).height(48)
              Text('还没有学习记录')
                .fontSize(fs(17, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor(inkColor(this.darkMode))
              Text('去首页的“非遗公益课程”看一节，档案就会留在这里。')
                .fontSize(fs(11, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .textAlign(TextAlign.Center)
            }
            .width('100%')
            .padding({ top: 60, left: 30, right: 30 })
          } else {
            Column() {
              ForEach(this.records, (item: LearningRecord) => {
                this.recordCard(item)
              }, (item: LearningRecord) => item.courseId.toString())
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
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
