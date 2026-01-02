import * as Haptics from 'expo-haptics';
import { StatusBar } from 'expo-status-bar';
import { useEffect } from 'react';
import { Platform, StyleSheet, Text, View } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withDelay, withSpring } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Spacing } from '@/theme';
import { Appear, KitImage, PressableScale } from '@/ui';

import { PremiumPalette as P } from './premiumPalette';

export type PurchaseSuccessScreenProps = { onClose: () => void };

type Piece = { id: number; emoji: string; x: number; y: number; size: number; rotation: number };

/** Emoji centers measured in the 370 × 353 card coordinate space of the design. */
const pieces: Piece[] = [
  { id: 0, emoji: '🚀', x: 36, y: 131.5, size: 36, rotation: -30 },
  { id: 1, emoji: '🎉', x: 84, y: 46.5, size: 36, rotation: -15 },
  { id: 2, emoji: '🔖', x: 86, y: 112, size: 36, rotation: 15 },
  { id: 3, emoji: '🎉', x: 280, y: 47.5, size: 36, rotation: -15 },
  { id: 4, emoji: '🎉', x: 287, y: 288.5, size: 36, rotation: -15 },
  { id: 5, emoji: '🎉', x: 97.5, y: 222, size: 72, rotation: -60 },
  { id: 6, emoji: '🎉', x: 281, y: 182, size: 96, rotation: -4.6 },
];

/** The artwork overflows the 370 × 353 card: 402 × 698.33 at (-16, -53.5). */
const ART = { x: -16, y: -53.5, width: 402, height: 698.33 };
/** The dark core capsule of the artwork, kept clear of confetti. */
const CORE = { x: 101, y: 62.5, width: 168, height: 228 };

/**
 * "All Set!" — shown after a successful premium purchase.
 *
 * The artwork (glass rings, glow, confirmation seal) comes from the design; the
 * party emoji are live text laid over it, kept out of the seal's core. The art
 * fades and scales in, the confetti settles around it, then the title, message
 * and button follow. Uses the same fixed dark surface in both appearances.
 */
export function PurchaseSuccessScreen({ onClose }: PurchaseSuccessScreenProps) {
  const insets = useSafeAreaInsets();
  const art = useSharedValue(0);
  const bottom = Platform.OS === 'android' ? insets.bottom + Spacing.md : Spacing.md;

  useEffect(() => {
    art.value = withDelay(100, withSpring(1, { duration: 800, dampingRatio: 0.8 }));
    const timer = setTimeout(() => {
      Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => {});
    }, 100);
    return () => clearTimeout(timer);
  }, [art]);

  const artStyle = useAnimatedStyle(() => ({
    opacity: Math.min(1, art.value),
    transform: [{ scale: 0.92 + 0.08 * art.value }],
  }));

  return (
    <View style={[styles.screen, { backgroundColor: P.screen }]}>
      <StatusBar style="light" />
      <View style={[styles.column, { paddingTop: insets.top + 56 }]}>
        <Animated.View style={[styles.card, artStyle]}>
          <KitImage name="purchase-success-art" contentFit="fill" style={styles.art} />
          {pieces.map((piece) => (
            <ConfettiPiece key={piece.id} piece={piece} />
          ))}
          {/* Redraws the core of the art over the confetti, so no emoji covers the seal. */}
          <View style={styles.core} pointerEvents="none">
            <KitImage
              name="purchase-success-art"
              contentFit="fill"
              style={[styles.art, { left: ART.x - CORE.x, top: ART.y - CORE.y }]}
            />
          </View>
        </Animated.View>

        <View style={styles.texts}>
          <Appear delay={550}>
            <Text style={[styles.title, { color: P.fg(0.9) }]}>All Set!</Text>
          </Appear>
          <Appear delay={650}>
            <Text style={[styles.message, { color: P.fg(0.7) }]}>{'Your subscription is confirmed.\nHappy listening! 🎧'}</Text>
          </Appear>
        </View>
      </View>

      <Appear delay={900} style={[styles.buttonWrap, { bottom }]}>
        <PressableScale onPress={onClose} accessibilityRole="button" style={[styles.button, { backgroundColor: P.primary }]}>
          <Text style={[styles.buttonLabel, { color: P.primaryForeground }]}>Start Listening</Text>
        </PressableScale>
      </Appear>
    </View>
  );
}

/** One emoji; settles into place shortly after the art, in a calm stagger. */
function ConfettiPiece({ piece }: { piece: Piece }) {
  const p = useSharedValue(0);
  useEffect(() => {
    p.value = withDelay(260 + piece.id * 45, withSpring(1, { duration: 700, dampingRatio: 0.8 }));
  }, [p, piece.id]);
  const animated = useAnimatedStyle(() => ({
    opacity: Math.min(1, p.value),
    transform: [{ rotate: `${piece.rotation + (1 - p.value) * 12}deg` }, { scale: 0.7 + 0.3 * p.value }],
  }));
  return (
    <Animated.View
      pointerEvents="none"
      style={[
        styles.piece,
        { left: piece.x - piece.size, top: piece.y - piece.size, width: piece.size * 2, height: piece.size * 2 },
        animated,
      ]}>
      <Text style={{ fontSize: piece.size, lineHeight: piece.size * 1.25 }}>{piece.emoji}</Text>
    </Animated.View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1 },
  column: { flex: 1, alignItems: 'center', justifyContent: 'center', gap: 28, paddingBottom: Spacing.md },
  card: { width: 370, height: 353 },
  art: { position: 'absolute', left: ART.x, top: ART.y, width: ART.width, height: ART.height },
  core: {
    position: 'absolute',
    left: CORE.x,
    top: CORE.y,
    width: CORE.width,
    height: CORE.height,
    borderRadius: CORE.width / 2,
    overflow: 'hidden',
  },
  piece: { position: 'absolute', alignItems: 'center', justifyContent: 'center' },
  texts: { alignSelf: 'stretch', alignItems: 'center', gap: Spacing.xs, paddingHorizontal: Spacing.md },
  title: { fontSize: 18, fontWeight: '600', lineHeight: 28 },
  message: { fontSize: 14, lineHeight: 22, textAlign: 'center' },
  buttonWrap: { position: 'absolute', left: Spacing.md, right: Spacing.md },
  button: { height: 48, borderRadius: 24, alignItems: 'center', justifyContent: 'center' },
  buttonLabel: { fontSize: 14, fontWeight: '500' },
});
