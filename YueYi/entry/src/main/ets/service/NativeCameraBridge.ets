import { camera } from '@kit.CameraKit';
import { image } from '@kit.ImageKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { webview } from '@kit.ArkWeb';

/**
 * ArkWeb native camera bridge.
 *
 * HarmonyOS WebView cannot call getUserMedia in a non-secure context such as
 * $rawfile, so the native side uses CameraKit to capture on a timer, receives a
 * PhotoAsset through the 'photoAssetAvailable' event, reads it as PixelMap and
 * hands the frames to the page.
 */
export class CameraBridge {
  private photoOutput: camera.PhotoOutput | null = null;
  private session: camera.CaptureSession | null = null;
  private input: camera.CameraInput | null = null;
  private ctl: webview.WebviewController | null = null;
  private ctx: common.Context | null = null;
  private timer: number = -1;
  private fps: number = 8;
  private busy: boolean = false;
  private running: boolean = false;

  attach(ctl: webview.WebviewController): void {
    this.ctl = ctl;
  }

  /** Probe for an available camera without opening it */
  hasCamera(context: common.Context): boolean {
    try {
      const mgr: camera.CameraManager = camera.getCameraManager(context);
      const devices: camera.CameraDevice[] = mgr.getSupportedCameras();
      return devices.length > 0;
    } catch (err) {
      const e = err as BusinessError;
      console.error(`[CameraBridge] probe failed: ${e.code} ${e.message}`);
      return false;
    }
  }

  async start(context: common.Context): Promise<boolean> {
    if (this.running) {
      return true;
    }
    this.ctx = context;
    try {
      const mgr: camera.CameraManager = camera.getCameraManager(context);
      const devices: camera.CameraDevice[] = mgr.getSupportedCameras();
      if (devices.length === 0) {
        console.warn('[CameraBridge] no camera device on this machine');
        return false;
      }
      let dev: camera.CameraDevice = devices[0];
      for (let i = 0; i < devices.length; i++) {
        if (devices[i].cameraPosition === camera.CameraPosition.CAMERA_POSITION_BACK) {
          dev = devices[i];
          break;
        }
      }

      const cap: camera.CameraOutputCapability = mgr.getSupportedOutputCapability(dev);
      const profiles: camera.Profile[] = cap.photoProfiles;
      if (profiles.length === 0) {
        console.warn('[CameraBridge] no photo profile');
        return false;
      }
      let prof: camera.Profile = profiles[0];
      let best: number = Number.MAX_VALUE;
      for (let i = 0; i < profiles.length; i++) {
        const d: number = Math.abs(profiles[i].size.width - 640) + Math.abs(profiles[i].size.height - 480);
        if (d < best) {
          best = d;
          prof = profiles[i];
        }
      }
      console.info(`[CameraBridge] profile ${prof.size.width}x${prof.size.height}`);

      const input: camera.CameraInput = mgr.createCameraInput(dev);
      await input.open();

      const output: camera.PhotoOutput = mgr.createPhotoOutput(prof, '');
      output.on('photoAssetAvailable', (err: BusinessError, asset: photoAccessHelper.PhotoAsset) => {
        this.busy = false;
        if (err || asset === undefined) {
          return;
        }
        this.readAndPush(asset);
      });

      const session: camera.CaptureSession = mgr.createCaptureSession();
      this.input = input;
      this.photoOutput = output;
      this.session = session;

      session.beginConfig();
      session.addInput(input);
      session.addOutput(output);
      await session.commitConfig();
      await session.start();
      this.running = true;

      this.timer = setInterval(() => {
        this.grabOne();
      }, Math.max(40, Math.floor(1000 / this.fps)));
      return true;
    } catch (err) {
      const e = err as BusinessError;
      console.error(`[CameraBridge] start failed: code=${e.code} msg=${e.message}`);
      this.stop();
      return false;
    }
  }

  private grabOne(): void {
    if (this.busy || this.photoOutput === null || this.ctl === null) {
      return;
    }
    this.busy = true;
    try {
      this.photoOutput.capture().catch((e: BusinessError) => {
        this.busy = false;
      });
    } catch (err) {
      this.busy = false;
      const e = err as BusinessError;
      console.error(`[CameraBridge] capture throw: ${e.code} ${e.message}`);
    }
  }

  private async readAndPush(asset: photoAccessHelper.PhotoAsset): Promise<void> {
    try {
      const fd: photoAccessHelper.PhotoAsset = asset;
      const dataSource: image.ImageSource = image.createImageSource(await fd.getReadOnlyFd());
      const pixmap: image.PixelMap = await dataSource.createPixelMap();
      await this.pushPixmap(pixmap);
      try {
        dataSource.release();
      } catch (e) {
      }
    } catch (err) {
      const e = err as BusinessError;
      console.error(`[CameraBridge] read asset failed: ${e.code} ${e.message}`);
    }
  }

  private async pushPixmap(pixmap: image.PixelMap): Promise<void> {
    const packer: image.ImagePacker = image.createImagePacker();
    try {
      const opt: image.PackingOption = { format: 'image/jpeg', quality: 45 };
      const data: ArrayBuffer = await packer.packing(pixmap, opt);
      const b64: string = this.bytesToBase64(new Uint8Array(data));
      const ctl = this.ctl;
      if (ctl !== null) {
        ctl.runJavaScript(`window.__zdbPushFrame && window.__zdbPushFrame('${b64}')`);
      }
    } catch (err) {
      const e = err as BusinessError;
      console.error(`[CameraBridge] pack failed: ${e.code} ${e.message}`);
    } finally {
      try {
        packer.release();
      } catch (e) {
      }
      try {
        pixmap.release();
      } catch (e) {
      }
    }
  }

  private bytesToBase64(bytes: Uint8Array): string {
    const chars: string = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
    let out: string = '';
    const len: number = bytes.length;
    let i: number = 0;
    while (i < len) {
      const b0: number = bytes[i];
      const has1: boolean = i + 1 < len;
      const has2: boolean = i + 2 < len;
      const b1: number = has1 ? bytes[i + 1] : 0;
      const b2: number = has2 ? bytes[i + 2] : 0;
      out += chars.charAt(b0 >> 2);
      out += chars.charAt(((b0 & 3) << 4) | (b1 >> 4));
      out += has1 ? chars.charAt(((b1 & 15) << 2) | (b2 >> 6)) : '=';
      out += has2 ? chars.charAt(b2 & 63) : '=';
      i += 3;
    }
    return out;
  }

  stop(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
      this.timer = -1;
    }
    this.running = false;
    const sess = this.session;
    const out = this.photoOutput;
    const inp = this.input;
    this.session = null;
    this.photoOutput = null;
    this.input = null;
    try {
      if (sess !== null) {
        sess.stop();
        sess.release();
      }
    } catch (e) {
    }
    try {
      if (out !== null) {
        out.off('photoAssetAvailable');
        out.release();
      }
    } catch (e) {
    }
    try {
      if (inp !== null) {
        inp.close();
      }
    } catch (e) {
    }
  }
}
