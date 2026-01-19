import * as Haptics from 'expo-haptics';
import { StatusBar } from 'expo-status-bar';
import { useCallback, useEffect, useMemo, useRef, useState, type ReactNode } from 'react';
import { Platform, Pressable, StyleSheet, View, useWindowDimensions } from 'react-native';
import { Gesture, GestureDetector } from 'react-native-gesture-handler';
import Animated, {
  cancelAnimation,
  Easing,
  useAnimatedStyle,
  useReducedMotion,
  useSharedValue,
  withSpring,
  withTiming,
  type SharedValue,
} from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { scheduleOnRN } from 'react-native-worklets';

import { player, usePlayer } from '@/core/player';
import { Avatar, KitIcon, Motion, Sheet } from '@/ui';
import { Spacing } from '@/theme';

import { makeWrappedStats, palettes, slides } from './content';
import { withOpacity } from './components';
import { WrappedMusic } from './music';
import { WrappedShareContent } from './ShareSheet';
import { WrappedSlideView } from './slides';

export type WrappedScreenProps = { onClose: () => void };

/** How long each slide stays on screen (ms). */
const SLIDE_MS = 6000;
/** Press duration that pauses the story (ms). */
const HOLD_MS = 220;
const LAST = slides.length - 1;

/**
 * Instagram-style "year in listening" story.
 *
 * Tap the right or left side to move between slides, press and hold to pause,
 * swipe sideways to turn the cube, and swipe down (or tap close) to dismiss.
 */
export function WrappedScreen({ onClose }: WrappedScreenProps) {
  const { width } = useWindowDimensions();
  const reduce = useReducedMotion();
  const stats = useMemo(() => makeWrappedStats(), []);
  const [music] = useState(() => new WrappedMusic());

  const [index, setIndex] = useState(0);
  /** Bumped when a slide is entered by tap or timer, so its entrance animation replays. */
  const [entries, setEntries] = useState<number[]>(() => slides.map(() => 0));
  const [restart, setRestart] = useState(0);
  const [holding, setHolding] = useState(false);
  const [dragging, setDragging] = useState(false);
  const [showShare, setShowShare] = useState(false);
  const [muted, setMuted] = useState(false);

  const pos = useSharedValue(0);
  const progress = useSharedValue(0);
  const dragY = useSharedValue(0);
  const axis = useSharedValue(0);
  const startPos = useSharedValue(0);

  const held = useSharedValue(false);
  const panned = useSharedValue(false);
  const clockIndex = useSharedValue(0);

  const indexRef = useRef(0);
  useEffect(() => {
    indexRef.current = index;
  }, [index]);
  const replayingRef = useRef(false);

  // Music starts with the story, pauses while held, stops on close.
  useEffect(() => {
    if (usePlayer.getState().isPlaying) player.pause();
    music.start();
    return () => music.stop();
  }, [music]);
  useEffect(() => music.setPaused(holding), [holding, music]);

  const go = useCallback(
    (target: number) => {
      const current = indexRef.current;
      // Past the last slide: the story is over, offer to share it.
      if (target > LAST) {
        setShowShare(true);
        return;
      }
      const clamped = Math.max(0, Math.min(target, LAST));
      cancelAnimation(progress);
      progress.set(0);
      if (clamped === current) {
        setRestart((r) => r + 1);
        return;
      }
      indexRef.current = clamped;
      setEntries((e) => e.map((n, i) => (i === clamped ? n + 1 : n)));
      setIndex(clamped);
      pos.set(
        Math.abs(clamped - current) > 1
          ? clamped
          : withTiming(clamped, { duration: reduce ? 250 : 500, easing: Easing.inOut(Easing.cubic) }),
      );
    },
    [pos, progress, reduce],
  );

  const goRef = useRef(go);
  useEffect(() => {
    goRef.current = go;
  }, [go]);
  const advance = useCallback(() => goRef.current(indexRef.current + 1), []);

  /** A swipe came to rest on `target`. */
  const settle = useCallback((target: number) => {
    setDragging(false);
    setIndex(target);
  }, []);

  // Story clock: fills the current bar on the UI thread, then turns to the next slide.
  useEffect(() => {
    if (holding || dragging || showShare) {
      cancelAnimation(progress);
      return;
    }
    // A new slide (reached by tap, timer or swipe) starts with an empty bar.
    if (clockIndex.get() !== index) {
      clockIndex.set(index);
      progress.set(0);
    }
    const remaining = Math.max(0, (1 - progress.get()) * SLIDE_MS);
    progress.set(
      withTiming(1, { duration: remaining, easing: Easing.linear }, (finished) => {
        if (finished) scheduleOnRN(advance);
      }),
    );
    return () => cancelAnimation(progress);
  }, [index, holding, dragging, showShare, restart, progress, advance, clockIndex]);

  const firstIndex = useRef(true);
  useEffect(() => {
    if (firstIndex.current) {
      firstIndex.current = false;
      return;
    }
    void Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
  }, [index]);

  const gesture = useMemo(() => {
    const pan = Gesture.Pan()
      .minDistance(12)
      .onStart((e) => {
        const horizontal = Math.abs(e.translationX) > Math.abs(e.translationY);
        panned.set(true);
        axis.set(horizontal ? 1 : 2);
        startPos.set(pos.get());
        if (horizontal) scheduleOnRN(setDragging, true);
      })
      .onUpdate((e) => {
        if (axis.get() === 1) {
          const base = Math.round(startPos.get());
          const lo = Math.max(0, base - 1);
          const hi = Math.min(LAST, base + 1);
          pos.set(Math.min(hi, Math.max(lo, startPos.get() - e.translationX / width)));
        } else {
          dragY.set(Math.max(0, e.translationY));
        }
      })
      .onEnd((e) => {
        if (axis.get() === 1) {
          const base = Math.round(startPos.get());
          const projected = Math.round(pos.get() - (e.velocityX / width) * 0.25);
          const target = Math.max(0, Math.min(LAST, Math.max(base - 1, Math.min(base + 1, projected))));
          pos.set(
            withTiming(target, { duration: 320, easing: Easing.out(Easing.cubic) }, (finished) => {
              if (finished) scheduleOnRN(settle, target);
            }),
          );
        } else if (e.translationY > 120) {
          scheduleOnRN(onClose);
        } else {
          dragY.set(withSpring(0, Motion.spring));
        }
        axis.set(0);
      });
    const hold = Gesture.LongPress()
      .minDuration(HOLD_MS)
      .onStart(() => {
        held.set(true);
        scheduleOnRN(setHolding, true);
      })
      .onFinalize(() => scheduleOnRN(setHolding, false));
    return Gesture.Simultaneous(pan, hold);
  }, [axis, startPos, pos, dragY, held, panned, width, settle, onClose]);

  const dragStyle = useAnimatedStyle(() => {
    const d = dragY.get();
    return { transform: [{ translateY: d }, { scale: 1 - (Math.min(d, 300) / 300) * 0.12 }] };
  });

  /** Taps on the left third go back, anywhere else forward (ignored after a hold or swipe). */
  const onTap = (x: number) => {
    if (held.get() || panned.get()) return;
    go(x < width * 0.33 ? indexRef.current - 1 : indexRef.current + 1);
  };

  const replay = () => {
    replayingRef.current = true;
    setTimeout(() => {
      replayingRef.current = false;
    }, 800);
    setShowShare(false);
    go(0);
  };

  /** Swiping the share card down closes the whole story. */
  const onShareDismiss = () => {
    if (replayingRef.current) return;
    setShowShare(false);
    onClose();
  };

  return (
    <View style={{ flex: 1, backgroundColor: '#0A0A0A' }}>
      <StatusBar style="light" hidden={Platform.OS === 'android'} />
      <GestureDetector gesture={gesture}>
        <Animated.View style={[{ flex: 1 }, dragStyle]}>
          <Pressable
            style={StyleSheet.absoluteFill}
            accessibilityLabel="Next slide"
            onPressIn={() => {
              held.set(false);
              panned.set(false);
            }}
            onPress={(e) => onTap(e.nativeEvent.pageX)}>
            {slides.map((slide, i) =>
              Math.abs(i - index) <= 1 ? (
                <CubeFace key={`${slide}-${entries[i]}`} index={i} pos={pos} width={width} reduce={reduce}>
                  <WrappedSlideView slide={slide} stats={stats} />
                </CubeFace>
              ) : null,
            )}
          </Pressable>
          <StoryChrome
            index={index}
            progress={progress}
            ink={palettes[slides[index]].ink}
            holding={holding}
            muted={muted}
            userImage={stats.userImage}
            userSymbol={stats.userSymbol}
            onToggleMute={() => {
              music.toggleMute();
              setMuted((m) => !m);
            }}
            onClose={onClose}
          />
        </Animated.View>
      </GestureDetector>
      <Sheet visible={showShare} onClose={onShareDismiss} detents={['large']}>
        <WrappedShareContent stats={stats} onReplay={replay} onClose={onShareDismiss} />
      </Sheet>
    </View>
  );
}

/**
 * One face of the cube. `index - pos` is the face's offset from the front
 * (-1 left, +1 right); each face hinges on the edge it shares with its
 * neighbor, so going forward turns to the face on the right.
 */
function CubeFace({
  index,
  pos,
  width,
  reduce,
  children,
}: {
  index: number;
  pos: SharedValue<number>;
  width: number;
  reduce: boolean;
  children: ReactNode;
}) {
  const face = useAnimatedStyle(() => {
    const p = Math.min(1, Math.max(-1, index - pos.value));
    if (reduce) return { opacity: 1 - Math.abs(p), transform: [] };
    const shift = p > 0 ? -width / 2 : width / 2;
    return {
      opacity: Math.abs(p) >= 1 ? 0 : 1,
      transform: [
        { perspective: width * 3 },
        { translateX: p * width },
        { translateX: shift },
        { rotateY: `${p * 90}deg` },
        { translateX: -shift },
      ],
    };
  });
  // Faces turning away darken slightly.
  const shade = useAnimatedStyle(() => ({
    opacity: reduce ? 0 : 0.3 * Math.min(1, Math.abs(index - pos.value)),
  }));
  return (
    <Animated.View style={[StyleSheet.absoluteFill, face]}>
      {children}
      <Animated.View pointerEvents="none" style={[StyleSheet.absoluteFill, { backgroundColor: '#000000' }, shade]} />
    </Animated.View>
  );
}

/** One story segment per slide, so the bars always match the slide on screen. */
function Segment({ state, progress, ink }: { state: -1 | 0 | 1; progress: SharedValue<number>; ink: string }) {
  const fill = useAnimatedStyle(() => ({
    width: `${(state < 0 ? 1 : state > 0 ? 0 : progress.value) * 100}%`,
  }));
  return (
    <View style={{ flex: 1, height: 2, borderRadius: 1, overflow: 'hidden', backgroundColor: withOpacity(ink, 0.3) }}>
      <Animated.View style={[{ height: 2, backgroundColor: ink }, fill]} />
    </View>
  );
}

function StoryChrome({
  index,
  progress,
  ink,
  holding,
  muted,
  userImage,
  userSymbol,
  onToggleMute,
  onClose,
}: {
  index: number;
  progress: SharedValue<number>;
  ink: string;
  holding: boolean;
  muted: boolean;
  userImage: string;
  userSymbol: string;
  onToggleMute: () => void;
  onClose: () => void;
}) {
  const insets = useSafeAreaInsets();
  const dim = useSharedValue(1);
  useEffect(() => {
    dim.value = withTiming(holding ? 0.3 : 1, { duration: 200, easing: Easing.out(Easing.quad) });
  }, [holding, dim]);
  const style = useAnimatedStyle(() => ({ opacity: dim.value }));

  return (
    <Animated.View
      pointerEvents="box-none"
      style={[
        { position: 'absolute', left: 0, right: 0, top: 0, paddingTop: insets.top + Spacing.lg + Spacing.xs, paddingHorizontal: Spacing.md, gap: Spacing.xs },
        style,
      ]}>
      <View pointerEvents="none" style={{ flexDirection: 'row', gap: Spacing.xs }}>
        {slides.map((slide, i) => (
          <Segment key={slide} state={i < index ? -1 : i > index ? 1 : 0} progress={progress} ink={ink} />
        ))}
      </View>
      <View pointerEvents="box-none" style={{ flexDirection: 'row', alignItems: 'center' }}>
        <View pointerEvents="none">
          <Avatar image={userImage} symbol={userSymbol} size={24} />
        </View>
        <View style={{ flex: 1 }} pointerEvents="none" />
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.lg - Spacing.xxs }}>
          <Pressable
            onPress={onToggleMute}
            hitSlop={10}
            accessibilityRole="button"
            accessibilityLabel={muted ? 'Unmute music' : 'Mute music'}
            style={({ pressed }) => ({ width: 24, height: 24, alignItems: 'center', justifyContent: 'center', opacity: pressed ? 0.5 : 1 })}>
            <KitIcon name={muted ? 'speaker.slash' : 'speaker.wave.2'} size={20} color={ink} />
          </Pressable>
          <Pressable
            onPress={onClose}
            hitSlop={10}
            accessibilityRole="button"
            accessibilityLabel="Close"
            style={({ pressed }) => ({ width: 24, height: 24, alignItems: 'center', justifyContent: 'center', opacity: pressed ? 0.5 : 1 })}>
            <KitIcon name="xmark" size={20} color={ink} />
          </Pressable>
        </View>
      </View>
    </Animated.View>
  );
}
