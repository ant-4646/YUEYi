import { Palette, fs } from '../common/Theme';

@Component
export struct XiaoYue {
  @Prop diameter: number = 64;
  @Prop compact: boolean = false;
  @Prop showLabel: boolean = true;
  @StorageLink('aiEnabled') aiEnabled: boolean = true;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State bob: boolean = false;
  private timer: number = -1;
  onTap: () => void = () => {};

  aboutToAppear(): void {
    if (!this.aiEnabled) {
      return;
    }
    this.timer = setInterval(() => {
      this.bob = !this.bob;
    }, 1400);
  }

  aboutToDisappear(): void {
    if (this.timer >= 0) {
      clearInterval(this.timer);
      this.timer = -1;
    }
  }

  build() {
    if (this.aiEnabled) {
      Column({ space: 2 }) {
        Stack({ alignContent: Alignment.Center }) {
          Circle()
            .width(this.diameter + 8).height(this.diameter + 8)
            .fill(this.darkMode ? '#33C9A45C' : '#22C9A45C')
          Image($rawfile('images/xiaoyue.png'))
            .width(this.diameter).height(this.diameter)
            .translate({ y: this.bob ? -3 : 0 })
            .animation({ duration: 900, curve: Curve.EaseInOut })
        }
        .width(this.diameter + 10).height(this.diameter + 10)
        if (!this.compact && this.showLabel) {
          Text('问小粤')
            .fontSize(fs(10, this.fontScale))
            .fontColor(this.darkMode ? '#A8D0B8' : Palette.green)
            .backgroundColor(this.darkMode ? '#332F4A3E' : '#EAF0EA')
            .borderRadius(9)
            .padding({ left: 7, right: 7, top: 2, bottom: 2 })
        }
      }
      .onClick(() => this.onTap())
    }
  }
}
