import { useState, type ReactNode } from 'react';
import { Share, StyleSheet, View } from 'react-native';
import Animated, { FadeIn } from 'react-native-reanimated';

import { repo } from '@/core/repository';
import { Radius, Spacing, useColors } from '@/theme';
import { Appear, AppText, KitIcon, PressableScale, ProgressBar, ScreenHeader, ScreenScroll, SegmentedControl, Sheet } from '@/ui';

import { BadgeUnlockedScreen } from './BadgeUnlockedScreen';
import { GoalCalendar } from './GoalCalendar';
import { GoalProgressHero } from './GoalProgressHero';
import { badgeSamples, type ProfileBadge } from './models';
import { BadgeArt, BadgeLabel, useTween } from './shared';
import { SetGoalSheet } from './SetGoalSheet';

export type ListeningGoalsScreenProps = Record<string, never>;

const BOOKS_FINISHED = 56;
const DAYS_REMAINING = 138;
const PERIOD_PROGRESS = 0.74;

/**
 * Listening goals with Period and Daily tabs. Period shows long-term progress toward a
 * book target, a half-arc hero and the achievement badges; Daily shows a scrolling
 * calendar of listening days.
 */
export function ListeningGoalsScreen(_props: ListeningGoalsScreenProps) {
  const colors = useColors();
  const [tab, setTab] = useState(0); // 0 = Period, 1 = Daily
  const [dailyMinutes, setDailyMinutes] = useState(repo.user.dailyGoalMinutes || 30);
  const [periodBooks, setPeriodBooks] = useState(90);
  const [periodDays, setPeriodDays] = useState(365);
  const [showSheet, setShowSheet] = useState(false);
  const [presentedBadge, setPresentedBadge] = useState<ProfileBadge | null>(null);

  const todayMinutes = Math.floor(repo.user.minutesListenedThisWeek / 5);

  const switcher = (
    <SegmentedControl options={['Period', 'Daily']} selectedIndex={tab} onChange={setTab} style={{ width: 150, height: 40 }} />
  );
  const editButton = (fullWidth: boolean) => (
    <PressableScale
      accessibilityRole="button"
      onPress={() => setShowSheet(true)}
      style={{
        height: 34,
        borderRadius: 17,
        paddingHorizontal: Spacing.md,
        backgroundColor: colors.primary,
        alignItems: 'center',
        justifyContent: 'center',
        flex: fullWidth ? 1 : undefined,
      }}>
      <AppText variant="smMedium" color={colors.primaryForeground}>
        Edit Goal
      </AppText>
    </PressableScale>
  );

  return (
    <>
      <ScreenHeader title="Listening Goals" />
      <ScreenScroll contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingBottom: Spacing.xl, gap: Spacing.md }}>
        {tab === 1 ? (
          <Animated.View key="daily" entering={FadeIn.duration(250)}>
            <GoalCard gap={Spacing.lg}>
              <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
                {switcher}
                {editButton(false)}
              </View>
              <GoalCalendar dailyGoal={dailyMinutes} todayMinutes={todayMinutes} books={repo.books} />
            </GoalCard>
          </Animated.View>
        ) : (
          <Animated.View key="period" entering={FadeIn.duration(250)} style={{ gap: Spacing.md }}>
            <GoalCard gap={Spacing.md}>
              <View style={{ alignSelf: 'flex-start' }}>{switcher}</View>
              <PeriodProgress books={periodBooks} days={periodDays} />
              <View style={{ flexDirection: 'row', gap: Spacing.sm }}>
                <PressableScale
                  accessibilityRole="button"
                  onPress={() => Share.share({ message: `I've finished ${BOOKS_FINISHED} of ${periodBooks} books this year!` }).catch(() => undefined)}
                  style={{
                    height: 34,
                    borderRadius: 17,
                    paddingHorizontal: Spacing.md,
                    borderWidth: 1,
                    borderColor: colors.border,
                    flexDirection: 'row',
                    alignItems: 'center',
                    gap: Spacing.xs,
                  }}>
                  <KitIcon name="lucide-upload" size={14} color={colors.foreground} />
                  <AppText variant="smMedium">Share</AppText>
                </PressableScale>
                {editButton(true)}
              </View>
            </GoalCard>

            <GoalProgressHero progress={PERIOD_PROGRESS} />

            <GoalCard gap={Spacing.lg}>
              <View style={{ gap: Spacing.xxs }}>
                <AppText variant="xsMedium">Achievements</AppText>
                <AppText variant="xs" color={colors.fg(0.7)}>
                  Collect badges as you read and listen.
                </AppText>
              </View>
              <BadgeGrid onOpen={setPresentedBadge} />
            </GoalCard>
          </Animated.View>
        )}
      </ScreenScroll>

      <Sheet visible={showSheet} onClose={() => setShowSheet(false)}>
        <SetGoalSheet
          initial={{ books: periodBooks, days: periodDays, minutes: dailyMinutes }}
          initialTab={tab}
          onConfirm={(v) => {
            setPeriodBooks(v.books);
            setPeriodDays(v.days);
            setDailyMinutes(v.minutes);
          }}
          onClose={() => setShowSheet(false)}
        />
      </Sheet>

      <Sheet visible={presentedBadge != null} onClose={() => setPresentedBadge(null)} detents={['large']}>
        {presentedBadge ? <BadgeUnlockedScreen badge={presentedBadge} onClose={() => setPresentedBadge(null)} /> : null}
      </Sheet>
    </>
  );
}

function GoalCard({ gap, children }: { gap: number; children: ReactNode }) {
  const colors = useColors();
  return (
    <View
      style={{
        gap,
        padding: Spacing.md,
        borderRadius: Radius.xl,
        backgroundColor: colors.card,
        borderWidth: StyleSheet.hairlineWidth,
        borderColor: colors.border,
      }}>
      {children}
    </View>
  );
}

function PeriodProgress({ books, days }: { books: number; days: number }) {
  const colors = useColors();
  const progress = useTween(PERIOD_PROGRESS, 200, 900);
  return (
    <View style={{ gap: Spacing.sm }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
          <KitIcon name="lucide-circle-dashed" size={16} color={colors.fg(0.7)} />
          <AppText variant="base" color={colors.fg(0.7)}>
            Progress
          </AppText>
        </View>
        <AppText variant="lgMedium">{`${Math.round(PERIOD_PROGRESS * 100)}%`}</AppText>
      </View>
      <ProgressBar progress={progress} tint={colors.primary} trackColor={colors.muted} />
      <View style={{ flexDirection: 'row', alignItems: 'flex-start', paddingTop: Spacing.xs }}>
        <Stat title="Book Finished" icon="lucide-book-open" value={BOOKS_FINISHED} total={books} />
        <Stat title="Days Remaining" icon="lucide-calendar" value={DAYS_REMAINING} total={days} />
      </View>
    </View>
  );
}

function Stat({ title, icon, value, total }: { title: string; icon: string; value: number; total: number }) {
  const colors = useColors();
  return (
    <View style={{ flex: 1, flexDirection: 'row', alignItems: 'flex-start', gap: Spacing.xs }}>
      <KitIcon name={icon} size={16} color={colors.fg(0.7)} />
      <View style={{ gap: Spacing.xxs }}>
        <AppText variant="xs" color={colors.fg(0.7)}>
          {title}
        </AppText>
        <AppText variant="baseMedium" color={colors.foregroundMuted}>
          <AppText variant="baseMedium">{value}</AppText>
          {`/${total}`}
        </AppText>
      </View>
    </View>
  );
}

function BadgeGrid({ onOpen }: { onOpen: (badge: ProfileBadge) => void }) {
  const rows: ProfileBadge[][] = [];
  for (let i = 0; i < badgeSamples.length; i += 3) rows.push(badgeSamples.slice(i, i + 3));
  return (
    <View style={{ gap: 28 }}>
      {rows.map((row, r) => (
        <View key={r} style={{ flexDirection: 'row', gap: Spacing.sm }}>
          {row.map((badge, c) => (
            <Appear key={badge.id} delay={(r * 3 + c) * 30} style={{ flex: 1 }}>
              <PressableScale accessibilityRole="button" accessibilityLabel={badge.name} onPress={() => onOpen(badge)} style={{ alignItems: 'center' }}>
                <BadgeArt badge={badge} size={100} />
                <View style={{ position: 'absolute', bottom: 0, left: 0, right: 0, alignItems: 'center' }}>
                  <BadgeLabel title={badge.name} />
                </View>
              </PressableScale>
            </Appear>
          ))}
        </View>
      ))}
    </View>
  );
}
