import { useColorScheme } from 'react-native';

import { darkColors, lightColors, type ColorTokens } from './colors';

export { darkColors, lightColors, p3, p3Hex, withAlpha, type ColorTokens } from './colors';
export { fonts, lineHeight, serifFont, type FontVariant } from './typography';

/** 4-point spacing scale (Tailwind-style, from the style guide). */
export const Spacing = { xxs: 4, xs: 8, sm: 12, md: 16, lg: 24, xl: 32, xxl: 48 } as const;

/** Corner radii. */
export const Radius = { sm: 8, md: 12, lg: 16, xl: 24, xxl: 32 } as const;

/**
 * The current color tokens. Follows the system appearance; Account → Preferences
 * can force dark or light (see `core/settings.ts`), which changes the app-wide
 * color scheme natively, so this hook and native controls stay in sync.
 */
export function useTheme(): { colors: ColorTokens; isDark: boolean } {
  const scheme = useColorScheme();
  const colors = scheme === 'light' ? lightColors : darkColors;
  return { colors, isDark: colors.isDark };
}

/** Shorthand for `useTheme().colors`. */
export function useColors(): ColorTokens {
  return useTheme().colors;
}
