import type { ReactNode } from 'react';
import { Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Appear, AppText, KitImage, Motion } from '@/ui';
import { fonts, Spacing } from '@/theme';

import { palettes, WrappedContent, type WrappedPalette, type WrappedSlide, type WrappedStats } from './content';
import { withOpacity, WrappedLaurelTitle, WrappedRankedList, WrappedRankSeal, WrappedShareButton, WrappedWave } from './components';

/** Renders one Wrapped slide on its flat color; content stays inside the safe area. */
export function WrappedSlideView({ slide, stats }: { slide: WrappedSlide; stats: WrappedStats }) {
  const insets = useSafeAreaInsets();
  const palette = palettes[slide];
  let content: ReactNode;
  switch (slide) {
    case 'intro':
      content = <IntroSlide stats={stats} palette={palette} />;
      break;
    case 'topShelf':
      content = <TopShelfSlide stats={stats} palette={palette} />;
      break;
    case 'authors':
      content = <AuthorsSlide stats={stats} palette={palette} />;
      break;
    case 'genres':
      content = <RankedSlide title="Top Genres" rows={WrappedContent.genres} stats={stats} palette={palette} />;
      break;
    case 'narrators':
      content = <RankedSlide title="Top Narrators" rows={WrappedContent.narrators} stats={stats} palette={palette} />;
      break;
    case 'badges':
      content = <BadgesSlide stats={stats} palette={palette} />;
      break;
  }
  return (
    <View style={{ flex: 1, backgroundColor: palette.background, paddingTop: insets.top, paddingBottom: insets.bottom }}>
      {content}
    </View>
  );
}

/** Shared layout: content area below the header with a footer pinned to the bottom. */
function SlideFrame({ children, footer }: { children: ReactNode; footer?: ReactNode }) {
  return (
    <View style={{ flex: 1, paddingTop: 70 }}>
      <View style={{ flex: 1 }}>{children}</View>
      {footer ? <View style={{ paddingHorizontal: Spacing.lg, paddingBottom: Spacing.md }}>{footer}</View> : null}
    </View>
  );
}

type SlideProps = { stats: WrappedStats; palette: WrappedPalette };

// MARK: - 1 · Intro

function IntroSlide({ stats, palette }: SlideProps) {
  return (
    <SlideFrame>
      <View style={{ flex: 1, paddingHorizontal: Spacing.lg, paddingTop: 130, justifyContent: 'center', gap: Spacing.xs }}>
        <Appear delay={50}>
          <Text style={{ fontSize: 88, fontWeight: '800', color: palette.accent }}>{stats.year}</Text>
        </Appear>
        <Appear delay={120} style={{ alignSelf: 'flex-start', marginBottom: Spacing.sm }}>
          <Text style={{ fontSize: 56, fontWeight: '300', color: palette.accent }}>wrapped</Text>
          <WrappedWave color="#F9A8D4" style={{ position: 'absolute', left: 0, right: 0, bottom: -10 }} />
        </Appear>
        <Appear delay={200}>
          <AppText variant="title2" color={palette.ink}>
            A Year of Listening
          </AppText>
        </Appear>
        <Appear delay={280}>
          <Text style={{ fontSize: 18, color: withOpacity(palette.ink, 0.95) }}>
            From epic adventures to timeless classics, here{'’'}s your {stats.year} listening journey.
          </Text>
        </Appear>
      </View>
    </SlideFrame>
  );
}

// MARK: - 2 · Top shelf

function TopShelfSlide({ stats, palette }: SlideProps) {
  const rows = [WrappedContent.covers.slice(0, 3), WrappedContent.covers.slice(3, 6)];
  return (
    <SlideFrame footer={<WrappedShareButton text={stats.shareText} />}>
      <View style={{ flex: 1, justifyContent: 'center', paddingHorizontal: Spacing.lg + Spacing.xs, paddingBottom: 40, gap: Spacing.md }}>
        <View style={{ gap: 8 }}>
          {rows.map((row, r) => (
            <View key={r} style={{ flexDirection: 'row', gap: 8 }}>
              {row.map((cover, c) => (
                <Appear key={cover} delay={50 + (r * 3 + c) * Motion.stagger} style={{ flex: 1 }}>
                  <View
                    style={{
                      aspectRatio: 0.73,
                      borderRadius: 6,
                      backgroundColor: palette.surface,
                      shadowColor: '#000000',
                      shadowOpacity: 0.12,
                      shadowRadius: 4,
                      shadowOffset: { width: 0, height: 2 },
                    }}>
                    <View style={{ flex: 1, borderRadius: 6, overflow: 'hidden' }}>
                      <KitImage name={cover} style={{ width: '100%', height: '100%' }} contentFit="cover" />
                    </View>
                  </View>
                </Appear>
              ))}
            </View>
          ))}
        </View>
        <Appear delay={400} style={{ gap: Spacing.xs }}>
          <Text style={{ fontSize: 20, fontWeight: '700', color: palette.ink }}>Russian Classics Addict</Text>
          <Text style={{ fontSize: 18, color: withOpacity(palette.ink, 0.85) }}>
            You completed {stats.completedCount} Russian novels this year. Heavy, deep, unforgettable.
          </Text>
        </Appear>
      </View>
    </SlideFrame>
  );
}

// MARK: - 3 · Authors

function AuthorsSlide({ stats, palette }: SlideProps) {
  const top = WrappedContent.topAuthor;
  const rows = [WrappedContent.authors.slice(0, 3), WrappedContent.authors.slice(3, 6)];
  return (
    <SlideFrame footer={<WrappedShareButton text={stats.shareText} />}>
      <View style={{ alignItems: 'center', gap: Spacing.md + Spacing.xxs }}>
        <WrappedLaurelTitle title="Top Authors" ink={palette.ink} style={{ marginTop: 40 }} />
        <Appear delay={100} style={{ alignItems: 'center', gap: Spacing.xs, marginTop: Spacing.xs }}>
          <View style={{ width: 112, height: 112 }}>
            <View style={{ width: 112, height: 112, borderRadius: 56, overflow: 'hidden', borderWidth: 2, borderColor: palette.ink }}>
              <KitImage name={top.image} style={{ width: '100%', height: '100%' }} />
            </View>
            <View style={{ position: 'absolute', top: -8, right: -10 }}>
              <WrappedRankSeal rank={1} fill={palette.accent} ink="rgba(0,0,0,0.8)" size={44} />
            </View>
          </View>
          <Text style={{ width: 130, fontSize: 20, fontWeight: '700', color: palette.ink, textAlign: 'center' }}>{top.name}</Text>
        </Appear>

        <View
          style={{
            alignSelf: 'stretch',
            marginHorizontal: Spacing.md,
            paddingHorizontal: Spacing.md,
            paddingVertical: Spacing.lg,
            borderRadius: 24,
            backgroundColor: palette.surface,
            gap: 14,
          }}>
          {rows.map((row, r) => (
            <View key={r} style={{ flexDirection: 'row', gap: 12 }}>
              {row.map((author, c) => (
                <Appear key={author.name} delay={250 + (r * 3 + c) * Motion.stagger} style={{ flex: 1, alignItems: 'center', gap: Spacing.xs }}>
                  <View style={{ width: 64, height: 64 }}>
                    <View style={{ width: 64, height: 64, borderRadius: 32, overflow: 'hidden', borderWidth: 1.5, borderColor: palette.ink }}>
                      <KitImage name={author.image} style={{ width: '100%', height: '100%' }} />
                    </View>
                    <View style={{ position: 'absolute', bottom: -8, left: 20 }}>
                      <WrappedRankSeal rank={r * 3 + c + 2} fill={palette.accent} ink="rgba(0,0,0,0.8)" size={24} />
                    </View>
                  </View>
                  <Text numberOfLines={2} style={{ fontSize: 11, color: '#7C2D12', textAlign: 'center', paddingTop: Spacing.xxs }}>
                    {author.name}
                  </Text>
                </Appear>
              ))}
            </View>
          ))}
        </View>
      </View>
    </SlideFrame>
  );
}

// MARK: - 4/5 · Genres and narrators

function RankedSlide({ title, rows, stats, palette }: SlideProps & { title: string; rows: typeof WrappedContent.genres }) {
  return (
    <SlideFrame footer={<WrappedShareButton text={stats.shareText} />}>
      <View style={{ alignItems: 'center', gap: Spacing.xl }}>
        <WrappedLaurelTitle title={title} ink={palette.ink} style={{ marginTop: 40 }} />
        <View style={{ alignSelf: 'stretch', paddingHorizontal: Spacing.lg, paddingTop: Spacing.md }}>
          <WrappedRankedList rows={rows} palette={palette} />
        </View>
      </View>
    </SlideFrame>
  );
}

// MARK: - 6 · Badges

function BadgesSlide({ stats, palette }: SlideProps) {
  const all = WrappedContent.badges;
  const rows = [all.slice(0, 2), all.slice(2, 4), all.slice(4)];
  return (
    <SlideFrame footer={<WrappedShareButton text={stats.shareText} />}>
      <View style={{ alignItems: 'center', gap: Spacing.lg }}>
        <WrappedLaurelTitle title="Badges Unlocked" ink={palette.ink} style={{ marginTop: 40 }} />
        <View style={{ alignItems: 'center', gap: Spacing.md, paddingTop: Spacing.lg }}>
          {rows.map((row, r) => (
            <View key={r} style={{ flexDirection: 'row', gap: Spacing.xl + Spacing.md }}>
              {row.map((badge, i) => (
                <Appear key={badge.name} scale={0.85} delay={100 + (r * 2 + i) * Motion.stagger} style={{ alignItems: 'center', gap: Spacing.xxs }}>
                  <KitImage name={badge.image} style={{ width: 88, height: 88 }} contentFit="contain" />
                  <View style={{ paddingHorizontal: Spacing.xs, paddingVertical: 2, borderRadius: 999, backgroundColor: '#E9B79F' }}>
                    <Text style={[fonts.xsMedium, { fontSize: 11, color: '#FFFFFF' }]}>{badge.name}</Text>
                  </View>
                </Appear>
              ))}
            </View>
          ))}
        </View>
      </View>
    </SlideFrame>
  );
}
