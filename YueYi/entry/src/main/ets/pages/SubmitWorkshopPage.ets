import { WorkshopApiService, WorkshopDetails } from '../service/WorkshopApiService';
import { SpeechService } from '../service/SpeechService';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct SubmitWorkshopPage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('backendToken') backendToken: string = '';
  @State name: string = '';
  @State submitType: string = '常设项目';
  @State eventStart: string = '';
  @State eventEnd: string = '';
  @State recurrence: string = '';
  @State category: string = '传统技艺';
  @State description: string = '';
  @State address: string = '';
  @State contact: string = '';
  @State images: string[] = [];
  @State error: string = '';
  @State loading: boolean = false;
  onBack: () => void = () => {};
  onNeedLogin: () => void = () => {};
  onSubmitted: () => void = () => {};
  onAgent: () => void = () => {};

  private categories: string[] = ['传统技艺', '传统美术', '建筑遗产', '民俗', '其他'];

  private addImage(): void {
    if (this.images.length >= 3) {
      return;
    }
    const pool: string[] = [
      'images/workshops/w1.png', 'images/workshops/w2.png',
      'images/workshops/w3.png', 'images/workshops/w4.png'
    ];
    this.images = [...this.images, pool[this.images.length % pool.length]];
  }

  private async submit(): Promise<void> {
    if (this.loading) {
      return;
    }
    if (!this.isLoggedIn) {
      this.onNeedLogin();
      return;
    }
    if (this.backendToken.length === 0) {
      this.error = '服务未连接，请检查网络后重新登录';
      return;
    }
    if (this.name.trim().length < 2) {
      this.error = '请填写非遗项目或地点名称';
      return;
    }
    if (this.address.trim().length < 4) {
      this.error = '请填写详细地址';
      return;
    }
    if (this.description.trim().length < 10) {
      this.error = '请简单介绍这项非遗或地点';
      return;
    }
    if (this.submitType === '限时活动' && this.eventStart.trim().length < 4) {
      this.error = '请填写活动开始时间，例如 2027-02-20';
      return;
    }
    this.error = '';
    this.loading = true;
    try {
      const details: WorkshopDetails = {
        category: this.category, submit_type: this.submitType,
        event_start: this.eventStart.trim(), event_end: this.eventEnd.trim(),
        recurrence: this.recurrence.trim()
      };
      await WorkshopApiService.report(this.backendToken, this.name.trim(), this.address.trim(),
        this.contact.trim(), this.description.trim(), this.images[0] ?? '', details);
      this.loading = false;
      this.onSubmitted();
    } catch (err) {
      this.loading = false;
      this.error = '提交失败，请稍后再试';
    }
  }

  @Builder
  fieldLabel(label: string) {
    Text(label)
      .fontSize(fs(12, this.fontScale))
      .fontWeight(FontWeight.Medium)
      .fontColor(inkColor(this.darkMode))
      .width('100%')
  }

  @Builder
  input(placeholder: string, value: string, onChange: (value: string) => void, height: number) {
    TextInput({ placeholder: placeholder, text: value })
      .width('100%')
      .height(height)
      .fontSize(fs(13, this.fontScale))
      .fontColor(inkColor(this.darkMode))
      .placeholderColor(subColor(this.darkMode))
      .backgroundColor(this.darkMode ? '#24302A' : '#F1E9DB')
      .borderRadius(12)
      .padding({ left: 12, right: 12 })
      .onChange((text: string) => onChange(text))
  }

  build() {
    Column() {
      AppHeader({
        showSearch: true, showBack: true, searchText: '补充非遗地点',
        onBack: () => this.onBack(),
        onSearch: (keyword: string) => {},
        onLogin: () => {},
        onAgent: () => this.onAgent()
      })
      Scroll() {
        Column({ space: 12 }) {
          Text('补充您知道的广东非遗')
            .fontSize(fs(20, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
            .maxLines(1)
            .width('100%')
          Text('工坊、传承人、建筑、民俗活动，皆可收录')
            .fontSize(fs(10, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .margin({ top: 2 })
            .width('100%')
          Text('提交后将在七天内审核，会有专人与您交接。')
            .fontSize(fs(11, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .width('100%')

          Row({ space: 10 }) {
            Text('🔊 朗读本页')
              .fontSize(fs(12, this.fontScale))
              .fontColor(Palette.cinnabar)
              .backgroundColor(this.darkMode ? '#2A3530' : '#F5E8E2')
              .padding({ left: 12, right: 12, top: 7, bottom: 7 })
              .borderRadius(16)
              .onClick(() => {
                SpeechService.speak('这是补充广东非遗的页面。请填写非遗项目或地点名称、类别、介绍、地址和联系方式。不会填写可以请家人或志愿者帮忙。');
              })
            Text('不会填？拨打 12345')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
          }
          .width('100%')

          Row({ space: 8 }) {
            Text('常设项目')
              .fontSize(fs(12, this.fontScale))
              .fontColor(this.submitType === '常设项目' ? '#FFFDF8' : subColor(this.darkMode))
              .backgroundColor(this.submitType === '常设项目' ? Palette.green : (this.darkMode ? '#24302A' : '#F1E9DB'))
              .padding({ left: 14, right: 14, top: 8, bottom: 8 })
              .borderRadius(16)
              .onClick(() => { this.submitType = '常设项目'; })
            Text('限时活动')
              .fontSize(fs(12, this.fontScale))
              .fontColor(this.submitType === '限时活动' ? '#FFFDF8' : subColor(this.darkMode))
              .backgroundColor(this.submitType === '限时活动' ? Palette.cinnabar : (this.darkMode ? '#24302A' : '#F1E9DB'))
              .padding({ left: 14, right: 14, top: 8, bottom: 8 })
              .borderRadius(16)
              .onClick(() => { this.submitType = '限时活动'; })
          }
          .width('100%')

          if (this.submitType === '限时活动') {
            Column({ space: 6 }) {
              this.fieldLabel('活动开始时间')
              this.input('例如：2027-02-20', this.eventStart, (value: string) => { this.eventStart = value; }, 48)
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')

            Column({ space: 6 }) {
              this.fieldLabel('活动结束时间（选填）')
              this.input('例如：2027-02-26', this.eventEnd, (value: string) => { this.eventEnd = value; }, 48)
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')

            Column({ space: 6 }) {
              this.fieldLabel('举办规律（选填）')
              this.input('例如：每年农历正月十五前后', this.recurrence,
                (value: string) => { this.recurrence = value; }, 48)
            }
            .alignItems(HorizontalAlign.Start)
            .width('100%')
          }

          Column({ space: 6 }) {
            this.fieldLabel('非遗项目 / 地点名称')
            this.input('例如：广彩瓷烧制技艺、陈家祠灰塑', this.name, (value: string) => { this.name = value; }, 48)
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          Column({ space: 6 }) {
            this.fieldLabel('类别')
            Row({ space: 7 }) {
              ForEach(this.categories, (item: string) => {
                Text(item)
                  .fontSize(fs(10, this.fontScale))
                  .fontColor(this.category === item ? '#FFFDF8' : subColor(this.darkMode))
                  .backgroundColor(this.category === item ? Palette.cinnabar : (this.darkMode ? '#24302A' : '#F1E9DB'))
                  .padding({ left: 9, right: 9, top: 6, bottom: 6 })
                  .borderRadius(12)
                  .onClick(() => { this.category = item; })
              }, (item: string) => item)
            }
            .width('100%')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          Column({ space: 6 }) {
            this.fieldLabel('介绍这项非遗 / 地点')
            TextArea({ placeholder: '这里有什么手艺、故事或建筑特色？', text: this.description })
              .width('100%')
              .height(100)
              .fontSize(fs(13, this.fontScale))
              .fontColor(inkColor(this.darkMode))
              .placeholderColor(subColor(this.darkMode))
              .backgroundColor(this.darkMode ? '#24302A' : '#F1E9DB')
              .borderRadius(12)
              .padding(12)
              .onChange((value: string) => { this.description = value; })
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          Column({ space: 6 }) {
            this.fieldLabel('地址 / 所在地区')
            this.input('请输入详细地址或所在地区', this.address, (value: string) => { this.address = value; }, 48)
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          Column({ space: 6 }) {
            this.fieldLabel('联系方式（选填）')
            this.input('手机号或微信号', this.contact, (value: string) => { this.contact = value; }, 48)
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          Column({ space: 6 }) {
            Row() {
              this.fieldLabel('图片')
              Blank()
              Text('添加图片 +')
                .fontSize(fs(10, this.fontScale))
                .fontColor(Palette.cinnabar)
                .onClick(() => this.addImage())
            }
            .width('100%')
            Row({ space: 8 }) {
              ForEach(this.images, (item: string) => {
                Image($rawfile(item))
                  .width(74).height(74)
                  .borderRadius(10)
                  .objectFit(ImageFit.Cover)
              }, (item: string, index: number) => item + index.toString())
              if (this.images.length < 3) {
                Text('+')
                  .fontSize(24)
                  .fontColor(subColor(this.darkMode))
                  .width(74).height(74)
                  .textAlign(TextAlign.Center)
                  .backgroundColor(this.darkMode ? '#24302A' : '#F1E9DB')
                  .borderRadius(10)
                  .onClick(() => this.addImage())
              }
            }
            .width('100%')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          if (this.error.length > 0) {
            Text(this.error)
              .fontSize(fs(11, this.fontScale))
              .fontColor(Palette.cinnabar)
              .width('100%')
          }

          Text(this.loading ? '正在提交…' : '提交审核')
            .fontSize(fs(15, this.fontScale))
            .fontColor('#FFFDF8')
            .fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Center)
            .width('100%').height(50)
            .backgroundColor(Palette.cinnabar)
            .borderRadius(25)
            .opacity(this.loading ? 0.7 : 1)
            .onClick(() => {
              if (!this.loading) {
                this.submit();
              }
            })
          Text('本次提交会保存到本地数据库，并由审核服务处理')
            .fontSize(fs(9, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ bottom: 24 })
        }
        .width('88%')
        .padding({ top: 12 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
