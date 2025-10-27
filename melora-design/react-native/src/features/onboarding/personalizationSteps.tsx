import * as Haptics from 'expo-haptics';
import { useState, type ReactNode } from 'react';
import { Platform, Pressable, StyleSheet, Text, View, type StyleProp, type ViewStyle } from 'react-native';
import Animated from 'react-native-reanimated';

import { p3Hex, Spacing, useColors } from '@/theme';
import { AppSlider, AppSwitch, Appear, Glass, KitIcon, PressableScale, SegmentedControl } from '@/ui';

import { fadeOffset } from './motion';
import {
  accentHexes,
  formatOptions,
  genreRows,
  goalModes,
  kindOptions,
  minutes,
  periods,
  themes,
  type PersonalizationDraft,
} from './personalizationModels';

type StepProps = {
  draft: PersonalizationDraft;
  update: (patch: Partial<PersonalizationDraft>) => void;
};

const selection = () => Haptics.selectionAsync().catch(() => {});

/** Calm row entrance used inside the steps. */
const calm = { duration: 380, dampingRatio: 1 };

function SectionLabel({ children }: { children: string }) {
  const colors = useColors();
  return <Text style={[styles.label, { color: colors.fg(0.7) }]}>{children}</Text>;
}

function Divider() {
  const colors = useColors();
  return <View style={{ height: 0.5, backgroundColor: colors.border }} />;
}

/** Elevated container used by steps two to four. */
function PersonalizationCard({ bottomPadding = Spacing.md, children }: { bottomPadding?: number; children: ReactNode }) {
  const colors = useColors();
  return (
    <View style={[styles.card, { paddingBottom: bottomPadding, backgroundColor: colors.elevated, borderColor: colors.border }]}>
      {children}
    </View>
  );
}

/** Native segmented control with a selection haptic. */
function Segmented({
  options,
  selectedIndex,
  onChange,
  style,
}: {
  options: string[];
  selectedIndex: number;
  onChange: (index: number) => void;
  style?: StyleProp<ViewStyle>;
}) {
  return (
    <SegmentedControl
      style={style}
      options={options}
      selectedIndex={selectedIndex}
      onChange={(i) => {
        if (i !== selectedIndex) selection();
        onChange(i);
      }}
    />
  );
}

// MARK: - Step 1: Genres

/** Multi-select genre chips, three per row. */
export function GenresStep({ draft, update }: StepProps) {
  const toggle = (name: string) => {
    selection();
    update({ genres: draft.genres.includes(name) ? draft.genres.filter((g) => g !== name) : [...draft.genres, name] });
  };
  return (
    <View style={{ gap: Spacing.sm }}>
      {genreRows.map((row, rowIndex) => (
        <Appear key={rowIndex} delay={rowIndex * 40} scale={1} offset={6} spring={calm} style={styles.chipRow}>
          {row.map((genre) => (
            <GenreChip
              key={genre.name}
              title={`${genre.name} ${genre.emoji}`}
              selected={draft.genres.includes(genre.name)}
              onPress={() => toggle(genre.name)}
            />
          ))}
        </Appear>
      ))}
    </View>
  );
}

function GenreChip({ title, selected, onPress }: { title: string; selected: boolean; onPress: () => void }) {
  const colors = useColors();
  return (
    <PressableScale
      onPress={onPress}
      accessibilityRole="button"
      accessibilityState={{ selected }}
      style={[
        styles.chip,
        {
          backgroundColor: colors.elevated,
          borderColor: selected ? colors.fg(0.6) : colors.border,
          borderWidth: selected ? 1 : 0.5,
        },
      ]}>
      <Text numberOfLines={1} style={[styles.chipLabel, { color: selected ? colors.foreground : colors.fg(0.7) }]}>
        {title}
      </Text>
    </PressableScale>
  );
}

// MARK: - Step 2: Habits

/** Format and content-type preferences. */
export function HabitsStep({ draft, update }: StepProps) {
  return (
    <Appear delay={20}>
      <PersonalizationCard>
        <View style={{ gap: 36 }}>
          <Segmented options={formatOptions} selectedIndex={draft.format} onChange={(format) => update({ format })} />
          <Segmented options={kindOptions} selectedIndex={draft.kind} onChange={(kind) => update({ kind })} />
        </View>
      </PersonalizationCard>
    </Appear>
  );
}

// MARK: - Step 3: Goal

/** Reading goal: period or daily target with a slider. */
export function GoalStep({ draft, update }: StepProps) {
  const isPeriod = draft.goalMode === 'period';
  const shift = isPeriod ? -24 : 24;
  return (
    <Appear delay={20}>
      <PersonalizationCard bottomPadding={Spacing.lg}>
        <View style={{ gap: Spacing.lg }}>
          <Segmented
            options={goalModes.map((m) => m.title)}
            selectedIndex={goalModes.findIndex((m) => m.id === draft.goalMode)}
            onChange={(i) => update({ goalMode: goalModes[i].id })}
          />
          <Animated.View key={draft.goalMode} entering={fadeOffset(shift)} style={{ gap: Spacing.lg }}>
            {isPeriod ? (
              <>
                <View style={{ gap: 10 }}>
                  <SectionLabel>Choose Duration</SectionLabel>
                  <Segmented
                    options={periods.map((d) => `${d} Days`)}
                    selectedIndex={periods.indexOf(draft.periodDays)}
                    onChange={(i) => update({ periodDays: periods[i] })}
                  />
                </View>
                <GoalRange title="Number of Books" value={draft.booksCount} min={1} max={190} onChange={(booksCount) => update({ booksCount })} />
              </>
            ) : (
              <>
                <View style={{ gap: 10 }}>
                  <SectionLabel>Minutes per Day</SectionLabel>
                  <Segmented
                    options={minutes.map((m) => `${m} min`)}
                    selectedIndex={minutes.indexOf(draft.dailyMinutes)}
                    onChange={(i) => update({ dailyMinutes: minutes[i] })}
                  />
                </View>
                <GoalRange
                  title="Chapters per Day"
                  value={draft.chaptersPerDay}
                  min={1}
                  max={10}
                  onChange={(chaptersPerDay) => update({ chaptersPerDay })}
                />
              </>
            )}
          </Animated.View>
        </View>
      </PersonalizationCard>
    </Appear>
  );
}

/** Horizontal inset of the native slider track: the thumb center never gets closer to the edge. */
const THUMB_INSET = Platform.OS === 'ios' ? 14 : 10;
/** Width of the box the value bubble is centered in. */
const BUBBLE_BOX = 120;

/**
 * Labelled native slider with a glass value bubble centered over the thumb and
 * 🐌 / 🧠 end markers.
 */
function GoalRange({
  title,
  value,
  min,
  max,
  onChange,
}: {
  title: string;
  value: number;
  min: number;
  max: number;
  onChange: (value: number) => void;
}) {
  const colors = useColors();
  const [width, setWidth] = useState(0);
  const fraction = (value - min) / (max - min);
  const center = THUMB_INSET + Math.max(0, width - THUMB_INSET * 2) * fraction;

  return (
    <View style={{ gap: Spacing.sm }}>
      <SectionLabel>{title}</SectionLabel>
      <View style={{ paddingTop: 36 }} onLayout={(e) => setWidth(e.nativeEvent.layout.width)}>
        <AppSlider
          value={value}
          min={min}
          max={max}
          step={1}
          tint={colors.fg(0.8)}
          onValueChange={(v) => {
            const rounded = Math.round(v);
            if (rounded !== value) {
              selection();
              onChange(rounded);
            }
          }}
        />
        {width > 0 ? (
          <View pointerEvents="none" style={[styles.bubbleBox, { left: center - BUBBLE_BOX / 2 }]}>
            <Glass style={[styles.bubble, { borderColor: colors.border }]} tint={colors.fg(0.04)}>
              <Text style={[styles.bubbleText, { color: colors.foreground }]}>{Math.round(value)}</Text>
            </Glass>
          </View>
        ) : null}
      </View>
      <View style={styles.markers}>
        <Text style={styles.marker}>🐌</Text>
        <Text style={styles.marker}>🧠</Text>
      </View>
    </View>
  );
}

// MARK: - Step 4: Appearance

/** Theme, accent color, brightness and text size. */
export function AppearanceStep({ draft, update }: StepProps) {
  const colors = useColors();
  return (
    <PersonalizationCard bottomPadding={Spacing.lg}>
      <View style={{ gap: Spacing.md }}>
        <Appear delay={40} style={styles.row}>
          <View style={{ flex: 1 }}>
            <SectionLabel>Theme</SectionLabel>
          </View>
          <Segmented
            style={{ width: 216 }}
            options={themes.map((t) => t.title)}
            selectedIndex={themes.findIndex((t) => t.id === draft.theme)}
            onChange={(i) => update({ theme: themes[i].id })}
          />
        </Appear>

        <Divider />

        <Appear delay={80} style={{ gap: Spacing.sm }}>
          <View style={[styles.row, { paddingVertical: Spacing.xs }]}>
            <View style={{ flex: 1 }}>
              <SectionLabel>Accent</SectionLabel>
            </View>
            <AppSwitch
              value={draft.accentEnabled}
              onValueChange={(accentEnabled) => {
                selection();
                update({ accentEnabled });
              }}
            />
          </View>
          <View
            style={[styles.swatches, { opacity: draft.accentEnabled ? 1 : 0.35 }]}
            pointerEvents={draft.accentEnabled ? 'auto' : 'none'}>
            {accentHexes.map((hex, index) => (
              <Swatch
                key={hex}
                color={p3Hex(hex)}
                selected={draft.accentIndex === index}
                onPress={() => {
                  if (draft.accentIndex !== index) selection();
                  update({ accentIndex: index });
                }}
              />
            ))}
          </View>
        </Appear>

        <Divider />

        <Appear delay={120} style={{ gap: Spacing.sm }}>
          <View style={[styles.row, { paddingBottom: Spacing.xs, gap: Spacing.sm }]}>
            <View style={{ flex: 1 }}>
              <SectionLabel>Brightness</SectionLabel>
            </View>
            <Text style={{ fontSize: 12, color: colors.fg(0.6) }}>Auto</Text>
            <AppSwitch
              value={draft.autoBrightness}
              onValueChange={(autoBrightness) => {
                selection();
                update({ autoBrightness });
              }}
            />
          </View>
          <Adjust
            value={draft.brightness}
            onChange={(brightness) => update({ brightness })}
            leading={{ name: 'onb-sun-dim', size: 20 }}
            trailing={{ name: 'onb-sun', size: 20 }}
          />
        </Appear>

        <Divider />

        <Appear delay={160} style={{ gap: Spacing.sm }}>
          <View style={{ paddingBottom: Spacing.xs }}>
            <SectionLabel>Text Size</SectionLabel>
          </View>
          <Adjust
            value={draft.textSize}
            onChange={(textSize) => update({ textSize })}
            leading={{ name: 'onb-text-smaller', size: 18 }}
            trailing={{ name: 'onb-text-larger', size: 24 }}
          />
        </Appear>
      </View>
    </PersonalizationCard>
  );
}

function Swatch({ color, selected, onPress }: { color: string; selected: boolean; onPress: () => void }) {
  const colors = useColors();
  return (
    <Pressable onPress={onPress} accessibilityRole="button" accessibilityState={{ selected }} hitSlop={4}>
      <View style={[styles.swatch, { backgroundColor: color }]}>
        {selected ? (
          <>
            <View style={[styles.swatchInner, { borderColor: colors.elevated }]} />
            <View style={[styles.swatchRing, { borderColor: color }]} />
            {/* White check on the colored swatch. */}
            <KitIcon name="icon-check" size={16} color="#FAFAFA" />
          </>
        ) : null}
      </View>
    </Pressable>
  );
}

function Adjust({
  value,
  onChange,
  leading,
  trailing,
}: {
  value: number;
  onChange: (value: number) => void;
  leading: { name: string; size: number };
  trailing: { name: string; size: number };
}) {
  const colors = useColors();
  return (
    <View style={[styles.row, { gap: 20 }]}>
      <KitIcon name={leading.name} size={leading.size} color={colors.foregroundMuted} />
      <View style={{ flex: 1 }}>
        <AppSlider value={value} onValueChange={onChange} tint={colors.fg(0.8)} />
      </View>
      <KitIcon name={trailing.name} size={trailing.size} color={colors.foregroundMuted} />
    </View>
  );
}

const styles = StyleSheet.create({
  label: { fontSize: 13, fontWeight: '500' },
  card: {
    paddingTop: Spacing.md,
    paddingHorizontal: Spacing.md,
    borderRadius: 28,
    borderCurve: 'continuous',
    borderWidth: 0.5,
    overflow: 'hidden',
  },
  chipRow: { flexDirection: 'row', gap: Spacing.sm },
  chip: { height: 44, paddingHorizontal: Spacing.md, borderRadius: 22, justifyContent: 'center' },
  chipLabel: { fontSize: 14 },
  bubbleBox: { position: 'absolute', top: 0, width: BUBBLE_BOX, height: 32, alignItems: 'center' },
  bubble: {
    height: 32,
    paddingHorizontal: 14,
    borderRadius: 16,
    justifyContent: 'center',
    borderWidth: StyleSheet.hairlineWidth,
    shadowColor: '#000',
    shadowOpacity: 0.08,
    shadowRadius: 8,
    shadowOffset: { width: 0, height: 2 },
  },
  bubbleText: { fontSize: 16, fontWeight: '600', fontVariant: ['tabular-nums'] },
  markers: { height: 32, flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' },
  marker: { fontSize: 24 },
  row: { flexDirection: 'row', alignItems: 'center' },
  swatches: { flexDirection: 'row', flexWrap: 'wrap', justifyContent: 'center', gap: Spacing.md, minHeight: 73 },
  swatch: { width: 28, height: 28, borderRadius: 14, alignItems: 'center', justifyContent: 'center' },
  swatchInner: { position: 'absolute', top: 0, left: 0, right: 0, bottom: 0, borderRadius: 14, borderWidth: 2 },
  swatchRing: { position: 'absolute', top: -3, left: -3, right: -3, bottom: -3, borderRadius: 17, borderWidth: 1.5 },
});
