import * as Haptics from 'expo-haptics';
import { useEffect, useMemo } from 'react';
import { StyleSheet, View } from 'react-native';
import Animated, {
  Easing,
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withSpring,
  withTiming,
  type SharedValue,
} from 'react-native-reanimated';

import { Spacing, useColors } from '@/theme';
import { AppText, KitIcon, Motion, PressableScale } from '@/ui';

import { sciFiVoyager, type ProfileBadge } from './models';
import { BadgeArt, BadgeLabel, SheetHeader, shareText } from './shared';

export type BadgeUnlockedScreenProps = {
  onClose: () => void;
  /** The badge to celebrate (defaults to Sci-Fi Voyager). */
  badge?: ProfileBadge;
};

/** Celebration for a newly earned badge: the medal pops in with a confetti burst and a success haptic. */
export function BadgeUnlockedScreen({ onClose, badge = sciFiVoyager }: BadgeUnlockedScreenProps) {
  const colors = useColors();
  const reduce = useReducedMotion();
  const revealed = useSharedValue(0);
  const burst = useSharedValue(0);

  useEffect(() => {
    const timer = setTimeout(() => {
      revealed.value = reduce ? withTiming(1, { duration: 300 }) : withSpring(1, Motion.pop);
      if (!reduce) burst.value = withTiming(3.2, { duration: 3200, easing: Easing.linear });
      Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => undefined);
    }, 300);
    return () => clearTimeout(timer);
  }, [reduce, revealed, burst]);

  const medalStyle = useAnimatedStyle(() => ({
    opacity: Math.min(1, revealed.value),
    transform: [{ scale: 0.2 + 0.8 * revealed.value }, { rotate: `${reduce ? 0 : -25 * (1 - revealed.value)}deg` }],
  }));
  const labelStyle = useAnimatedStyle(() => ({
    opacity: Math.min(1, revealed.value),
    transform: [{ translateY: 92 }, { scale: 0.6 + 0.4 * revealed.value }],
  }));
  const textStyle = useAnimatedStyle(() => ({
    opacity: Math.min(1, revealed.value),
    transform: [{ translateY: 12 * (1 - revealed.value) }],
  }));
  const actionsStyle = useAnimatedStyle(() => ({
    opacity: Math.min(1, revealed.value),
    transform: [{ translateY: 20 * (1 - revealed.value) }],
  }));

  return (
    <View style={{ flex: 1, backgroundColor: colors.elevated, padding: Spacing.md, gap: Spacing.lg }}>
      <SheetHeader title="Badge Unlocked!" onClose={onClose} />
      <View style={{ flex: 1 }} />
      <View style={{ height: 280, alignItems: 'center', justifyContent: 'center' }} accessibilityLabel={badge.name}>
        {!reduce ? <Confetti time={burst} /> : null}
        <Animated.View style={medalStyle}>
          <BadgeArt badge={badge} size={220} />
        </Animated.View>
        <Animated.View style={[{ position: 'absolute' }, labelStyle]}>
          <BadgeLabel title={badge.name} large />
        </Animated.View>
      </View>
      <Animated.View style={textStyle}>
        <AppText variant="base" color={colors.fg(0.8)} leading style={{ textAlign: 'center' }}>
          {`You've just earned the ${badge.name} badge. ${badge.message}`}
        </AppText>
      </Animated.View>
      {/* Sits the medal above the vertical center. */}
      <View style={{ flex: 2 }} />
      <Animated.View style={[{ gap: Spacing.sm }, actionsStyle]}>
        <PressableScale
          onPress={() => shareText(`I just unlocked the ${badge.name} badge!`)}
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
          <KitIcon name="lucide-upload" size={16} color={colors.primaryForeground} />
          <AppText variant="smMedium" color={colors.primaryForeground}>
            Share
          </AppText>
        </PressableScale>
        <PressableScale
          onPress={onClose}
          accessibilityRole="button"
          style={{ height: 48, borderRadius: 24, borderWidth: 1, borderColor: colors.border, alignItems: 'center', justifyContent: 'center' }}>
          <AppText variant="smMedium" color={colors.fg(0.8)}>
            Continue
          </AppText>
        </PressableScale>
      </Animated.View>
    </View>
  );
}

// Confetti

type Piece = { angle: number; speed: number; size: number; spin: number; colorIndex: number; round: boolean };

function makePieces(): Piece[] {
  let seed = 7;
  const next = () => {
    seed = (seed * 1664525 + 1013904223) % 4294967296;
    return seed / 4294967296;
  };
  return Array.from({ length: 70 }, () => ({
    angle: next() * 2 * Math.PI,
    speed: 140 + next() * 220,
    size: 6 + next() * 7,
    spin: (next() - 0.5) * 14,
    colorIndex: Math.floor(next() * 5) % 5,
    round: next() > 0.7,
  }));
}

/** One-shot confetti burst that fades out after about three seconds. */
function Confetti({ time }: { time: SharedValue<number> }) {
  const colors = useColors();
  const pieces = useMemo(() => makePieces(), []);
  const palette = [colors.star, colors.successBright, colors.destructive, colors.foreground, colors.info];
  return (
    <View pointerEvents="none" style={StyleSheet.absoluteFill}>
      {pieces.map((piece, index) => (
        <ConfettiPiece key={index} piece={piece} color={palette[piece.colorIndex]} time={time} />
      ))}
    </View>
  );
}

function ConfettiPiece({ piece, color, time }: { piece: Piece; color: string; time: SharedValue<number> }) {
  const style = useAnimatedStyle(() => {
    const t = time.value;
    if (t <= 0 || t >= 3.2) return { opacity: 0 };
    const drag = 1 - Math.exp(-2.2 * t);
    const x = Math.cos(piece.angle) * piece.speed * drag;
    const y = Math.sin(piece.angle) * piece.speed * drag + 130 * t * t;
    return {
      opacity: 1 - Math.max(0, (t - 1.8) / 1.4),
      transform: [{ translateX: x }, { translateY: y }, { rotate: `${piece.spin * t}rad` }],
    };
  });
  return (
    <Animated.View
      style={[
        {
          position: 'absolute',
          left: '50%',
          top: '50%',
          width: piece.size,
          height: piece.size / 2,
          marginLeft: -piece.size / 2,
          marginTop: -piece.size / 4,
          borderRadius: piece.round ? piece.size / 4 : 1.5,
          backgroundColor: color,
          opacity: 0,
        },
        style,
      ]}
    />
  );
}
