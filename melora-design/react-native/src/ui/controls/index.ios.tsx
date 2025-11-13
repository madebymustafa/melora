import { Host, Picker, ProgressView, Slider, Text, Toggle } from '@expo/ui/swift-ui';
import { labelsHidden, pickerStyle, tag, tint } from '@expo/ui/swift-ui/modifiers';
import { useRef } from 'react';

import { useColors } from '@/theme';

import type { ProgressBarProps, SegmentedControlProps, SliderProps, SwitchProps } from './types';

export type { ProgressBarProps, SegmentedControlProps, SliderProps, SwitchProps } from './types';

/** Native toggle (SwiftUI `Toggle`). */
export function AppSwitch({ value, onValueChange, disabled, colorScheme, tint: color }: SwitchProps) {
  const colors = useColors();
  return (
    <Host colorScheme={colorScheme} matchContents>
      <Toggle
        isOn={value}
        onIsOnChange={disabled ? undefined : onValueChange}
        modifiers={[labelsHidden(), tint((color as string) ?? colors.foreground)]}
      />
    </Host>
  );
}

/** Native slider (SwiftUI `Slider`). Fills the available width. */
export function AppSlider({ value, onValueChange, onSlidingComplete, min = 0, max = 1, step, colorScheme, tint: color, style }: SliderProps) {
  const colors = useColors();
  const latest = useRef(value);
  return (
    <Host colorScheme={colorScheme} matchContents={{ vertical: true }} style={[{ width: '100%' }, style]}>
      <Slider
        value={value}
        min={min}
        max={max}
        step={step}
        onValueChange={(v) => {
          latest.current = v;
          onValueChange(v);
        }}
        onEditingChanged={(editing) => {
          if (!editing) onSlidingComplete?.(latest.current);
        }}
        modifiers={[tint((color as string) ?? colors.foreground)]}
      />
    </Host>
  );
}

/** Native segmented control (SwiftUI `Picker` with the segmented style). */
export function SegmentedControl({ options, selectedIndex, onChange, colorScheme, style }: SegmentedControlProps) {
  return (
    <Host colorScheme={colorScheme} style={[{ height: 32, width: '100%' }, style]}>
      <Picker
        selection={selectedIndex}
        onSelectionChange={(i: number) => onChange(i)}
        modifiers={[pickerStyle('segmented')]}>
        {options.map((option, i) => (
          <Text key={option} modifiers={[tag(i)]}>
            {option}
          </Text>
        ))}
      </Picker>
    </Host>
  );
}

/** Native linear progress bar (SwiftUI `ProgressView`). */
export function ProgressBar({ progress, colorScheme, tint: color, style }: ProgressBarProps) {
  const colors = useColors();
  return (
    <Host colorScheme={colorScheme} matchContents={{ vertical: true }} style={[{ width: '100%' }, style]}>
      <ProgressView
        value={Math.min(1, Math.max(0, progress))}
        modifiers={[tint((color as string) ?? colors.foreground)]}
      />
    </Host>
  );
}
