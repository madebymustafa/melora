import { Stack } from 'expo-router';
import { Platform } from 'react-native';

import { useColors } from '@/theme';

/** A page sheet with its own navigation bar (title + close button). */
export default function SheetStackLayout() {
  const colors = useColors();
  return (
    <Stack
      screenOptions={{
        headerTintColor: colors.foreground,
        headerTitleStyle: { color: colors.foreground },
        headerShadowVisible: false,
        headerBackVisible: false,
        headerTransparent: Platform.OS === 'ios',
        headerStyle: Platform.OS === 'ios' ? undefined : { backgroundColor: colors.background },
        contentStyle: { backgroundColor: colors.background },
      }}
    />
  );
}
