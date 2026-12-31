import { accessibility } from '@kit.AccessibilityKit';
import { SpeechService } from '../service/SpeechService';

/**
 * Elder-friendly "tap to hear, tap again to act" semantics.
 *
 * Interaction contract:
 *   - 1st tap: read the item aloud ("Search. Tap again to open") without acting
 *   - tap again within 600ms: run the original action
 *   - a gap longer than 600ms: read it again
 *
 * Design notes:
 *   - implemented inside onClick instead of a global onTouchIntercept, because
 *     intercepting the first touch breaks list scrolling
 *   - a screen reader already speaks every item, so TapGuard stays out of the way
 */
export class TapGuard {
  private static readonly DOUBLE_MS: number = 600;
  private static lastKey: string = '';
  private static lastAt: number = 0;
  private static lastSpoken: string = '';

  /** Spoken hint for the current page, updated by Index on every route change */
  static pageHint: string = '粤遗';

  static setPageHint(hint: string): void {
    TapGuard.pageHint = hint;
  }

  /**
 * Handle one tap: the first reads, the second executes.
 * @param label spoken text, e.g. "Search heritage"
 * @param action the real tap action
 */
  static handle(label: string, action: () => void): void {
    // System screen reader is on: let the platform handle it
    if (TapGuard.screenReaderOn()) {
      action();
      return;
    }
    // TTS is off: keep the original tap behaviour
    if (!TapGuard.ttsOn()) {
      action();
      return;
    }

    const now = Date.now();
    const same = label === TapGuard.lastKey;
    const quick = now - TapGuard.lastAt < TapGuard.DOUBLE_MS;

    if (same && quick) {
      TapGuard.lastKey = '';
      TapGuard.lastAt = 0;
      action();
      return;
    }

    TapGuard.lastKey = label;
    TapGuard.lastAt = now;
    if (label.length > 0) {
      TapGuard.speak(label + '。再点一次打开');
    }
  }

  /** Semantic alias for pages that want to say 'read this one first' */
  static tapRead(label: string, action: () => void): void {
    TapGuard.handle(label, action);
  }

  /** Plain text area: one tap reads it aloud and does nothing else */
  static speakOnly(label: string): void {
    if (!TapGuard.ttsOn() || TapGuard.screenReaderOn()) {
      return;
    }
    if (label.length > 0) {
      TapGuard.speak(label);
    }
  }

  /** Read the current page hint */
  static speakPageHint(extra: string = ''): void {
    if (!TapGuard.ttsOn() || TapGuard.screenReaderOn()) {
      return;
    }
    const text: string = extra.length > 0 ? extra : TapGuard.pageHint;
    if (text.length > 0) {
      TapGuard.speak(text);
    }
  }

  private static ttsOn(): boolean {
    try {
      const v: boolean | undefined = AppStorage.get<boolean>('ttsEnabled');
      return v === undefined ? true : v;
    } catch (err) {
      return true;
    }
  }

  /** Whether the system screen reader is enabled */
  static screenReaderOn(): boolean {
    try {
      return accessibility.isScreenReaderOpenSync();
    } catch (err) {
      return false;
    }
  }

  private static speak(text: string): void {
    if (TapGuard.screenReaderOn()) {
      return;
    }
    if (text === TapGuard.lastSpoken) {
      return;
    }
    TapGuard.lastSpoken = text;
    SpeechService.speak(text).then((ok: boolean) => {
      if (!ok) {
        TapGuard.lastSpoken = '';
      }
    });
  }

  static stop(): void {
    TapGuard.lastSpoken = '';
    TapGuard.lastKey = '';
    TapGuard.lastAt = 0;
    SpeechService.stop();
  }
}
