import { LinearGradient } from 'expo-linear-gradient';
import { useEffect } from 'react';
import { Pressable, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import Animated, { useAnimatedStyle, useReducedMotion, useSharedValue, withDelay, withTiming } from 'react-native-reanimated';
import Svg, { Circle, Defs, Stop, LinearGradient as SvgLinearGradient } from 'react-native-svg';

import { fonts, p3, Spacing, useColors } from '@/theme';

import { Glass } from './Glass';
import { KitIcon } from './KitIcon';
import { KitImage } from './media';
import { PressableScale } from './Motion';
import { AppText } from './Text';

/** Full-width capsule button for primary actions ("Next", "Start Listening"). */
export function PrimaryButton({
  title,
  icon,
  onPress,
  disabled,
  style,
}: {
  title: string;
  icon?: string;
  onPress: () => void;
  disabled?: boolean;
  style?: StyleProp<ViewStyle>;
}) {
  const colors = useColors();
  return (
    <PressableScale
      onPress={onPress}
      disabled={disabled}
      accessibilityRole="button"
      style={[
        {
          height: 56,
          borderRadius: 28,
          backgroundColor: colors.primary,
          flexDirection: 'row',
          alignItems: 'center',
          justifyContent: 'center',
          gap: Spacing.xs,
          opacity: disabled ? 0.4 : 1,
        },
        style,
      ]}>
      {icon ? <KitIcon name={icon} size={18} color={colors.primaryForeground} /> : null}
      <AppText variant="lgMedium" color={colors.primaryForeground}>
        {title}
      </AppText>
    </PressableScale>
  );
}

/** Secondary capsule button with a glass background. */
export function GlassButton({
  title,
  icon,
  onPress,
  style,
}: {
  title: string;
  icon?: string;
  onPress: () => void;
  style?: StyleProp<ViewStyle>;
}) {
  const colors = useColors();
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" style={style}>
      <Glass
        interactive
        style={{ height: 52, borderRadius: 26, paddingHorizontal: Spacing.lg, flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: Spacing.xs }}>
        {icon ? <KitIcon name={icon} size={18} color={colors.foreground} /> : null}
        <AppText variant="lgMedium">{title}</AppText>
      </Glass>
    </PressableScale>
  );
}

/** Circular glass icon button for floating actions (back, share, more) over content. */
export function GlassIconButton({
  icon,
  size = 40,
  onPress,
  color,
  accessibilityLabel,
  style,
}: {
  icon: string;
  size?: number;
  onPress: () => void;
  color?: string;
  accessibilityLabel?: string;
  style?: StyleProp<ViewStyle>;
}) {
  const colors = useColors();
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" accessibilityLabel={accessibilityLabel} style={style}>
      <Glass interactive style={{ width: size, height: size, borderRadius: size / 2, alignItems: 'center', justifyContent: 'center' }}>
        <KitIcon name={icon} size={size * 0.45} color={color ?? colors.foreground} />
      </Glass>
    </PressableScale>
  );
}

/**
 * Icon-only button for navigation bars (`headerRight` / `headerLeft`). The system
 * already draws glass behind bar items on iOS 26, so this adds none of its own.
 */
export function HeaderIconButton({
  icon,
  onPress,
  accessibilityLabel,
  color,
}: {
  icon: string;
  onPress: () => void;
  accessibilityLabel?: string;
  color?: string;
}) {
  const colors = useColors();
  return (
    <Pressable
      onPress={onPress}
      hitSlop={8}
      accessibilityRole="button"
      accessibilityLabel={accessibilityLabel}
      style={({ pressed }) => ({ width: 36, height: 36, alignItems: 'center', justifyContent: 'center', opacity: pressed ? 0.5 : 1 })}>
      <KitIcon name={icon} size={20} color={color ?? colors.foreground} />
    </Pressable>
  );
}

/** Section header with an optional chevron action: "Keep Listening   ›" */
export function SectionHeader({ title, onAction, style }: { title: string; onAction?: () => void; style?: StyleProp<ViewStyle> }) {
  const colors = useColors();
  return (
    <View style={[{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }, style]}>
      <AppText variant="xlSemibold">{title}</AppText>
      {onAction ? (
        <PressableScale onPress={onAction} hitSlop={10} accessibilityLabel={`Show all ${title}`}>
          <KitIcon name="chevron.right" size={18} color={colors.fg(0.6)} />
        </PressableScale>
      ) : null}
    </View>
  );
}

/** Small rating label: ★ 4.6 (1.2k) */
export function RatingLabel({ rating, count }: { rating: number; count: number }) {
  const colors = useColors();
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: 4 }}>
      <KitIcon name="star.fill" size={12} color={colors.star} />
      <AppText variant="xs" color={colors.fg(0.9)}>
        {rating.toFixed(1)}
      </AppText>
      <AppText variant="xs" color={colors.fg(0.5)}>
        ({Format.compact(count)})
      </AppText>
    </View>
  );
}

/** "Verified" seal: the seal uses the text color and the checkmark the background color. */
export function VerifiedBadge({ size = 16 }: { size?: number }) {
  const colors = useColors();
  return (
    <View accessibilityLabel="Verified" style={{ width: size, height: size, alignItems: 'center', justifyContent: 'center' }}>
      <KitIcon name="checkmark.seal.fill" size={size} color={colors.foreground} />
    </View>
  );
}

/** The brand logo on a dark disc inside a purple-to-magenta ring (Gift and Premium screens). */
export function BrandBadge({ size = 100 }: { size?: number }) {
  const ring = [p3(0.35, 0.18, 0.45), p3(0.62, 0.18, 0.55), p3(0.45, 0.16, 0.25), p3(0.35, 0.18, 0.45)];
  return (
    <View
      style={{
        width: size,
        height: size,
        shadowColor: p3(0.62, 0.18, 0.55),
        shadowOpacity: 0.35,
        shadowRadius: 18,
        shadowOffset: { width: 0, height: 6 },
      }}>
      <LinearGradient
        colors={ring as [string, string, ...string[]]}
        start={{ x: 0, y: 0 }}
        end={{ x: 1, y: 1 }}
        style={{ width: size, height: size, borderRadius: size / 2, borderWidth: 0.75, borderColor: 'rgba(255,255,255,0.25)' }}
      />
      <View
        style={{
          position: 'absolute',
          left: size * 0.2,
          top: size * 0.2,
          width: size * 0.6,
          height: size * 0.6,
          borderRadius: size * 0.3,
          backgroundColor: '#121316',
        }}
      />
      <View style={[StyleSheet.absoluteFill, { alignItems: 'center', justifyContent: 'center' }]}>
        <KitImage
          name="logo-icon"
          contentFit="contain"
          style={{ height: size * 0.56, width: size * 0.36, transform: [{ translateX: size * 0.02 }, { translateY: -size * 0.04 }] }}
        />
      </View>
    </View>
  );
}

/**
 * A laurel branch that grows in once when it appears. Use a pair (`leading` /
 * `trailing`) around a title.
 */
export function AnimatedLaurel({
  side = 'leading',
  color,
  height = 40,
  delay = 0,
}: {
  side?: 'leading' | 'trailing';
  color?: string;
  height?: number;
  /** ms */
  delay?: number;
}) {
  const colors = useColors();
  const reduce = useReducedMotion();
  const p = useSharedValue(reduce ? 1 : 0);
  useEffect(() => {
    if (!reduce) p.value = withDelay(delay, withTiming(1, { duration: 900 }));
  }, [delay, reduce, p]);
  const style = useAnimatedStyle(() => ({
    opacity: p.value,
    transform: [{ translateY: (1 - p.value) * height * 0.25 }, { scale: 0.6 + 0.4 * p.value }],
  }));
  return (
    <Animated.View style={[{ width: height * 0.6, height, alignItems: 'center', justifyContent: 'center' }, style]}>
      <View style={side === 'trailing' ? { transform: [{ scaleX: -1 }] } : undefined}>
        <KitIcon name="wrapped-laurel" size={height} color={color ?? colors.warning} />
      </View>
    </Animated.View>
  );
}

/** A ring progress indicator (goal heroes). Pure SVG, animated by the parent. */
export function RingProgress({
  progress,
  size,
  stroke = 8,
  color,
  track,
}: {
  progress: number;
  size: number;
  stroke?: number;
  color: string;
  track: string;
}) {
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  return (
    <Svg width={size} height={size} style={{ transform: [{ rotate: '-90deg' }] }}>
      <Defs>
        <SvgLinearGradient id="ring" x1="0" y1="0" x2="1" y2="1">
          <Stop offset="0" stopColor={color} />
          <Stop offset="1" stopColor={color} />
        </SvgLinearGradient>
      </Defs>
      <Circle cx={size / 2} cy={size / 2} r={r} stroke={track} strokeWidth={stroke} fill="none" />
      <Circle
        cx={size / 2}
        cy={size / 2}
        r={r}
        stroke="url(#ring)"
        strokeWidth={stroke}
        strokeLinecap="round"
        fill="none"
        strokeDasharray={`${c} ${c}`}
        strokeDashoffset={c * (1 - Math.min(1, Math.max(0, progress)))}
      />
    </Svg>
  );
}

/** Formatting helpers shared by all screens. */
export const Format = {
  /** "14h 49m" or "21m". */
  duration(seconds: number) {
    const h = Math.floor(seconds / 3600);
    const m = Math.floor((seconds % 3600) / 60);
    return h > 0 ? `${h}h ${m}m` : `${m}m`;
  },
  /** "00:06:15" */
  clock(seconds: number) {
    const s = Math.max(0, Math.floor(seconds || 0));
    const pad = (n: number) => String(n).padStart(2, '0');
    return `${pad(Math.floor(s / 3600))}:${pad(Math.floor((s % 3600) / 60))}:${pad(s % 60)}`;
  },
  /** "6:15" or "1:06:15" */
  shortClock(seconds: number) {
    const s = Math.max(0, Math.floor(seconds || 0));
    const h = Math.floor(s / 3600);
    const m = Math.floor((s % 3600) / 60);
    const sec = String(s % 60).padStart(2, '0');
    return h > 0 ? `${h}:${String(m).padStart(2, '0')}:${sec}` : `${m}:${sec}`;
  },
  /** 1234 → "1.2K", 8420 → "8.4K", 1200000 → "1.2M" (like `.notation(.compactName)`). */
  compact(n: number) {
    if (n >= 1_000_000) return `${trim(n / 1_000_000)}M`;
    if (n >= 1_000) return `${trim(n / 1_000)}K`;
    return String(n);
  },
  /** 12345 → "12,345" */
  number(n: number) {
    return n.toLocaleString('en-US');
  },
};

function trim(v: number) {
  const s = v.toFixed(1);
  return s.endsWith('.0') ? s.slice(0, -2) : s;
}

/** Typography shortcut for places that need a raw style object (e.g. TextInput). */
export const textStyle = fonts;
