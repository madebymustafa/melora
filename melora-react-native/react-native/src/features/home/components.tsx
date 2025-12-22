import { useEffect, useState } from 'react';
import { StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { useReducedMotion } from 'react-native-reanimated';

import type { Book } from '@/core/models';
import { repo } from '@/core/repository';
import { Radius, Spacing, useColors } from '@/theme';
import { AppText, Appear, BookCover, Format, KitIcon, KitImage, Motion, PressableScale } from '@/ui';

import type { ArtCrop } from './homeData';

/** Author name of a book, or an empty string. */
export function authorName(book: Book): string {
  return repo.author(book.authorId)?.name ?? '';
}

/**
 * Section title (18 semibold) with a trailing chevron and an optional subtitle.
 * Tapping it runs `onPress` (usually the shelf's full list).
 */
export function HomeSectionHeader({
  title,
  subtitle,
  onPress,
  style,
}: {
  title: string;
  subtitle?: string;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}) {
  const colors = useColors();
  const content = (
    <View style={{ gap: 4 }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', minHeight: 28 }}>
        <AppText style={{ fontSize: 18, fontWeight: '600', flex: 1 }} numberOfLines={1}>
          {title}
        </AppText>
        <KitIcon name="chevron.right" size={20} color={colors.foreground} />
      </View>
      {subtitle ? (
        <AppText style={{ fontSize: 13 }} color={colors.fg(0.7)} numberOfLines={1}>
          {subtitle}
        </AppText>
      ) : null}
    </View>
  );
  if (!onPress) return <View style={style}>{content}</View>;
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" style={style} pressedScale={0.98}>
      {content}
    </PressableScale>
  );
}

/**
 * A 52 pt tile with a name on the elevated surface and a faint crop of a
 * shared art texture behind it (Home category chips and the Categories grid).
 */
export function ArtTile({ name, crop, onPress }: { name: string; crop: ArtCrop; onPress: () => void }) {
  const colors = useColors();
  const [width, setWidth] = useState(0);
  const height = 52;
  const flipped = crop.width < 0;
  const w = Math.abs(crop.width) * width;
  const h = Math.abs(crop.height) * height;
  const x = Math.min(crop.left, crop.left + crop.width) * width;
  const y = Math.min(crop.top, crop.top + crop.height) * height;
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" style={{ flex: 1 }}>
      <View
        onLayout={(e) => setWidth(e.nativeEvent.layout.width)}
        style={{
          height,
          borderRadius: Radius.lg,
          borderCurve: 'continuous',
          overflow: 'hidden',
          backgroundColor: colors.elevated,
          justifyContent: 'center',
          paddingHorizontal: Spacing.md,
        }}>
        {width > 0 ? (
          <KitImage
            name={crop.art}
            contentFit="fill"
            style={{
              position: 'absolute',
              left: x,
              top: y,
              width: w,
              height: h,
              opacity: crop.opacity,
              transform: flipped ? [{ rotate: '180deg' }] : undefined,
            }}
          />
        ) : null}
        <AppText style={{ fontSize: 14, fontWeight: '500' }} color={colors.fg(0.9)} numberOfLines={1}>
          {name}
        </AppText>
        <View
          pointerEvents="none"
          style={[
            StyleSheet.absoluteFill,
            { borderRadius: Radius.lg, borderCurve: 'continuous', borderWidth: 0.5, borderColor: colors.border },
          ]}
        />
      </View>
    </PressableScale>
  );
}

/** Tappable book row: cover, title, caption and duration, with a divider below. */
export function BookRow({ book, caption, showsDivider, onPress }: { book: Book; caption: string; showsDivider: boolean; onPress: () => void }) {
  const colors = useColors();
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" pressedScale={0.98}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md, paddingVertical: Spacing.sm }}>
        <BookCover book={book} width={64} />
        <View style={{ flex: 1, gap: Spacing.xxs }}>
          <AppText variant="smMedium" numberOfLines={1}>
            {book.title}
          </AppText>
          <AppText variant="xs" color={colors.fg(0.7)} numberOfLines={1}>
            {caption}
          </AppText>
          <AppText variant="xs" color={colors.fg(0.6)}>
            {Format.duration(book.durationSeconds)}
          </AppText>
        </View>
      </View>
      {showsDivider ? <View style={{ height: 0.5, backgroundColor: colors.border, marginLeft: 80 }} /> : null}
    </PressableScale>
  );
}

/** Vertical list of tappable book rows with a staggered entrance. */
export function BookRowList({ books, caption, onSelect }: { books: Book[]; caption: (book: Book) => string; onSelect: (book: Book) => void }) {
  return (
    <View>
      {books.map((book, index) => (
        <Appear key={`${book.id}-${index}`} delay={Math.min(index * Motion.stagger, 500)}>
          <BookRow book={book} caption={caption(book)} showsDivider={index < books.length - 1} onPress={() => onSelect(book)} />
        </Appear>
      ))}
    </View>
  );
}

/**
 * A number that eases from 0 to `target` once, after `delay` ms (drives the
 * native progress bars as they fill in).
 */
export function useEasedValue(target: number, delay = 300, duration = 900): number {
  const reduce = useReducedMotion();
  const [value, setValue] = useState(0);
  useEffect(() => {
    if (reduce) return;
    let frame = 0;
    let start = 0;
    const step = (now: number) => {
      if (!start) start = now;
      const t = Math.min(1, (now - start) / duration);
      setValue(target * (1 - (1 - t) * (1 - t)));
      if (t < 1) frame = requestAnimationFrame(step);
    };
    const timer = setTimeout(() => {
      frame = requestAnimationFrame(step);
    }, delay);
    return () => {
      clearTimeout(timer);
      cancelAnimationFrame(frame);
    };
  }, [target, delay, duration, reduce]);
  return reduce ? target : value;
}
