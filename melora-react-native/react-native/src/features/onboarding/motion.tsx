import { useEffect, type ReactNode } from 'react';
import type { StyleProp, ViewStyle } from 'react-native';
import Animated, {
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withDelay,
  withSpring,
  withTiming,
  type EntryExitAnimationFunction,
} from 'react-native-reanimated';

import { Motion } from '@/ui';

/** Short cross-fade with a small offset, used for step and page changes. */
export function fadeOffset(dx: number, dy = 0, duration: number = Motion.smooth): EntryExitAnimationFunction {
  return () => {
    'worklet';
    return {
      initialValues: { opacity: 0, transform: [{ translateX: dx }, { translateY: dy }] },
      animations: {
        opacity: withTiming(1, { duration }),
        transform: [{ translateX: withTiming(0, { duration }) }, { translateY: withTiming(0, { duration }) }],
      },
    };
  };
}

/** Fade out with a small offset. */
export function fadeOffsetOut(dx: number, dy = 0, duration = 240): EntryExitAnimationFunction {
  return () => {
    'worklet';
    return {
      initialValues: { opacity: 1, transform: [{ translateX: 0 }, { translateY: 0 }] },
      animations: {
        opacity: withTiming(0, { duration }),
        transform: [{ translateX: withTiming(dx, { duration }) }, { translateY: withTiming(dy, { duration }) }],
      },
    };
  };
}

type SpringConfig = { duration: number; dampingRatio: number };

/** Fade in while scaling from `from` to 1. */
export function scaleIn(from: number, spring: SpringConfig = Motion.spring): EntryExitAnimationFunction {
  return () => {
    'worklet';
    return {
      initialValues: { opacity: 0, transform: [{ scale: from }] },
      animations: {
        opacity: withTiming(1, { duration: Math.min(spring.duration, 320) }),
        transform: [{ scale: withSpring(1, spring) }],
      },
    };
  };
}

/** Fade out while scaling to `to`. */
export function scaleOut(to: number, duration = 260): EntryExitAnimationFunction {
  return () => {
    'worklet';
    return {
      initialValues: { opacity: 1, transform: [{ scale: 1 }] },
      animations: {
        opacity: withTiming(0, { duration }),
        transform: [{ scale: withTiming(to, { duration }) }],
      },
    };
  };
}

/**
 * Entrance that scales from `from` and fades in after `delay` ms. Applied to a
 * full-canvas layer, the scale pulls the content in from the canvas center.
 */
export function PopIn({
  delay = 0,
  from = 0.3,
  spring = Motion.spring,
  style,
  pointerEvents,
  children,
}: {
  delay?: number;
  from?: number;
  spring?: SpringConfig;
  style?: StyleProp<ViewStyle>;
  pointerEvents?: 'none' | 'box-none' | 'auto';
  children?: ReactNode;
}) {
  const reduce = useReducedMotion();
  const p = useSharedValue(0);
  useEffect(() => {
    p.value = withDelay(delay, reduce ? withTiming(1, { duration: 300 }) : withSpring(1, spring));
  }, [delay, reduce, spring, p]);
  const animated = useAnimatedStyle(() => ({
    opacity: Math.min(1, Math.max(0, p.value)),
    transform: [{ scale: reduce ? 1 : from + (1 - from) * p.value }],
  }));
  return (
    <Animated.View pointerEvents={pointerEvents} style={[style, animated]}>
      {children}
    </Animated.View>
  );
}
