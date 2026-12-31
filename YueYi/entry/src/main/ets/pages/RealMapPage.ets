import { webview } from '@kit.ArkWeb';
import { AppHeader } from '../components/AppHeader';
import { Palette, fs, pageBg } from '../common/Theme';

@Component
export struct RealMapPage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State ready: boolean = false;
  private controller: webview.WebviewController = new webview.WebviewController();
  onBack: () => void = () => {};

  aboutToAppear(): void {
    setTimeout(() => {
      this.ready = true;
    }, 4000);
  }
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onAgent: () => void = () => {};

  build() {
    Column() {
      AppHeader({
        showSearch: true, showBack: true, searchText: '',
        onBack: () => this.onBack(),
        onSearch: (keyword: string) => this.onSearch(keyword),
        onAgent: () => this.onAgent()
      })
      Stack({ alignContent: Alignment.TopStart }) {
        Web({ src: $rawfile('map/osm-inline.html'), controller: this.controller })
          .width('100%').height('100%')
          .javaScriptAccess(true)
          .domStorageAccess(true)
          .fileAccess(true)
          .mixedMode(MixedMode.All)
          .onPageEnd(() => { this.ready = true; })
        if (!this.ready) {
          Column({ space: 8 }) {
            LoadingProgress().width(42).height(42).color(Palette.cinnabar)
            Text('正在加载真实地图…')
              .fontSize(fs(11, this.fontScale))
              .fontColor('#6B6257')
          }
          .width('100%').height('100%')
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#EFE7D8')
        }
        Row({ space: 6 }) {
          Text('真实地图')
            .fontSize(fs(9, this.fontScale))
            .fontColor(Palette.green)
          Text('· 底图')
            .fontSize(fs(9, this.fontScale))
            .fontColor('#6B6257')
        }
        .padding({ left: 10, right: 10, top: 5, bottom: 5 })
        .backgroundColor('#EEFFFDF8')
        .borderRadius(10)
        .margin({ left: 12, top: 12 })
      }
      .layoutWeight(1)
      .width('100%')
      .backgroundColor('#EFE7D8')
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}
