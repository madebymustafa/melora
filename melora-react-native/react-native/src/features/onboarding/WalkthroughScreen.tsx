import * as Haptics from 'expo-haptics';
import { useEffect, useRef, useState } from 'react';
import { Platform, Pressable, StyleSheet, Text, View } from 'react-native';
import { Gesture, GestureDetector } from 'react-native-gesture-handler';
import Animated, { useAnimatedStyle, useSharedValue, withSpring } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Spacing, useColors } from '@/theme';
import { Appear, KitImage, Motion, PressableScale } from '@/ui';

import { fadeOffset, fadeOffsetOut, scaleIn, scaleOut } from './motion';

export type WalkthroughScreenProps = { onFinish?: () => void };

type Page = { id: number; image: string; title: string; message: string };

const pages: Page[] = [
  {
    id: 0,
    image: 'walkthrough-1',
    title: "Discover stories you'll love",
    message: 'Explore books, audiobooks, and genres tailored to your taste, from timeless classics to hidden gems.',
  },
  {
    id: 1,
    image: 'walkthrough-2',
    title: 'Read or listen, anytime',
    message: 'Your stories, always with you, wherever life takes you, in every moment.',
  },
  {
    id: 2,
    image: 'walkthrough-3',
    title: 'Share your journey',
    message: 'Earn badges, post reviews, and see what friends are reading, build your own reading story.',
  },
];

/** Horizontal distance the page text travels when it changes. */
const TEXT_SHIFT = 48;

/**
 * Three-page introduction shown on first launch.
 *
 * The illustration cross-fades between pages, the text slides in the swipe
 * direction and the page indicator stretches to the active page. Swipe
 * left/right or use the buttons.
 */
export function WalkthroughScreen({ onFinish }: WalkthroughScreenProps) {
  const colors = useColors();
  const insets = useSafeAreaInsets();
  const [index, setIndex] = useState(0);
  const [forward, setForward] = useState(true);
  const drag = useSharedValue(0);
  const isLast = index === pages.length - 1;

  const finish = () => onFinish?.();

  const advance = (step: number, finishAtEnd = true) => {
    const next = index + step;
    if (next < 0 || next >= pages.length) {
      if (next >= pages.length && finishAtEnd) finish();
      return;
    }
    setForward(step > 0);
    setIndex(next);
  };

  const firstRender = useRef(true);
  useEffect(() => {
    if (firstRender.current) {
      firstRender.current = false;
      return;
    }
    Haptics.selectionAsync().catch(() => {});
  }, [index]);

  const pan = Gesture.Pan()
    .runOnJS(true)
    .activeOffsetX([-20, 20])
    .failOffsetY([-20, 20])
    .onUpdate((e) => {
      drag.value = e.translationX;
    })
    .onEnd((e) => {
      const step = e.translationX < -60 ? 1 : e.translationX > 60 ? -1 : 0;
      if (step !== 0) advance(step, false);
    })
    .onFinalize(() => {
      drag.value = withSpring(0, Motion.spring);
    });

  const parallax = useAnimatedStyle(() => ({ transform: [{ translateX: drag.value * 0.4 }] }));
  const page = pages[index];
  const bottom = Platform.OS === 'android' ? insets.bottom + Spacing.md : Spacing.md;

  return (
    <GestureDetector gesture={pan}>
      <View style={[styles.screen, { backgroundColor: colors.background }]}>
        {/* Illustration: 603 pt picture; the second page sits higher, as in the design. */}
        <Animated.View style={[styles.illustration, parallax]} pointerEvents="none">
          <Animated.View key={page.id} entering={scaleIn(1.08)} exiting={scaleOut(0.94, 300)} style={StyleSheet.absoluteFill}>
            <KitImage
              name={page.image}
              style={{ width: '100%', height: 603, transform: [{ translateY: page.id === 1 ? -35 : 16 }] }}
            />
          </Animated.View>
        </Animated.View>

        <Appear delay={100} scale={0.96} offset={40} style={[styles.cardWrap, { bottom }]}>
          <View style={[styles.card, { backgroundColor: colors.elevated, borderColor: colors.border }]}>
            <View style={styles.textArea}>
              <Animated.View
                key={page.id}
                entering={fadeOffset(forward ? TEXT_SHIFT : -TEXT_SHIFT)}
                exiting={fadeOffsetOut(forward ? -TEXT_SHIFT : TEXT_SHIFT)}
                style={styles.text}>
                <Text style={[styles.title, { color: colors.foreground }]}>{page.title}</Text>
                <Text style={[styles.message, { color: colors.fg(0.7) }]}>{page.message}</Text>
              </Animated.View>
            </View>

            <View style={{ gap: 28 }}>
              <PageIndicator count={pages.length} index={index} />
              <PressableScale
                onPress={() => advance(1)}
                accessibilityRole="button"
                style={[styles.button, { backgroundColor: colors.primary }]}>
                <Text style={[styles.buttonLabel, { color: colors.primaryForeground }]}>{isLast ? 'Get started' : 'Next'}</Text>
              </PressableScale>
            </View>

            {!isLast && (
              <Animated.View entering={fadeOffset(0, 0, 200)} exiting={fadeOffsetOut(0, 0, 200)} style={styles.skipWrap}>
                <Pressable
                  onPress={finish}
                  accessibilityRole="button"
                  style={({ pressed }) => [styles.skip, { opacity: pressed ? 0.5 : 1 }]}>
                  <Text style={[styles.skipLabel, { color: colors.fg(0.4) }]}>Skip</Text>
                </Pressable>
              </Animated.View>
            )}
          </View>
        </Appear>
      </View>
    </GestureDetector>
  );
}

/** Capsule dots; the active one stretches. */
export function PageIndicator({ count, index }: { count: number; index: number }) {
  return (
    <View style={styles.indicator}>
      {Array.from({ length: count }, (_, i) => (
        <IndicatorDot key={i} active={i === index} />
      ))}
    </View>
  );
}

function IndicatorDot({ active }: { active: boolean }) {
  const colors = useColors();
  const p = useSharedValue(active ? 1 : 0);
  useEffect(() => {
    p.value = withSpring(active ? 1 : 0, Motion.spring);
  }, [active, p]);
  const animated = useAnimatedStyle(() => ({ width: 12 + 24 * p.value }));
  const fadeIn = useAnimatedStyle(() => ({ opacity: p.value }));
  return (
    <Animated.View style={[styles.dot, { backgroundColor: colors.fg(0.3) }, animated]}>
      <Animated.View style={[StyleSheet.absoluteFill, { backgroundColor: colors.fg(0.8), borderRadius: 2 }, fadeIn]} />
    </Animated.View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1 },
  illustration: { position: 'absolute', top: 0, left: 0, right: 0, height: 603 },
  cardWrap: { position: 'absolute', left: Spacing.md, right: Spacing.md, height: 458 },
  card: {
    flex: 1,
    padding: Spacing.md,
    borderRadius: 28,
    borderCurve: 'continuous',
    borderWidth: 0.5,
  },
  textArea: { flex: 1, overflow: 'hidden' },
  text: { position: 'absolute', top: 96, left: 0, right: 0, gap: Spacing.sm, alignItems: 'center' },
  title: { fontSize: 24, fontWeight: '500', lineHeight: 32, textAlign: 'center' },
  message: { fontSize: 13, lineHeight: 19, textAlign: 'center' },
  button: { height: 48, borderRadius: 24, alignItems: 'center', justifyContent: 'center' },
  buttonLabel: { fontSize: 14, fontWeight: '500' },
  skipWrap: { position: 'absolute', top: 8, right: 7 },
  skip: { paddingHorizontal: 20, paddingVertical: 14 },
  skipLabel: { fontSize: 11, fontWeight: '500' },
  indicator: { flexDirection: 'row', gap: 8, justifyContent: 'center' },
  dot: { height: 4, borderRadius: 2, overflow: 'hidden' },
});
