import type { MaterialColors } from '@expo/ui/jetpack-compose';
import { useColorScheme } from 'react-native';

/** Material 3 color scheme matching the design tokens, for native Compose controls. */
const dark: Partial<MaterialColors> = {
  primary: '#F3F3F3',
  onPrimary: '#000000',
  primaryContainer: '#26292D',
  onPrimaryContainer: '#FAFAFA',
  secondary: '#FAFAFA',
  onSecondary: '#121316',
  secondaryContainer: '#26292D',
  onSecondaryContainer: '#FAFAFA',
  background: '#121316',
  onBackground: '#FAFAFA',
  surface: '#121316',
  onSurface: '#FAFAFA',
  surfaceVariant: '#26292D',
  onSurfaceVariant: '#96989E',
  surfaceContainerLow: '#1C1D20',
  surfaceContainer: '#1C1D20',
  surfaceContainerHigh: '#1C1D20',
  surfaceContainerHighest: '#26292D',
  outline: '#373942',
  outlineVariant: '#373942',
};

const light: Partial<MaterialColors> = {
  primary: '#000000',
  onPrimary: '#FAFAFA',
  primaryContainer: '#E6E6E6',
  onPrimaryContainer: '#0A0A0A',
  secondary: '#0A0A0A',
  onSecondary: '#F8FAFC',
  secondaryContainer: '#E6E6E6',
  onSecondaryContainer: '#0A0A0A',
  background: '#F8FAFC',
  onBackground: '#0A0A0A',
  surface: '#F8FAFC',
  onSurface: '#0A0A0A',
  surfaceVariant: '#E6E6E6',
  onSurfaceVariant: '#6B6E75',
  surfaceContainerLow: '#FFFFFF',
  surfaceContainer: '#FFFFFF',
  surfaceContainerHigh: '#FFFFFF',
  surfaceContainerHighest: '#E6E6E6',
  outline: '#E5E5E5',
  outlineVariant: '#E5E5E5',
};

export function useMaterialColors(force?: 'light' | 'dark'): Partial<MaterialColors> {
  const scheme = useColorScheme();
  return (force ?? scheme) === 'light' ? light : dark;
}
