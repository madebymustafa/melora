import { Appearance } from 'react-native';

import { readStored, useStoredState, writeStored } from './storage';

/** App-wide settings and onboarding flags, persisted on the device. */

export type AppearanceOption = 'system' | 'dark' | 'light';

export const SettingsKeys = {
  hasSeenWalkthrough: 'hasSeenWalkthrough',
  isSignedIn: 'isSignedIn',
  hasPersonalized: 'hasPersonalized',
  appearance: 'appearance',
} as const;

/** Applies the stored appearance (call once at startup). */
export function applyStoredAppearance() {
  applyAppearance(readStored<AppearanceOption>(SettingsKeys.appearance, 'system'));
}

function applyAppearance(option: AppearanceOption) {
  Appearance.setColorScheme(option === 'system' ? 'unspecified' : option);
}

/** Dark / light / system, set in Account → Preferences. */
export function useAppearance(): [AppearanceOption, (value: AppearanceOption) => void] {
  const [value, setValue] = useStoredState<AppearanceOption>(SettingsKeys.appearance, 'system');
  return [
    value,
    (next) => {
      setValue(next);
      applyAppearance(next);
    },
  ];
}

export function setFlag(key: keyof typeof SettingsKeys, value: boolean) {
  writeStored(SettingsKeys[key], value);
}

export function getFlag(key: keyof typeof SettingsKeys): boolean {
  return readStored(SettingsKeys[key], false);
}
