import * as Haptics from 'expo-haptics';
import { useEffect, useMemo, useState } from 'react';
import { PanResponder, ScrollView, View } from 'react-native';

import { repo } from '@/core/repository';
import { Spacing, useColors } from '@/theme';
import { AppSwitch, AppText, KitIcon, PressableScale, SegmentedControl } from '@/ui';

import { useActionMenu } from './ActionMenu';
import { FieldRadius, PillButton } from './components';
import {
  ExploreFormats,
  ExploreSorts,
  LENGTH_BOUNDS,
  type ExploreFilter,
  type ExploreSort,
} from './models';

function SheetHeader({ title, onClose }: { title: string; onClose: () => void }) {
  const colors = useColors();
  return (
    <View style={{ height: 40, alignItems: 'center', justifyContent: 'center' }}>
      <AppText variant="baseMedium">{title}</AppText>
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
  );
}

/** Filter sheet for book results. Edits a draft and applies it on confirm. */
export function ExploreFilterSheet({
  filter,
  onApply,
  onClose,
}: {
  filter: ExploreFilter;
  onApply: (filter: ExploreFilter) => void;
  onClose: () => void;
}) {
  const colors = useColors();
  const menu = useActionMenu();
  const [draft, setDraft] = useState(filter);
  const languages = useMemo(() => Array.from(new Set(repo.books.map((b) => b.language))).sort(), []);
  const patch = (changes: Partial<ExploreFilter>) => {
    void Haptics.selectionAsync();
    setDraft((d) => ({ ...d, ...changes }));
  };

  const upper = draft.lengthHours[1];
  const lengthLabel = `${draft.lengthHours[0]} - ${upper >= LENGTH_BOUNDS[1] ? `${upper}+` : upper} hour`;

  const field = (title: string, value: string | undefined, onPress: () => void) => (
    <PressableScale
      onPress={onPress}
      accessibilityRole="button"
      pressedScale={0.98}
      style={{
        height: 40,
        paddingHorizontal: Spacing.sm,
        borderRadius: FieldRadius,
        borderCurve: 'continuous',
        backgroundColor: colors.background,
        flexDirection: 'row',
        alignItems: 'center',
      }}>
      <AppText variant="base" color={value ? colors.foreground : colors.foregroundMuted} style={{ flex: 1 }}>
        {value ?? title}
      </AppText>
      <KitIcon name="icon-chevron-down" size={16} color={colors.foregroundMuted} />
    </PressableScale>
  );

  const toggle = (title: string, value: boolean, onChange: (v: boolean) => void) => (
    <View style={{ height: 36, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
      <AppText variant="sm">{title}</AppText>
      <AppSwitch value={value} onValueChange={onChange} tint={colors.primary} />
    </View>
  );

  return (
    <View style={{ flex: 1, padding: Spacing.md, gap: Spacing.lg, backgroundColor: colors.elevated }}>
      <SheetHeader title="Filter" onClose={onClose} />
      <ScrollView style={{ flex: 1 }} contentContainerStyle={{ gap: Spacing.lg }} showsVerticalScrollIndicator={false}>
        {field('Category', repo.category(draft.categoryId)?.name, () =>
          menu.open('Category', [
            { label: 'Any', checked: draft.categoryId == null, onPress: () => patch({ categoryId: null }) },
            ...repo.categories.map((c) => ({ label: c.name, checked: draft.categoryId === c.id, onPress: () => patch({ categoryId: c.id }) })),
          ]),
        )}
        {field('Language', draft.language ?? undefined, () =>
          menu.open('Language', [
            { label: 'Any', checked: draft.language == null, onPress: () => patch({ language: null }) },
            ...languages.map((l) => ({ label: l, checked: draft.language === l, onPress: () => patch({ language: l }) })),
          ]),
        )}
        <View style={{ alignItems: 'flex-start' }}>
          <SegmentedControl
            options={[...ExploreFormats]}
            selectedIndex={ExploreFormats.indexOf(draft.format)}
            onChange={(i) => patch({ format: ExploreFormats[i] })}
            style={{ width: 237, height: 40 }}
          />
        </View>
        <View style={{ gap: Spacing.lg }}>
          <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
            <AppText variant="sm">Length</AppText>
            <AppText variant="sm">{lengthLabel}</AppText>
          </View>
          <RangeSlider range={draft.lengthHours} bounds={LENGTH_BOUNDS} onChange={(lengthHours) => setDraft((d) => ({ ...d, lengthHours }))} />
        </View>
        <View style={{ gap: Spacing.xs }}>
          {toggle('Friends are Reading', draft.friendsReading, (v) => patch({ friendsReading: v }))}
          {toggle('Most Listened', draft.mostListened, (v) => patch({ mostListened: v }))}
        </View>
      </ScrollView>
      <PillButton
        title="Filter"
        height={48}
        fillsWidth
        onPress={() => {
          onApply(draft);
          onClose();
        }}
      />
      {menu.element}
    </View>
  );
}

const THUMB = 24;

type SliderState = { range: [number, number]; track: number; onChange: (range: [number, number]) => void; origin: number };

function thumbResponder(which: 0 | 1, bounds: [number, number], live: SliderState) {
  const span = bounds[1] - bounds[0];
  return PanResponder.create({
    onStartShouldSetPanResponder: () => true,
    onMoveShouldSetPanResponder: () => true,
    onPanResponderTerminationRequest: () => false,
    onPanResponderGrant: () => {
      Object.assign(live, { origin: ((live.range[which] - bounds[0]) / span) * live.track });
    },
    onPanResponderMove: (_, g) => {
      const ratio = Math.min(Math.max((live.origin + g.dx) / live.track, 0), 1);
      const value = Math.round(bounds[0] + ratio * span);
      if (which === 0) live.onChange([Math.min(value, live.range[1] - 1), live.range[1]]);
      else live.onChange([live.range[0], Math.max(value, live.range[0] + 1)]);
    },
  });
}

/** Two-thumb slider for a range, snapped to whole units. */
function RangeSlider({
  range,
  bounds,
  onChange,
}: {
  range: [number, number];
  bounds: [number, number];
  onChange: (range: [number, number]) => void;
}) {
  const colors = useColors();
  const [width, setWidth] = useState(0);
  const track = Math.max(width - THUMB, 1);
  const span = bounds[1] - bounds[0];

  const [live] = useState<SliderState>(() => ({ range, track, onChange, origin: 0 }));
  useEffect(() => {
    Object.assign(live, { range, track, onChange });
  });
  const [low, high] = useState(() => [thumbResponder(0, bounds, live), thumbResponder(1, bounds, live)])[0];

  const lowX = ((range[0] - bounds[0]) / span) * track;
  const highX = ((range[1] - bounds[0]) / span) * track;
  const thumb = {
    position: 'absolute' as const,
    top: 0,
    width: THUMB,
    height: THUMB,
    borderRadius: THUMB / 2,
    backgroundColor: colors.primary,
    shadowColor: '#000',
    shadowOpacity: 0.25,
    shadowRadius: 4,
    shadowOffset: { width: 0, height: 2 },
    elevation: 3,
  };

  return (
    <View style={{ height: THUMB, justifyContent: 'center' }} onLayout={(e) => setWidth(e.nativeEvent.layout.width)}>
      <View style={{ height: 4, borderRadius: 2, backgroundColor: colors.muted }} />
      <View style={{ position: 'absolute', left: lowX + THUMB / 2, width: Math.max(highX - lowX, 0), height: 4, borderRadius: 2, backgroundColor: colors.primary }} />
      <View {...low.panHandlers} style={[thumb, { left: lowX }]} accessibilityLabel="Minimum length" />
      <View {...high.panHandlers} style={[thumb, { left: highX }]} accessibilityLabel="Maximum length" />
    </View>
  );
}

/** Sort sheet with a single-selection radio list. */
export function ExploreSortSheet({
  sort,
  onSelect,
  onClose,
}: {
  sort: ExploreSort;
  onSelect: (sort: ExploreSort) => void;
  onClose: () => void;
}) {
  const colors = useColors();
  return (
    <View style={{ flex: 1, padding: Spacing.md, gap: Spacing.lg, backgroundColor: colors.elevated }}>
      <SheetHeader title="Sort by" onClose={onClose} />
      <ScrollView style={{ flex: 1 }} showsVerticalScrollIndicator={false}>
        {ExploreSorts.map((option) => {
          const selected = option === sort;
          return (
            <PressableScale
              key={option}
              pressedScale={0.98}
              accessibilityRole="radio"
              accessibilityState={{ selected }}
              onPress={() => {
                void Haptics.selectionAsync();
                onSelect(option);
                setTimeout(onClose, 250);
              }}
              style={{ height: 48, flexDirection: 'row', alignItems: 'center', gap: Spacing.sm }}>
              <View
                style={{
                  width: 24,
                  height: 24,
                  borderRadius: 12,
                  alignItems: 'center',
                  justifyContent: 'center',
                  backgroundColor: selected ? colors.primary : colors.background,
                  borderWidth: selected ? 0 : 0.5,
                  borderColor: colors.border,
                }}>
                {selected ? <KitIcon name="icon-check" size={14} color={colors.primaryForeground} /> : null}
              </View>
              <AppText variant="sm">{option}</AppText>
            </PressableScale>
          );
        })}
      </ScrollView>
    </View>
  );
}
