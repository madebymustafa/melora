import * as Haptics from 'expo-haptics';
import { View } from 'react-native';

import { useStoredState } from '@/core/storage';
import { Appear, AppText, Motion, PressableScale, ScreenHeader, ScreenScroll } from '@/ui';
import { Radius, Spacing, useColors } from '@/theme';

import { AccountCard, AccountFootnote, AccountToggleRow } from './components';

export type NotificationSettingsScreenProps = Record<string, never>;

const KINDS = [
  { id: 'releases', title: 'New Releases' },
  { id: 'likes', title: 'Likes & Comments' },
  { id: 'friends', title: 'Friend Activity' },
  { id: 'recommendations', title: 'Book Recommendations' },
  { id: 'daily', title: 'Daily Reminders' },
  { id: 'progress', title: 'Progress & Milestones' },
  { id: 'goal', title: 'Reading Goal' },
];

/** Notification toggles in one card with a reset action. */
export function NotificationSettingsScreen(_props: NotificationSettingsScreenProps) {
  const colors = useColors();
  // Comma-separated ids of the notifications the user turned off.
  const [disabledRaw, setDisabledRaw] = useStoredState('notifications.disabled', '');
  const disabled = new Set(disabledRaw.split(',').filter(Boolean));

  const setEnabled = (id: string, isOn: boolean) => {
    const next = new Set(disabled);
    if (isOn) next.delete(id);
    else next.add(id);
    setDisabledRaw([...next].sort().join(','));
  };

  return (
    <>
      <ScreenHeader title="Notifications" />
      <ScreenScroll contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingVertical: Spacing.sm, gap: Spacing.md }}>
        <Appear delay={0}>
          <AccountCard>
            <View style={{ paddingHorizontal: Spacing.md, paddingVertical: Spacing.xxs }}>
              {KINDS.map((kind) => (
                <AccountToggleRow key={kind.id} title={kind.title} value={!disabled.has(kind.id)} onValueChange={(on) => setEnabled(kind.id, on)} />
              ))}
            </View>
          </AccountCard>
        </Appear>

        <Appear delay={Motion.stagger}>
          <View style={{ gap: Spacing.xs }}>
            <PressableScale
              onPress={() => {
                setDisabledRaw('');
                Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => {});
              }}
              accessibilityRole="button"
              pressedScale={0.98}
              style={{
                height: 48,
                paddingHorizontal: Spacing.md,
                justifyContent: 'center',
                backgroundColor: colors.card,
                borderRadius: Radius.lg,
                borderCurve: 'continuous',
                borderWidth: 0.5,
                borderColor: colors.border,
              }}>
              <AppText variant="base" color={colors.destructive}>
                Reset notification settings
              </AppText>
            </PressableScale>
            <AccountFootnote>Reset all notifications to default.</AccountFootnote>
          </View>
        </Appear>
      </ScreenScroll>
    </>
  );
}
