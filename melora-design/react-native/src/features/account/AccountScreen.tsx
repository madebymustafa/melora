import * as WebBrowser from 'expo-web-browser';
import { router } from 'expo-router';
import * as Haptics from 'expo-haptics';
import { Alert, Linking, View } from 'react-native';

import { useAppState } from '@/core/appState';
import { repo } from '@/core/repository';
import { setFlag } from '@/core/settings';
import { nav } from '@/navigation/nav';
import { Appear, AppText, Avatar, KitIcon, Motion, PressableScale, ScreenHeader, ScreenScroll, VerifiedBadge } from '@/ui';
import { Spacing, p3, useColors } from '@/theme';

import { AccountCard, AccountRowLabel, Hairline } from './components';
import { PremiumBanner } from './PremiumBanner';

export type AccountScreenProps = Record<string, never>;

function ActionRow({ icon, title, badge, chevron = true, onPress }: { icon: string; title: string; badge?: number; chevron?: boolean; onPress: () => void }) {
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" pressedScale={0.98}>
      <AccountRowLabel icon={icon} title={title} badge={badge} showsChevron={chevron} />
    </PressableScale>
  );
}

/** Small "Get 35%" capsule: flat rose pill with a gift icon (the bar adds its own glass). */
function PremiumBadge({ title, onPress }: { title: string; onPress: () => void }) {
  const colors = useColors();
  const fg = colors.isDark ? p3(1, 1, 1) : p3(0.62, 0.07, 0.22);
  const bg = colors.isDark ? p3(0.89, 0.11, 0.27) : p3(0.98, 0.44, 0.52);
  return (
    <PressableScale
      onPress={onPress}
      accessibilityRole="button"
      style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs, paddingHorizontal: 6, paddingVertical: Spacing.xxs, borderRadius: 999, backgroundColor: bg }}>
      <KitIcon name="icon-gift" size={14} color={fg} />
      <AppText variant="xs" color={fg}>
        {title}
      </AppText>
    </PressableScale>
  );
}

/** Account tab root: profile header, premium banner and grouped navigation rows. */
export function AccountScreen(_props: AccountScreenProps) {
  const colors = useColors();
  const user = repo.user;
  const isPremium = useAppState((s) => s.isPremium) || user.isPremium;

  const confirmSignOut = () =>
    Alert.alert('Sign out of your account?', undefined, [
      {
        text: 'Sign Out',
        style: 'destructive',
        onPress: () => {
          Haptics.notificationAsync(Haptics.NotificationFeedbackType.Warning).catch(() => {});
          setFlag('isSignedIn', false);
          router.replace('/');
        },
      },
      { text: 'Cancel', style: 'cancel' },
    ]);

  return (
    <>
      <ScreenHeader title="Account" large right={<PremiumBadge title="Get 35%" onPress={() => nav.gift()} />} />
      <ScreenScroll contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingVertical: Spacing.sm, gap: Spacing.md }}>
        <AccountCard>
          <View style={{ padding: Spacing.md, gap: Spacing.lg }}>
            <Appear delay={0}>
              <View style={{ alignItems: 'center', gap: Spacing.xs }} accessible>
                <Avatar image={user.avatarImage} symbol={user.avatarSymbol || 'person.fill'} size={44} seed={user.name} />
                <View style={{ alignItems: 'center', gap: Spacing.xxs }}>
                  <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
                    <AppText variant="lgMedium">{user.name}</AppText>
                    <VerifiedBadge />
                  </View>
                  <AppText variant="xs" color={colors.fg(0.9)}>
                    Dostoevsky for depth, Gogol for grin.
                  </AppText>
                </View>
              </View>
            </Appear>

            <Appear delay={Motion.stagger}>
              <PremiumBanner isPremium={isPremium} onPress={() => nav.premium()} />
            </Appear>

            <View style={{ gap: Spacing.xxs }}>
              <Appear delay={Motion.stagger * 2}>
                <View style={{ gap: Spacing.xxs }}>
                  <ActionRow icon="user-round" title="Profile" onPress={() => nav.profile()} />
                  <ActionRow icon="settings" title="Account" onPress={() => nav.accountDetail()} />
                  <ActionRow icon="goal" title="Listening Goals" onPress={() => nav.goals()} />
                  <ActionRow icon="trophy" title="Leaderboards" onPress={() => nav.leaderboards()} />
                  <ActionRow icon="star" title="My Reviews" onPress={() => nav.myReviews()} />
                  <ActionRow icon="baby" title="Kids Mode" onPress={() => nav.kidsMode()} />
                  <ActionRow icon="mail" title="Messages" badge={3} onPress={() => nav.messages()} />
                  <ActionRow icon="settings-2" title="Preferences" onPress={() => nav.preferences()} />
                  <ActionRow icon="bell-ring" title="Notifications" onPress={() => nav.notificationSettings()} />
                </View>
              </Appear>
              <Appear delay={Motion.stagger * 3}>
                <View style={{ gap: Spacing.xxs }}>
                  <Hairline style={{ marginLeft: 36, marginVertical: Spacing.sm }} />
                  <ActionRow icon="shield" title="Privacy" onPress={() => WebBrowser.openBrowserAsync('https://example.com/privacy')} />
                  <ActionRow icon="life-buoy" title="Support" onPress={() => Linking.openURL('mailto:support@example.com')} />
                  <ActionRow icon="message-square-quote" title="Send Feedback" chevron={false} onPress={() => nav.feedback()} />
                  <ActionRow icon="scroll-text" title="Terms of Use" onPress={() => WebBrowser.openBrowserAsync('https://example.com/terms')} />
                </View>
              </Appear>
            </View>
          </View>
        </AccountCard>

        <Appear delay={Motion.stagger * 4}>
          <View style={{ alignItems: 'center' }}>
            <PressableScale
              onPress={confirmSignOut}
              accessibilityRole="button"
              style={{ height: 40, paddingHorizontal: Spacing.lg, flexDirection: 'row', alignItems: 'center', gap: Spacing.xs, opacity: 0.45 }}>
              <KitIcon name="lucide-log-out" size={14} color={colors.foreground} />
              <AppText variant="smMedium">Log out</AppText>
            </PressableScale>
          </View>
        </Appear>
      </ScreenScroll>
    </>
  );
}
