import type { ReactNode } from 'react';
import { StyleSheet, TextInput, View, type StyleProp, type ViewStyle } from 'react-native';

import { fonts, Radius, Spacing, useColors } from '@/theme';
import { AppText, KitIcon, PressableScale } from '@/ui';

/** Rounded search field with a leading magnifier. */
export function SearchField({
  value,
  onChangeText,
  background,
  onFocus,
  onBlur,
  style,
}: {
  value: string;
  onChangeText: (text: string) => void;
  background?: string;
  onFocus?: () => void;
  onBlur?: () => void;
  style?: StyleProp<ViewStyle>;
}) {
  const colors = useColors();
  return (
    <View
      style={[
        {
          flex: 1,
          flexDirection: 'row',
          alignItems: 'center',
          gap: Spacing.xs,
          height: 40,
          paddingHorizontal: Spacing.sm,
          borderRadius: Radius.md,
          backgroundColor: background ?? colors.elevated,
          borderWidth: background ? 0 : StyleSheet.hairlineWidth,
          borderColor: colors.border,
        },
        style,
      ]}>
      <KitIcon name="magnifyingglass" size={16} color={colors.foregroundMuted} />
      <TextInput
        value={value}
        onChangeText={onChangeText}
        onFocus={onFocus}
        onBlur={onBlur}
        placeholder="Search"
        placeholderTextColor={colors.foregroundMuted}
        returnKeyType="search"
        autoCorrect={false}
        selectionColor={colors.foreground}
        style={[fonts.base, { flex: 1, color: colors.foreground, paddingVertical: 0 }]}
      />
    </View>
  );
}

/** "No Results for “query”" placeholder. */
export function SearchEmpty({ query }: { query: string }) {
  const colors = useColors();
  return (
    <View style={{ alignItems: 'center', gap: Spacing.xs, paddingVertical: Spacing.xxl, paddingHorizontal: Spacing.lg }}>
      <KitIcon name="magnifyingglass" size={36} color={colors.foregroundMuted} />
      <AppText variant="xlSemibold">{`No Results for “${query}”`}</AppText>
      <AppText variant="base" color={colors.foregroundMuted} style={{ textAlign: 'center' }}>
        Check the spelling or try a new search.
      </AppText>
    </View>
  );
}

/** Round check marker for single-choice book rows. */
export function SelectCircle({ selected }: { selected: boolean }) {
  const colors = useColors();
  return (
    <View
      style={{
        width: 24,
        height: 24,
        borderRadius: 12,
        alignItems: 'center',
        justifyContent: 'center',
        backgroundColor: selected ? colors.primary : colors.background,
        borderWidth: 1,
        borderColor: selected ? colors.primary : colors.border,
      }}>
      {selected ? <KitIcon name="checkmark" size={14} color={colors.primaryForeground} /> : null}
    </View>
  );
}

/** Capsule text button (Cancel / Next style actions in sheets). */
export function TextAction({ title, onPress, children }: { title?: string; onPress: () => void; children?: ReactNode }) {
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" hitSlop={8}>
      {children ?? <AppText variant="sm">{title}</AppText>}
    </PressableScale>
  );
}
