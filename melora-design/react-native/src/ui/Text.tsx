import { Text, type TextProps } from 'react-native';

import { fonts, lineHeight, useColors, type FontVariant } from '@/theme';

/**
 * Text in one of the kit's type styles. Color defaults to the theme foreground.
 *
 * ```tsx
 * <AppText variant="xlSemibold">Keep Listening</AppText>
 * <AppText variant="base" color={colors.fg(0.6)} leading>{book.synopsis}</AppText>
 * ```
 */
export function AppText({
  variant = 'base',
  color,
  leading,
  style,
  ...rest
}: TextProps & {
  variant?: FontVariant;
  color?: string;
  /** Adds the style's paragraph line spacing (for multi-line text). */
  leading?: boolean;
}) {
  const colors = useColors();
  return (
    <Text
      {...rest}
      style={[fonts[variant], { color: color ?? colors.foreground }, leading && { lineHeight: lineHeight(variant) }, style]}
    />
  );
}
