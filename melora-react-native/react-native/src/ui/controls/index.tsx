import {
  Host,
  LinearProgressIndicator,
  SegmentedButton,
  SingleChoiceSegmentedButtonRow,
  Slider,
  Switch,
  Text,
} from '@expo/ui/jetpack-compose';
import { useRef } from 'react';

import { darkColors, lightColors, useColors } from '@/theme';
import { useMaterialColors } from './materialColors';

import type { ProgressBarProps, SegmentedControlProps, SliderProps, SwitchProps } from './types';

export type { ProgressBarProps, SegmentedControlProps, SliderProps, SwitchProps } from './types';

/** Native Material 3 switch (Jetpack Compose). */
export function AppSwitch({ value, onValueChange, disabled, colorScheme, tint }: SwitchProps) {
  const material = useMaterialColors(colorScheme);
  return (
    <Host colorScheme={colorScheme} matchContents colorOverrides={material}>
      <Switch
        value={value}
        enabled={!disabled}
        onCheckedChange={onValueChange}
        colors={tint ? { checkedTrackColor: tint, checkedBorderColor: tint } : undefined}
      />
    </Host>
  );
}

/** Native Material 3 slider (Jetpack Compose). Fills the available width. */
export function AppSlider({ value, onValueChange, onSlidingComplete, min = 0, max = 1, step, colorScheme, tint, style }: SliderProps) {
  const themeColors = useColors();
  const colors = colorScheme ? (colorScheme === 'dark' ? darkColors : lightColors) : themeColors;
  const material = useMaterialColors(colorScheme);
  const latest = useRef(value);
  const steps = step ? Math.max(0, Math.round((max - min) / step) - 1) : 0;
  const color = tint ?? colors.foreground;
  return (
    <Host colorScheme={colorScheme} matchContents={{ vertical: true }} style={[{ width: '100%' }, style]} colorOverrides={material}>
      <Slider
        value={value}
        min={min}
        max={max}
        steps={steps}
        colors={{ thumbColor: color, activeTrackColor: color, inactiveTrackColor: colors.muted, activeTickColor: 'transparent', inactiveTickColor: 'transparent' }}
        onValueChange={(v) => {
          latest.current = v;
          onValueChange(v);
        }}
        onValueChangeFinished={() => onSlidingComplete?.(latest.current)}
      />
    </Host>
  );
}

/** Native Material 3 segmented buttons (Jetpack Compose). */
export function SegmentedControl({ options, selectedIndex, onChange, colorScheme, style }: SegmentedControlProps) {
  const material = useMaterialColors(colorScheme);
  return (
    <Host colorScheme={colorScheme} matchContents={{ vertical: true }} style={[{ width: '100%' }, style]} colorOverrides={material}>
      <SingleChoiceSegmentedButtonRow>
        {options.map((option, i) => (
          <SegmentedButton key={option} selected={i === selectedIndex} onClick={() => onChange(i)}>
            <SegmentedButton.Label>
              <Text maxLines={1} softWrap={false} overflow="ellipsis" style={{ fontSize: options.length > 3 ? 12 : 14 }}>
                {option}
              </Text>
            </SegmentedButton.Label>
          </SegmentedButton>
        ))}
      </SingleChoiceSegmentedButtonRow>
    </Host>
  );
}

/** Native Material 3 linear progress indicator (Jetpack Compose). */
export function ProgressBar({ progress, colorScheme, tint, trackColor, style }: ProgressBarProps) {
  const themeColors = useColors();
  const colors = colorScheme ? (colorScheme === 'dark' ? darkColors : lightColors) : themeColors;
  return (
    <Host colorScheme={colorScheme} matchContents={{ vertical: true }} style={[{ width: '100%' }, style]}>
      <LinearProgressIndicator
        progress={Math.min(1, Math.max(0, progress))}
        color={tint ?? colors.foreground}
        trackColor={trackColor ?? colors.muted}
        gapSize={0}
        drawStopIndicator={{ stopSize: 0 }}
      />
    </Host>
  );
}
