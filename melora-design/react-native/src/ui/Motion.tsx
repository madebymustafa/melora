import { useEffect, type ReactNode } from 'react';
import { Pressable, type PressableProps, type StyleProp, type ViewStyle } from 'react-native';
import Animated, {
  Easing,
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withDelay,
  withRepeat,
  withSpring,
  withTiming,
} from 'react-native-reanimated';

/**
 * Motion presets. All animation goes through these so timing feels consistent
 * and can be tuned in one place. Every preset respects the system Reduce
 * Motion setting: entrances become simple fades and looping motion stops.
 */
export const Motion = {
  /** Default spring for entrances and state changes. */
  spring: { duration: 550, dampingRatio: 0.78 },
  /** Bouncier spring for celebratory "pop" moments. */
  pop: { duration: 450, dampingRatio: 0.55 },
  /** Calm ease for step and page changes (ms). */
  smooth: 380,
  /** Delay between staggered elements (ms). */
  stagger: 80,
} as const;

/**
 * Entrance: the content fades in, scales up slightly and rises into place.
 *
 * ```tsx
 * <Appear delay={80}><Card /></Appear>
 * ```
 */
export function Appear({
  delay = 0,
  scale = 0.92,
  offset = 12,
  spring = Motion.spring,
  style,
  children,
}: {
  /** Delay in milliseconds. */
  delay?: number;
  scale?: number;
  offset?: number;
  spring?: { duration: number; dampingRatio: number };
  style?: StyleProp<ViewStyle>;
  children?: ReactNode;
}) {
  const reduce = useReducedMotion();
  const p = useSharedValue(0);
  useEffect(() => {
    p.value = withDelay(delay, reduce ? withTiming(1, { duration: 300 }) : withSpring(1, spring));
  }, [delay, reduce, spring, p]);
  const animated = useAnimatedStyle(() => ({
    opacity: Math.min(1, p.value),
    transform: reduce
      ? []
      : [{ translateY: (1 - p.value) * offset }, { scale: scale + (1 - scale) * p.value }],
  }));
  return <Animated.View style={[style, animated]}>{children}</Animated.View>;
}

/**
 * Continuous, subtle floating motion for decorative background elements.
 */
export function Floating({
  amplitude = 6,
  rotation = 4,
  period = 4000,
  phase = 0,
  style,
  children,
}: {
  amplitude?: number;
  /** Degrees. */
  rotation?: number;
  /** Full cycle in milliseconds. */
  period?: number;
  /** 0…1 offset so neighbours don't move in sync. */
  phase?: number;
  style?: StyleProp<ViewStyle>;
  children?: ReactNode;
}) {
  const reduce = useReducedMotion();
  const t = useSharedValue(-1);
  useEffect(() => {
    if (reduce) return;
    const start = ((phase % 1) + 0.15) * period * 0.5;
    t.value = withDelay(
      start,
      withRepeat(withTiming(1, { duration: period / 2, easing: Easing.inOut(Easing.ease) }), -1, true),
    );
  }, [reduce, period, phase, t]);
  const animated = useAnimatedStyle(() => ({
    transform: [
      { translateX: t.value * amplitude * 0.4 },
      { translateY: -t.value * amplitude },
      { rotate: `${t.value * rotation}deg` },
    ],
  }));
  return <Animated.View style={[style, animated]}>{children}</Animated.View>;
}

/** Slow, barely noticeable scale pulse that keeps a hero element alive. */
export function Breathing({
  amount = 0.02,
  period = 4000,
  style,
  children,
}: {
  amount?: number;
  period?: number;
  style?: StyleProp<ViewStyle>;
  children?: ReactNode;
}) {
  const reduce = useReducedMotion();
  const t = useSharedValue(0);
  useEffect(() => {
    if (reduce) return;
    t.value = withRepeat(withTiming(1, { duration: period / 2, easing: Easing.inOut(Easing.ease) }), -1, true);
  }, [reduce, period, t]);
  const animated = useAnimatedStyle(() => ({ transform: [{ scale: 1 + amount * t.value }] }));
  return <Animated.View style={[style, animated]}>{children}</Animated.View>;
}

const AnimatedPressable = Animated.createAnimatedComponent(Pressable);

/**
 * A tappable area that shrinks and dims slightly while pressed. Use for any
 * custom tappable card or button.
 */
export function PressableScale({
  style,
  children,
  pressedScale = 0.95,
  ...rest
}: Omit<PressableProps, 'style' | 'children'> & {
  style?: StyleProp<ViewStyle>;
  children?: ReactNode;
  pressedScale?: number;
}) {
  const pressed = useSharedValue(0);
  const animated = useAnimatedStyle(() => ({
    transform: [{ scale: 1 - (1 - pressedScale) * pressed.value }],
    opacity: 1 - 0.2 * pressed.value,
  }));
  return (
    <AnimatedPressable
      {...rest}
      onPressIn={(e) => {
        pressed.value = withSpring(1, { duration: 250, dampingRatio: 0.7 });
        rest.onPressIn?.(e);
      }}
      onPressOut={(e) => {
        pressed.value = withSpring(0, { duration: 250, dampingRatio: 0.7 });
        rest.onPressOut?.(e);
      }}
      style={[style, animated]}>
      {children}
    </AnimatedPressable>
  );
}
