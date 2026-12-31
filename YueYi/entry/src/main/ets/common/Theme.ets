/**
 * Visual theme: antique style x warm amber night reading.
 *
 * Day mode (antique): rice-paper base, ink-brown text, cinnabar accents, gilt
 * hairline borders — the texture of an old album leaf.
 * Night mode (warm amber): slightly warmer and more yellow than day, lower blue
 * light and contrast, and never a dark background. Text stays dark ink on paper,
 * so nothing turns black-on-black the way a dark theme does.
 */
/**
 * Layout grid: one 20vp page margin and an 8pt spacing rhythm across the app.
 * Pages may only use these values — no ad-hoc 3/7/14/18 gaps.
 */
export class Space {
  static readonly xxs: number = 2;
  static readonly xs: number = 4;
  static readonly sm: number = 8;
  static readonly md: number = 12;
  static readonly lg: number = 16;
  static readonly xl: number = 24;
  static readonly xxl: number = 32;
  static readonly xxxl: number = 44;
}

/** Page margins and card spacing */
export class Metrics {
  /** Horizontal page margin */
  static readonly gutter: number = 20;
  /** Section spacing above and below headings */
  static readonly sectionGap: number = 28;
  /** Card corner radius */
  static readonly cardRadius: number = 18;
  /** Small radius for chips and inputs */
  static readonly radiusSm: number = 12;
  /** Pill radius */
  static readonly radiusPill: number = 999;
  /** Bottom tab bar height; page content must clear it */
  static readonly tabBarHeight: number = 92;
  /** Bottom breathing room for lists */
  static readonly bottomInset: number = 24;
}

/** Type scale, used with fs() */
export class Type {
  static readonly display: number = 30;
  static readonly title: number = 20;
  static readonly subtitle: number = 16;
  static readonly body: number = 14;
  static readonly caption: number = 12;
  static readonly micro: number = 10.5;
}

export class Palette {
  // Day: antique style (rice paper / ink brown / cinnabar / gilt)
  static readonly paper: string = '#E8DCC0';
  static readonly paperDeep: string = '#DED0AC';
  static readonly card: string = '#F1E7CB';
  static readonly ink: string = '#3A2A1A';
  static readonly sub: string = '#7C6644';
  static readonly line: string = '#CBB58C';

  // Primary accents: cinnabar and gold
  static readonly cinnabar: string = '#A8452F';
  static readonly cinnabarSoft: string = '#EBD3C6';
  static readonly green: string = '#4A5D3A';
  static readonly greenSoft: string = '#DDE3CD';
  static readonly gold: string = '#B08A3E';
  static readonly goldSoft: string = '#E7D6AE';
  static readonly cyan: string = '#2E7E8A';

  // Night: warm amber reading mode (warmer than day, still dark ink on light paper)
  static readonly darkBg: string = '#E9D9A6';
  static readonly darkCard: string = '#F3E6B8';
  static readonly darkInk: string = '#3A2C10';
  static readonly darkSub: string = '#7A6534';
  static readonly darkLine: string = '#D2BA7C';
}

export function pageBg(dark: boolean): string {
  return dark ? Palette.darkBg : Palette.paper;
}

export function cardBg(dark: boolean): string {
  return dark ? Palette.darkCard : Palette.card;
}

export function inkColor(dark: boolean): string {
  return dark ? Palette.darkInk : Palette.ink;
}

export function subColor(dark: boolean): string {
  return dark ? Palette.darkSub : Palette.sub;
}

export function lineColor(dark: boolean): string {
  return dark ? Palette.darkLine : Palette.line;
}

export function softBg(dark: boolean): string {
  return dark ? '#E3D29C' : Palette.paperDeep;
}

/** Soft relief: white highlight by day, warm gold inner stroke at night */
export function highlightColor(dark: boolean): string {
  return dark ? '#33B08A3E' : '#CCFFF8E8';
}

/** Soft drop shadow (lighter at night so the paper stays bright) */
export function shadowColor(dark: boolean): string {
  return dark ? '#1A6B4A12' : '#24896A3A';
}

/** Gradient for the primary action button */
export function goldGradient(): [string, string] {
  return ['#D4AE63', '#A97F3C'];
}

export function fs(base: number, scale: number): number {
  return Math.round(base * scale);
}

export function formatTime(ts: number): string {
  const d = new Date(ts);
  const h = d.getHours().toString().padStart(2, '0');
  const m = d.getMinutes().toString().padStart(2, '0');
  return `${h}:${m}`;
}

export function formatDate(ts: number): string {
  const d = new Date(ts);
  const month = (d.getMonth() + 1).toString().padStart(2, '0');
  const day = d.getDate().toString().padStart(2, '0');
  return `${d.getFullYear()}.${month}.${day}`;
}

export function categoryColor(category: string): string {
  if (category.indexOf('技艺') >= 0) {
    return '#A8452F';
  }
  if (category.indexOf('美术') >= 0) {
    return '#9A6B2F';
  }
  if (category.indexOf('表演') >= 0 || category.indexOf('戏剧') >= 0 ||
    category.indexOf('舞蹈') >= 0 || category.indexOf('音乐') >= 0) {
    return '#4A5D3A';
  }
  if (category.indexOf('建筑') >= 0) {
    return '#5E6B58';
  }
  return '#7A5B3E';
}

export function mapXPct(lng: number): number {
  return Math.max(4, Math.min(96, (lng - 109.3) / 8.2 * 100));
}

export function mapYPct(lat: number): number {
  return Math.max(4, Math.min(94, (25.6 - lat) / 5.5 * 100));
}

export function splitImages(value: string): string[] {
  if (value.length === 0) {
    return [];
  }
  return value.split('|');
}

export function shortText(value: string, max: number): string {
  if (value.length <= max) {
    return value;
  }
  return value.substring(0, max) + '…';
}
