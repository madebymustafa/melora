import * as Haptics from 'expo-haptics';
import type { ReactNode } from 'react';
import { StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';

import { AppSwitch, AppText, KitIcon, PressableScale, Sheet } from '@/ui';
import { Radius, Spacing, p3, useColors } from '@/theme';

/** Rounded themed container that groups rows. */
export function AccountCard({ children, style }: { children: ReactNode; style?: StyleProp<ViewStyle> }) {
  const colors = useColors();
  return (
    <View
      style={[
        {
          width: '100%',
          backgroundColor: colors.card,
          borderRadius: Radius.lg,
          borderWidth: StyleSheet.hairlineWidth,
          borderColor: colors.border,
          borderCurve: 'continuous',
        },
        style,
      ]}>
      {children}
    </View>
  );
}

/** Hairline separator between rows. */
export function Hairline({ inset = 0, style }: { inset?: number; style?: StyleProp<ViewStyle> }) {
  const colors = useColors();
  return <View style={[{ height: StyleSheet.hairlineWidth, backgroundColor: colors.border, marginHorizontal: inset }, style]} />;
}

/** Standard row: optional icon, title, trailing value, badge and chevron. */
export function AccountRowLabel({
  icon,
  title,
  value,
  badge,
  showsChevron = true,
}: {
  icon?: string;
  title: string;
  value?: string;
  badge?: number;
  showsChevron?: boolean;
}) {
  const colors = useColors();
  const badgeColor = colors.isDark ? p3(0.98, 0.44, 0.52) : p3(0.86, 0.15, 0.15);
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md, paddingVertical: Spacing.sm }}>
      {icon ? <KitIcon name={`lucide-${icon}`} size={20} color={colors.fg(0.7)} /> : null}
      <AppText variant="base" color={colors.fg(0.7)}>
        {title}
      </AppText>
      <View style={{ flex: 1, minWidth: Spacing.xs }} />
      {value ? (
        <AppText variant="base" color={colors.foregroundMuted} numberOfLines={1}>
          {value}
        </AppText>
      ) : null}
      {badge && badge > 0 ? (
        <View
          style={{
            minWidth: 20,
            height: 20,
            paddingHorizontal: Spacing.xxs,
            borderRadius: 10,
            backgroundColor: badgeColor,
            alignItems: 'center',
            justifyContent: 'center',
          }}>
          <AppText variant="xsMedium" color="#FFFFFF">
            {badge}
          </AppText>
        </View>
      ) : null}
      {showsChevron ? <KitIcon name="lucide-chevron-right" size={20} color={colors.fg(0.7)} /> : null}
    </View>
  );
}

/** Row with a native switch and an optional caption. */
export function AccountToggleRow({
  title,
  subtitle,
  value,
  onValueChange,
}: {
  title: string;
  subtitle?: string;
  value: boolean;
  onValueChange: (value: boolean) => void;
}) {
  const colors = useColors();
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md, paddingVertical: Spacing.sm }}>
      <View style={{ flex: 1, gap: Spacing.xxs }}>
        <AppText variant="base" color={colors.fg(0.7)}>
          {title}
        </AppText>
        {subtitle ? (
          <AppText variant="xs" color={colors.foregroundMuted}>
            {subtitle}
          </AppText>
        ) : null}
      </View>
      <AppSwitch
        value={value}
        onValueChange={(next) => {
          Haptics.selectionAsync().catch(() => {});
          onValueChange(next);
        }}
      />
    </View>
  );
}

/** Footnote shown below a card. */
export function AccountFootnote({ children }: { children: string }) {
  const colors = useColors();
  return (
    <AppText variant="xs" color={colors.foregroundMuted} style={{ paddingHorizontal: Spacing.xs }}>
      {children}
    </AppText>
  );
}

/** Full-width capsule action (primary fill). */
export function CapsuleButton({
  title,
  height = 48,
  disabled,
  icon,
  onPress,
}: {
  title: string;
  height?: number;
  disabled?: boolean;
  icon?: string;
  onPress: () => void;
}) {
  const colors = useColors();
  return (
    <PressableScale
      onPress={onPress}
      disabled={disabled}
      accessibilityRole="button"
      style={{
        width: '100%',
        height,
        borderRadius: height / 2,
        backgroundColor: colors.primary,
        opacity: disabled ? 0.5 : 1,
        flexDirection: 'row',
        alignItems: 'center',
        justifyContent: 'center',
        gap: Spacing.xs,
      }}>
      <AppText variant="smMedium" color={colors.primaryForeground}>
        {title}
      </AppText>
      {icon ? <KitIcon name={icon} size={16} color={colors.primaryForeground} /> : null}
    </PressableScale>
  );
}

/** Field-style button that opens a native sheet with a list of options. */
export function OptionField<T extends string | number>({
  placeholder,
  title,
  value,
  options,
  format = String,
  onChange,
  visible,
  onOpen,
  onClose,
}: {
  placeholder?: string;
  title: string;
  value: T | null;
  options: readonly T[];
  format?: (value: T) => string;
  onChange: (value: T) => void;
  visible: boolean;
  onOpen: () => void;
  onClose: () => void;
}) {
  const colors = useColors();
  return (
    <>
      <PressableScale
          onPress={onOpen}
          accessibilityRole="button"
          pressedScale={0.98}
          style={{
            height: 40,
            borderRadius: Radius.md,
            borderCurve: 'continuous',
            backgroundColor: colors.cardInner,
            paddingHorizontal: Spacing.md,
            flexDirection: 'row',
            alignItems: 'center',
            justifyContent: 'space-between',
          }}>
          <AppText variant="sm" color={value == null ? colors.fg(0.7) : colors.foreground}>
            {value == null ? (placeholder ?? title) : format(value)}
          </AppText>
          <KitIcon name="lucide-chevron-down" size={16} color={colors.fg(0.7)} />
      </PressableScale>
      <Sheet visible={visible} onClose={onClose} detents="fit">
        <OptionList title={title} value={value} options={options} format={format} onSelect={(v) => { onChange(v); onClose(); }} />
      </Sheet>
    </>
  );
}

/** Titled list of options with a check mark on the selected one. */
export function OptionList<T extends string | number>({
  title,
  value,
  options,
  format = String,
  onSelect,
}: {
  title: string;
  value: T | null;
  options: readonly T[];
  format?: (value: T) => string;
  onSelect: (value: T) => void;
}) {
  const colors = useColors();
  return (
    <View style={{ backgroundColor: colors.elevated, paddingHorizontal: Spacing.md, paddingTop: Spacing.lg, paddingBottom: Spacing.lg }}>
      <AppText variant="baseMedium" style={{ textAlign: 'center', marginBottom: Spacing.sm }}>
        {title}
      </AppText>
      {options.map((option, index) => (
        <View key={String(option)}>
          {index > 0 ? <Hairline /> : null}
          <PressableScale
            onPress={() => {
              Haptics.selectionAsync().catch(() => {});
              onSelect(option);
            }}
            pressedScale={0.98}
            style={{ height: 48, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
            <AppText variant="base" color={option === value ? colors.foreground : colors.fg(0.7)}>
              {format(option)}
            </AppText>
            {option === value ? <KitIcon name="lucide-check" size={18} color={colors.foreground} /> : null}
          </PressableScale>
        </View>
      ))}
    </View>
  );
}
