import * as Haptics from 'expo-haptics';
import { useEffect, useState, type ReactNode } from 'react';
import { StyleSheet, View } from 'react-native';
import Animated, { FadeIn } from 'react-native-reanimated';

import { Spacing, useColors } from '@/theme';
import { AppSlider, AppText, Format, KitIcon, PressableScale, SegmentedControl } from '@/ui';

import { SheetHeader } from './shared';

const DURATIONS = [30, 90, 180, 365];

export type GoalValues = { books: number; days: number; minutes: number };

/** Sheet content to set a goal: a Period / Daily switch, then a duration with a number of books or minutes per day. */
export function SetGoalSheet({
  initial,
  initialTab = 0,
  onConfirm,
  onClose,
}: {
  initial: GoalValues;
  initialTab?: number;
  onConfirm: (values: GoalValues) => void;
  onClose: () => void;
}) {
  const colors = useColors();
  const [tab, setTab] = useState(initialTab);
  const [books, setBooks] = useState(initial.books);
  const [days, setDays] = useState(initial.days);
  const [minutes, setMinutes] = useState(initial.minutes);

  return (
    <View style={{ height: 500, backgroundColor: colors.elevated, padding: Spacing.md, paddingTop: Spacing.lg, gap: Spacing.lg }}>
      <SheetHeader title="Set Your Goal" onClose={onClose} />
      <SegmentedControl options={['Period', 'Daily']} selectedIndex={tab} onChange={setTab} style={{ width: 160, height: 40 }} />

      {tab === 0 ? (
        <Animated.View entering={FadeIn.duration(250)} style={{ gap: Spacing.lg }}>
          <View style={{ gap: Spacing.sm }}>
            <AppText variant="sm" color={colors.fg(0.7)}>
              Choose Duration
            </AppText>
            <SegmentedControl
              options={DURATIONS.map((d) => `${d} Days`)}
              selectedIndex={Math.max(0, DURATIONS.indexOf(days))}
              onChange={(i) => {
                setDays(DURATIONS[i]);
                Haptics.selectionAsync().catch(() => undefined);
              }}
              style={{ height: 40 }}
            />
          </View>
          <SliderBlock
            title="Number of Books"
            value={books}
            min={1}
            max={100}
            step={1}
            onChange={setBooks}
            bubble={
              <>
                <KitIcon name="lucide-book-open" size={16} color="#FFFFFF" />
                <AppText variant="smMedium" color="#FFFFFF">{`${books} Books`}</AppText>
              </>
            }
          />
        </Animated.View>
      ) : (
        <Animated.View entering={FadeIn.duration(250)}>
          <SliderBlock
            title="Minutes per Day"
            value={minutes}
            min={5}
            max={240}
            step={5}
            onChange={setMinutes}
            bubble={
              <>
                <KitIcon name="lucide-clock" size={16} color="#FFFFFF" />
                <AppText variant="smMedium" color="#FFFFFF">{Format.duration(minutes * 60)}</AppText>
              </>
            }
          />
        </Animated.View>
      )}

      <View style={{ flex: 1 }} />

      <PressableScale
        accessibilityRole="button"
        onPress={() => {
          onConfirm({ books, days, minutes });
          onClose();
        }}
        style={{ height: 48, borderRadius: 24, backgroundColor: colors.primary, alignItems: 'center', justifyContent: 'center' }}>
        <AppText variant="smMedium" color={colors.primaryForeground}>
          Confirm Goal
        </AppText>
      </PressableScale>
    </View>
  );
}

/** A titled native slider with a value bubble that follows the thumb. */
function SliderBlock({
  title,
  value,
  min,
  max,
  step,
  onChange,
  bubble,
}: {
  title: string;
  value: number;
  min: number;
  max: number;
  step: number;
  onChange: (value: number) => void;
  bubble: ReactNode;
}) {
  const colors = useColors();
  const [width, setWidth] = useState(0);
  const [bubbleWidth, setBubbleWidth] = useState(0);
  const fraction = (value - min) / (max - min);
  const center = 16 + (width - 32) * fraction;

  useEffect(() => {
    Haptics.selectionAsync().catch(() => undefined);
  }, [value]);

  return (
    <View style={{ gap: Spacing.sm }}>
      <AppText variant="sm" color={colors.fg(0.7)}>
        {title}
      </AppText>
      <View style={{ height: 40 }} onLayout={(e) => setWidth(e.nativeEvent.layout.width)}>
        <View
          onLayout={(e) => setBubbleWidth(e.nativeEvent.layout.width)}
          style={{
            position: 'absolute',
            left: center - bubbleWidth / 2,
            height: 40,
            flexDirection: 'row',
            alignItems: 'center',
            gap: Spacing.xs,
            paddingHorizontal: Spacing.md,
            borderRadius: 20,
            backgroundColor: '#3B2A7A',
            borderWidth: StyleSheet.hairlineWidth,
            borderColor: 'rgba(255,255,255,0.25)',
            opacity: width > 0 && bubbleWidth > 0 ? 1 : 0,
          }}>
          {bubble}
        </View>
      </View>
      <AppSlider value={value} min={min} max={max} step={step} onValueChange={(v) => onChange(Math.round(v))} tint={colors.foreground} />
      <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
        <AppText style={{ fontSize: 16 }}>{'\u{1F40C}'}</AppText>
        <AppText style={{ fontSize: 16 }}>{'\u{1F9E0}'}</AppText>
      </View>
    </View>
  );
}
