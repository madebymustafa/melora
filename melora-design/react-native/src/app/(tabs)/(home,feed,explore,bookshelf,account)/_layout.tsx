import { Stack } from 'expo-router';
import { Platform } from 'react-native';

import { useColors } from '@/theme';

/**
 * Every tab has its own stack with the same set of screens, so any screen can
 * open a book, author, narrator, series or category from anywhere in a tab
 * (see `navigation/nav.ts`). The anchors pick each tab's root screen.
 */
export const unstable_settings = {
  anchor: 'home',
  feed: { anchor: 'feed' },
  explore: { anchor: 'explore' },
  bookshelf: { anchor: 'bookshelf' },
  account: { anchor: 'account' },
};

export default function TabStackLayout() {
  const colors = useColors();
  return (
    <Stack
      screenOptions={{
        headerTintColor: colors.foreground,
        headerTitleStyle: { color: colors.foreground },
        headerLargeTitleStyle: { color: colors.foreground },
        headerBackButtonDisplayMode: 'minimal',
        headerShadowVisible: false,
        headerLargeTitleShadowVisible: false,
        contentStyle: { backgroundColor: colors.background },
        // iOS: content scrolls under the bar with the system scroll-edge effect.
        headerTransparent: Platform.OS === 'ios',
        scrollEdgeEffects: { top: 'soft' },
        headerStyle: Platform.OS === 'ios' ? undefined : { backgroundColor: colors.background },
      }}
    />
  );
}
