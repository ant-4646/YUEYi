import { AppDatabase } from '../data/AppDatabase';
import { Course, CourseLesson, LearningRecord } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct CourseDetail {
  @Prop course: Course = {
    id: 0, heritageId: 0, title: '', subtitle: '', cover: '', lecturer: '',
    level: '', lessonCount: 0, totalMinutes: 0, intro: ''
  };
  @Prop lessons: CourseLesson[] = [];
  @StorageLink('userId') userId: number = 0;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State currentLesson: CourseLesson = {
    id: 0, courseId: 0, title: '', video: '', startSec: 0, endSec: 0, duration: '', sort: 0
  };
  @State visited: number[] = [];
  @State prepared: boolean = false;
  @State totalSeconds: number = 0;
  private controller: VideoController = new VideoController();
  onBack: () => void = () => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onAgent: () => void = () => {};
  onOpenMicro: () => void = () => {};

  aboutToAppear(): void {
    this.loadRecord();
  }

  private async loadRecord(): Promise<void> {
    try {
      const records = await AppDatabase.getLearningRecords(this.userId);
      for (let i = 0; i < records.length; i++) {
        if (records[i].courseId === this.course.id) {
          const ids = records[i].completedLessons.length > 0
            ? records[i].completedLessons.split(',') : [];
          const parsed: number[] = [];
          for (let j = 0; j < ids.length; j++) {
            const n = Number(ids[j]);
            if (!isNaN(n) && n > 0) {
              parsed.push(n);
            }
          }
          this.visited = parsed;
          this.totalSeconds = records[i].totalSeconds;
          const lastId = records[i].lastLessonId;
          for (let j = 0; j < this.lessons.length; j++) {
            if (this.lessons[j].id === lastId) {
              this.currentLesson = this.lessons[j];
            }
          }
          break;
        }
      }
    } catch (err) {
      // A fresh archive starts empty.
    }
    if (this.currentLesson.id === 0 && this.lessons.length > 0) {
      this.currentLesson = this.lessons[0];
    }
  }

  private isVisited(id: number): boolean {
    return this.visited.indexOf(id) >= 0;
  }

  private async saveRecord(): Promise<void> {
    let seconds = 0;
    for (let i = 0; i < this.lessons.length; i++) {
      if (this.isVisited(this.lessons[i].id)) {
        seconds += Math.max(0, this.lessons[i].endSec - this.lessons[i].startSec);
      }
    }
    this.totalSeconds = seconds;
    const record: LearningRecord = {
      userId: this.userId, courseId: this.course.id,
      lastLessonId: this.currentLesson.id,
      completedLessons: this.visited.join(','),
      totalSeconds: seconds, updatedAt: Date.now()
    };
    try {
      await AppDatabase.saveLearning(record);
    } catch (err) {
      // Keep the local UI state even if the write fails.
    }
  }

  private async completeTask(): Promise<void> {
    if (this.currentLesson.id > 0 && this.visited.indexOf(this.currentLesson.id) < 0) {
      this.visited = [...this.visited, this.currentLesson.id];
    }
    await this.saveRecord();
    const done = this.visited.length;
    if (done >= 3) {
      this.getUIContext().getPromptAction().showToast({
        message: '3 个章节任务已完成，再动手玩一次「手势皮影」即可解锁入门证书',
        duration: 3000
      });
    } else {
      this.getUIContext().getPromptAction().showToast({
        message: '本章任务完成，进度 ' + done.toString() + ' / 3', duration: 2000
      });
    }
  }

  private selectLesson(item: CourseLesson): void {
    this.currentLesson = item;
    if (this.visited.indexOf(item.id) < 0) {
      this.visited = [...this.visited, item.id];
    }
    this.saveRecord();
    if (this.prepared) {
      this.controller.setCurrentTime(item.startSec);
      this.controller.start();
    }
  }

  private continueLearning(): void {
    if (this.currentLesson.id === 0 && this.lessons.length > 0) {
      this.currentLesson = this.lessons[0];
    }
    if (this.prepared) {
      this.controller.setCurrentTime(this.currentLesson.startSec);
      this.controller.start();
    }
  }

  private lessonState(item: CourseLesson): string {
    if (this.currentLesson.id === item.id) {
      return '正在学';
    }
    return this.isVisited(item.id) ? '看过' : '';
  }

  @Builder
  lessonRow(item: CourseLesson) {
    Row({ space: 10 }) {
      Text(item.sort.toString().padStart(2, '0'))
        .fontSize(fs(11, this.fontScale))
        .fontColor(this.isVisited(item.id) ? Palette.green : subColor(this.darkMode))
        .width(24)
      Column({ space: 3 }) {
        Text(item.title)
          .fontSize(fs(13, this.fontScale))
          .fontWeight(this.currentLesson.id === item.id ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(inkColor(this.darkMode))
        Text(item.duration + ' · ' + this.lessonState(item))
          .fontSize(fs(9, this.fontScale))
          .fontColor(this.isVisited(item.id) ? Palette.green : subColor(this.darkMode))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      if (this.currentLesson.id === item.id) {
        Text('播放')
          .fontSize(fs(9, this.fontScale))
          .fontColor('#FFFDF8')
          .backgroundColor(Palette.cinnabar)
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(8)
      }
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .border({ width: { bottom: 1 }, color: lineColor(this.darkMode) })
    .onClick(() => this.selectLesson(item))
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
          Stack({ alignContent: Alignment.BottomStart }) {
            Video({
              src: $rawfile(this.currentLesson.video.length > 0 ?
                this.currentLesson.video : 'video/heritage.mp4'),
              previewUri: $rawfile(this.course.cover),
              controller: this.controller
            })
              .width('100%').height(220)
              .objectFit(ImageFit.Cover)
              .controls(true)
              .autoPlay(false)
              .onPrepared(() => {
                this.prepared = true;
                if (this.currentLesson.id > 0) {
                  this.controller.setCurrentTime(this.currentLesson.startSec);
                }
              })
            Row({ space: 6 }) {
              Text('公益公开课')
                .fontSize(fs(9, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor('#99B5462F')
                .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                .borderRadius(8)
              Text(this.course.level)
                .fontSize(fs(9, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor('#66000000')
                .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                .borderRadius(8)
            }
            .padding(12)
          }
          .width('100%').height(220)
          .backgroundColor('#000000')

          Column({ space: 10 }) {
            Text(this.course.title)
              .fontSize(fs(25, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text(this.course.subtitle)
              .fontSize(fs(12, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
            Row({ space: 10 }) {
              Text('讲师：' + this.course.lecturer)
                .fontSize(fs(10, this.fontScale))
                .fontColor(Palette.green)
              Text('共 ' + this.course.lessonCount + ' 节')
                .fontSize(fs(10, this.fontScale))
                .fontColor(subColor(this.darkMode))
              Text('约 ' + this.course.totalMinutes + ' 分钟')
                .fontSize(fs(10, this.fontScale))
                .fontColor(subColor(this.darkMode))
            }
            .width('100%')

            Row({ space: 10 }) {
              Text('继续学习')
                .fontSize(fs(13, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor(Palette.cinnabar)
                .padding({ left: 18, right: 18, top: 10, bottom: 10 })
                .borderRadius(20)
                .onClick(() => this.continueLearning())
              Text(this.visited.length.toString() + ' / ' + this.course.lessonCount + ' 节看过')
                .fontSize(fs(10, this.fontScale))
                .fontColor(Palette.cinnabar)
            }
            .width('100%')

            Column({ space: 8 }) {
              Row() {
                Text('本章任务')
                  .fontSize(fs(13, this.fontScale))
                  .fontWeight(FontWeight.Bold)
                  .fontColor(inkColor(this.darkMode))
                Blank()
                Text(this.visited.length.toString() + ' / 3 解锁证书')
                  .fontSize(fs(9, this.fontScale))
                  .fontColor(this.visited.length >= 3 ? Palette.green : Palette.cinnabar)
              }
              .width('100%')
              Text('看完本节，跟着做一次：' + this.currentLesson.title)
                .fontSize(fs(10, this.fontScale))
                .fontColor(subColor(this.darkMode))
                .width('100%')
              Button(this.isVisited(this.currentLesson.id) ? '本章已完成' : '完成任务 +1')
                .height(34)
                .fontSize(fs(11, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor(this.isVisited(this.currentLesson.id) ? Palette.green : Palette.cinnabar)
                .borderRadius(17)
                .onClick(() => this.completeTask())
              // Certificate prerequisites: three chapter tasks plus one shadow-puppet play-through
              Row({ space: 8 }) {
                Column({ space: 3 }) {
                  Text('动手环节')
                    .fontSize(fs(12, this.fontScale))
                    .fontWeight(FontWeight.Bold)
                    .fontColor(inkColor(this.darkMode))
                  Text(this.visited.length >= 3 ?
                    '章节已齐，去玩「手势皮影」解锁入门证书' : '完成 3 个章节任务后再来动手')
                    .fontSize(fs(9, this.fontScale))
                    .fontColor(subColor(this.darkMode))
                    .maxLines(2)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                Button('去玩皮影')
                  .height(30)
                  .fontSize(fs(10, this.fontScale))
                  .fontColor(this.darkMode ? '#1E1712' : '#FFFDF8')
                  .backgroundColor(Palette.gold)
                  .borderRadius(15)
                  .enabled(this.visited.length >= 3)
                  .onClick(() => this.onOpenMicro())
              }
              .width('100%')
              .margin({ top: 10 })
              .padding({ top: 10 })
              .border({ width: { top: 1 }, color: '#E8D6C4' })
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#FFF4E8')
            .borderRadius(14)
            .border({ width: 1, color: '#E8D6C4' })

            Text('课程介绍')
              .fontSize(fs(17, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
              .margin({ top: 6 })
            Text(this.course.intro)
              .fontSize(fs(13, this.fontScale))
              .fontColor(inkColor(this.darkMode))
              .lineHeight(fs(23, this.fontScale))
              .width('100%')

            Text('课程目录')
              .fontSize(fs(17, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
              .margin({ top: 6 })
            Column() {
              ForEach(this.lessons, (item: CourseLesson) => {
                this.lessonRow(item)
              }, (item: CourseLesson) => item.id.toString())
            }
            .width('100%')
            .padding({ left: 14, right: 14 })
            .backgroundColor(cardBg(this.darkMode))
            .borderRadius(16)
            .border({ width: 1, color: lineColor(this.darkMode) })

            Text('完成 3 个章节任务即可解锁入门证书；学习档案只对自己可见。')
              .fontSize(fs(9, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 12, bottom: 30 })
          }
          .width('90%')
          .alignItems(HorizontalAlign.Start)
          .margin({ top: 14 })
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
