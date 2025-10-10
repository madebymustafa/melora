import { NativeTabs } from 'expo-router/native-tabs';
import { useEffect } from 'react';
import { Platform, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { player, usePlayer } from '@/core/player';
import { MiniPlayer } from '@/features/player/MiniPlayer';
import { useColors } from '@/theme';

/**
 * Main navigation with the system tab bar (Liquid Glass on iOS 26+, Material 3
 * navigation bar on Android). The mini player sits above the tab bar as the
 * bottom accessory. Full-height chat screens hide both (`player.suppressMiniPlayer()`).
 *
 * iOS keeps Explore as the system search tab at the trailing edge; Android
 * uses the design's order (Home · Feed · Explore · Bookshelf · Account).
 */
export default function TabLayout() {
  const colors = useColors();
  const hasBook = usePlayer((s) => s.book != null);
  const suppressed = usePlayer((s) => s.miniPlayerSuppressionCount > 0);

  useEffect(() => {
    player.restoreLastBook();
  }, []);

  const explore = (
    <NativeTabs.Trigger name="(explore)" role={Platform.OS === 'ios' ? 'search' : undefined} disableAutomaticSearchActivation>
      <NativeTabs.Trigger.Label>Explore</NativeTabs.Trigger.Label>
      <NativeTabs.Trigger.Icon src={require('../../../assets/tabs/explore.png')} renderingMode="template" />
    </NativeTabs.Trigger>
  );

  const tabs = (
    <NativeTabs
      tintColor={colors.foreground}
      iconColor={{ default: colors.fg(0.5), selected: colors.foreground }}
      labelStyle={{ default: { color: colors.fg(0.5) }, selected: { color: colors.foreground } }}
      backgroundColor={colors.background}
      indicatorColor={colors.muted}
      rippleColor={colors.fg(0.1)}
      minimizeBehavior="onScrollDown"
      labelVisibilityMode="labeled"
      hidden={suppressed}>
      {Platform.OS === 'ios' && hasBook && !suppressed ? (
        <NativeTabs.BottomAccessory>
          <Accessory />
        </NativeTabs.BottomAccessory>
      ) : null}
      <NativeTabs.Trigger name="(home)">
        <NativeTabs.Trigger.Label>Home</NativeTabs.Trigger.Label>
        <NativeTabs.Trigger.Icon src={require('../../../assets/tabs/home.png')} renderingMode="template" />
      </NativeTabs.Trigger>
      <NativeTabs.Trigger name="(feed)">
        <NativeTabs.Trigger.Label>Feed</NativeTabs.Trigger.Label>
        <NativeTabs.Trigger.Icon src={require('../../../assets/tabs/feed.png')} renderingMode="template" />
      </NativeTabs.Trigger>
      {Platform.OS === 'android' ? explore : null}
      <NativeTabs.Trigger name="(bookshelf)">
        <NativeTabs.Trigger.Label>Bookshelf</NativeTabs.Trigger.Label>
        <NativeTabs.Trigger.Icon src={require('../../../assets/tabs/bookshelf.png')} renderingMode="template" />
      </NativeTabs.Trigger>
      <NativeTabs.Trigger name="(account)">
        <NativeTabs.Trigger.Label>Account</NativeTabs.Trigger.Label>
        <NativeTabs.Trigger.Icon src={require('../../../assets/tabs/account.png')} renderingMode="template" />
      </NativeTabs.Trigger>
      {Platform.OS === 'ios' ? explore : null}
    </NativeTabs>
  );

  if (Platform.OS === 'ios') return tabs;
  // Android has no tab bar accessory: the mini player floats above the navigation bar.
  return (
    <View style={{ flex: 1 }}>
      {tabs}
      {hasBook && !suppressed ? <FloatingMiniPlayer /> : null}
    </View>
  );
}

/** Height of the Material 3 navigation bar (without the system navigation inset). */
const ANDROID_TAB_BAR_HEIGHT = 80;

function FloatingMiniPlayer() {
  const insets = useSafeAreaInsets();
  return (
    <View style={{ position: 'absolute', left: 0, right: 0, bottom: insets.bottom + ANDROID_TAB_BAR_HEIGHT + 8 }}>
      <MiniPlayer placement="regular" />
    </View>
  );
}

function Accessory() {
  const placement = NativeTabs.BottomAccessory.usePlacement();
  return <MiniPlayer placement={placement} />;
}
