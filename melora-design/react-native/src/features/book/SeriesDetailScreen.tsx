import { LinearGradient } from 'expo-linear-gradient';
import * as Haptics from 'expo-haptics';
import { Stack } from 'expo-router';
import { StatusBar } from 'expo-status-bar';
import { useState } from 'react';
import { Platform, Share, StyleSheet, View, useWindowDimensions } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { player } from '@/core/player';
import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Spacing, lineHeight, serifFont } from '@/theme';
import { Appear, AppText, HeaderIconButton, KitIcon, KitImage, Motion, PressableScale } from '@/ui';

export type SeriesDetailScreenProps = { seriesId: string };

/** Dedicated key art and hero image per series; others use their lead cover as key art. */
const artwork: Record<string, { background: string; hero?: string }> = {
  'series-lotr': { background: 'lotr-hero-bg', hero: 'lotr-hero-ring' },
  'series-dune': { background: 'series-dune-keyart' },
};

/** "12.3k" style counts. */
function compactCount(value: number): string {
  if (value < 1000) return String(value);
  const thousands = Math.round(value / 100) / 10;
  return `${Number.isInteger(thousands) ? thousands : thousands.toFixed(1)}k`;
}

/** "A", "A and B", "A, B, and C". */
function listFormat(items: string[]): string {
  if (items.length <= 2) return items.join(' and ');
  return `${items.slice(0, -1).join(', ')}, and ${items[items.length - 1]}`;
}

const WHITE = '#FFFFFF';
const white = (a: number) => `rgba(255,255,255,${a})`;

/**
 * Full-screen series page: full-bleed artwork, title, book names, rating,
 * tags and a "Listen" call to action.
 */
export function SeriesDetailScreen({ seriesId }: SeriesDetailScreenProps) {
  const insets = useSafeAreaInsets();
  const { width, height } = useWindowDimensions();
  const [isSaved, setSaved] = useState(false);
  const series = repo.seriesById(seriesId);
  const books = series ? repo.booksByIds(series.bookIds) : [];
  const art = artwork[seriesId];
  const keyArt = art?.background ?? books[0]?.coverImage;
  const average = books.length ? books.reduce((sum, b) => sum + b.rating, 0) / books.length : 0;
  const ratingCount = books.reduce((sum, b) => sum + b.ratingCount, 0);
  const topTags = [...new Set(books.flatMap((b) => b.categoryIds).map((id) => repo.category(id)?.name).filter((n): n is string => !!n))].slice(0, 3);
  const first = books[0];
  const headerHeight = insets.top + (Platform.OS === 'ios' ? 44 : 64);

  return (
    <View style={{ flex: 1, backgroundColor: '#000000' }}>
      <StatusBar style="light" />
      <Stack.Screen
        options={{
          headerShown: true,
          title: '',
          headerTransparent: true,
          headerStyle: { backgroundColor: 'transparent' },
          headerTintColor: WHITE,
          headerRight: () => (
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
              <HeaderIconButton
                icon={isSaved ? 'heart.fill' : 'heart'}
                color={WHITE}
                accessibilityLabel={isSaved ? 'Remove from saved' : 'Save series'}
                onPress={() => {
                  setSaved((v) => !v);
                  void Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Soft);
                }}
              />
              <HeaderIconButton
                icon="square.and.arrow.up"
                color={WHITE}
                accessibilityLabel="Share"
                onPress={() => {
                  if (series) void Share.share({ message: series.title });
                }}
              />
            </View>
          ),
        }}
      />

      {/* Backdrop */}
      <View style={StyleSheet.absoluteFill} pointerEvents="none">
        {keyArt ? (
          art?.hero ? (
            <KitImage name={keyArt} contentFit="cover" style={{ width, height: (width * 793) / 401 }} />
          ) : (
            <KitImage name={keyArt} contentFit="cover" style={{ width, height }} />
          )
        ) : null}
        <LinearGradient
          colors={['rgba(0,0,0,0.35)', 'rgba(0,0,0,0.25)', '#000000']}
          locations={[0, 0.5, 0.95]}
          style={StyleSheet.absoluteFill}
        />
      </View>

      <View style={{ flex: 1, alignItems: 'center', paddingTop: headerHeight + Spacing.md }}>
        <Appear scale={0.9} offset={0} spring={Motion.pop} style={{ height: 209, width: '100%' }}>
          {art?.hero ? <KitImage name={art.hero} contentFit="contain" style={{ width: '100%', height: 209 }} /> : null}
        </Appear>

        <View style={{ alignItems: 'center', gap: Spacing.sm, paddingTop: Spacing.xs + Spacing.xxs, paddingHorizontal: Spacing.md }}>
          <Appear delay={100}>
            <AppText
              color={WHITE}
              adjustsFontSizeToFit
              minimumFontScale={0.7}
              numberOfLines={2}
              style={{ fontFamily: serifFont, fontSize: 30, fontWeight: '500', lineHeight: 42, textAlign: 'center', minHeight: 72 }}>
              {series?.title ?? ''}
            </AppText>
          </Appear>
          <Appear delay={150} style={{ paddingHorizontal: Spacing.xl + Spacing.xxs }}>
            <AppText variant="sm" color={white(0.9)} numberOfLines={2} style={{ textAlign: 'center', lineHeight: lineHeight('sm') }}>
              {listFormat(books.map((b) => b.title))}
            </AppText>
          </Appear>
          <Appear delay={200}>
            <PressableScale
              onPress={() => first && nav.reviews(first.id)}
              accessibilityRole="button"
              style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
              <KitIcon name="icon-star-filled" size={12} color={WHITE} />
              <AppText variant="xs" color={white(0.9)}>
                {average.toFixed(1)} ({compactCount(ratingCount)})
              </AppText>
              <KitIcon name="icon-chevron-right" size={12} color={white(0.9)} />
            </PressableScale>
          </Appear>
          <Appear delay={250}>
            <AppText variant="xs" color={white(0.7)}>
              {topTags.join(' • ')}
            </AppText>
          </Appear>
        </View>

        <View style={{ flex: 1 }} />

        <Appear delay={350} style={{ paddingBottom: Spacing.lg + Spacing.md + insets.bottom }}>
          <PressableScale
            accessibilityRole="button"
            onPress={() => {
              if (!first) return;
              nav.bookDetail(first.id);
              player.play(first);
            }}
            style={{
              flexDirection: 'row',
              alignItems: 'center',
              gap: Spacing.xs,
              height: 48,
              paddingHorizontal: Spacing.lg,
              borderRadius: 24,
              backgroundColor: '#F3F3F3',
            }}>
            <KitIcon name="icon-play" size={16} color="#000000" />
            <AppText variant="lgMedium" color="#000000">
              Listen
            </AppText>
          </PressableScale>
        </Appear>
      </View>
    </View>
  );
}
