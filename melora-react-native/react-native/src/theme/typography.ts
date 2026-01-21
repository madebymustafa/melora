import type { TextStyle } from 'react-native';

/**
 * Type scale from the Figma style guide (system font: SF Pro on iOS, Roboto on
 * Android). Names follow the `size/weight` convention used in the design file
 * and match the other platform versions of the kit.
 */
export type FontVariant =
  | 'xs'
  | 'xsMedium'
  | 'sm'
  | 'smMedium'
  | 'base'
  | 'baseMedium'
  | 'baseSemibold'
  | 'lg'
  | 'lgMedium'
  | 'xl'
  | 'xlSemibold'
  | 'title2'
  | 'title'
  | 'largeTitle'
  | 'display';

const f = (fontSize: number, fontWeight: TextStyle['fontWeight']): TextStyle => ({ fontSize, fontWeight });

export const fonts: Record<FontVariant, TextStyle> = {
  xs: f(12, '400'),
  xsMedium: f(12, '500'),
  sm: f(13, '400'),
  smMedium: f(13, '500'),
  base: f(14, '400'),
  baseMedium: f(14, '500'),
  baseSemibold: f(14, '600'),
  lg: f(16, '400'),
  lgMedium: f(16, '500'),
  xl: f(18, '400'),
  xlSemibold: f(18, '600'),
  title2: f(20, '600'),
  title: f(24, '600'),
  largeTitle: f(30, '600'),
  display: f(36, '700'),
};

/** Extra space between lines of multi-line text, per style (from the style guide). */
const lineSpacing: Record<FontVariant, number> = {
  xs: 4,
  xsMedium: 4,
  sm: 4,
  smMedium: 4,
  base: 6,
  baseMedium: 6,
  baseSemibold: 6,
  lg: 8,
  lgMedium: 8,
  xl: 8,
  xlSemibold: 8,
  title2: 8,
  title: 6,
  largeTitle: 6,
  display: 6,
};

/** Line height for multi-line paragraphs in a given style. */
export function lineHeight(variant: FontVariant): number {
  return Math.round((fonts[variant].fontSize ?? 14) * 1.2 + lineSpacing[variant]);
}

/** Cinzel, the display serif used by the year-in-review story. */
export const serifFont = 'Cinzel';
