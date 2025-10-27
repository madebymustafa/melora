import * as Haptics from 'expo-haptics';
import { useEffect, useRef, useState } from 'react';
import { BackHandler, Platform, StyleSheet, Text, View } from 'react-native';
import { Gesture, GestureDetector } from 'react-native-gesture-handler';
import Animated, { FadeIn, LinearTransition, useAnimatedStyle, useSharedValue, withTiming } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { useAppearance } from '@/core/settings';
import { p3Hex, Spacing, useColors } from '@/theme';
import { Appear, Floating, Glass, Motion, PressableScale } from '@/ui';

import { fadeOffset, scaleIn, scaleOut } from './motion';
import {
  allGenres,
  bubbleSlots,
  bubbleTints,
  initialDraft,
  selectedGenres,
  type DraftTheme,
  type PersonalizationDraft,
} from './personalizationModels';
import { AppearanceStep, GenresStep, GoalStep, HabitsStep } from './personalizationSteps';

export type PersonalizationFlowProps = { onFinish: () => void };

const STEP_COUNT = 4;

const titles = ['Pick your favorite genres', 'How do you enjoy your books?', 'Set Your Goal', 'Make it yours'];
const subtitles = [
  'Tell us what you like so we can recommend the perfect stories for you.',
  "We'll tailor your experience to match your habits.",
  'Select your theme and reading style.',
  'Select your theme and reading style.',
];

/**
 * Four-step personalization flow (genres, habits, goal, appearance) with a
 * shared title, four-segment stepper and primary button, anchored to the
 * bottom edge. Picked genres float above the panel in glass bubbles.
 *
 * Answers live in a local draft; hand them to your own persistence layer in
 * `onFinish`. The chosen theme is applied right away. Swipe from the left edge
 * (or use the system back gesture on Android) to go back.
 */
export function PersonalizationFlow({ onFinish }: PersonalizationFlowProps) {
  const colors = useColors();
  const insets = useSafeAreaInsets();
  const [, setAppearance] = useAppearance();
  const [step, setStep] = useState(0);
  const [forward, setForward] = useState(true);
  const [themeChosen, setThemeChosen] = useState(false);
  const [draft, setDraft] = useState<PersonalizationDraft>(() => initialDraft(colors.isDark ? 'dark' : 'light'));

  // Mirror the system appearance until the user picks a theme.
  const seeded: DraftTheme = colors.isDark ? 'dark' : 'light';
  const shownDraft = themeChosen ? draft : { ...draft, theme: seeded };

  const update = (patch: Partial<PersonalizationDraft>) => {
    if (patch.theme && patch.theme !== shownDraft.theme) {
      setThemeChosen(true);
      setAppearance(patch.theme);
    }
    setDraft((d) => ({ ...d, ...patch }));
  };

  const next = () => {
    if (step >= STEP_COUNT - 1) return onFinish();
    Haptics.selectionAsync().catch(() => {});
    setForward(true);
    setStep((s) => s + 1);
  };

  const back = () => {
    if (step === 0) return false;
    Haptics.selectionAsync().catch(() => {});
    setForward(false);
    setStep((s) => s - 1);
    return true;
  };

  const backRef = useRef(back);
  useEffect(() => {
    backRef.current = back;
  });

  useEffect(() => {
    if (Platform.OS !== 'android') return;
    const sub = BackHandler.addEventListener('hardwareBackPress', () => backRef.current());
    return () => sub.remove();
  }, []);

  // Swipe from the left edge to go back.
  const edgeSwipe = Gesture.Pan()
    .runOnJS(true)
    .hitSlop({ left: 0, width: 28 })
    .activeOffsetX(30)
    .failOffsetY([-30, 30])
    .onEnd((e) => {
      if (e.translationX > 80) back();
    });

  const bottom = Platform.OS === 'android' ? insets.bottom + Spacing.md : Spacing.md;
  const contentGap = step === 0 ? 40 : 32;
  const buttonTitle = step === 2 ? 'Set Goal' : 'Next';

  return (
    <GestureDetector gesture={edgeSwipe}>
      <View style={[styles.screen, { backgroundColor: colors.background }]}>
        <View style={[styles.bubbles, { paddingTop: insets.top }]} pointerEvents="none">
          <GenreBubbles genres={step === 0 ? selectedGenres(draft) : []} />
        </View>

        <Appear delay={50} scale={1} offset={24} spring={{ duration: Motion.smooth, dampingRatio: 1 }} style={[styles.panel, { paddingBottom: bottom }]}>
          <View style={{ gap: 20 }}>
            <Animated.View key={step} entering={FadeIn.duration(Motion.smooth)} style={{ gap: Spacing.sm }}>
              <Text style={[styles.title, { color: colors.foreground }]}>{titles[step]}</Text>
              <Text style={[styles.subtitle, { color: colors.fg(0.7) }]}>{subtitles[step]}</Text>
            </Animated.View>
            <View style={styles.stepper}>
              {Array.from({ length: STEP_COUNT }, (_, i) => (
                <StepperSegment key={i} active={i <= step} />
              ))}
            </View>
          </View>

          <Animated.View key={step} entering={fadeOffset(forward ? 24 : -24)} style={{ marginTop: contentGap }}>
            {step === 0 && <GenresStep draft={shownDraft} update={update} />}
            {step === 1 && <HabitsStep draft={shownDraft} update={update} />}
            {step === 2 && <GoalStep draft={shownDraft} update={update} />}
            {step === 3 && <AppearanceStep draft={shownDraft} update={update} />}
          </Animated.View>

          <PressableScale
            onPress={next}
            accessibilityRole="button"
            style={[styles.button, { marginTop: contentGap, backgroundColor: colors.primary }]}>
            <Text style={[styles.buttonLabel, { color: colors.primaryForeground }]}>{buttonTitle}</Text>
          </PressableScale>
        </Appear>
      </View>
    </GestureDetector>
  );
}

function StepperSegment({ active }: { active: boolean }) {
  const colors = useColors();
  const p = useSharedValue(active ? 1 : 0);
  useEffect(() => {
    p.value = withTiming(active ? 1 : 0, { duration: Motion.smooth });
  }, [active, p]);
  const fill = useAnimatedStyle(() => ({ opacity: p.value }));
  return (
    <View style={[styles.segment, { backgroundColor: colors.fg(0.2) }]}>
      <Animated.View style={[StyleSheet.absoluteFill, { backgroundColor: colors.fg(0.9) }, fill]} />
    </View>
  );
}

// MARK: - Genre bubbles

/**
 * Floating glass bubbles for the genres picked on the first step. A bubble pops
 * in when a chip is selected and out when it is deselected; up to seven slots,
 * the last one shows "+N" when more genres are picked.
 */
function GenreBubbles({ genres }: { genres: string[] }) {
  const colors = useColors();
  const shown = genres.slice(0, bubbleSlots.length);
  return (
    <View style={styles.bubbleCenter}>
      {allGenres.map((genre) => {
        const index = shown.indexOf(genre.name);
        if (index < 0) return null;
        const slot = bubbleSlots[index];
        const isOverflow = index === bubbleSlots.length - 1 && genres.length > bubbleSlots.length;
        return (
          <Animated.View
            key={genre.name}
            entering={scaleIn(0.3, Motion.pop)}
            exiting={scaleOut(0.3)}
            layout={LinearTransition.springify().dampingRatio(Motion.spring.dampingRatio).duration(Motion.spring.duration)}
            style={{
              position: 'absolute',
              left: slot.x - slot.size / 2,
              top: slot.y - slot.size / 2,
              width: slot.size,
              height: slot.size,
            }}>
            <Floating amplitude={6} rotation={3} period={4000 + index * 600} phase={index * 0.37} style={{ flex: 1 }}>
              <Glass tint={p3Hex(bubbleTints[index % bubbleTints.length], 0.18)} style={[styles.bubble, { borderRadius: slot.size / 2 }]}>
                {isOverflow ? (
                  <Text style={{ fontSize: slot.size * 0.3, fontWeight: '600', color: colors.foreground }}>
                    +{genres.length - index}
                  </Text>
                ) : (
                  <Text style={{ fontSize: slot.size * 0.44, lineHeight: slot.size * 0.56 }}>{genre.emoji}</Text>
                )}
              </Glass>
            </Floating>
          </Animated.View>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1 },
  bubbles: { flex: 1, alignItems: 'center', justifyContent: 'center' },
  bubbleCenter: { width: 0, height: 0 },
  panel: { paddingHorizontal: Spacing.md, paddingTop: 24 },
  title: { fontSize: 20, fontWeight: '500' },
  subtitle: { fontSize: 14, lineHeight: 19.5 },
  stepper: { flexDirection: 'row', gap: Spacing.sm },
  segment: { flex: 1, height: 4, borderRadius: 2, overflow: 'hidden' },
  button: { height: 48, borderRadius: 24, alignItems: 'center', justifyContent: 'center' },
  buttonLabel: { fontSize: 14, fontWeight: '500' },
  bubble: { flex: 1, alignItems: 'center', justifyContent: 'center' },
});
