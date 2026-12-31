import { AppDatabase } from '../data/AppDatabase';
import { CertificateStatus, Course, LearningRecord } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct CertificatePage {
  @StorageLink('userId') userId: number = 0;
  @StorageLink('nickname') nickname: string = '粤遗学习者';
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('certificateReady') certificateReady: boolean = false;
  @StorageLink('certificateProgress') certificateProgress: number = 0;
  @State records: LearningRecord[] = [];
  @State courses: Course[] = [];
  @State loading: boolean = true;
  @State assignmentText: string = '';
  @State certStatus: CertificateStatus = {
    progress: 0, learningDone: false, assignmentStatus: 'none', ready: false
  };
  @Prop certificateTitle: string = '非遗学习纪念证书';
  @Prop graduateDate: string = '';
  onBack: () => void = () => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onAgent: () => void = () => {};
  onNeedLogin: () => void = () => {};
  onOpenArchive: () => void = () => {};

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      this.courses = await AppDatabase.getCourses();
      if (this.isLoggedIn && this.userId > 0) {
        this.records = await AppDatabase.getLearningRecords(this.userId);
        this.certStatus = await AppDatabase.getCertificateStatus(this.userId);
      }
    } catch (err) {
      this.records = [];
    }
    this.syncCertificateState();
    this.loading = false;
  }

  private syncCertificateState(): void {
    this.certificateReady = this.certStatus.ready;
    this.certificateProgress = this.certStatus.progress;
  }

  private async refreshStatus(): Promise<void> {
    if (this.userId <= 0) {
      return;
    }
    this.certStatus = await AppDatabase.getCertificateStatus(this.userId);
    this.records = await AppDatabase.getLearningRecords(this.userId);
    this.syncCertificateState();
  }

  private async markLearning(): Promise<void> {
    await AppDatabase.markCertificateLearning(this.userId);
    await this.refreshStatus();
    this.getUIContext().getPromptAction().showToast({
      message: '学习完成，请提交课程作业', duration: 1800
    });
  }

  private async submitAssignment(): Promise<void> {
    if (this.assignmentText.trim().length === 0) {
      this.getUIContext().getPromptAction().showToast({
        message: '请先填写作业内容', duration: 1600
      });
      return;
    }
    await AppDatabase.submitCertificateAssignment(this.userId, this.assignmentText.trim());
    this.assignmentText = '';
    await this.refreshStatus();
    this.getUIContext().getPromptAction().showToast({
      message: '作业已提交，等待审核', duration: 1800
    });
  }

  private async approveAssignment(): Promise<void> {
    await AppDatabase.approveCertificateAssignment(this.userId);
    await this.refreshStatus();
    if (this.certStatus.ready) {
      this.getUIContext().getPromptAction().showToast({
        message: '审核通过，证书已解锁', duration: 2200
      });
    }
  }

  private learnerName(): string {
    return this.isLoggedIn ? this.nickname : '粤遗学习者';
  }

  private courseNames(): string {
    const names: string[] = [];
    for (let i = 0; i < this.records.length; i++) {
      for (let j = 0; j < this.courses.length; j++) {
        if (this.courses[j].id === this.records[i].courseId) {
          names.push(this.courses[j].title);
        }
      }
    }
    return names.length > 0 ? names.slice(0, 3).join('、') : '广东非遗公益课程';
  }

  private totalMinutes(): number {
    let seconds = 0;
    for (let i = 0; i < this.records.length; i++) {
      seconds += this.records[i].totalSeconds;
    }
    return Math.max(1, Math.round(seconds / 60));
  }

  private issueDate(): string {
    const now = new Date();
    return now.getFullYear().toString() + '年' + (now.getMonth() + 1).toString() + '月' +
      now.getDate().toString() + '日';
  }

  private serial(): string {
    const now = new Date();
    const month = (now.getMonth() + 1).toString().padStart(2, '0');
    const day = now.getDate().toString().padStart(2, '0');
    return 'YY-' + now.getFullYear().toString() + month + day + '-' +
      (this.userId > 0 ? this.userId.toString() : '0000');
  }

  @Builder
  lockedCertificate() {
    Column({ space: 12 }) {
      Image($rawfile('images/icons/certificate.svg'))
        .width(64).height(64)
        .opacity(0.45)
      Text('证书待解锁')
        .fontSize(fs(22, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F1F1F')
      Text('完成课程学习并通过作业审核后，证书会恢复彩色并可查看。')
        .fontSize(fs(12, this.fontScale))
        .fontColor('#3D3D3D')
        .width('86%')
        .textAlign(TextAlign.Center)
        .lineHeight(fs(20, this.fontScale))

      Row() {
        Text('解锁进度')
          .fontSize(fs(12, this.fontScale))
          .fontColor('#333333')
        Blank()
        Text(this.certStatus.progress.toString() + '%')
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F1F1F')
      }
      .width('86%')
      Progress({ value: this.certStatus.progress, total: 100, type: ProgressType.Linear })
        .width('86%')
        .height(10)
        .color(Palette.cinnabar)
        .backgroundColor('#D8D2C6')

      Column({ space: 8 }) {
        Row({ space: 8 }) {
          Text(this.certStatus.learningDone ? '✓' : '1')
            .fontSize(fs(12, this.fontScale))
            .fontColor('#FFFDF8')
            .width(22).height(22)
            .textAlign(TextAlign.Center)
            .backgroundColor(this.certStatus.learningDone ? Palette.green : '#8A8A8A')
            .borderRadius(11)
          Text(this.certStatus.learningDone ? '课程学习已完成' : '完成至少一门课程的学习')
            .fontSize(fs(12, this.fontScale))
            .fontColor('#1F1F1F')
        }
        .width('100%')
        Row({ space: 8 }) {
          Text(this.certStatus.assignmentStatus === 'approved' ? '✓' :
            (this.certStatus.assignmentStatus === 'pending' ? '…' : '2'))
            .fontSize(fs(12, this.fontScale))
            .fontColor('#FFFDF8')
            .width(22).height(22)
            .textAlign(TextAlign.Center)
            .backgroundColor(this.certStatus.assignmentStatus === 'approved' ? Palette.green :
              (this.certStatus.assignmentStatus === 'pending' ? '#B58A3A' : '#8A8A8A'))
            .borderRadius(11)
          Text(this.certStatus.assignmentStatus === 'approved' ? '作业审核已通过' :
            (this.certStatus.assignmentStatus === 'pending' ? '作业审核中' : '提交课程作业'))
            .fontSize(fs(12, this.fontScale))
            .fontColor('#1F1F1F')
        }
        .width('100%')
      }
      .width('86%')
      .padding(12)
      .backgroundColor('#F8F3E9')
      .borderRadius(10)
      .border({ width: 1, color: '#D8CCBB' })

      if (!this.certStatus.learningDone) {
        Text('完成学习')
          .fontSize(fs(13, this.fontScale))
          .fontColor('#FFFDF8')
          .backgroundColor(Palette.cinnabar)
          .padding({ left: 22, right: 22, top: 10, bottom: 10 })
          .borderRadius(20)
          .onClick(() => this.markLearning())
      }

      if (this.certStatus.learningDone && this.certStatus.assignmentStatus === 'none') {
        TextArea({ placeholder: '写下你的课程作业，例如：广彩勾线、填色、描金的步骤和体会', text: this.assignmentText })
          .width('86%')
          .height(90)
          .fontSize(fs(12, this.fontScale))
          .backgroundColor('#FFFFFF')
          .border({ width: 1, color: '#CFC8BA' })
          .borderRadius(10)
          .onChange((value: string) => { this.assignmentText = value; })
        Text('提交课程作业')
          .fontSize(fs(13, this.fontScale))
          .fontColor('#FFFDF8')
          .backgroundColor(Palette.cinnabar)
          .padding({ left: 22, right: 22, top: 10, bottom: 10 })
          .borderRadius(20)
          .onClick(() => this.submitAssignment())
      }

      if (this.certStatus.assignmentStatus === 'pending') {
        Text('作业已提交，等待审核')
          .fontSize(fs(12, this.fontScale))
          .fontColor('#8A5A1E')
        Text('模拟审核通过')
          .fontSize(fs(12, this.fontScale))
          .fontColor('#FFFDF8')
          .backgroundColor(Palette.green)
          .padding({ left: 20, right: 20, top: 9, bottom: 9 })
          .borderRadius(18)
          .onClick(() => this.approveAssignment())
      }

      Text('去学习档案')
        .fontSize(fs(11, this.fontScale))
        .fontColor('#4A4A4A')
        .border({ width: 1, color: '#8A8A8A' })
        .padding({ left: 20, right: 20, top: 8, bottom: 8 })
        .borderRadius(16)
        .onClick(() => this.onOpenArchive())
    }
    .width('100%')
    .padding({ top: 30, bottom: 26 })
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(this.darkMode ? '#2A241D' : '#F4F1EA')
    .borderRadius(12)
    .border({ width: 1, color: '#CFC8BA' })
    .margin({ top: 14 })
  }

  @Builder
  seal() {
    Stack({ alignContent: Alignment.Center }) {
      Text('粤遗')
        .fontSize(fs(18, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor('#B5462F')
        .letterSpacing(2)
    }
    .width(86).height(86)
    .borderRadius(43)
    .border({ width: 3, color: '#B5462F' })
    .rotate({ angle: -12 })
    .opacity(0.85)
  }

  build() {
    Column() {
      AppHeader({
        showSearch: false, showBack: true, showAccount: false, pageTitle: '我的证书',
        onBack: () => this.onBack(),
        onSearch: (keyword: string) => this.onSearch(keyword),
        onAgent: () => this.onAgent()
      })

      Scroll() {
        Column({ space: 0 }) {
          if (!this.isLoggedIn) {
            Column({ space: 8 }) {
              Image($rawfile('images/icons/certificate.svg')).width(64).height(64)
              Text('登录后查看学习证书')
                .fontSize(fs(16, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor(inkColor(this.darkMode))
              Text('证书根据你的非遗学习记录生成，不设考试和等级。')
                .fontSize(fs(11, this.fontScale))
                .fontColor(subColor(this.darkMode))
              Text('去登录')
                .fontSize(fs(13, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor(Palette.cinnabar)
                .padding({ left: 22, right: 22, top: 10, bottom: 10 })
                .borderRadius(20)
                .margin({ top: 8 })
                .onClick(() => this.onNeedLogin())
            }
            .width('100%')
            .padding({ top: 70 })
            .alignItems(HorizontalAlign.Center)
          } else {
            if (this.certStatus.ready) {
            Column({ space: 0 }) {
              Text('粤 遗')
                .fontSize(fs(15, this.fontScale))
                .fontColor('#B5462F')
                .letterSpacing(4)
                .width('100%')
                .textAlign(TextAlign.Center)
                .margin({ top: 26 })
              Text(this.certificateTitle)
                .fontSize(fs(27, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor('#3B2A1E')
                .width('100%')
                .textAlign(TextAlign.Center)
                .margin({ top: 8, bottom: 4 })
              Text('CERTIFICATE OF PARTICIPATION')
                .fontSize(fs(8, this.fontScale))
                .fontColor('#9A7B5A')
                .letterSpacing(1)
                .width('100%')
                .textAlign(TextAlign.Center)
                .margin({ bottom: 20 })

              Divider().width('70%').strokeWidth(1).color('#D8C4A8').margin({ bottom: 18 })

              Text('兹证明')
                .fontSize(fs(12, this.fontScale))
                .fontColor('#7A5A40')
                .width('86%')
                .textAlign(TextAlign.Start)
              Text(this.learnerName())
                .fontSize(fs(24, this.fontScale))
                .fontWeight(FontWeight.Bold)
                .fontColor('#3B2A1E')
                .width('86%')
                .textAlign(TextAlign.Center)
                .margin({ top: 6, bottom: 6 })
                .border({ width: { bottom: 1 }, color: '#C9AE8D' })
                .padding({ bottom: 4 })

              Text('参与“粤遗”广东非遗数字地图公益学习，学习课程：')
                .fontSize(fs(11, this.fontScale))
                .fontColor('#6B503A')
                .width('86%')
                .lineHeight(fs(20, this.fontScale))
                .margin({ top: 14 })
              Text(this.courseNames())
                .fontSize(fs(14, this.fontScale))
                .fontWeight(FontWeight.Medium)
                .fontColor('#3B2A1E')
                .width('86%')
                .lineHeight(fs(23, this.fontScale))
                .margin({ top: 4, bottom: 8 })
              Text('累计学习 ' + this.totalMinutes().toString() + ' 分钟，特发此证，以作纪念。')
                .fontSize(fs(11, this.fontScale))
                .fontColor('#6B503A')
                .width('86%')
                .lineHeight(fs(20, this.fontScale))

              Row() {
                Column({ space: 4 }) {
                  Text('发证单位')
                    .fontSize(fs(9, this.fontScale))
                    .fontColor('#9A7B5A')
                  Text('粤遗 · 广东非遗数字地图')
                    .fontSize(fs(11, this.fontScale))
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#3B2A1E')
                }
                .alignItems(HorizontalAlign.Start)
                Blank()
                this.seal()
              }
              .width('86%')
              .margin({ top: 22, bottom: 6 })

              Row() {
                Text('证书编号：' + this.serial())
                  .fontSize(fs(9, this.fontScale))
                  .fontColor('#9A7B5A')
                Blank()
                Text('毕业日期：' + (this.graduateDate.length > 0 ? this.graduateDate : this.issueDate()))
                  .fontSize(fs(9, this.fontScale))
                  .fontColor('#9A7B5A')
              }
              .width('86%')
              .padding({ top: 8 })
              .border({ width: { top: 1 }, color: '#D8C4A8' })
            }
            .width('100%')
            .padding({ bottom: 24 })
            .backgroundColor(this.darkMode ? '#2A241D' : '#FFFBF0')
            .borderRadius(4)
            .border({ width: 8, color: this.darkMode ? '#3A3025' : '#F3E7D1' })
            .margin({ top: 14 })
            .shadow({ radius: 14, color: '#22000000', offsetY: 6 })

            Row({ space: 10 }) {
              Text('保存图片')
                .fontSize(fs(12, this.fontScale))
                .fontColor(Palette.cinnabar)
                .border({ width: 1, color: Palette.cinnabar })
                .padding({ left: 24, right: 24, top: 10, bottom: 10 })
                .borderRadius(20)
                .onClick(() => {
                  this.getUIContext().getPromptAction().showToast({
                    message: '演示版暂不支持保存图片', duration: 1800
                  });
                })
              Text('分享证书')
                .fontSize(fs(12, this.fontScale))
                .fontColor('#FFFDF8')
                .backgroundColor(Palette.cinnabar)
                .padding({ left: 24, right: 24, top: 10, bottom: 10 })
                .borderRadius(20)
                .onClick(() => {
                  this.getUIContext().getPromptAction().showToast({
                    message: '演示版暂不支持分享', duration: 1800
                  });
                })
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .margin({ top: 22, bottom: 30 })
            } else {
              this.lockedCertificate()
            }
          }

          Blank().height(40)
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
