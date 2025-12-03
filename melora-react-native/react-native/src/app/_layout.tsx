import { DarkTheme, DefaultTheme, Stack, ThemeProvider } from 'expo-router';
import * as SplashScreen from 'expo-splash-screen';
import { StatusBar } from 'expo-status-bar';
import { useEffect } from 'react';
import { LogBox, Platform, StatusBar as RNStatusBar } from 'react-native';
import { GestureHandlerRootView } from 'react-native-gesture-handler';

import { applyStoredAppearance } from '@/core/settings';
import { useTheme } from '@/theme';

applyStoredAppearance();
// Performance hints about shadows on translucent (glass) views are expected.
LogBox.ignoreLogs(['(ADVICE)', 'Sending `onAnimatedValueUpdate`']);
SplashScreen.preventAutoHideAsync().catch(() => {});

/** Deep links to a presentation (player, story, sheets…) open it over the main tabs. */
export const unstable_settings = { anchor: '(tabs)' };

/** Full-screen presentation (SwiftUI `.fullScreenCover`). */
const cover = {
  presentation: Platform.OS === 'ios' ? 'fullScreenModal' : 'modal',
  animation: 'slide_from_bottom',
  gestureEnabled: Platform.OS === 'ios',
} as const;

/** Large sheet with its own navigation bar (SwiftUI `.sheet` + `NavigationStack`). */
const pageSheet = {
  presentation: Platform.OS === 'ios' ? 'pageSheet' : 'modal',
  animation: Platform.OS === 'ios' ? undefined : 'slide_from_bottom',
} as const;

/** On Android the sheet is full screen (edge to edge), so its content starts below the status bar. */
const sheetContent = Platform.OS === 'android' ? { paddingTop: RNStatusBar.currentHeight ?? 24 } : undefined;

export default function RootLayout() {
  const { colors, isDark } = useTheme();

  useEffect(() => {
    SplashScreen.hideAsync().catch(() => {});
  }, []);

  const base = isDark ? DarkTheme : DefaultTheme;
  const navTheme = {
    ...base,
    colors: {
      ...base.colors,
      primary: colors.foreground,
      background: colors.background,
      card: colors.background,
      text: colors.foreground,
      border: colors.border,
    },
  };

  return (
    <GestureHandlerRootView style={{ flex: 1, backgroundColor: colors.background }}>
      <ThemeProvider value={navTheme}>
        <StatusBar style={isDark ? 'light' : 'dark'} />
        <Stack screenOptions={{ headerShown: false, contentStyle: { backgroundColor: colors.background } }}>
          <Stack.Screen name="index" />
          <Stack.Screen name="(tabs)" options={{ animation: 'fade' }} />
          <Stack.Screen name="dev/index" options={{ headerShown: true, title: 'Screens' }} />
          <Stack.Screen name="dev/[id]" options={{ ...pageSheet, contentStyle: [{ backgroundColor: colors.background }, sheetContent] }} />
          <Stack.Screen name="player" options={{ ...cover, statusBarStyle: 'light' }} />
          <Stack.Screen name="premium" options={{ ...cover, statusBarStyle: 'light' }} />
          <Stack.Screen name="purchase-success" options={{ ...cover, animation: 'fade', statusBarStyle: 'light' }} />
          <Stack.Screen name="wrapped" options={{ ...cover, gestureEnabled: false, statusBarStyle: 'light' }} />
          <Stack.Screen name="write-review/[bookId]" options={cover} />
          <Stack.Screen name="app-rating" options={{ presentation: 'transparentModal', animation: 'fade' }} />
          <Stack.Screen name="finished/[bookId]" options={{ ...cover, statusBarStyle: 'light' }} />
          <Stack.Screen name="notifications" options={pageSheet} />
          <Stack.Screen name="feedback" options={pageSheet} />
          <Stack.Screen name="gift" options={{ ...pageSheet, contentStyle: [{ backgroundColor: colors.background }, sheetContent] }} />
          <Stack.Screen name="choose-narrator/[bookId]" options={{ ...pageSheet, contentStyle: [{ backgroundColor: colors.background }, sheetContent] }} />
          <Stack.Screen name="badge" options={{ ...pageSheet, contentStyle: [{ backgroundColor: colors.background }, sheetContent] }} />
        </Stack>
      </ThemeProvider>
    </GestureHandlerRootView>
  );
}
