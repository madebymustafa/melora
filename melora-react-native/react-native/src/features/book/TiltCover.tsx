import { LinearGradient } from 'expo-linear-gradient';
import { useEffect, type ReactNode } from 'react';
import { View } from 'react-native';
import { Gesture, GestureDetector } from 'react-native-gesture-handler';
import Animated, {
  Easing,
  interpolate,
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withDelay,
  withSequence,
  withSpring,
  withTiming,
} from 'react-native-reanimated';

/**
 * Gives its content a gentle 3D "holo card" feel:
 * - On appear it rises in, sways once while a glossy glare sweeps across it,
 *   then settles flat.
 * - While touched, the touched point lifts toward the viewer and the glare
 *   follows the finger; releasing springs it back.
 */
export function TiltCover({
  size,
  cornerRadius,
  maxAngle = 12,
  children,
}: {
  size: number;
  cornerRadius: number;
  maxAngle?: number;
  children: ReactNode;
}) {
  const reduce = useReducedMotion();
  const appeared = useSharedValue(0);
  const introX = useSharedValue(0.7);
  const introY = useSharedValue(-0.5);
  const touchX = useSharedValue(0);
  const touchY = useSharedValue(0);
  const active = useSharedValue(0);

  useEffect(() => {
    if (reduce) return;
    appeared.value = withDelay(50, withSpring(1, { duration: 800, dampingRatio: 0.7 }));
    const sway = (to: number) =>
      withDelay(
        200,
        withSequence(
          withTiming(to, { duration: 1200, easing: Easing.inOut(Easing.ease) }),
          withSpring(0, { duration: 900, dampingRatio: 0.65 }),
        ),
      );
    introX.value = sway(-0.45);
    introY.value = sway(0.3);
  }, [reduce, appeared, introX, introY]);

  const pan = Gesture.Pan()
    .minDistance(0)
    .enabled(!reduce)
    .onBegin((e) => {
      touchX.value = withSpring(Math.min(1, Math.max(-1, (e.x / size) * 2 - 1)), { duration: 250, dampingRatio: 0.7 });
      touchY.value = withSpring(Math.min(1, Math.max(-1, (e.y / size) * 2 - 1)), { duration: 250, dampingRatio: 0.7 });
      active.value = withSpring(1, { duration: 250, dampingRatio: 0.7 });
    })
    .onUpdate((e) => {
      touchX.value = withSpring(Math.min(1, Math.max(-1, (e.x / size) * 2 - 1)), { duration: 250, dampingRatio: 0.7 });
      touchY.value = withSpring(Math.min(1, Math.max(-1, (e.y / size) * 2 - 1)), { duration: 250, dampingRatio: 0.7 });
    })
    .onFinalize(() => {
      active.value = withSpring(0, { duration: 600, dampingRatio: 0.6 });
    });

  const tiltStyle = useAnimatedStyle(() => {
    const px = introX.value + (touchX.value - introX.value) * active.value;
    const py = introY.value + (touchY.value - introY.value) * active.value;
    return {
      transform: [
        { perspective: 600 },
        { rotateX: `${-py * maxAngle}deg` },
        { rotateY: `${px * maxAngle}deg` },
        { scale: 1 + 0.04 * active.value },
      ],
    };
  });

  /** Specular highlight that sits opposite the tilt, like light on glass. */
  const glareStyle = useAnimatedStyle(() => {
    const px = introX.value + (touchX.value - introX.value) * active.value;
    const py = introY.value + (touchY.value - introY.value) * active.value;
    return { transform: [{ translateX: -px * 0.6 * size }, { translateY: -py * 0.6 * size }] };
  });

  const entranceStyle = useAnimatedStyle(() => ({
    opacity: appeared.value,
    transform: [
      { perspective: 600 },
      { rotateX: `${interpolate(appeared.value, [0, 1], [18, 0])}deg` },
      { scale: interpolate(appeared.value, [0, 1], [0.86, 1]) },
    ],
  }));

  if (reduce) {
    return <View style={{ width: size, height: size, borderRadius: cornerRadius, overflow: 'hidden' }}>{children}</View>;
  }

  return (
    <Animated.View style={[{ width: size, height: size }, entranceStyle]}>
      <GestureDetector gesture={pan}>
        <Animated.View style={[{ width: size, height: size, borderRadius: cornerRadius, borderCurve: 'continuous', overflow: 'hidden' }, tiltStyle]}>
          {children}
          <Animated.View
            pointerEvents="none"
            style={[{ position: 'absolute', left: -size, top: -size, width: size * 3, height: size * 3 }, glareStyle]}>
            {/* The gradient spans one cover diagonal, starting 0.1 in from the top-left corner. */}
            <LinearGradient
              colors={['rgba(255,255,255,0)', 'rgba(255,255,255,0.28)', 'rgba(255,255,255,0.05)', 'rgba(255,255,255,0)']}
              locations={[0, 0.45, 0.6, 1]}
              start={{ x: 1.1 / 3, y: 1.1 / 3 }}
              end={{ x: 2.1 / 3, y: 2.1 / 3 }}
              style={{ flex: 1, mixBlendMode: 'screen' }}
            />
          </Animated.View>
        </Animated.View>
      </GestureDetector>
    </Animated.View>
  );
}
