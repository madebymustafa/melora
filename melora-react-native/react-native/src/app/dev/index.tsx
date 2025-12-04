import { router, type Href } from 'expo-router';
import { Pressable, SectionList, View } from 'react-native';

import { useAppearance, type AppearanceOption } from '@/core/settings';
import { devEntries, type DevEntry } from '@/dev/entries';
import { Spacing, useColors } from '@/theme';
import { AppText, KitIcon, SegmentedControl } from '@/ui';

const schemes: AppearanceOption[] = ['system', 'dark', 'light'];

/**
 * Debug screen gallery: jump straight to any screen while developing or
 * customizing the kit, without walking through the whole app flow.
 * Deep link: `audiobook://dev` (gallery) or `audiobook://dev/<id>` (one screen).
 */
export default function DevMenu() {
  const colors = useColors();
  const [appearance, setAppearance] = useAppearance();
  const groups = [...new Set(devEntries.map((e) => e.group))].sort();
  const sections = groups.map((g) => ({ title: g, data: devEntries.filter((e) => e.group === g) }));

  return (
    <SectionList
      style={{ flex: 1, backgroundColor: colors.background }}
      contentInsetAdjustmentBehavior="automatic"
      contentContainerStyle={{ padding: Spacing.md, paddingBottom: Spacing.xxl }}
      ListHeaderComponent={
        <SegmentedControl
          options={['System', 'Dark', 'Light']}
          selectedIndex={schemes.indexOf(appearance)}
          onChange={(i) => setAppearance(schemes[i])}
          style={{ marginBottom: Spacing.md }}
        />
      }
      sections={sections}
      keyExtractor={(e) => e.id}
      renderSectionHeader={({ section }) => (
        <AppText variant="smMedium" color={colors.foregroundMuted} style={{ marginTop: Spacing.md, marginBottom: Spacing.xs }}>
          {section.title.toUpperCase()}
        </AppText>
      )}
      renderItem={({ item }) => <Row entry={item} />}
    />
  );
}

function Row({ entry }: { entry: DevEntry }) {
  const colors = useColors();
  return (
    <Pressable
      onPress={() => openDevEntry(entry)}
      style={({ pressed }) => ({
        flexDirection: 'row',
        alignItems: 'center',
        paddingVertical: 12,
        borderBottomWidth: 0.5,
        borderBottomColor: colors.border,
        opacity: pressed ? 0.5 : 1,
      })}>
      <View style={{ flex: 1 }}>
        <AppText variant="base">{entry.title}</AppText>
        <AppText variant="xs" color={colors.foregroundMuted}>
          {entry.id}
        </AppText>
      </View>
      <KitIcon name="chevron.right" size={16} color={colors.fg(0.4)} />
    </Pressable>
  );
}

export function openDevEntry(entry: DevEntry) {
  entry.prepare?.();
  router.push((entry.href ?? `/dev/${entry.id}`) as Href);
}
