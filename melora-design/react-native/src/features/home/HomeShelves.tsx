import { Image } from 'expo-image';
import { LinearGradient } from 'expo-linear-gradient';
import { Platform, StyleSheet, View } from 'react-native';
import Svg, { Defs, LinearGradient as SvgGradient, Stop, Text as SvgText } from 'react-native-svg';

import type { Book } from '@/core/models';
import { player } from '@/core/player';
import { kitImages } from '@/generated/images';
import { nav } from '@/navigation/nav';
import { p3, Radius, Spacing, useColors, withAlpha } from '@/theme';
import { AnimatedLaurel, AppText, BookCover, Format, KitIcon, PressableScale, PrimaryButton, ProgressBar, RatingLabel } from '@/ui';

import { authorName, useEasedValue } from './components';

/** 158 pt cover with title and author. */
export function CoverItem({ book }: { book: Book }) {
  const colors = useColors();
  return (
    <View style={{ width: 158, gap: Spacing.xs }}>
      <BookCover book={book} width={158} cornerRadius={Radius.sm} />
      <View style={{ gap: 4 }}>
        <AppText style={{ fontSize: 13, fontWeight: '500' }} numberOfLines={1}>
          {book.title}
        </AppText>
        <AppText style={{ fontSize: 12 }} color={colors.fg(0.6)} numberOfLines={1}>
          {authorName(book)}
        </AppText>
      </View>
    </View>
  );
}

/** Cover, native progress bar, time left and title. */
export function KeepListeningItem({ book, fraction }: { book: Book; fraction: number }) {
  const colors = useColors();
  const shown = useEasedValue(fraction);
  return (
    <View style={{ width: 158, gap: Spacing.xs }}>
      <BookCover book={book} width={158} cornerRadius={Radius.sm} />
      <ProgressBar progress={shown} tint={colors.primary} />
      <AppText style={{ fontSize: 12, lineHeight: 16 }} color={colors.fg(0.6)} numberOfLines={1}>
        {Format.duration(Math.floor(book.durationSeconds * (1 - fraction)))} left
      </AppText>
      <AppText style={{ fontSize: 13, fontWeight: '500', lineHeight: 16 }} numberOfLines={1}>
        {book.title}
      </AppText>
    </View>
  );
}

const rankFont = Platform.select({ ios: 'ui-rounded', default: undefined });

/** Big rank number that tucks behind the lower-left corner of a portrait cover. */
export function RankedItem({ book, rank }: { book: Book; rank: number }) {
  const colors = useColors();
  const digits = String(rank);
  const numberWidth = 74 * digits.length;
  const gradientId = `rank-${rank}`;
  return (
    <View style={{ gap: Spacing.xs }}>
      <View style={{ height: 150, flexDirection: 'row', alignItems: 'flex-end' }}>
        <Svg width={numberWidth} height={172} style={{ marginRight: -18, marginBottom: -22 }}>
          <Defs>
            <SvgGradient id={gradientId} x1="0" y1="0" x2="0" y2="1">
              <Stop offset="0.3" stopColor={colors.fg(0.4)} />
              <Stop offset="1" stopColor={colors.fg(0.06)} />
            </SvgGradient>
          </Defs>
          <SvgText
            x={numberWidth / 2}
            y={143}
            textAnchor="middle"
            fontSize={120}
            fontWeight="800"
            fontFamily={rankFont}
            fill={`url(#${gradientId})`}>
            {digits}
          </SvgText>
        </Svg>
        <View
          style={{
            shadowColor: '#000',
            shadowOpacity: 0.25,
            shadowRadius: 10,
            shadowOffset: { width: 0, height: 8 },
            elevation: 6,
            borderRadius: Radius.sm,
          }}>
          <BookCover book={book} width={120} cornerRadius={Radius.sm} />
        </View>
      </View>
      <View style={{ gap: 2, paddingLeft: 56, maxWidth: numberWidth - 18 + 120 }}>
        <AppText variant="smMedium" numberOfLines={1}>
          {book.title}
        </AppText>
        <AppText variant="xs" color={colors.fg(0.6)} numberOfLines={1}>
          {authorName(book)}
        </AppText>
      </View>
    </View>
  );
}

/** Large card with cover, synopsis, rating and a Listen button. */
export function FeaturedBookCard({ book }: { book: Book }) {
  const colors = useColors();
  const laurel = colors.isDark ? p3(0.68, 0.55, 1.0) : p3(0.55, 0.38, 0.95);
  const source = kitImages[book.coverImage as keyof typeof kitImages];
  return (
    <PressableScale onPress={() => nav.book(book.id)} pressedScale={0.98} accessibilityRole="button">
      <View
        style={{
          borderRadius: Radius.xl,
          borderCurve: 'continuous',
          overflow: 'hidden',
          backgroundColor: colors.elevated,
          padding: Spacing.md,
          gap: Spacing.sm,
        }}>
        {/* The cover art as a faint texture behind the whole card. */}
        <Image source={source} style={[StyleSheet.absoluteFill, { opacity: 0.18 }]} contentFit="cover" blurRadius={2} />
        <LinearGradient
          colors={['transparent', withAlpha(colors.elevated, 0.85)]}
          style={StyleSheet.absoluteFill}
          pointerEvents="none"
        />

        <View style={{ alignItems: 'center', paddingTop: Spacing.xs, paddingBottom: Spacing.xxs }}>
          <View
            style={{
              shadowColor: '#000',
              shadowOpacity: 0.4,
              shadowRadius: 16,
              shadowOffset: { width: 0, height: 8 },
              elevation: 10,
              borderRadius: Radius.md,
            }}>
            <BookCover book={book} width={128} cornerRadius={Radius.md} />
            <View style={{ position: 'absolute', left: -26, bottom: -6 }}>
              <AnimatedLaurel side="leading" color={laurel} height={52} delay={200} />
            </View>
            <View style={{ position: 'absolute', right: -26, bottom: -6 }}>
              <AnimatedLaurel side="trailing" color={laurel} height={52} delay={200} />
            </View>
          </View>
        </View>

        <AppText variant="lgMedium">{book.title}</AppText>
        <AppText variant="sm" color={colors.fg(0.7)} numberOfLines={4}>
          {book.synopsis}
        </AppText>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm }}>
          <RatingLabel rating={book.rating} count={book.ratingCount} />
          <AppText variant="xs" color={colors.fg(0.4)}>
            ·
          </AppText>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: 4 }}>
            <KitIcon name="clock" size={12} color={colors.fg(0.6)} />
            <AppText variant="xs" color={colors.fg(0.6)}>
              {Format.duration(book.durationSeconds)}
            </AppText>
          </View>
        </View>
        <PrimaryButton
          title="Listen"
          icon="play.fill"
          style={{ marginTop: Spacing.xxs }}
          onPress={() => {
            nav.book(book.id);
            player.play(book);
          }}
        />
        <View
          pointerEvents="none"
          style={[
            StyleSheet.absoluteFill,
            { borderRadius: Radius.xl, borderCurve: 'continuous', borderWidth: 0.5, borderColor: colors.border },
          ]}
        />
      </View>
    </PressableScale>
  );
}
