import { useMemo, useState } from 'react';
import { StyleSheet, View } from 'react-native';

import { repo } from '@/core/repository';
import { p3, Spacing, useColors } from '@/theme';
import { Appear, AnimatedLaurel, AppText, HeaderIconButton, KitIcon, Motion, ScreenHeader, ScreenScroll, SegmentedControl } from '@/ui';

import { leaderboardEntries, leaderboardPeriods, type LeaderboardEntry } from './models';
import { ActionMenu, MedalShape, ProfileAvatar, Rise, shareText } from './shared';

export type LeaderboardsScreenProps = Record<string, never>;

/** Listening-time ranking with a period switcher, a top-3 podium and a list that includes the current user. */
export function LeaderboardsScreen(_props: LeaderboardsScreenProps) {
  const [periodIndex, setPeriodIndex] = useState(0);
  const [menu, setMenu] = useState(false);
  const period = leaderboardPeriods[periodIndex];
  const entries = useMemo(() => leaderboardEntries(period.id, repo.user), [period.id]);
  const rank = entries.findIndex((e) => e.isCurrentUser) + 1;
  const me = entries.find((e) => e.isCurrentUser);

  return (
    <>
      <ScreenHeader
        title={'Leaderboards \u{1F3C6}'}
        right={<HeaderIconButton icon="icon-ellipsis-vertical" onPress={() => setMenu(true)} accessibilityLabel="More" />}
      />
      <ScreenScroll contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingBottom: Spacing.xl, gap: Spacing.lg }}>
        <Appear>
          <SegmentedControl
            options={leaderboardPeriods.map((p) => p.title)}
            selectedIndex={periodIndex}
            onChange={setPeriodIndex}
            style={{ height: 40 }}
          />
        </Appear>

        {entries.length >= 3 ? <Podium key={period.id} first={entries[0]} second={entries[1]} third={entries[2]} /> : null}

        <View style={{ gap: Spacing.xxs }}>
          {entries.slice(3).map((entry, index) => (
            <Appear key={`${period.id}-${entry.id}`} delay={Motion.stagger * Math.min(index, 6)} offset={20}>
              <Row rank={index + 4} entry={entry} />
            </Appear>
          ))}
        </View>
      </ScreenScroll>
      <ActionMenu
        visible={menu}
        onClose={() => setMenu(false)}
        actions={[
          {
            label: 'Share My Rank',
            icon: 'square.and.arrow.up',
            onPress: () =>
              shareText(`I'm #${rank} on the leaderboard ${period.title.toLowerCase()} with ${me?.hours ?? 0} hours of listening!`),
          },
        ]}
      />
    </>
  );
}

function Podium({ first, second, third }: { first: LeaderboardEntry; second: LeaderboardEntry; third: LeaderboardEntry }) {
  return (
    <View style={{ flexDirection: 'row', alignItems: 'flex-end', paddingTop: Spacing.md }}>
      <PodiumColumn entry={second} rank={2} avatar={70} />
      <PodiumColumn entry={first} rank={1} avatar={84} lift />
      <PodiumColumn entry={third} rank={3} avatar={70} />
    </View>
  );
}

function PodiumColumn({ entry, rank, avatar, lift }: { entry: LeaderboardEntry; rank: number; avatar: number; lift?: boolean }) {
  const colors = useColors();
  const color =
    rank === 1
      ? colors.isDark ? p3(1.0, 0.65, 0.05) : p3(0.96, 0.6, 0.02)
      : rank === 2
        ? colors.isDark ? p3(0.1, 0.78, 0.55) : p3(0.05, 0.7, 0.48)
        : colors.isDark ? p3(0.6, 0.38, 1.0) : p3(0.52, 0.3, 0.95);
  const stage = avatar + 6;
  const seal = rank === 1 ? 40 : 34;
  return (
    <View style={{ flex: 1, alignItems: 'center', gap: 6, transform: [{ translateY: lift ? -14 : 0 }] }}>
      <View style={{ width: stage, height: stage }}>
        {rank === 1 ? (
          <View
            pointerEvents="none"
            style={{
              position: 'absolute',
              top: avatar * 0.12,
              left: -avatar,
              right: -avatar,
              height: stage,
              flexDirection: 'row',
              alignItems: 'center',
              justifyContent: 'center',
              gap: avatar * 0.62,
            }}>
            <AnimatedLaurel side="leading" color={color} height={avatar * 0.62} delay={300} />
            <AnimatedLaurel side="trailing" color={color} height={avatar * 0.62} delay={300} />
          </View>
        ) : null}

        <Rise delay={120 + rank * 80}>
          <View style={{ width: stage, height: stage, borderRadius: stage / 2, borderWidth: 2.5, borderColor: color, alignItems: 'center', justifyContent: 'center' }}>
            <ProfileAvatar symbol={entry.symbol} image={entry.image} size={avatar} />
          </View>
        </Rise>

        <View
          style={{
            position: 'absolute',
            left: stage / 2 + avatar * 0.42 - seal / 2,
            top: stage / 2 - avatar * 0.4 - seal / 2,
            width: seal,
            height: seal,
            alignItems: 'center',
            justifyContent: 'center',
          }}>
          <MedalShape size={seal} color={color} lobes={8} />
          <AppText style={{ color: '#FFFFFF', fontSize: rank === 1 ? 17 : 14, fontWeight: '700' }}>{`#${rank}`}</AppText>
        </View>

        <View
          pointerEvents="none"
          style={{ position: 'absolute', left: -30, right: -30, top: stage / 2 + avatar / 2 + 4 - 12, alignItems: 'center' }}>
          <View
            style={{
              paddingHorizontal: Spacing.xs,
              paddingVertical: 4,
              borderRadius: 12,
              backgroundColor: colors.elevated,
              borderWidth: StyleSheet.hairlineWidth,
              borderColor: colors.border,
            }}>
            <AppText variant="xsMedium" color={colors.fg(0.8)}>{`${entry.hours} hours`}</AppText>
          </View>
        </View>
      </View>
      <AppText variant="baseMedium" numberOfLines={1} adjustsFontSizeToFit minimumFontScale={0.8} style={{ paddingTop: Spacing.sm, maxWidth: '100%' }}>
        {entry.name}
      </AppText>
    </View>
  );
}

function Row({ rank, entry }: { rank: number; entry: LeaderboardEntry }) {
  const colors = useColors();
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm, paddingHorizontal: Spacing.sm, paddingVertical: Spacing.xs }}>
      <View style={{ width: 44, height: 44, alignItems: 'center', justifyContent: 'center' }}>
        <MedalShape size={44} color={colors.isDark ? p3(0.99, 0.82, 0.25) : p3(0.99, 0.78, 0.2)} lobes={8} />
        <AppText variant="smMedium" color="#422006">{`#${rank}`}</AppText>
      </View>
      <View style={{ flex: 1, gap: 2 }}>
        <AppText variant="baseMedium">{entry.name}</AppText>
        <AppText variant="sm" color={colors.foregroundMuted}>{`${entry.hours} hours`}</AppText>
      </View>
      <Change change={entry.change} />
      <ProfileAvatar symbol={entry.symbol} image={entry.image} size={48} />
    </View>
  );
}

function Change({ change }: { change: number }) {
  const colors = useColors();
  if (change === 0) {
    return (
      <AppText variant="sm" color={colors.foregroundMuted}>
        {'—'}
      </AppText>
    );
  }
  return (
    <View style={{ alignItems: 'center', gap: 2 }}>
      <AppText variant="sm">{Math.abs(change)}</AppText>
      <KitIcon name={change > 0 ? 'chevron.up' : 'chevron.down'} size={11} color={change > 0 ? colors.successBright : colors.destructive} />
    </View>
  );
}
