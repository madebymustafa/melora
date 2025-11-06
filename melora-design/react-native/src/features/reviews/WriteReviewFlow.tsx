import * as Haptics from 'expo-haptics';
import { useEffect, useRef, useState, type ComponentRef } from 'react';
import { KeyboardAvoidingView, Platform, ScrollView, StyleSheet, TextInput, View } from 'react-native';
import Animated, {
  Easing,
  useAnimatedProps,
  useAnimatedStyle,
  useSharedValue,
  withDelay,
  withSpring,
  withTiming,
  type EntryExitAnimationFunction,
} from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import Svg, { Path } from 'react-native-svg';

import { useAppState } from '@/core/appState';
import type { Review } from '@/core/models';
import { repo } from '@/core/repository';
import { Appear, AppText, Avatar, BookCover, Breathing, KitIcon, Motion, PressableScale, PrimaryButton } from '@/ui';
import { fonts, Radius, Spacing, useColors } from '@/theme';

import { selectionHaptic, StarRatingDisplay, StarRatingInput } from './components';

export type WriteReviewFlowProps = {
  bookId: string;
  onFinish: () => void;
  /** Receives the finished review (e.g. to show it in a list right away). */
  onSubmit?: (review: Review) => void;
};

type Step = 'feelings' | 'write' | 'success';

const characterLimit = 500;

const emotions = [
  { emoji: '😂', label: 'Funny' },
  { emoji: '🥰', label: 'Heartwarming' },
  { emoji: '😴', label: 'Boring' },
  { emoji: '😕', label: 'Confusing' },
  { emoji: '😊', label: 'Cozy' },
  { emoji: '🧑‍🏫', label: 'Informative' },
  { emoji: '💡', label: 'Inspiring' },
  { emoji: '🤯', label: 'Mind-blowing' },
  { emoji: '💪', label: 'Motivating' },
  { emoji: '📖', label: 'Page-turner' },
  { emoji: '🙄', label: 'Predictable' },
  { emoji: '😮', label: 'Unpredictable' },
];

function slideIn(dx: number): EntryExitAnimationFunction {
  return () => {
    'worklet';
    return {
      initialValues: { opacity: 0, transform: [{ translateX: dx }] },
      animations: {
        opacity: withTiming(1, { duration: 300 }),
        transform: [{ translateX: withSpring(0, { duration: 550, dampingRatio: 0.78 }) }],
      },
    };
  };
}

function slideOut(dx: number): EntryExitAnimationFunction {
  return () => {
    'worklet';
    return {
      initialValues: { opacity: 1, transform: [{ translateX: 0 }] },
      animations: {
        opacity: withTiming(0, { duration: 250 }),
        transform: [{ translateX: withSpring(dx, { duration: 550, dampingRatio: 0.78 }) }],
      },
    };
  };
}

/**
 * Two-step "Write a review" flow followed by a small celebratory success state:
 * 1. pick the emotions the title evoked, 2. rate with stars and write a few words.
 */
export function WriteReviewFlow({ bookId, onFinish, onSubmit }: WriteReviewFlowProps) {
  const colors = useColors();
  const insets = useSafeAreaInsets();
  const book = repo.book(bookId) ?? repo.books[0];
  const [step, setStep] = useState<Step>('feelings');
  const [forward, setForward] = useState(true);
  const [selected, setSelected] = useState<string[]>([]);
  const [rating, setRating] = useState(0);
  const [text, setText] = useState('');

  const go = (next: Step, isForward: boolean) => {
    setForward(isForward);
    setStep(next);
  };

  const submit = () => {
    if (!book) return;
    const review: Review = {
      id: `review-${Date.now()}`,
      bookId: book.id,
      userName: 'You',
      rating,
      text: text.trim(),
      tags: emotions.filter((e) => selected.includes(e.label)).map((e) => e.label.toLowerCase()),
      likes: 0,
      comments: 0,
      date: new Date().toISOString().slice(0, 10),
    };
    useAppState.getState().markReviewed(book.id);
    onSubmit?.(review);
    go('success', true);
  };

  if (!book) return null;

  const entering = step === 'success' ? undefined : slideIn(forward ? 60 : -60);
  const exiting = slideOut(forward ? -60 : 60);

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      {step === 'feelings' ? (
        <Animated.View key="feelings" entering={entering} exiting={exiting} style={StyleSheet.absoluteFill}>
          <View style={{ flex: 1, paddingTop: insets.top, paddingBottom: insets.bottom }}>
            <FeelingsStep
              selected={selected}
              onToggle={(label) =>
                setSelected((list) => (list.includes(label) ? list.filter((l) => l !== label) : [...list, label]))
              }
              onBack={onFinish}
              onNext={() => go('write', true)}
            />
          </View>
        </Animated.View>
      ) : null}
      {step === 'write' ? (
        <Animated.View key="write" entering={entering} exiting={exiting} style={StyleSheet.absoluteFill}>
          <View style={{ flex: 1, paddingTop: insets.top, paddingBottom: insets.bottom }}>
            <WriteStep
              bookId={book.id}
              rating={rating}
              onRating={setRating}
              text={text}
              onText={setText}
              onCancel={onFinish}
              onSend={submit}
            />
          </View>
        </Animated.View>
      ) : null}
      {step === 'success' ? (
        <Animated.View key="success" style={{ flex: 1, paddingTop: insets.top, paddingBottom: insets.bottom }}>
          <SuccessStep rating={rating} onDone={onFinish} />
        </Animated.View>
      ) : null}
    </View>
  );
}

// MARK: Step 1 — feelings

function FeelingsStep({
  selected,
  onToggle,
  onBack,
  onNext,
}: {
  selected: string[];
  onToggle: (label: string) => void;
  onBack: () => void;
  onNext: () => void;
}) {
  const colors = useColors();
  return (
    <View style={{ flex: 1, paddingHorizontal: Spacing.md, paddingTop: Spacing.lg, paddingBottom: Spacing.xs, gap: Spacing.md }}>
      <View style={{ flexDirection: 'row' }}>
        <PressableScale onPress={onBack} accessibilityRole="button" style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm }}>
          <KitIcon name="chevron.left" size={20} color={colors.foreground} />
          <AppText variant="lgMedium">Back</AppText>
        </PressableScale>
      </View>

      <View style={{ flex: 1 }} />

      <View style={[styles.card, { backgroundColor: colors.elevated, borderColor: colors.border, padding: Spacing.lg, gap: Spacing.sm, alignItems: 'center' }]}>
        <AppText variant="lgMedium" style={{ textAlign: 'center' }}>
          How did this title make you feel?
        </AppText>
        <AppText variant="xs" color={colors.foregroundMuted} style={{ textAlign: 'center', paddingHorizontal: Spacing.sm }}>
          Pick the emotions that best match your listening experience.
        </AppText>
        <View style={{ flexDirection: 'row', flexWrap: 'wrap', justifyContent: 'center', columnGap: 10, rowGap: 12, paddingTop: Spacing.sm }}>
          {emotions.map((emotion, offset) => (
            <Appear key={emotion.label} delay={100 + offset * 40} scale={0.7} offset={8}>
              <EmotionChip
                emoji={emotion.emoji}
                label={emotion.label}
                isSelected={selected.includes(emotion.label)}
                onPress={() => {
                  selectionHaptic();
                  onToggle(emotion.label);
                }}
              />
            </Appear>
          ))}
        </View>
      </View>

      <PrimaryButton title="Next" onPress={onNext} />
    </View>
  );
}

function EmotionChip({ emoji, label, isSelected, onPress }: { emoji: string; label: string; isSelected: boolean; onPress: () => void }) {
  const colors = useColors();
  return (
    <PressableScale
      onPress={onPress}
      accessibilityRole="button"
      accessibilityState={{ selected: isSelected }}
      style={{
        height: 40,
        paddingHorizontal: Spacing.md,
        borderRadius: 20,
        flexDirection: 'row',
        alignItems: 'center',
        gap: Spacing.xs,
        borderWidth: isSelected ? 1 : 0.5,
        borderColor: isSelected ? colors.fg(0.9) : colors.border,
      }}>
      <AppText style={{ fontSize: 12 }}>{emoji}</AppText>
      <AppText variant={isSelected ? 'smMedium' : 'sm'} color={isSelected ? colors.foreground : colors.fg(0.6)}>
        {label}
      </AppText>
    </PressableScale>
  );
}

// MARK: Step 2 — rate and write

function WriteStep({
  bookId,
  rating,
  onRating,
  text,
  onText,
  onCancel,
  onSend,
}: {
  bookId: string;
  rating: number;
  onRating: (r: number) => void;
  text: string;
  onText: (t: string) => void;
  onCancel: () => void;
  onSend: () => void;
}) {
  const colors = useColors();
  const book = repo.book(bookId);
  const author = book ? repo.author(book.authorId) : undefined;
  const input = useRef<ComponentRef<typeof TextInput>>(null);
  const canSend = rating > 0 && text.trim().length > 0;

  useEffect(() => {
    const t = setTimeout(() => input.current?.focus(), 450);
    return () => clearTimeout(t);
  }, []);

  return (
    <KeyboardAvoidingView style={{ flex: 1 }} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
      <ScrollView
        style={{ flex: 1 }}
        // Taps on the stars (and anywhere else) keep the keyboard up; drag down to dismiss it.
        keyboardShouldPersistTaps="always"
        keyboardDismissMode="interactive"
        showsVerticalScrollIndicator={false}
        contentContainerStyle={{ flexGrow: 1, paddingHorizontal: Spacing.md, paddingTop: Spacing.lg, paddingBottom: Spacing.xs, gap: Spacing.md }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
          <PressableScale onPress={onCancel} accessibilityRole="button" hitSlop={8}>
            <AppText variant="base">Cancel</AppText>
          </PressableScale>
          <PressableScale
            onPress={() => {
              input.current?.blur();
              onSend();
            }}
            disabled={!canSend}
            accessibilityRole="button"
            style={{
              height: 40,
              paddingHorizontal: Spacing.lg,
              borderRadius: 20,
              backgroundColor: colors.primary,
              justifyContent: 'center',
              opacity: canSend ? 1 : 0.4,
            }}>
            <AppText variant="baseMedium" color={colors.primaryForeground}>
              Send
            </AppText>
          </PressableScale>
        </View>

        {book ? (
          <View style={[styles.bookRow, { backgroundColor: colors.elevated, borderColor: colors.border }]}>
            <BookCover book={book} width={56} />
            <View style={{ flex: 1, gap: 2 }}>
              <AppText variant="xsMedium">{book.title}</AppText>
              <AppText variant="xs" color={colors.fg(0.7)}>
                {author?.name ?? ''}
              </AppText>
            </View>
          </View>
        ) : null}

        <View style={[styles.card, { flex: 1, minHeight: 260, padding: Spacing.md, gap: Spacing.sm, backgroundColor: colors.elevated, borderColor: colors.border }]}>
          <View style={{ flex: 1, flexDirection: 'row', alignItems: 'flex-start', gap: Spacing.sm }}>
            <Avatar image={repo.user.avatarImage} symbol={repo.user.avatarSymbol || 'person.fill'} size={32} />
            <TextInput
              ref={input}
              value={text}
              onChangeText={onText}
              maxLength={characterLimit}
              multiline
              placeholder="Share your thoughts…"
              placeholderTextColor={colors.foregroundMuted}
              style={[fonts.lg, { flex: 1, alignSelf: 'stretch', color: colors.foreground, textAlignVertical: 'top', paddingTop: 6, paddingBottom: 0, paddingHorizontal: 0 }]}
            />
          </View>
          <View style={{ alignItems: 'center', paddingVertical: Spacing.md, borderRadius: Radius.lg, backgroundColor: colors.background }}>
            <StarRatingInput
              rating={rating}
              onChange={onRating}
              size={32}
              spacing={8}
              filledColor={colors.isDark ? '#F0ABFC' : '#C026D3'}
            />
          </View>
        </View>
      </ScrollView>
    </KeyboardAvoidingView>
  );
}

// MARK: Success

function SuccessStep({ rating, onDone }: { rating: number; onDone: () => void }) {
  const colors = useColors();
  return (
    <Animated.View entering={slideIn(0)} style={{ flex: 1, gap: Spacing.lg, paddingBottom: Spacing.xs }}>
      <View style={{ flex: 1 }} />
      <View style={{ height: 220, alignItems: 'center', justifyContent: 'center' }}>
        <ReviewSuccessBadge />
      </View>
      <View style={{ alignItems: 'center', gap: Spacing.sm, paddingHorizontal: Spacing.lg }}>
        <Appear delay={700}>
          <AppText variant="title">Thanks for your review!</AppText>
        </Appear>
        <Appear delay={800}>
          <AppText variant="base" color={colors.foregroundMuted} style={{ textAlign: 'center' }}>
            Your thoughts help other listeners find their next story.
          </AppText>
        </Appear>
        <Appear delay={900} style={{ paddingTop: Spacing.xs }}>
          <StarRatingDisplay rating={rating} size={22} spacing={6} />
        </Appear>
      </View>
      <View style={{ flex: 1 }} />
      <Appear delay={1000} style={{ paddingHorizontal: Spacing.md }}>
        <PrimaryButton title="Done" onPress={onDone} />
      </Appear>
    </Animated.View>
  );
}

const AnimatedPath = Animated.createAnimatedComponent(Path);
const checkLength = 80;

/** Pops in a badge, draws its checkmark and bursts a little confetti. */
function ReviewSuccessBadge() {
  const colors = useColors();
  const palette = [colors.warning, colors.successBright, colors.info, colors.destructive, colors.foreground];
  const badge = useSharedValue(0);
  const check = useSharedValue(0);
  const [burst, setBurst] = useState(false);

  useEffect(() => {
    badge.value = withDelay(100, withSpring(1, Motion.pop));
    check.value = withDelay(550, withTiming(1, { duration: 400, easing: Easing.out(Easing.ease) }));
    const t1 = setTimeout(() => Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => {}), 150);
    const t2 = setTimeout(() => setBurst(true), 950);
    return () => {
      clearTimeout(t1);
      clearTimeout(t2);
    };
  }, [badge, check]);

  const badgeStyle = useAnimatedStyle(() => ({
    opacity: Math.min(1, badge.value),
    transform: [{ scale: 0.2 + 0.8 * badge.value }],
  }));
  const checkProps = useAnimatedProps(() => ({ strokeDashoffset: checkLength * (1 - check.value) }));

  return (
    <View style={{ width: 260, height: 220, alignItems: 'center', justifyContent: 'center' }}>
      {Array.from({ length: 18 }, (_, index) => (
        <ConfettiPiece key={index} index={index} color={palette[index % palette.length]} burst={burst} />
      ))}
      <Breathing amount={0.03} period={3000}>
        <Animated.View
          style={[{ width: 104, height: 104, borderRadius: 52, backgroundColor: colors.success, alignItems: 'center', justifyContent: 'center' }, badgeStyle]}>
          <Svg width={52} height={42} viewBox="-4 -4 52 42">
            <AnimatedPath
              d="M0 20.4 L15.84 34 L44 0"
              stroke="#FFFFFF"
              strokeWidth={7}
              strokeLinecap="round"
              strokeLinejoin="round"
              fill="none"
              strokeDasharray={`${checkLength} ${checkLength}`}
              animatedProps={checkProps}
            />
          </Svg>
        </Animated.View>
      </Breathing>
    </View>
  );
}

function ConfettiPiece({ index, color, burst }: { index: number; color: string; burst: boolean }) {
  const p = useSharedValue(0);
  const angle = (index / 18) * 2 * Math.PI + (index % 3) * 0.12;
  const distance = 80 + ((index * 37) % 50);
  const even = index % 2 === 0;

  useEffect(() => {
    if (burst) p.value = withDelay((index % 4) * 40, withTiming(1, { duration: 1300, easing: Easing.out(Easing.ease) }));
  }, [burst, index, p]);

  const style = useAnimatedStyle(() => ({
    opacity: 1 - p.value,
    transform: [
      { translateX: Math.cos(angle) * distance * p.value },
      { translateY: Math.sin(angle) * distance * p.value },
      { rotate: `${index * 70 * p.value}deg` },
    ],
  }));

  return (
    <Animated.View
      style={[{ position: 'absolute', width: even ? 8 : 5, height: even ? 5 : 10, borderRadius: 2, backgroundColor: color }, style]}
    />
  );
}

const styles = StyleSheet.create({
  card: {
    borderRadius: Radius.xl,
    borderCurve: 'continuous',
    borderWidth: 0.5,
    width: '100%',
  },
  bookRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: Spacing.sm,
    padding: Spacing.xs,
    borderRadius: Radius.md,
    borderCurve: 'continuous',
    borderWidth: 0.5,
  },
});
