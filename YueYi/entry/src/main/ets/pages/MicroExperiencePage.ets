import { webview } from '@kit.ArkWeb';
import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { fs } from '../common/Theme';
import { CameraBridge } from '../service/NativeCameraBridge';

/** Stage colour, matched to the dark puppet-theatre stage embedded in the page */
const STAGE_BG: string = '#0E0A07';
const STAGE_BAR: string = '#17100A';
const STAGE_LINE: string = '#2E2116';
const STAGE_GOLD: string = '#D9B36C';
const STAGE_GOLD_DIM: string = '#9C856A';
const STAGE_TEXT: string = '#F3E9D6';
const STAGE_SUB: string = '#A08B70';
const STAGE_CARD: string = '#1A120C';

/** Camera bridge exposed to the page: native capture starts only when the page really calls getUserMedia */
class CameraBridgeProxy {
  onStart: () => void = () => {};
  onStop: () => void = () => {};

  startCamera(): boolean {
    this.onStart();
    return true;
  }

  stopCamera(): boolean {
    this.onStop();
    return true;
  }
}

/**
 * Gesture shadow puppetry — micro experience page.
 *
 * The page comes from rawfile/zhangdeng/index.bundle.html (single-file inlined to
 * avoid ES module restrictions). The camera goes through a native bridge:
 * CameraBridge grabs frames with CameraKit and pushes them to micro-bridge.js,
 * which feeds MediaPipe hand tracking and puppeteers the puppet.
 */
@Component
export struct MicroExperiencePage {
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State loading: boolean = true;
  @State errorText: string = '';
  @State camState: string = '';
  @State reloadKey: number = 0;
  private controller: webview.WebviewController = new webview.WebviewController();
  private bridge: CameraBridge = new CameraBridge();
  private proxy: CameraBridgeProxy = new CameraBridgeProxy();

  onBack: () => void = () => {};
  onFinish: () => void = () => {};

  aboutToAppear(): void {
    this.proxy.onStart = () => {
      this.startNativeCamera();
    };
    this.proxy.onStop = () => {
      this.bridge.stop();
    };
  }

  aboutToDisappear(): void {
    this.bridge.stop();
  }

  /** Virtual origin: the page loads from https://appassets.local/, which the interceptor maps to rawfile */
  private readonly ASSET_HOST: string = 'http://appassets.local/';

  private mimeOf(rel: string): string {
    if (rel.endsWith('.html')) {
      return 'text/html';
    }
    if (rel.endsWith('.js')) {
      return 'text/javascript';
    }
    if (rel.endsWith('.wasm')) {
      return 'application/wasm';
    }
    if (rel.endsWith('.json')) {
      return 'application/json';
    }
    if (rel.endsWith('.css')) {
      return 'text/css';
    }
    return 'application/octet-stream';
  }

  /**
 * Intercept virtual-origin requests and serve rawfile assets over same-origin
 * https. That gives the page a real origin instead of null, so MediaPipe can
 * fetch and importScripts its wasm without hitting CORS.
 */
  private interceptAsset(event: OnInterceptRequestEvent): WebResourceResponse | null {
    if (!event || !event.request) {
      return null;
    }
    const url: string = event.request.getRequestUrl();
    if (!url.startsWith(this.ASSET_HOST)) {
      return null;
    }
    let rel: string = url.substring(this.ASSET_HOST.length);
    const q: number = rel.indexOf('?');
    if (q >= 0) {
      rel = rel.substring(0, q);
    }
    const h: number = rel.indexOf('#');
    if (h >= 0) {
      rel = rel.substring(0, h);
    }
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const data: Uint8Array = ctx.resourceManager.getRawFileContentSync(rel);
      const response = new WebResourceResponse();
      response.setResponseCode(200);
      response.setReasonMessage('OK');
      response.setResponseData(data.buffer as ArrayBuffer);
      response.setResponseIsReady(true);
      response.setResponseMimeType(this.mimeOf(rel));
      if (rel.endsWith('.html') || rel.endsWith('.js') || rel.endsWith('.css')) {
        response.setResponseEncoding('utf-8');
      }
      const headers: Array<Header> = [
        { headerKey: 'Access-Control-Allow-Origin', headerValue: '*' },
        { headerKey: 'Access-Control-Allow-Headers', headerValue: '*' },
        { headerKey: 'Cross-Origin-Resource-Policy', headerValue: 'cross-origin' }
      ];
      response.setResponseHeader(headers);
      return response;
    } catch (err) {
      const e = err as BusinessError;
      console.error(`[MicroExperience] intercept ${rel} failed: ${e.code} ${e.message}`);
      return null;
    }
  }

  private async ensureCamera(): Promise<boolean> {
    const permissions: Permissions[] = ['ohos.permission.CAMERA'];
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const manager = abilityAccessCtrl.createAtManager();
      const result = await manager.requestPermissionsFromUser(context, permissions);
      for (let i = 0; i < result.authResults.length; i++) {
        if (result.authResults[i] !== 0) {
          return false;
        }
      }
      return true;
    } catch (err) {
      const e = err as BusinessError;
      console.error(`request camera permission failed: ${e.code} ${e.message}`);
      return false;
    }
  }

  /** Start native capture once the bridge script is ready */
  private async startNativeCamera(): Promise<void> {
    const granted = await this.ensureCamera();
    if (!granted) {
      this.camState = '未授权摄像头，可用「键盘 · 鼠标操作」或「看演示」';
      this.controller.runJavaScript('window.__zdbCameraFail && window.__zdbCameraFail()');
      return;
    }
    // Probe for a camera first and report back immediately, so the page does not sit through an 8-second timeout
    if (!this.bridge.hasCamera(this.getUIContext().getHostContext() as common.Context)) {
      this.camState = '本机无可用摄像头，已切到演示 / 键盘模式';
      this.controller.runJavaScript('window.__zdbCameraFail && window.__zdbCameraFail()');
      return;
    }
    this.bridge.attach(this.controller);
    const ctx = this.getUIContext().getHostContext() as common.Context;
    const ok = await this.bridge.start(ctx);
    if (ok) {
      this.camState = '相机桥已连接 · 抬起手掌即可起灯';
      this.controller.runJavaScript('window.__zdbCameraReady && window.__zdbCameraReady()');
    } else {
      this.camState = '相机启动失败，已切到演示 / 键盘模式';
      this.controller.runJavaScript('window.__zdbCameraFail && window.__zdbCameraFail()');
    }
  }

  @Builder
  topBar() {
    Row() {
      Row({ space: 2 }) {
        Text('‹')
          .fontSize(26)
          .fontColor(STAGE_GOLD)
          .fontWeight(FontWeight.Lighter)
          .margin({ bottom: 3 })
        Text('返回')
          .fontSize(fs(13, this.fontScale))
          .fontColor(STAGE_GOLD)
      }
      .padding({ left: 12, right: 10, top: 8, bottom: 8 })
      .onClick(() => {
        console.info('[MicroExperience] top-back clicked');
        this.bridge.stop();
        this.onBack();
      })

      Blank()

      Column({ space: 1 }) {
        Text('掌 灯')
          .fontSize(fs(17, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(STAGE_TEXT)
          .letterSpacing(3)
        Text('手势皮影 · 15 分钟微体验')
          .fontSize(fs(9, this.fontScale))
          .fontColor(STAGE_GOLD_DIM)
      }

      Blank()

      Text('完成')
        .fontSize(fs(12, this.fontScale))
        .fontWeight(FontWeight.Medium)
        .fontColor('#1B120A')
        .padding({ left: 14, right: 14, top: 7, bottom: 7 })
        .backgroundColor(STAGE_GOLD)
        .borderRadius(15)
        .margin({ right: 4 })
        .onClick(() => {
          console.info('[MicroExperience] top-finish clicked');
          this.bridge.stop();
          this.onFinish();
        })
    }
    .width('100%')
    .height(54)
    .padding({ left: 4, right: 12 })
    .backgroundColor(STAGE_BAR)
    .border({ width: { bottom: 1 }, color: STAGE_LINE })
  }

  @Builder
  camNotice() {
    Row({ space: 8 }) {
      Text('●')
        .fontSize(8)
        .fontColor('#E0A24C')
      Text(this.camState)
        .fontSize(fs(10, this.fontScale))
        .fontColor('#EBC98D')
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 8, bottom: 8 })
    .backgroundColor('#21170D')
  }

  @Builder
  loadingView() {
    Column({ space: 16 }) {
      Stack() {
        Text('灯')
          .fontSize(34)
          .fontColor(STAGE_GOLD)
          .fontWeight(FontWeight.Bold)
      }
      .width(78)
      .height(78)
      .borderRadius(39)
      .backgroundColor(STAGE_CARD)
      .border({ width: 1, color: '#5C4528' })

      LoadingProgress()
        .width(30)
        .height(30)
        .color(STAGE_GOLD)

      Text('正在起灯…')
        .fontSize(fs(12, this.fontScale))
        .fontColor(STAGE_GOLD_DIM)
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height('100%')
    .backgroundColor(STAGE_BG)
  }

  @Builder
  errorView() {
    Column({ space: 18 }) {
      Stack() {
        Text('灯')
          .fontSize(30)
          .fontColor('#1B120A')
          .fontWeight(FontWeight.Bold)
      }
      .width(66)
      .height(66)
      .borderRadius(33)
      .backgroundColor(STAGE_GOLD)

      Text('灯没点着')
        .fontSize(fs(19, this.fontScale))
        .fontWeight(FontWeight.Bold)
        .fontColor(STAGE_TEXT)

      Text(this.errorText)
        .fontSize(fs(11, this.fontScale))
        .fontColor(STAGE_SUB)
        .textAlign(TextAlign.Center)
        .lineHeight(18)
        .padding({ left: 12, right: 12 })

      Row({ space: 12 }) {
        Button('重新加载')
          .height(40)
          .fontSize(fs(13, this.fontScale))
          .fontColor('#1B120A')
          .backgroundColor(STAGE_GOLD)
          .borderRadius(20)
          .onClick(() => {
            this.bridge.stop();
            this.loading = true;
            this.errorText = '';
            this.reloadKey++;
          })
        Button('返回')
          .height(40)
          .fontSize(fs(13, this.fontScale))
          .fontColor(STAGE_GOLD)
          .backgroundColor(Color.Transparent)
          .border({ width: 1, color: '#6E5430' })
          .borderRadius(20)
          .onClick(() => {
            console.info('[MicroExperience] error-back clicked');
            this.bridge.stop();
            this.onBack();
          })
      }
      .margin({ top: 4 })
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height('100%')
    .padding(28)
    .backgroundColor(STAGE_BG)
  }

  build() {
    Column() {
      this.topBar()

      if (this.camState.length > 0) {
        this.camNotice()
      }

      Stack() {
        if (this.errorText.length > 0) {
          // Load failed: stop rendering the WebView so its error page cannot cover the native buttons; back and retry stay native
          this.errorView()
        } else {
          Web({ src: 'http://appassets.local/zhangdeng/index.bundle.html?r=' + this.reloadKey, controller: this.controller })
            .onInterceptRequest((event: OnInterceptRequestEvent) => this.interceptAsset(event))
            .javaScriptProxy({
              object: this.proxy,
              name: 'zdNative',
              methodList: ['startCamera', 'stopCamera'],
              controller: this.controller
            })
            .javaScriptAccess(true)
            .domStorageAccess(true)
            .fileAccess(true)
            .imageAccess(true)
            .mixedMode(MixedMode.All)
            .mediaPlayGestureAccess(false)
            // Disable native WebView scrolling and bounce so page rubber-banding cannot swallow taps
            .overScrollMode(OverScrollMode.NEVER)
            .onPageBegin(() => {
              this.loading = false;
              this.errorText = '';
            })
            .onErrorReceive((event: OnErrorReceiveEvent) => {
              this.loading = false;
              const isMain: boolean = !event || !event.request || event.request.isMainFrame();
              if (event && event.error && isMain) {
                console.error(`[MicroExperience] load error: ${event.error.getErrorInfo()}`);
                this.bridge.stop();
                this.errorText = '皮影戏加载失败：' + event.error.getErrorInfo();
              }
            })
            .width('100%')
            .height('100%')

          if (this.loading) {
            this.loadingView()
          }
        }
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(STAGE_BG)
  }
}
