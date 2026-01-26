import { Stack } from 'expo-router';
import type { ComponentRef, ReactNode, Ref } from 'react';
import { Platform, ScrollView, type ScrollViewProps } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { usePlayer } from '@/core/player';
import { useColors } from '@/theme';

/**
 * Native navigation bar options for the current screen (a native stack header:
 * UINavigationBar on iOS, a Material top app bar on Android).
 *
 * ```tsx
 * <ScreenHeader title="Notifications" right={<HeaderIconButton icon="xmark" onPress={onClose} />} />
 * <ScreenHeader title="Bookshelf" large />      // large collapsing title (iOS)
 * <ScreenHeader hidden />                       // custom chrome, no bar
 * ```
 *
 * Toolbar buttons get no glass of their own: on iOS 26 the system draws it.
 */
export function ScreenHeader({
  title = '',
  large = false,
  hidden = false,
  right,
  left,
}: {
  title?: string;
  /** Large title that collapses into the bar on scroll (iOS). */
  large?: boolean;
  hidden?: boolean;
  right?: ReactNode;
  left?: ReactNode;
}) {
  return (
    <Stack.Screen
      options={{
        headerShown: !hidden,
        title,
        headerLargeTitle: Platform.OS === 'ios' && large,
        headerRight: right ? () => right : undefined,
        headerLeft: left ? () => left : undefined,
      }}
    />
  );
}

/**
 * The standard scroll container of a screen: theme background, content that
 * scrolls under the transparent navigation bar (iOS) and room at the bottom for
 * the tab bar and the mini player.
 */
export function ScreenScroll({
  style,
  contentContainerStyle,
  children,
  ref,
  ...rest
}: ScrollViewProps & { children?: ReactNode; ref?: Ref<ComponentRef<typeof ScrollView>> }) {
  const colors = useColors();
  const bottom = useContentBottomInset();
  return (
    <ScrollView
      ref={ref}
      contentInsetAdjustmentBehavior="automatic"
      showsVerticalScrollIndicator={false}
      keyboardDismissMode="interactive"
      {...rest}
      style={[{ flex: 1, backgroundColor: colors.background }, style]}
      contentContainerStyle={[{ paddingBottom: bottom }, contentContainerStyle]}>
      {children}
    </ScrollView>
  );
}

/**
 * Extra bottom padding for scroll content inside the tabs, so the last row can
 * scroll above the mini player. iOS insets scroll views for the tab bar itself.
 */
export function useContentBottomInset(): number {
  const miniPlayer = useAndroidMiniPlayerSpace();
  return 24 + miniPlayer;
}

/** Room taken by the floating mini player on Android (iOS hosts it in the tab bar). */
function useAndroidMiniPlayerSpace(): number {
  const visible = usePlayer((s) => s.book != null && s.miniPlayerSuppressionCount === 0);
  return Platform.OS === 'android' && visible ? 72 : 0;
}

/**
 * Bottom padding for content pinned to the bottom of a non-scrolling screen
 * inside the tabs (buttons, composers), so it stays above the tab bar and the
 * mini player. On iOS the safe area includes the tab bar; on Android the tab
 * content already ends above the navigation bar.
 */
export function useBottomBarInset(extra = 8): number {
  const insets = useSafeAreaInsets();
  const miniPlayer = useAndroidMiniPlayerSpace();
  return (Platform.OS === 'ios' ? insets.bottom : miniPlayer) + extra;
}
