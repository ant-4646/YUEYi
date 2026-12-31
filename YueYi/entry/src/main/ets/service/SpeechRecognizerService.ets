import { speechRecognizer } from '@kit.CoreSpeechKit';
import { audio } from '@kit.AudioKit';

export type SpeechTextHandler = (text: string) => void;
export type SpeechStateHandler = (listening: boolean) => void;
export type SpeechErrorHandler = (message: string) => void;

/**
 * Mandarin recognition.
 *
 * The SDK only accepts `audioType: 'pcm'`, so the app must capture the mic and
 * feed frames through writeAudio. Creating/destroying the engine and capturer
 * for every utterance caused native crashes on the emulator, so both are
 * created once and reused for the whole app session.
 */
export class SpeechRecognizerService {
  private static engine: speechRecognizer.SpeechRecognitionEngine | null = null;
  private static capturer: audio.AudioCapturer | null = null;
  private static sessionId: string = '';
  private static active: boolean = false;
  private static finishing: boolean = false;
  private static timer: number = -1;
  private static frame: Uint8Array = new Uint8Array(640);
  private static frameSize: number = 0;
  private static audioSent: boolean = false;
  private static chunks: Uint8Array[] = [];
  private static totalBytes: number = 0;
  private static readonly MAX_BYTES: number = 16000 * 2 * 20;
  private static onText: SpeechTextHandler = (text: string) => {};
  private static onState: SpeechStateHandler = (listening: boolean) => {};
  private static onError: SpeechErrorHandler = (message: string) => {};
  private static onDone: () => void = () => {};

  private static async ensureEngine(): Promise<speechRecognizer.SpeechRecognitionEngine> {
    if (SpeechRecognizerService.engine !== null) {
      return SpeechRecognizerService.engine;
    }
    const engine = await speechRecognizer.createEngine({
      language: 'zh-CN',
      online: 1,
      extraParams: {
        'recognizerMode': 'short',
        'sysGeneralLexicon': ['广绣', '广彩', '潮州木雕', '醒狮', '粤剧', '香云纱', '灰塑', '榄雕']
      }
    });
    SpeechRecognizerService.engine = engine;
    return engine;
  }

  private static async ensureCapturer(): Promise<audio.AudioCapturer> {
    if (SpeechRecognizerService.capturer !== null) {
      return SpeechRecognizerService.capturer;
    }
    const capturer = await audio.createAudioCapturer({
      streamInfo: {
        samplingRate: audio.AudioSamplingRate.SAMPLE_RATE_16000,
        channels: audio.AudioChannel.CHANNEL_1,
        sampleFormat: audio.AudioSampleFormat.SAMPLE_FORMAT_S16LE,
        encodingType: audio.AudioEncodingType.ENCODING_TYPE_RAW
      },
      capturerInfo: { source: audio.SourceType.SOURCE_TYPE_MIC, capturerFlags: 0 }
    });
    capturer.on('readData', (buffer: ArrayBuffer) => {
      SpeechRecognizerService.onAudio(buffer);
    });
    SpeechRecognizerService.capturer = capturer;
    return capturer;
  }

  private static onAudio(buffer: ArrayBuffer): void {
    if (!SpeechRecognizerService.active || SpeechRecognizerService.finishing) {
      return;
    }
    const engine = SpeechRecognizerService.engine;
    if (engine === null) {
      return;
    }
    const input = new Uint8Array(buffer);
    // Keep the raw PCM so the same utterance can be retried with Cantonese ASR.
    if (SpeechRecognizerService.totalBytes < SpeechRecognizerService.MAX_BYTES) {
      const copy = new Uint8Array(input.length);
      copy.set(input);
      SpeechRecognizerService.chunks.push(copy);
      SpeechRecognizerService.totalBytes += input.length;
    }
    let offset = 0;
    while (offset < input.length) {
      const count = Math.min(
        SpeechRecognizerService.frame.length - SpeechRecognizerService.frameSize,
        input.length - offset
      );
      SpeechRecognizerService.frame.set(
        input.subarray(offset, offset + count), SpeechRecognizerService.frameSize);
      SpeechRecognizerService.frameSize += count;
      offset += count;
      if (SpeechRecognizerService.frameSize === SpeechRecognizerService.frame.length) {
        try {
          engine.writeAudio(SpeechRecognizerService.sessionId, SpeechRecognizerService.frame);
          SpeechRecognizerService.audioSent = true;
        } catch (err) {
          // A dropped frame is not fatal; keep the session alive.
        }
        SpeechRecognizerService.frame = new Uint8Array(640);
        SpeechRecognizerService.frameSize = 0;
      }
    }
  }

  static async start(onText: SpeechTextHandler, onState: SpeechStateHandler,
    onError: SpeechErrorHandler, onDone: () => void): Promise<void> {
    if (SpeechRecognizerService.active) {
      onError('上一段录音正在结束，请稍后再试');
      return;
    }
    SpeechRecognizerService.active = true;
    SpeechRecognizerService.finishing = false;
    SpeechRecognizerService.audioSent = false;
    SpeechRecognizerService.frameSize = 0;
    SpeechRecognizerService.chunks = [];
    SpeechRecognizerService.totalBytes = 0;
    SpeechRecognizerService.onText = onText;
    SpeechRecognizerService.onState = onState;
    SpeechRecognizerService.onError = onError;
    SpeechRecognizerService.onDone = onDone;
    const sessionId = 'yueyi-asr-' + Date.now().toString();
    SpeechRecognizerService.sessionId = sessionId;
    try {
      const engine = await SpeechRecognizerService.ensureEngine();
      const capturer = await SpeechRecognizerService.ensureCapturer();
      if (!SpeechRecognizerService.active || SpeechRecognizerService.sessionId !== sessionId) {
        return;
      }
      engine.setListener({
        onStart: (id: string, message: string) => {},
        onEvent: (id: string, message: number, extra: string) => {},
        onResult: (id: string, result: speechRecognizer.SpeechRecognitionResult) => {
          if (id === sessionId && result.isFinal && result.result.trim().length > 0) {
            SpeechRecognizerService.finish(result.result.trim(), '');
          }
        },
        onComplete: (id: string, message: string) => {
          if (id === sessionId) {
            SpeechRecognizerService.finish('', '没有识别到文字，请再说一次');
          }
        },
        onError: (id: string, code: number, message: string) => {
          if (id === sessionId) {
            SpeechRecognizerService.finish('', '语音识别失败，请重试');
          }
        }
      });
      // The capturer is reused; make sure the previous run really stopped.
      if (capturer.state === audio.AudioState.STATE_RUNNING) {
        await capturer.stop();
      }
      engine.startListening({
        sessionId: sessionId,
        audioInfo: { audioType: 'pcm', sampleRate: 16000, soundChannel: 1, sampleBit: 16 }
      });
      await capturer.start();
      SpeechRecognizerService.onState(true);
      SpeechRecognizerService.timer = setTimeout(() => SpeechRecognizerService.stop(), 20000);
    } catch (err) {
      SpeechRecognizerService.finish('', '语音启动失败，请改用文字输入');
    }
  }

  /** Returns the last utterance's PCM (16kHz mono S16LE) once. */
  static takeLastPcm(): Uint8Array | null {
    if (SpeechRecognizerService.totalBytes < 3200) {
      SpeechRecognizerService.chunks = [];
      SpeechRecognizerService.totalBytes = 0;
      return null;
    }
    const pcm = new Uint8Array(SpeechRecognizerService.totalBytes);
    let offset = 0;
    for (let i = 0; i < SpeechRecognizerService.chunks.length; i++) {
      pcm.set(SpeechRecognizerService.chunks[i], offset);
      offset += SpeechRecognizerService.chunks[i].length;
    }
    SpeechRecognizerService.chunks = [];
    SpeechRecognizerService.totalBytes = 0;
    return pcm;
  }

  static stop(): void {
    if (!SpeechRecognizerService.active || SpeechRecognizerService.finishing) {
      return;
    }
    SpeechRecognizerService.finishing = true;
    SpeechRecognizerService.active = false;
    clearTimeout(SpeechRecognizerService.timer);
    SpeechRecognizerService.onState(false);
    if (!SpeechRecognizerService.audioSent) {
      SpeechRecognizerService.finish('', '录音时间太短，请按住说完再松开');
      return;
    }
    SpeechRecognizerService.stopCapturer();
    const engine = SpeechRecognizerService.engine;
    try {
      engine?.finish(SpeechRecognizerService.sessionId);
    } catch (err) {
      SpeechRecognizerService.finish('', '');
      return;
    }
    SpeechRecognizerService.timer = setTimeout(
      () => SpeechRecognizerService.finish('', '语音识别超时，请重试'), 6000);
  }

  static cancel(): void {
    if (!SpeechRecognizerService.active && !SpeechRecognizerService.finishing) {
      return;
    }
    const engine = SpeechRecognizerService.engine;
    const sessionId = SpeechRecognizerService.sessionId;
    SpeechRecognizerService.active = false;
    SpeechRecognizerService.finishing = false;
    SpeechRecognizerService.sessionId = '';
    clearTimeout(SpeechRecognizerService.timer);
    SpeechRecognizerService.stopCapturer();
    try {
      engine?.finish(sessionId);
    } catch (err) {
      // Discarding the session.
    }
    SpeechRecognizerService.onState(false);
    SpeechRecognizerService.onDone();
  }

  private static stopCapturer(): void {
    const capturer = SpeechRecognizerService.capturer;
    if (capturer === null) {
      return;
    }
    try {
      if (capturer.state === audio.AudioState.STATE_RUNNING) {
        capturer.stop();
      }
    } catch (err) {
      // Ignore; the capturer is reused next time.
    }
  }

  private static finish(text: string, error: string): void {
    if (!SpeechRecognizerService.active && !SpeechRecognizerService.finishing) {
      return;
    }
    SpeechRecognizerService.active = false;
    SpeechRecognizerService.finishing = false;
    clearTimeout(SpeechRecognizerService.timer);
    SpeechRecognizerService.sessionId = '';
    SpeechRecognizerService.stopCapturer();
    SpeechRecognizerService.onState(false);
    SpeechRecognizerService.onDone();
    if (text.length > 0) {
      SpeechRecognizerService.onText(text);
    } else if (error.length > 0) {
      SpeechRecognizerService.onError(error);
    }
  }
}
