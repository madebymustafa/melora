import { LinearGradient } from 'expo-linear-gradient';
import { useEffect } from 'react';
import { StyleSheet, Text, View, type StyleProp, type ViewStyle } from 'react-native';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import Svg, { Defs, Ellipse, RadialGradient, Stop } from 'react-native-svg';

import { useColors, withAlpha } from '@/theme';
import { Floating, Glass, KitImage, Motion } from '@/ui';

import { PopIn } from './motion';

export type SplashScreenProps = {
  onFinish?: () => void;
  /** Time on screen in milliseconds before `onFinish` is called. */
  duration?: number;
  style?: StyleProp<ViewStyle>;
};

/** Canvas size of the design; every position below is measured in it. */
const CANVAS = { width: 370, height: 353 };

type Cover = { id: number; image: string; x: number; y: number; size: number; rotation: number };

/** Cover centers in canvas coordinates. */
const covers: Cover[] = [
  { id: 0, image: 'cover-ikigai', x: 92, y: 80, size: 78, rotation: -16 },
  { id: 1, image: 'cover-the-lord-of-the-rings', x: 237, y: 56, size: 84, rotation: 12 },
  { id: 2, image: 'cover-1984', x: 318, y: 205, size: 80, rotation: 14 },
  { id: 3, image: 'cover-the-burning-island', x: 70, y: 232, size: 78, rotation: -38 },
  { id: 4, image: 'cover-dune', x: 226, y: 286, size: 88, rotation: 8 },
];

type Emoji = { id: number; glyph: string; x: number; y: number; size: number };

const backEmojis: Emoji[] = [
  { id: 0, glyph: '📮', x: 36, y: 131.5, size: 34 },
  { id: 1, glyph: '🧠', x: 84, y: 46.5, size: 30 },
];
const midEmojis: Emoji[] = [
  { id: 2, glyph: '🔖', x: 339, y: 111, size: 30 },
  { id: 3, glyph: '📕', x: 280, y: 47.5, size: 30 },
];
const frontEmojis: Emoji[] = [{ id: 4, glyph: '🎧', x: 137, y: 288.6, size: 30 }];

/** Soft color glows (top-left origin and size in canvas coordinates). */
const glows = [
  { id: 'purple', color: '#BF5AF2', x: 10, y: 103, w: 146, h: 122 },
  { id: 'pink', color: '#FF375F', x: 227, y: 83, w: 116, h: 95 },
  { id: 'periwinkle', color: '#8C99FF', x: 117, y: 9, w: 132, h: 64 },
  { id: 'cyan', color: '#64D2FF', x: 237, y: 11, w: 71, h: 59 },
];
/** Extra room around each glow for its soft edge. */
const GLOW_SPREAD = 30;

const fill = StyleSheet.absoluteFill;

/**
 * Launch screen, laid out on the 370 × 353 canvas of the design.
 *
 * Back to front: soft color glows and emojis, three faint outer glass capsules,
 * book covers, a frosted inner capsule, the core with the logo, and a bottom
 * fade into the background. Calls `onFinish` after `duration` milliseconds.
 */
export function SplashScreen({ onFinish, duration = 2600, style }: SplashScreenProps) {
  const colors = useColors();

  useEffect(() => {
    if (!onFinish) return;
    const timer = setTimeout(onFinish, duration);
    return () => clearTimeout(timer);
  }, [onFinish, duration]);

  return (
    <View style={[styles.screen, { backgroundColor: colors.background }, style]} pointerEvents="none">
      <View style={styles.canvas}>
        <Glows />
        <Emojis items={backEmojis} />
        <OuterCapsule width={434} height={540} x={-32} y={-93.5} delay={420} strength={0.35} />
        <Emojis items={midEmojis} />
        <OuterCapsule width={362} height={460} x={4} y={-53.5} delay={300} strength={0.6} />
        <OuterCapsule width={304} height={384} x={33} y={-15.5} delay={180} strength={0.85} />
        <Emojis items={frontEmojis} />
        <Covers />
        <InnerGlass />
        <LinearGradient
          colors={[withAlpha(colors.background, 0), colors.background]}
          style={{ position: 'absolute', left: -16, top: 163.5, width: 402, height: 341 }}
          pointerEvents="none"
        />
      </View>
    </View>
  );
}

function Glows() {
  const opacity = useSharedValue(0);
  useEffect(() => {
    opacity.value = withTiming(0.75, { duration: 1000, easing: Easing.out(Easing.ease) });
  }, [opacity]);
  const animated = useAnimatedStyle(() => ({ opacity: opacity.value }));
  const pad = GLOW_SPREAD;
  return (
    <Animated.View style={[{ position: 'absolute', left: -pad, top: -pad }, animated]}>
      <Svg width={CANVAS.width + pad * 2} height={CANVAS.height + pad * 2}>
        <Defs>
          {glows.map((g) => (
            <RadialGradient key={g.id} id={`glow-${g.id}`} cx="50%" cy="50%" r="50%">
              <Stop offset="0" stopColor={g.color} stopOpacity={1} />
              <Stop offset="0.45" stopColor={g.color} stopOpacity={0.8} />
              <Stop offset="1" stopColor={g.color} stopOpacity={0} />
            </RadialGradient>
          ))}
        </Defs>
        {glows.map((g) => (
          <Ellipse
            key={g.id}
            cx={g.x + g.w / 2 + pad}
            cy={g.y + g.h / 2 + pad}
            rx={g.w / 2 + pad}
            ry={g.h / 2 + pad}
            fill={`url(#glow-${g.id})`}
          />
        ))}
      </Svg>
    </Animated.View>
  );
}

function Emojis({ items }: { items: Emoji[] }) {
  return (
    <>
      {items.map((item) => (
        <PopIn key={item.id} style={fill} delay={300 + item.id * 50} spring={{ duration: 700, dampingRatio: 0.6 }}>
          <Floating
            amplitude={4}
            rotation={5}
            period={(4 + (item.id % 3)) * 1000}
            phase={item.id}
            style={{
              position: 'absolute',
              left: item.x - item.size,
              top: item.y - item.size,
              width: item.size * 2,
              height: item.size * 2,
              alignItems: 'center',
              justifyContent: 'center',
            }}>
            <Text style={{ fontSize: item.size, lineHeight: item.size * 1.25 }}>{item.glyph}</Text>
          </Floating>
        </PopIn>
      ))}
    </>
  );
}

/** Outer glass capsule; outer rings are fainter (`strength`). Grows out from behind the inner capsule. */
function OuterCapsule({
  width,
  height,
  x,
  y,
  delay,
  strength,
}: {
  width: number;
  height: number;
  x: number;
  y: number;
  delay: number;
  strength: number;
}) {
  return (
    <PopIn style={fill} delay={delay} from={0.25} spring={{ duration: 650, dampingRatio: 0.78 }}>
      <View
        style={{
          position: 'absolute',
          left: x,
          top: y,
          width,
          height,
          opacity: strength,
          borderRadius: Math.min(width, height) / 2,
          shadowColor: '#000',
          shadowOpacity: 0.05 * strength,
          shadowRadius: 24,
          shadowOffset: { width: 0, height: 14 },
        }}>
        <Glass variant="clear" style={{ flex: 1, borderRadius: Math.min(width, height) / 2 }} />
      </View>
    </PopIn>
  );
}

function Covers() {
  return (
    <>
      {covers.map((cover) => (
        <PopIn key={cover.id} style={fill} delay={150 + cover.id * 50} from={0.6} spring={{ duration: 900, dampingRatio: 0.75 }}>
          <Floating
            amplitude={3}
            rotation={1.5}
            period={(5 + (cover.id % 3)) * 1000}
            phase={cover.id}
            style={{
              position: 'absolute',
              left: cover.x - cover.size / 2,
              top: cover.y - cover.size / 2,
              width: cover.size,
              height: cover.size,
            }}>
            <View
              style={{
                flex: 1,
                transform: [{ rotate: `${cover.rotation}deg` }],
                borderRadius: 8,
                shadowColor: '#000',
                shadowOpacity: 0.2,
                shadowRadius: 10,
                shadowOffset: { width: 0, height: 6 },
                elevation: 6,
              }}>
              <KitImage name={cover.image} style={{ width: cover.size, height: cover.size, borderRadius: 8 }} />
            </View>
          </Floating>
        </PopIn>
      ))}
    </>
  );
}

/** Inner glass capsule (236 × 298 at 67, 27.5) with the core and logo on top. */
function InnerGlass() {
  const colors = useColors();
  const frame = { x: 67, y: 27.5, width: 236, height: 298 };
  return (
    <PopIn style={fill} delay={50} spring={{ duration: 550, dampingRatio: 0.72 }}>
      <Glass
        variant="clear"
        style={{ position: 'absolute', left: frame.x, top: frame.y, width: frame.width, height: frame.height, borderRadius: frame.width / 2 }}
      />
      {/* Core (168 × 208 at 32, 45 inside the inner capsule). */}
      <View
        style={{
          position: 'absolute',
          left: frame.x + 32,
          top: frame.y + 45,
          width: 168,
          height: 208,
          borderRadius: 84,
          backgroundColor: colors.background,
          shadowColor: '#000',
          shadowOpacity: 0.08,
          shadowRadius: 20,
          shadowOffset: { width: 0, height: 8 },
          elevation: 8,
        }}
      />
      {/* Icon and wordmark. */}
      <PopIn
        delay={220}
        from={0.6}
        spring={Motion.pop}
        style={{
          position: 'absolute',
          left: frame.x + 78.5 + 39.5 - 55,
          top: frame.y + 100.5 + 48.5 - 48.5,
          width: 110,
          height: 97,
          alignItems: 'center',
          justifyContent: 'center',
          gap: 6,
        }}>
        <KitImage name="logo-icon" contentFit="contain" style={{ width: 110, height: 60 }} />
        <Text style={{ fontSize: 24, fontWeight: '800', fontStyle: 'italic', color: colors.foreground }}>Melora</Text>
      </PopIn>
    </PopIn>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, alignItems: 'center', justifyContent: 'center', overflow: 'hidden' },
  canvas: { width: CANVAS.width, height: CANVAS.height },
});
