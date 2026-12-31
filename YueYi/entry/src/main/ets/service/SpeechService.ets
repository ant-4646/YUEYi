import { textToSpeech } from '@kit.CoreSpeechKit';
import { BusinessError } from '@kit.BasicServicesKit';

export class SpeechService {
  private static engine: textToSpeech.TextToSpeechEngine | null = null;
  private static initializing: boolean = false;
  private static speaking: boolean = false;
  private static language: string = 'zh-CN';
  private static onState: ((speaking: boolean) => void) | null = null;

  static setStateListener(listener: (speaking: boolean) => void): void {
    SpeechService.onState = listener;
  }

  static isSpeaking(): boolean {
    return SpeechService.speaking;
  }

  static async init(language: string = 'zh-CN'): Promise<boolean> {
    if (SpeechService.engine !== null && SpeechService.language === language) {
      return true;
    }
    if (SpeechService.initializing) {
      return false;
    }
    SpeechService.initializing = true;
    if (SpeechService.engine !== null) {
      try {
        await SpeechService.engine.shutdown();
      } catch (err) {
        console.warn('TTS engine switch failed');
      }
      SpeechService.engine = null;
    }
    try {
      let engine: textToSpeech.TextToSpeechEngine;
      try {
        engine = await textToSpeech.createEngine({
          language: language, person: 13, online: 1
        });
        SpeechService.language = language;
      } catch (err) {
        // Fall back to Mandarin when the device has no Cantonese voice.
        engine = await textToSpeech.createEngine({
          language: 'zh-CN', person: 13, online: 1
        });
        SpeechService.language = 'zh-CN';
      }
      engine.setListener({
        onStart: (requestId: string): void => {
          SpeechService.speaking = true;
          SpeechService.notify();
        },
        onComplete: (requestId: string): void => {
          SpeechService.speaking = false;
          SpeechService.notify();
        },
        onStop: (requestId: string): void => {
          SpeechService.speaking = false;
          SpeechService.notify();
        },
        onError: (requestId: string, errorCode: number, errorMessage: string): void => {
          SpeechService.speaking = false;
          SpeechService.notify();
          console.error(`TTS error ${errorCode}: ${errorMessage}`);
        }
      });
      SpeechService.engine = engine;
      return true;
    } catch (err) {
      const error = err as BusinessError;
      console.error(`TTS init failed: ${error.message}`);
      return false;
    } finally {
      SpeechService.initializing = false;
    }
  }

  static async speak(text: string, language: string = 'zh-CN'): Promise<boolean> {
    if (text.trim().length === 0) {
      return false;
    }
    const ready = await SpeechService.init(language);
    if (!ready || SpeechService.engine === null) {
      return false;
    }
    try {
      if (SpeechService.speaking) {
        SpeechService.engine.stop();
      }
      const requestId = `yueyi${Date.now()}`;
      const params: textToSpeech.SpeakParams = { requestId: requestId };
      SpeechService.engine.speak(text, params);
      return true;
    } catch (err) {
      const error = err as BusinessError;
      console.error(`TTS speak failed: ${error.message}`);
      return false;
    }
  }

  static stop(): void {
    if (SpeechService.engine !== null) {
      try {
        SpeechService.engine.stop();
      } catch (err) {
        console.error('TTS stop failed');
      }
    }
    SpeechService.speaking = false;
    SpeechService.notify();
  }

  private static notify(): void {
    if (SpeechService.onState !== null) {
      SpeechService.onState(SpeechService.speaking);
    }
  }
}
