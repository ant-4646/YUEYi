import { AppHeader } from '../components/AppHeader';
import { WorkshopApiService } from '../service/WorkshopApiService';
import { Palette, cardBg, fs, inkColor, lineColor, pageBg, subColor } from '../common/Theme';

@Component
export struct WorkshopReportPage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('backendToken') backendToken: string = '';
  @State name: string = '';
  @State address: string = '';
  @State contact: string = '';
  @State intro: string = '';
  @State error: string = '';
  @State loading: boolean = false;
  onBack: () => void = () => {};
  onDone: () => void = () => {};
  onNeedLogin: () => void = () => {};

  private async submit(): Promise<void> {
    if (this.name.trim().length < 2) {
      this.error = '请填写工坊名称';
      return;
    }
    if (this.address.trim().length < 4) {
      this.error = '请填写详细地址';
      return;
    }
    if (this.intro.trim().length < 10) {
      this.error = '请简单介绍工坊在做什么';
      return;
    }
    if (this.backendToken.length === 0) {
      this.onNeedLogin();
      return;
    }
    this.loading = true;
    this.error = '';
    try {
      await WorkshopApiService.report(
        this.backendToken, this.name.trim(), this.address.trim(),
        this.contact.trim(), this.intro.trim()
      );
      this.getUIContext().getPromptAction().showToast({
        message: '已上报，服务审核通过后会出现在地图', duration: 2600
      });
      this.onDone();
    } catch (err) {
      this.error = '上报失败，请检查网络后重试';
    }
    this.loading = false;
  }

  @Builder
  field(label: string, placeholder: string, value: string, onChange: (v: string) => void, multiline: boolean) {
    Column({ space: 6 }) {
      Text(label)
        .fontSize(fs(12, this.fontScale))
        .fontColor(inkColor(this.darkMode))
        .fontWeight(FontWeight.Bold)
        .width('100%')
      if (multiline) {
        TextArea({ text: value, placeholder: placeholder })
          .height(96).width('100%')
          .fontSize(fs(12, this.fontScale))
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(12)
          .onChange((v: string) => onChange(v))
      } else {
        TextInput({ text: value, placeholder: placeholder })
          .height(44).width('100%')
          .fontSize(fs(12, this.fontScale))
          .backgroundColor(cardBg(this.darkMode))
          .borderRadius(12)
          .onChange((v: string) => onChange(v))
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Column() {
      AppHeader({
        showSearch: false, showBack: true, searchText: '', onBack: () => this.onBack(),
        onSearch: (keyword: string) => {}, onAgent: () => {}
      })
      Scroll() {
        Column({ space: 14 }) {
          Column({ space: 4 }) {
            Text('上报工坊')
              .fontSize(fs(26, this.fontScale))
              .fontWeight(FontWeight.Bold)
              .fontColor(inkColor(this.darkMode))
              .width('100%')
            Text('线下知道、地图上没有的非遗工坊，可以在这里补充。审核通过后上图。')
              .fontSize(fs(11, this.fontScale))
              .fontColor(subColor(this.darkMode))
              .width('100%')
          }
          .width('100%')

          this.field('工坊名称', '例如：西关打铜老铺', this.name, (v: string) => { this.name = v; }, false)
          this.field('地址', '例如：广州市荔湾区恩宁路 12 号', this.address, (v: string) => { this.address = v; }, false)
          this.field('联系方式', '电话 / 微信，方便服务核实', this.contact, (v: string) => { this.contact = v; }, false)
          this.field('工坊介绍', '做什么手艺、能不能体验、大概价格', this.intro, (v: string) => { this.intro = v; }, true)

          if (this.error.length > 0) {
            Text(this.error)
              .fontSize(fs(11, this.fontScale))
              .fontColor(Palette.cinnabar)
              .width('100%')
          }

          Button(this.loading ? '提交中...' : '提交上报')
            .width('100%').height(46)
            .backgroundColor(Palette.cinnabar)
            .fontColor('#FFFDF8')
            .fontSize(fs(14, this.fontScale))
            .borderRadius(23)
            .enabled(!this.loading)
            .onClick(() => this.submit())

          Text('通过后，工坊会出现在“地图 → 附近景点”，并进入工坊列表。')
            .fontSize(fs(9, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .width('100%')
            .textAlign(TextAlign.Center)
          Blank().height(40)
        }
        .width('90%')
        .padding({ top: 8, bottom: 24 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
