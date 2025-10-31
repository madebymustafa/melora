import { darkColors } from '@/theme';

/**
 * The design shows the premium screens on a fixed dark surface in both
 * appearances: the dark theme tokens plus these extras.
 */
export const PremiumPalette = {
  ...darkColors,
  /** Screen background, slightly deeper than the dark theme background. */
  screen: '#0C0C0C',
  discountFill: '#FECDD3',
  discountText: '#BE123C',
} as const;
