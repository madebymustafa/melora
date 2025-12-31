import { StatusBar } from 'expo-status-bar';
import { useState } from 'react';
import { StyleSheet, View } from 'react-native';

import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Appear, AppText, BookCover, Format, KitIcon, KitImage, Motion, PressableScale, Sheet } from '@/ui';
import { darkColors, Radius, Spacing, withAlpha } from '@/theme';

import { ShareBookSheet } from './ShareBookSheet';

export type FinishedListeningScreenProps = { bookId: string; onClose: () => void };

/** Always dark: it floats over the dark player and the confetti art is drawn on dark. */
const c = darkColors;

/**
 * Celebration card shown when a book ends: cover, a short summary and three
 * follow-up actions over a dimmed, cover-tinted backdrop.
 */
export function FinishedListeningScreen({ bookId, onClose }: FinishedListeningScreenProps) {
  const book = repo.book(bookId) ?? repo.books[0];
  const [showShare, setShowShare] = useState(false);
  if (!book) return null;

  return (
    <View style={{ flex: 1, backgroundColor: '#000', justifyContent: 'center' }}>
      <StatusBar style="light" />
      <View style={[StyleSheet.absoluteFill, { backgroundColor: withAlpha(book.coverColor, 0.55) }]} />
      <View style={[StyleSheet.absoluteFill, { backgroundColor: 'rgba(0,0,0,0.7)' }]} />

      <View style={styles.card}>
        <KitImage name="finished-confetti" contentFit="contain" style={styles.confetti} />
        <Appear delay={100} scale={0.8} offset={0} spring={Motion.pop}>
          <BookCover book={book} width={128} cornerRadius={Radius.sm} />
        </Appear>

        <View style={{ alignItems: 'center', gap: Spacing.xs, paddingHorizontal: Spacing.md }}>
          <AppText variant="lgMedium" color={c.foreground} style={{ textAlign: 'center' }}>
            {`You’ve finished ${book.title}!`}
          </AppText>
          <AppText variant="base" color={c.fg(0.7)} style={{ textAlign: 'center' }}>
            {`${Format.duration(book.durationSeconds)} well spent. Ready to share your thoughts?`}
          </AppText>
        </View>

        <View style={{ alignSelf: 'stretch', gap: Spacing.sm }}>
          <PressableScale
            onPress={() => {
              onClose();
              nav.reviews(book.id);
            }}
            accessibilityRole="button"
            style={[styles.button, { backgroundColor: c.primary }]}>
            <KitIcon name="icon-star" size={16} color={c.primaryForeground} />
            <AppText variant="baseMedium" color={c.primaryForeground}>
              Rate & Review
            </AppText>
          </PressableScale>
          <PressableScale onPress={() => setShowShare(true)} accessibilityRole="button" style={styles.button}>
            <KitIcon name="square.and.arrow.up" size={16} color={c.foreground} />
            <AppText variant="baseMedium" color={c.foreground}>
              Share Progress
            </AppText>
          </PressableScale>
          <PressableScale onPress={onClose} accessibilityRole="button" style={styles.button}>
            <AppText variant="baseMedium" color={c.foreground}>
              {'Discover What’s Next'}
            </AppText>
          </PressableScale>
        </View>
      </View>

      <Sheet visible={showShare} onClose={() => setShowShare(false)} detents={['large']}>
        <ShareBookSheet bookId={book.id} onClose={() => setShowShare(false)} />
      </Sheet>
    </View>
  );
}

const styles = StyleSheet.create({
  card: {
    marginHorizontal: Spacing.md,
    alignItems: 'center',
    gap: Spacing.lg,
    padding: Spacing.md,
    paddingTop: Spacing.md + Spacing.xl + Spacing.xs,
    paddingBottom: Spacing.md + Spacing.xs,
    borderRadius: Radius.xxl,
    borderCurve: 'continuous',
    backgroundColor: darkColors.elevated,
    overflow: 'hidden',
  },
  confetti: {
    position: 'absolute',
    top: -5,
    left: 0,
    right: 0,
    width: '100%',
    aspectRatio: 1110 / 1321,
  },
  button: {
    height: 48,
    borderRadius: 24,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: Spacing.xs,
  },
});
