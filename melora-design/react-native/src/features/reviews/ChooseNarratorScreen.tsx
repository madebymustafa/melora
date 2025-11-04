import { useEffect, useRef, useState } from 'react';
import { ScrollView, View } from 'react-native';
import Animated, {
  cancelAnimation,
  Easing,
  FadeIn,
  FadeOut,
  useAnimatedProps,
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withRepeat,
  withTiming,
  type SharedValue,
} from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import Svg, { Circle } from 'react-native-svg';

import type { Narrator } from '@/core/models';
import { repo } from '@/core/repository';
import { Appear, AppText, Avatar, KitIcon, PressableScale, SegmentedControl } from '@/ui';
import { Spacing, useColors } from '@/theme';

import { compactCount, PersonVerifiedBadge, selectionHaptic } from './components';

export type ChooseNarratorScreenProps = { bookId: string; onClose: () => void };

const sampleDuration = 6000;
const filters = ['All', 'Ai Voice', 'Narrators'];

/** Mock AI voice offered next to the human narrators. */
const aiVoice: Narrator = {
  id: 'ai-aurora',
  name: 'Aurora',
  bio: 'AI generated voice',
  avatarSymbol: 'waveform.circle.fill',
  avatarImage: 'voice-aurora',
  followers: 9_000,
};

const isAI = (n: Narrator) => n.id.startsWith('ai-');

/**
 * "Choose Your Narrator": filter, narrator list and sample playback. Sample
 * playback is simulated (an animated waveform and progress ring). Tapping a
 * row selects that voice.
 */
export function ChooseNarratorScreen({ bookId, onClose }: ChooseNarratorScreenProps) {
  const colors = useColors();
  const insets = useSafeAreaInsets();
  const book = repo.book(bookId) ?? repo.books[0];
  const [filter, setFilter] = useState(0);
  const [selectedId, setSelectedId] = useState(book?.narratorId ?? '');
  const [playingId, setPlayingId] = useState<string | null>(null);
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null);

  useEffect(() => () => {
    if (timer.current) clearTimeout(timer.current);
  }, []);

  const all = [...repo.narrators, aiVoice];
  const voices = filter === 1 ? all.filter(isAI) : filter === 2 ? all.filter((n) => !isAI(n)) : all;

  const titleCount = (n: Narrator) => (isAI(n) ? 12 : Math.max(1, repo.books.filter((b) => b.narratorId === n.id).length));

  const toggleSample = (id: string) => {
    if (timer.current) clearTimeout(timer.current);
    if (playingId === id) {
      setPlayingId(null);
      return;
    }
    setPlayingId(id);
    timer.current = setTimeout(() => setPlayingId(null), sampleDuration);
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.elevated, paddingTop: Spacing.md, paddingHorizontal: Spacing.md, gap: Spacing.md }}>
      <View style={{ height: 40, alignItems: 'center', justifyContent: 'center' }}>
        <AppText variant="baseMedium">Choose Your Narrator</AppText>
        <PressableScale
          onPress={onClose}
          accessibilityRole="button"
          accessibilityLabel="Close"
          style={{
            position: 'absolute',
            right: 0,
            width: 40,
            height: 40,
            borderRadius: 20,
            backgroundColor: colors.muted,
            alignItems: 'center',
            justifyContent: 'center',
          }}>
          <KitIcon name="icon-close" size={16} color={colors.foreground} />
        </PressableScale>
      </View>

      <AppText variant="xs" color={colors.fg(0.7)} style={{ textAlign: 'center' }}>
        You can change how this book sounds anytime. Pick from professional narrators already available, or let AI generate a voice that matches your style. Once selected, the book will play in that voice.
      </AppText>

      <View style={{ width: 227, alignSelf: 'center' }}>
        <SegmentedControl
          options={filters}
          selectedIndex={filter}
          onChange={(i) => {
            selectionHaptic();
            setFilter(i);
          }}
        />
      </View>

      <ScrollView style={{ flex: 1 }} showsVerticalScrollIndicator={false} contentContainerStyle={{ paddingBottom: insets.bottom + Spacing.md }}>
        {voices.map((voice, offset) => (
          <Appear key={`${filter}-${voice.id}`} delay={offset * 50} scale={0.97} offset={8}>
            <NarratorRow
              narrator={voice}
              titles={titleCount(voice)}
              isSelected={selectedId === voice.id}
              isPlaying={playingId === voice.id}
              onToggleSample={() => toggleSample(voice.id)}
              onSelect={() => {
                if (selectedId !== voice.id) selectionHaptic();
                setSelectedId(voice.id);
              }}
            />
          </Appear>
        ))}
      </ScrollView>
    </View>
  );
}

const AnimatedCircle = Animated.createAnimatedComponent(Circle);
const ringRadius = 32.5;
const ringLength = 2 * Math.PI * ringRadius;

function NarratorRow({
  narrator,
  titles,
  isSelected,
  isPlaying,
  onToggleSample,
  onSelect,
}: {
  narrator: Narrator;
  titles: number;
  isSelected: boolean;
  isPlaying: boolean;
  onToggleSample: () => void;
  onSelect: () => void;
}) {
  const colors = useColors();
  const ai = isAI(narrator);
  const progress = useSharedValue(0);

  useEffect(() => {
    if (isPlaying) {
      progress.value = 0;
      progress.value = withTiming(1, { duration: sampleDuration, easing: Easing.linear });
    } else {
      progress.value = withTiming(0, { duration: 200, easing: Easing.out(Easing.ease) });
    }
  }, [isPlaying, progress]);

  const ringProps = useAnimatedProps(() => ({ strokeDashoffset: ringLength * (1 - progress.value) }));

  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md, paddingVertical: Spacing.sm }}>
      <PressableScale onPress={onToggleSample} accessibilityRole="button" accessibilityLabel={isPlaying ? 'Pause sample' : 'Play sample'}>
        <View style={{ width: 68, height: 68, alignItems: 'center', justifyContent: 'center' }}>
          <Avatar image={narrator.avatarImage} symbol={narrator.avatarSymbol} size={64} seed={narrator.id} />
          {isPlaying ? (
            <Animated.View
              entering={FadeIn.duration(200)}
              exiting={FadeOut.duration(200)}
              style={{ position: 'absolute', width: 64, height: 64, borderRadius: 32, backgroundColor: 'rgba(0,0,0,0.35)', alignItems: 'center', justifyContent: 'center' }}>
              <KitIcon name="icon-pause" size={18} color="#FFFFFF" />
            </Animated.View>
          ) : null}
          <Svg width={68} height={68} style={{ position: 'absolute', transform: [{ rotate: '-90deg' }] }} pointerEvents="none">
            <AnimatedCircle
              cx={34}
              cy={34}
              r={ringRadius}
              stroke={colors.destructive}
              strokeWidth={3}
              strokeLinecap="round"
              fill="none"
              strokeDasharray={`${ringLength} ${ringLength}`}
              animatedProps={ringProps}
            />
          </Svg>
        </View>
      </PressableScale>

      <PressableScale onPress={onSelect} accessibilityRole="button" accessibilityState={{ selected: isSelected }} style={{ flex: 1, gap: Spacing.xs }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md }}>
          <View style={{ flex: 1, flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
            <AppText variant="smMedium" color={colors.fg(0.9)} numberOfLines={1} style={{ flexShrink: 1 }}>
              {ai ? `${narrator.name} (AI Voice)` : narrator.name}
            </AppText>
            {ai ? <AIBadge /> : <PersonVerifiedBadge />}
          </View>
          {isSelected ? (
            <KitIcon name="checkmark" size={14} color={colors.foreground} />
          ) : (
            <KitIcon name="icon-ellipsis-vertical" size={12} color={colors.fg(0.9)} />
          )}
        </View>
        <View style={{ height: 16, justifyContent: 'center' }}>
          {isPlaying ? (
            <Animated.View key="wave" entering={FadeIn.duration(200)} exiting={FadeOut.duration(150)}>
              <Waveform />
            </Animated.View>
          ) : (
            <Animated.View key="meta" entering={FadeIn.duration(200)} style={{ flexDirection: 'row', gap: Spacing.xxs }}>
              <AppText variant="xs" color={colors.fg(0.6)}>
                {compactCount(narrator.followers)} Followers
              </AppText>
              <AppText variant="xs" color={colors.fg(0.5)}>
                •
              </AppText>
              <AppText variant="xs" color={colors.fg(0.6)}>
                {titles === 1 ? '1 Title' : `${titles} Titles`}
              </AppText>
            </Animated.View>
          )}
        </View>
      </PressableScale>

      <View pointerEvents="none" style={{ position: 'absolute', left: 80, right: 0, bottom: 0, height: 0.5, backgroundColor: colors.border }} />
    </View>
  );
}

function AIBadge() {
  return (
    <View
      style={{
        height: 24,
        paddingHorizontal: Spacing.xs,
        borderRadius: 12,
        flexDirection: 'row',
        alignItems: 'center',
        gap: Spacing.xxs,
        backgroundColor: '#4C2A9A',
        borderWidth: 1,
        borderColor: 'rgba(124,92,224,0.5)',
      }}>
      <KitIcon name="icon-sparkles" size={14} color="#FFFFFF" />
      <AppText variant="xsMedium" color="#FFFFFF">
        AI
      </AppText>
    </View>
  );
}

/** Small animated bar waveform shown while a sample plays. */
function Waveform() {
  const reduce = useReducedMotion();
  const t = useSharedValue(0);
  useEffect(() => {
    if (reduce) return;
    t.value = withRepeat(withTiming(1000, { duration: 1000 * 1000, easing: Easing.linear }), -1, false);
    return () => cancelAnimation(t);
  }, [reduce, t]);
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: 3, height: 16 }}>
      {Array.from({ length: 24 }, (_, i) => (
        <WaveBar key={i} index={i} t={t} still={reduce} />
      ))}
    </View>
  );
}

function WaveBar({ index, t, still }: { index: number; t: SharedValue<number>; still: boolean }) {
  const colors = useColors();
  const style = useAnimatedStyle(() => {
    const wave = still ? 0.5 : (Math.sin(t.value * 6 + index * 0.7) + Math.sin(t.value * 3.3 + index * 1.9) + 2) / 4;
    return { height: 4 + 14 * wave };
  });
  return <Animated.View style={[{ width: 3, borderRadius: 1.5, backgroundColor: colors.fg(0.8) }, style]} />;
}
