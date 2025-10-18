import * as Haptics from 'expo-haptics';
import { LinearGradient } from 'expo-linear-gradient';
import { useHeaderHeight } from 'expo-router/react-navigation';
import { useEffect, useMemo, useRef, useState } from 'react';
import { Platform, StyleSheet, Text, View } from 'react-native';
import Animated, { Easing, useAnimatedStyle, useReducedMotion, useSharedValue, withSpring, withTiming } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { player } from '@/core/player';
import { nav } from '@/navigation/nav';
import { Appear, Glass, KitIcon, KitImage, PressableScale, ScreenHeader } from '@/ui';
import { Spacing, useColors, withAlpha } from '@/theme';

import { openChat, showTalkMenu } from './actions';
import { AICircleButton, AIPortrait, pickPhoto, useMicColors } from './components';
import { findPersona, type AIPersona } from './models';
import { MoreButton } from './PersonaChat';
import { sessionFor, useChatSession } from './session';

/** Words per visual line, used to keep the active line in view. */
const WORDS_PER_LINE = 6;
const LINE_HEIGHT = 32;
const WINDOW = 6;
const WORD_MS = 380;

export type AITalkScreenProps = {
  bookId: string;
  characterId: string;
  /** True when pushed from the persona's chat; the transcript button then goes back to it. */
  fromChat?: boolean;
};

/** "Talk to a Character": the portrait inside two glass rings, a karaoke-style transcript and the voice controls. */
export function AITalkScreen({ bookId, characterId, fromChat }: AITalkScreenProps) {
  const persona = useMemo(() => findPersona(bookId, characterId), [bookId, characterId]);
  if (!persona) {
    return (
      <View style={{ flex: 1 }}>
        <ScreenHeader title="" />
      </View>
    );
  }
  return <Talk bookId={bookId} persona={persona} fromChat={!!fromChat} />;
}

function Talk({ bookId, persona, fromChat }: { bookId: string; persona: AIPersona; fromChat: boolean }) {
  const colors = useColors();
  const insets = useSafeAreaInsets();
  const headerHeight = useHeaderHeight();
  const reduce = useReducedMotion();
  const { mic, ring } = useMicColors();
  const session = sessionFor(persona);
  const { messages, isReplying } = useChatSession(session);
  const nextSuggestion = useRef(0);

  useEffect(() => player.suppressMiniPlayer(), []);
  useEffect(() => {
    if (!fromChat) return () => session.cancel();
  }, [fromChat, session]);

  const replying = useRef(isReplying);
  useEffect(() => {
    if (replying.current !== isReplying) void Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Medium);
    replying.current = isReplying;
  }, [isReplying]);

  const passage = useMemo(() => {
    const reply = [...messages].reverse().find((m) => m.role === 'assistant' && m.text);
    if (reply && (messages.length > persona.history.length + 1 || !persona.spokenSample)) return reply.text;
    return persona.spokenSample ?? [...messages].reverse().find((m) => m.role === 'assistant')?.text ?? '';
  }, [messages, persona]);
  const words = useMemo(() => passage.split(' ').filter(Boolean), [passage]);
  const end = Math.max(words.length - WINDOW, 0);

  // Advance the highlighted phrase word by word; a new passage starts from its first word.
  const [progress, setProgress] = useState({ passage, cursor: 0 });
  const cursor = reduce ? 14 : progress.passage === passage ? progress.cursor : 0;
  useEffect(() => {
    if (reduce) return;
    const timer = setInterval(
      () =>
        setProgress((p) => {
          const current = p.passage === passage ? p.cursor : 0;
          if (p.passage === passage && current >= end) return p;
          return { passage, cursor: current < end ? current + 1 : current };
        }),
      WORD_MS,
    );
    return () => clearInterval(timer);
  }, [passage, end, reduce]);

  const isSpeaking = !reduce && (isReplying || cursor < end);

  const askNext = () => {
    const list = persona.suggestions;
    if (!list.length) return;
    session.send(list[nextSuggestion.current % list.length]);
    nextSuggestion.current += 1;
  };

  const openTranscript = () => (fromChat ? nav.back() : openChat(bookId, persona));

  const addPhoto = async () => {
    const image = await pickPhoto('library');
    if (image) session.sendImage(image);
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <ScreenHeader title="" right={<MoreButton onPress={() => showTalkMenu(bookId, persona)} />} />
      <View
        style={{
          flex: 1,
          alignItems: 'center',
          gap: Spacing.lg,
          paddingTop: (Platform.OS === 'ios' ? headerHeight : 0) + 80 - 56 + Spacing.md,
        }}>
        <Hero persona={persona} speaking={isSpeaking} />
        <Transcript words={words} cursor={cursor} />
      </View>
      <View
        style={{
          flexDirection: 'row',
          justifyContent: 'center',
          alignItems: 'center',
          gap: Spacing.lg,
          padding: Spacing.md,
          paddingBottom: Spacing.md + insets.bottom,
        }}>
        <AICircleButton icon="icon-plus" label="Add photo" onPress={addPhoto} />
        <AICircleButton icon="icon-feather" label="Transcript" onPress={openTranscript} />
        <AICircleButton icon="icon-more" label="More options" onPress={() => showTalkMenu(bookId, persona)} />
        <PressableScale
          onPress={askNext}
          disabled={isReplying}
          accessibilityRole="button"
          accessibilityLabel="Ask a question"
          style={{
            width: 56,
            height: 56,
            borderRadius: 28,
            borderWidth: 4,
            borderColor: ring,
            alignItems: 'center',
            justifyContent: 'center',
            margin: -4,
          }}>
          <View style={{ width: 48, height: 48, borderRadius: 24, backgroundColor: mic, alignItems: 'center', justifyContent: 'center' }}>
            <KitIcon name="icon-mic" size={16} color="#FFFFFF" />
          </View>
        </PressableScale>
      </View>
    </View>
  );
}

/** Two glass rings over the orange artwork. While the character speaks they pulse to a simulated voice level. */
function Hero({ persona, speaking }: { persona: AIPersona; speaking: boolean }) {
  const colors = useColors();
  const outer = useSharedValue(0);
  const inner = useSharedValue(0);

  useEffect(() => {
    const set = (level: number) => {
      outer.value = withSpring(level, { duration: 320, dampingRatio: 0.55 });
      inner.value = withSpring(level, { duration: 260, dampingRatio: 0.5 });
    };
    if (!speaking) {
      set(0);
      return;
    }
    let timer: ReturnType<typeof setTimeout>;
    let cancelled = false;
    const rand = (min: number, max: number) => min + Math.random() * (max - min);
    // Random syllable-like peaks while speaking.
    const peak = () => {
      if (cancelled) return;
      set(rand(0.25, 1));
      timer = setTimeout(() => {
        if (cancelled) return;
        set(rand(0, 0.3));
        timer = setTimeout(peak, rand(90, 180));
      }, rand(140, 260));
    };
    peak();
    return () => {
      cancelled = true;
      clearTimeout(timer);
    };
  }, [speaking, outer, inner]);

  const outerStyle = useAnimatedStyle(() => ({ transform: [{ scale: 1 + outer.value * 0.05 }] }));
  const innerStyle = useAnimatedStyle(() => ({ transform: [{ scale: 1 + inner.value * 0.08 }] }));
  const ringShadow = { shadowColor: '#000000', shadowOpacity: 0.3, shadowOffset: { width: 0, height: 16 }, shadowRadius: 12 };

  return (
    <Appear scale={0.9} style={{ width: 260, height: 260, alignItems: 'center', justifyContent: 'center' }}>
      <View pointerEvents="none" style={{ position: 'absolute', width: 470, height: 470, alignItems: 'center', justifyContent: 'center' }}>
        <KitImage
          name="talk-wave"
          contentFit="contain"
          style={{
            position: 'absolute',
            width: 352.575,
            height: 352.575,
            transform: [{ translateX: 4 }, { translateY: -4 }, { rotate: '-25.54deg' }],
          }}
        />
        <KitImage
          name="talk-bg"
          contentFit="contain"
          style={{ position: 'absolute', width: 386.313, height: 386.313, transform: [{ translateY: -1 }] }}
        />
      </View>
      <Animated.View style={[{ position: 'absolute', width: 260, height: 260, borderRadius: 130 }, ringShadow, outerStyle]}>
        <Glass variant="clear" style={{ flex: 1, borderRadius: 130 }} />
      </Animated.View>
      <Animated.View style={[{ position: 'absolute', width: 200, height: 200, borderRadius: 100 }, ringShadow, innerStyle]}>
        <Glass variant="clear" style={{ flex: 1, borderRadius: 100 }} />
      </Animated.View>
      <View style={{ borderRadius: 66, borderWidth: 2, borderColor: colors.background }}>
        <AIPortrait persona={persona} size={128} />
      </View>
    </Appear>
  );
}

/** Spoken words are dim, the current phrase is bright, upcoming words are dim again. */
function Transcript({ words, cursor }: { words: string[]; cursor: number }) {
  const colors = useColors();
  const offset = useSharedValue(0);
  const line = Math.max(0, Math.floor(cursor / WORDS_PER_LINE) - 3);

  useEffect(() => {
    offset.value = withTiming(-line * LINE_HEIGHT, { duration: 300, easing: Easing.out(Easing.quad) });
  }, [line, offset]);

  const style = useAnimatedStyle(() => ({ transform: [{ translateY: offset.value }] }));

  return (
    <View style={{ height: 300, alignSelf: 'stretch', marginHorizontal: Spacing.lg + Spacing.md, overflow: 'hidden' }}>
      <Animated.View style={style}>
        <Text style={{ fontSize: 20, fontWeight: '500', lineHeight: LINE_HEIGHT }}>
          {words.map((word, index) => {
            const active = index >= cursor && index < cursor + WINDOW;
            const isDuke = word.replace(/[^a-zA-Z]/g, '').toLowerCase() === 'duke';
            return (
              <Text
                key={index}
                style={[
                  { color: active ? colors.foreground : colors.fg(0.6) },
                  isDuke && { textDecorationLine: 'underline', textDecorationColor: '#10B981' },
                ]}>
                {word}
                {index === words.length - 1 ? '' : ' '}
              </Text>
            );
          })}
        </Text>
      </Animated.View>
      <LinearGradient
        pointerEvents="none"
        colors={[withAlpha(colors.background, 0.9), withAlpha(colors.background, 0)]}
        style={[StyleSheet.absoluteFill, { bottom: undefined, height: 60 }]}
      />
      <LinearGradient
        pointerEvents="none"
        colors={[withAlpha(colors.background, 0), colors.background]}
        style={[StyleSheet.absoluteFill, { top: undefined, height: 66 }]}
      />
    </View>
  );
}

