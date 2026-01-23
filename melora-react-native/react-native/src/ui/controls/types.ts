import type { ColorValue, StyleProp, ViewStyle } from 'react-native';

/**
 * Native platform controls: SwiftUI on iOS, Jetpack Compose (Material 3) on
 * Android, rendered through `@expo/ui`. Never draw toggles, sliders or
 * progress bars by hand.
 */

export type SwitchProps = {
  colorScheme?: 'light' | 'dark';
  value: boolean;
  onValueChange: (value: boolean) => void;
  disabled?: boolean;
  /** On-state tint (defaults to the theme foreground, like the other platform versions). */
  tint?: ColorValue;
};

export type SliderProps = {
  /** Force a color scheme (e.g. 'dark' on screens with a fixed dark background). */
  colorScheme?: 'light' | 'dark';
  value: number;
  onValueChange: (value: number) => void;
  /** Called when the user lifts the finger. */
  onSlidingComplete?: (value: number) => void;
  min?: number;
  max?: number;
  /** Step between values (e.g. 5 → 0, 5, 10…). */
  step?: number;
  /** Active track / thumb tint (defaults to the theme foreground). */
  tint?: ColorValue;
  style?: StyleProp<ViewStyle>;
};

export type SegmentedControlProps = {
  colorScheme?: 'light' | 'dark';
  options: string[];
  selectedIndex: number;
  onChange: (index: number) => void;
  style?: StyleProp<ViewStyle>;
};

export type ProgressBarProps = {
  colorScheme?: 'light' | 'dark';
  /** 0…1 */
  progress: number;
  tint?: ColorValue;
  /** Unfilled track color (Android; iOS uses the system track). */
  trackColor?: ColorValue;
  style?: StyleProp<ViewStyle>;
};
