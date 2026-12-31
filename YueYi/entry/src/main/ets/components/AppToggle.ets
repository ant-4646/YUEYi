import { Palette } from '../common/Theme';

@Component
export struct AppToggle {
  @Prop checked: boolean = false;
  @Prop isEnabled: boolean = true;
  @StorageLink('darkMode') darkMode: boolean = false;
  onChange: (value: boolean) => void = (value: boolean) => {};

  build() {
    Stack({ alignContent: Alignment.Start }) {
      Circle()
        .width(26).height(26)
        .fill(Color.White)
        .shadow({ radius: 4, color: '#22000000', offsetY: 1 })
        .margin({ left: 2 })
        .translate({ x: this.checked ? 22 : 0 })
        .animation({ duration: 180, curve: Curve.EaseInOut })
    }
    .width(52).height(30)
    .backgroundColor(this.checked ? Palette.cyan : (this.darkMode ? '#4A514C' : '#D9D9D9'))
    .borderRadius(15)
    .opacity(this.isEnabled ? 1 : 0.5)
    .onClick(() => {
      if (this.isEnabled) {
        this.onChange(!this.checked);
      }
    })
  }
}
