import { audio } from '@kit.AudioKit';
import { http } from '@kit.NetworkKit';
import { util } from '@kit.ArkTS';

export type AsrTextHandler = (text: string) => void;
export type AsrStateHandler = (listening: boolean) => void;
export type AsrErrorHandler = (message: string) => void;

export class LocalAsrService {
  private static active: boolean = false;
  private static capturer: audio.AudioCapturer | null = null;
  private static chunks: Uint8Array[] = [];
  private static token: string = '';
  private static timer: number = -1;
  private static stopping: boolean = false;
  private static totalBytes: number = 0;
  private static readonly MAX_BYTES: number = 16000 * 2 * 15;
  private static onText: AsrTextHandler = (text: string) => {};
  private static onState: AsrStateHandler = (listening: boolean) => {};
  private static onError: AsrErrorHandler = (message: string) => {};
  private static onDone: () => void = () => {};

  static isActive(): boolean {
    return LocalAsrService.active;
  }

  /** Upload an already-recorded PCM buffer (16k mono S16LE) and return text. */
  static async transcribePcm(token: string, pcm: Uint8Array, language: string): Promise<string> {
    const request = http.createHttp();
    try {
      const base64 = new util.Base64Helper().encodeToStringSync(pcm);
      const headers: Record<string, string> = { 'Content-Type': 'application/json' };
      if (token.length > 0) {
        headers['Authorization'] = 'Bearer ' + token;
      }
      const response = await request.request('http://10.0.2.2:8000/api/v1/asr/pcm', {
        method: http.RequestMethod.POST,
        header: headers,
        extraData: JSON.stringify({ pcm: base64, sample_rate: 16000, language: language }),
        connectTimeout: 8000,
        readTimeout: 120000
      });
      if (response.responseCode !== 200) {
        return '';
      }
      const body = typeof response.result === 'string'
        ? response.result : JSON.stringify(response.result);
      const text = (JSON.parse(body) as Record<string, string>)['text'];
      return text ? text.trim() : '';
    } catch (err) {
      return '';
    } finally {
      request.destroy();
    }
  }

  static async start(token: string, onText: AsrTextHandler, onState: AsrStateHandler,
    onError: AsrErrorHandler, onDone: () => void): Promise<void> {
    if (LocalAsrService.active) {
      onError('上一段录音正在结束，请稍后再试');
      return;
    }
    // A previous session must release the mic before a new capturer is created,
    // otherwise two capturers fight for the device and the process is killed.
    if (LocalAsrService.capturer !== null || LocalAsrService.stopping) {
      await LocalAsrService.releaseCapturer();
      LocalAsrService.stopping = false;
    }
    LocalAsrService.active = true;
    LocalAsrService.stopping = false;
    LocalAsrService.chunks = [];
    LocalAsrService.totalBytes = 0;
    LocalAsrService.token = token;
    LocalAsrService.onText = onText;
    LocalAsrService.onState = onState;
    LocalAsrService.onError = onError;
    LocalAsrService.onDone = onDone;
    try {
      const capturer = await audio.createAudioCapturer({
        streamInfo: {
          samplingRate: audio.AudioSamplingRate.SAMPLE_RATE_16000,
          channels: audio.AudioChannel.CHANNEL_1,
          sampleFormat: audio.AudioSampleFormat.SAMPLE_FORMAT_S16LE,
          encodingType: audio.AudioEncodingType.ENCODING_TYPE_RAW
        },
        capturerInfo: { source: audio.SourceType.SOURCE_TYPE_MIC, capturerFlags: 0 }
      });
      LocalAsrService.capturer = capturer;
      capturer.on('readData', (buffer: ArrayBuffer) => {
        if (!LocalAsrService.active) {
          return;
        }
        const chunk = new Uint8Array(buffer.slice(0));
        LocalAsrService.chunks.push(chunk);
        LocalAsrService.totalBytes += chunk.length;
        // Cap the recording so memory stays bounded on long presses.
        if (LocalAsrService.totalBytes >= LocalAsrService.MAX_BYTES) {
          LocalAsrService.stop();
        }
      });
      await capturer.start();
      LocalAsrService.onState(true);
      LocalAsrService.timer = setTimeout(() => LocalAsrService.stop(), 20000);
    } catch (err) {
      LocalAsrService.active = false;
      await LocalAsrService.releaseCapturer();
      onError('无法启动粤语录音，请检查麦克风权限');
    }
  }

  static stop(): void {
    if (!LocalAsrService.active || LocalAsrService.stopping) {
      return;
    }
    LocalAsrService.stopping = true;
    LocalAsrService.active = false;
    clearTimeout(LocalAsrService.timer);
    LocalAsrService.onState(false);
    const chunks = LocalAsrService.chunks;
    LocalAsrService.chunks = [];
    LocalAsrService.totalBytes = 0;
    LocalAsrService.releaseCapturer().then(() => {
      LocalAsrService.stopping = false;
      const total = chunks.reduce((sum: number, item: Uint8Array) => sum + item.length, 0);
      if (total < 3200) {
        LocalAsrService.onError('录音时间太短，请按住说完再松开');
        LocalAsrService.onDone();
        return;
      }
      const pcm = new Uint8Array(total);
      let offset = 0;
      for (let i = 0; i < chunks.length; i++) {
        pcm.set(chunks[i], offset);
        offset += chunks[i].length;
      }
      LocalAsrService.upload(pcm);
    });
  }

  static cancel(): void {
    LocalAsrService.active = false;
    LocalAsrService.stopping = true;
    clearTimeout(LocalAsrService.timer);
    LocalAsrService.chunks = [];
    LocalAsrService.totalBytes = 0;
    // Always release the mic, otherwise the next start() hits a device conflict.
    LocalAsrService.releaseCapturer().then(() => {
      LocalAsrService.stopping = false;
    });
  }

  private static async releaseCapturer(): Promise<void> {
    const capturer = LocalAsrService.capturer;
    LocalAsrService.capturer = null;
    if (capturer === null) {
      return;
    }
    try {
      capturer.off('readData');
      if (capturer.state === audio.AudioState.STATE_RUNNING) {
        await capturer.stop();
      }
      await capturer.release();
    } catch (err) {
      console.warn('粤语录音释放失败');
    }
  }

  private static cleanup(): void {
    clearTimeout(LocalAsrService.timer);
    LocalAsrService.capturer = null;
    LocalAsrService.chunks = [];
  }

  private static async upload(pcm: Uint8Array): Promise<void> {
    const request = http.createHttp();
    try {
      const base64 = new util.Base64Helper().encodeToStringSync(pcm);
      const response = await request.request('http://10.0.2.2:8000/api/v1/asr/pcm', {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ' + LocalAsrService.token
        },
        extraData: JSON.stringify({ pcm: base64, sample_rate: 16000, language: 'yue' }),
        connectTimeout: 8000,
        readTimeout: 120000
      });
      const body = typeof response.result === 'string'
        ? response.result : JSON.stringify(response.result);
      if (response.responseCode !== 200) {
        throw new Error('ASR ' + response.responseCode.toString());
      }
      const text = (JSON.parse(body) as Record<string, string>)['text'];
      if (text && text.trim().length > 0) {
        LocalAsrService.onText(text.trim());
      } else {
        LocalAsrService.onError('没有听清粤语，请再说一次');
      }
    } catch (err) {
      LocalAsrService.onError('本地粤语转写失败，请重试或改用文字输入');
    } finally {
      request.destroy();
      LocalAsrService.chunks = [];
      LocalAsrService.onDone();
    }
  }
}
