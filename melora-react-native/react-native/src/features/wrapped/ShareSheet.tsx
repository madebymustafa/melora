import { Pressable, Share, Text, View } from 'react-native';

import { Appear, AppText, Glass, KitIcon, KitImage, PressableScale } from '@/ui';
import { Spacing, useColors } from '@/theme';

import { palettes, WrappedContent, type WrappedStats } from './content';
import { withOpacity } from './components';

/** Shown when the story ends: the shareable summary card with share and replay actions. */
export function WrappedShareContent({
  stats,
  onReplay,
  onClose,
}: {
  stats: WrappedStats;
  onReplay: () => void;
  onClose: () => void;
}) {
  const colors = useColors();
  const share = () =>
    void Share.share({ title: `My ${stats.year} Wrapped`, message: stats.shareText });

  return (
    <View style={{ flex: 1, paddingHorizontal: Spacing.md }}>
      <View style={{ height: 52, flexDirection: 'row', justifyContent: 'flex-end', alignItems: 'center' }}>
        <Pressable
          onPress={onClose}
          hitSlop={10}
          accessibilityRole="button"
          accessibilityLabel="Close"
          style={({ pressed }) => ({ width: 36, height: 36, alignItems: 'center', justifyContent: 'center', opacity: pressed ? 0.5 : 1 })}>
          <KitIcon name="xmark" size={17} color={colors.foreground} />
        </Pressable>
      </View>
      <View style={{ alignItems: 'center', gap: Spacing.lg, paddingTop: Spacing.sm }}>
        <Appear delay={50} scale={0.85}>
          <View
            style={{
              width: 220,
              transform: [{ rotate: '-2deg' }],
              shadowColor: '#000000',
              shadowOpacity: 0.35,
              shadowRadius: 24,
              shadowOffset: { width: 0, height: 12 },
            }}>
            <WrappedShareCard stats={stats} />
          </View>
        </Appear>

        <Appear delay={150} style={{ alignItems: 'center', gap: Spacing.xxs }}>
          <AppText variant="title2">That{'’'}s a wrap!</AppText>
          <AppText variant="base" color={colors.foregroundMuted} style={{ textAlign: 'center' }}>
            Share your {stats.year} listening story with friends.
          </AppText>
        </Appear>

        <Appear delay={250} style={{ alignSelf: 'stretch', gap: Spacing.sm }}>
          <PressableScale
            onPress={share}
            accessibilityRole="button"
            style={{
              height: 48,
              borderRadius: 24,
              backgroundColor: colors.primary,
              flexDirection: 'row',
              alignItems: 'center',
              justifyContent: 'center',
              gap: Spacing.xs,
            }}>
            <KitIcon name="square.and.arrow.up" size={16} color={colors.primaryForeground} />
            <AppText variant="smMedium" color={colors.primaryForeground}>
              Share
            </AppText>
          </PressableScale>
          <PressableScale onPress={onReplay} accessibilityRole="button">
            <Glass interactive style={{ height: 48, borderRadius: 24, alignItems: 'center', justifyContent: 'center' }}>
              <AppText variant="smMedium">Watch again</AppText>
            </Glass>
          </PressableScale>
        </Appear>
      </View>
    </View>
  );
}

/** The story-sized summary card (intro slide palette). */
export function WrappedShareCard({ stats }: { stats: WrappedStats }) {
  const palette = palettes.intro;
  const stat = (value: string, label: string) => (
    <View style={{ flexDirection: 'row', alignItems: 'baseline', gap: Spacing.xs, paddingVertical: 2 }}>
      <Text style={{ fontSize: 22, fontWeight: '700', color: palette.ink }}>{value}</Text>
      <Text style={{ fontSize: 14, color: withOpacity(palette.ink, 0.75) }}>{label}</Text>
    </View>
  );
  return (
    <View style={{ aspectRatio: 9 / 16, padding: Spacing.lg, borderRadius: 24, overflow: 'hidden', backgroundColor: palette.background }}>
      <Text style={{ fontSize: 56, fontWeight: '800', color: palette.accent }}>{stats.year}</Text>
      <Text style={{ fontSize: 34, fontWeight: '300', color: palette.accent, marginBottom: Spacing.md }}>wrapped</Text>
      <View style={{ flexDirection: 'row', marginBottom: Spacing.md }}>
        {WrappedContent.covers.slice(0, 4).map((cover, index) => (
          <View
            key={cover}
            style={{
              flex: 1,
              aspectRatio: 0.73,
              marginLeft: index === 0 ? 0 : -18,
              transform: [{ rotate: `${(index - 2) * 5 + 2}deg` }],
              shadowColor: '#000000',
              shadowOpacity: 0.3,
              shadowRadius: 4,
              shadowOffset: { width: 0, height: 2 },
            }}>
            <View style={{ flex: 1, borderRadius: 4, overflow: 'hidden' }}>
              <KitImage name={cover} style={{ width: '100%', height: '100%' }} />
            </View>
          </View>
        ))}
      </View>
      {stat(String(stats.hours), 'hours listened')}
      {stat(String(stats.completedCount), 'books completed')}
      {stat(stats.topCategoryName, 'top genre')}
    </View>
  );
}
