import { Platform, processColor } from 'react-native';

/**
 * Semantic color tokens mirrored from the Figma variables (`shared/tokens.json`).
 * Every token has a dark and a light value. Screens only use these tokens
 * (through `useTheme().colors`), never raw hex values.
 */

let p3Supported: boolean | undefined;

/**
 * A Display P3 color (components 0…1). P3 is more saturated than sRGB on
 * wide-color screens; platforms without P3 support get the sRGB equivalent.
 */
export function p3(r: number, g: number, b: number, alpha = 1): string {
  if (p3Supported === undefined) {
    try {
      p3Supported = Platform.OS !== 'web' && processColor('color(display-p3 1 0 0)') != null;
    } catch {
      p3Supported = false;
    }
  }
  if (p3Supported) return `color(display-p3 ${r} ${g} ${b}${alpha < 1 ? ` / ${alpha}` : ''})`;
  return rgba(Math.min(255, r * 255), Math.min(255, g * 255), Math.min(255, b * 255), alpha);
}

/** `p3Hex('#FF2D6F')`: hex components interpreted in Display P3. */
export function p3Hex(hex: string, alpha = 1): string {
  const v = parseInt(hex.replace('#', ''), 16) || 0;
  return p3(((v >> 16) & 0xff) / 255, ((v >> 8) & 0xff) / 255, (v & 0xff) / 255, alpha);
}

/** `withAlpha('#121316', 0.4)` → `rgba(18,19,22,0.4)`. */
export function withAlpha(hex: string, alpha: number): string {
  const v = parseInt(hex.replace('#', '').slice(0, 6), 16) || 0;
  return rgba((v >> 16) & 0xff, (v >> 8) & 0xff, v & 0xff, alpha);
}

function rgba(r: number, g: number, b: number, a: number) {
  return `rgba(${Math.round(r)},${Math.round(g)},${Math.round(b)},${a})`;
}

export type ColorTokens = {
  isDark: boolean;
  // Backgrounds
  background: string;
  layout: string;
  elevated: string;
  card: string;
  cardInner: string;
  muted: string;
  mask: string;
  playerBackground: string;
  // Content
  foreground: string;
  foregroundMuted: string;
  /** Foreground at an opacity, e.g. `fg(0.6)`. */
  fg: (opacity: number) => string;
  // Actions
  primary: string;
  primaryForeground: string;
  // Lines
  border: string;
  // Status (Display P3)
  success: string;
  successBright: string;
  warning: string;
  info: string;
  destructive: string;
  /** Rating stars and highlights. */
  star: string;
};

const darkFg = '#FAFAFA';
const lightFg = '#0A0A0A';

export const darkColors: ColorTokens = {
  isDark: true,
  background: '#121316',
  layout: '#121316',
  elevated: '#1C1D20',
  card: withAlpha('#2B2E35', 0.3),
  cardInner: withAlpha('#0C0C10', 0.3),
  muted: '#26292D',
  mask: withAlpha('#121316', 0.8),
  playerBackground: withAlpha('#121316', 0.4),
  foreground: darkFg,
  foregroundMuted: '#96989E',
  fg: (o) => withAlpha(darkFg, o),
  primary: '#F3F3F3',
  primaryForeground: '#000000',
  border: '#373942',
  success: p3(0.0, 0.62, 0.42),
  successBright: p3(0.1, 0.82, 0.48),
  warning: p3(1.0, 0.72, 0.0),
  info: p3(0.18, 0.42, 1.0),
  destructive: p3(1.0, 0.27, 0.25),
  star: p3(1.0, 0.78, 0.05),
};

export const lightColors: ColorTokens = {
  isDark: false,
  background: '#F8FAFC',
  layout: '#F8FAFC',
  elevated: '#FFFFFF',
  card: '#FFFFFF',
  cardInner: withAlpha('#0A0A0A', 0.04),
  muted: '#E6E6E6',
  mask: withAlpha('#FFFFFF', 0.8),
  playerBackground: withAlpha('#FFFFFF', 0.2),
  foreground: lightFg,
  foregroundMuted: '#6B6E75',
  fg: (o) => withAlpha(lightFg, o),
  primary: '#000000',
  primaryForeground: '#FAFAFA',
  border: '#E5E5E5',
  success: p3(0.0, 0.55, 0.37),
  successBright: p3(0.0, 0.68, 0.4),
  warning: p3(0.93, 0.58, 0.0),
  info: p3(0.1, 0.32, 0.92),
  destructive: p3(0.9, 0.16, 0.16),
  star: p3(0.98, 0.64, 0.0),
};
