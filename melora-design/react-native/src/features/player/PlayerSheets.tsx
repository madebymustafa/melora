import { useRef, useState, type ComponentRef } from 'react';
import { ScrollView, View, type NativeScrollEvent, type NativeSyntheticEvent } from 'react-native';
import Animated, { FadeIn, FadeOut } from 'react-native-reanimated';

import { player, usePlayer } from '@/core/player';
import { AppText, Format, KitIcon, PressableScale, SegmentedControl } from '@/ui';
import { Spacing, useColors } from '@/theme';

import { selectionHaptic, SheetCapsuleButton, SheetHeader } from './shared';

/** Chapter list; the current chapter shows a pause/play badge. Use with detents `['medium', 'large']`. */
export function ChaptersSheet({ onClose }: { onClose: () => void }) {
  const colors = useColors();
  const book = usePlayer((s) => s.book);
  const chapterIndex = usePlayer((s) => s.chapterIndex);
  const isPlaying = usePlayer((s) => s.isPlaying);
  const chapters = book?.chapters ?? [];

  return (
    <View style={{ flex: 1 }}>
      <SheetHeader title={book?.title ?? ''} onClose={onClose} />
      <ScrollView style={{ flex: 1 }} contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingBottom: Spacing.lg }} showsVerticalScrollIndicator={false}>
        {chapters.map((chapter, index) => (
          <View key={chapter.id}>
            <PressableScale
              pressedScale={0.98}
              onPress={() => {
                player.selectChapter(index);
                onClose();
              }}
              accessibilityRole="button"
              style={{ minHeight: 76, flexDirection: 'row', alignItems: 'center' }}>
              <View style={{ flex: 1, gap: Spacing.xs }}>
                <AppText variant="baseMedium">{chapter.title}</AppText>
                <AppText variant="xs" color={colors.fg(0.6)}>
                  {Format.duration(chapter.durationSeconds)}
                </AppText>
              </View>
              {index === chapterIndex ? (
                <View
                  style={{
                    width: 44,
                    height: 44,
                    borderRadius: 22,
                    backgroundColor: colors.primary,
                    alignItems: 'center',
                    justifyContent: 'center',
                  }}>
                  <KitIcon name={isPlaying ? 'icon-pause-solid' : 'icon-play-solid'} size={16} color={colors.primaryForeground} />
                </View>
              ) : null}
            </PressableScale>
            {index < chapters.length - 1 ? <View style={{ height: 0.5, backgroundColor: colors.border }} /> : null}
          </View>
        ))}
      </ScrollView>
    </View>
  );
}

const sleepSteps = Array.from({ length: 24 }, (_, i) => (i + 1) * 5);
const tickWidth = 24;

/** Sleep timer: a snapping ruler to pick the minutes, then "Start". Sized to fit. */
export function SleepTimerSheet({ onClose }: { onClose: () => void }) {
  const colors = useColors();
  const sleepDeadline = usePlayer((s) => s.sleepDeadline);
  const [minutes, setMinutes] = useState(20);
  const [width, setWidth] = useState(0);
  const scrollRef = useRef<ComponentRef<typeof ScrollView>>(null);
  const initialIndex = sleepSteps.indexOf(20);

  const onScroll = (e: NativeSyntheticEvent<NativeScrollEvent>) => {
    const index = Math.min(sleepSteps.length - 1, Math.max(0, Math.round(e.nativeEvent.contentOffset.x / tickWidth)));
    const value = sleepSteps[index];
    if (value !== minutes) {
      setMinutes(value);
      selectionHaptic();
    }
  };

  return (
    <View>
      <SheetHeader title="Sleep timer" onClose={onClose} />
      <View style={{ alignItems: 'center', paddingTop: Spacing.xs, height: 32 }}>
        <Animated.View key={minutes} entering={FadeIn.duration(150)} exiting={FadeOut.duration(100)} style={{ position: 'absolute', top: Spacing.xs }}>
          <AppText style={{ fontSize: 20, fontWeight: '500', fontVariant: ['tabular-nums'] }}>{minutes} min</AppText>
        </Animated.View>
      </View>
      <View style={{ height: 96, marginTop: Spacing.md }} onLayout={(e) => setWidth(e.nativeEvent.layout.width)}>
        {width > 0 ? (
          <ScrollView
            ref={scrollRef}
            horizontal
            showsHorizontalScrollIndicator={false}
            snapToInterval={tickWidth}
            decelerationRate="fast"
            contentOffset={{ x: initialIndex * tickWidth, y: 0 }}
            contentContainerStyle={{ paddingHorizontal: (width - tickWidth) / 2 }}
            onScroll={onScroll}
            scrollEventThrottle={16}>
            {sleepSteps.map((step) => {
              const selected = step === minutes;
              return (
                <PressableScale
                  key={step}
                  pressedScale={1}
                  onPress={() => scrollRef.current?.scrollTo({ x: sleepSteps.indexOf(step) * tickWidth, animated: true })}
                  style={{ width: tickWidth, height: 96, alignItems: 'center', justifyContent: 'center' }}>
                  <View style={{ width: 1, height: selected ? 90 : 48, borderRadius: 0.5, backgroundColor: colors.fg(selected ? 0.9 : 0.25) }} />
                </PressableScale>
              );
            })}
          </ScrollView>
        ) : null}
      </View>
      <SheetCapsuleButton
        title={sleepDeadline != null ? 'Turn off' : 'Start'}
        onPress={() => {
          player.setSleepTimer(sleepDeadline != null ? null : minutes);
          onClose();
        }}
        style={{ marginHorizontal: Spacing.md, marginVertical: Spacing.md }}
      />
    </View>
  );
}

const speeds = [0.75, 1, 1.25, 1.5, 2];

/** Playback speed picker. Sized to fit. */
export function SpeedSheet({ onClose }: { onClose: () => void }) {
  const rate = usePlayer((s) => s.rate);
  const selected = Math.max(0, speeds.indexOf(rate));
  return (
    <View>
      <SheetHeader title="Playback speed" onClose={onClose} />
      <View style={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.xs, paddingBottom: Spacing.lg }}>
        <SegmentedControl
          options={speeds.map((s) => `${s}x`)}
          selectedIndex={selected}
          onChange={(i) => {
            selectionHaptic();
            player.setRate(speeds[i]);
          }}
        />
      </View>
    </View>
  );
}
