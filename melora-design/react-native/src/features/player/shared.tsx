import * as Haptics from 'expo-haptics';
import { View, type StyleProp, type ViewStyle } from 'react-native';

import { AppText, GlassIconButton, KitIcon, PressableScale } from '@/ui';
import { Spacing, useColors } from '@/theme';

/** Inline sheet title with a trailing close button, shared by the player sheets. */
export function SheetHeader({ title, onClose }: { title: string; onClose: () => void }) {
  return (
    <View style={{ height: 52, paddingHorizontal: Spacing.md, justifyContent: 'center' }}>
      {title ? (
        <AppText
          variant="lgMedium"
          numberOfLines={1}
          style={{ fontSize: 17, fontWeight: '600', textAlign: 'center', paddingHorizontal: 48 }}>
          {title}
        </AppText>
      ) : null}
      <GlassIconButton
        icon="xmark"
        size={36}
        onPress={onClose}
        accessibilityLabel="Close"
        style={{ position: 'absolute', right: Spacing.md, top: 8 }}
      />
    </View>
  );
}

/** 48 pt capsule button used inside the player sheets (filled or outlined). */
export function SheetCapsuleButton({
  title,
  icon,
  filled = true,
  onPress,
  disabled,
  style,
}: {
  title: string;
  icon?: string;
  filled?: boolean;
  onPress: () => void;
  disabled?: boolean;
  style?: StyleProp<ViewStyle>;
}) {
  const colors = useColors();
  const fg = filled ? colors.primaryForeground : colors.foreground;
  return (
    <PressableScale
      onPress={onPress}
      disabled={disabled}
      accessibilityRole="button"
      style={[
        {
          height: 48,
          borderRadius: 24,
          flexDirection: 'row',
          alignItems: 'center',
          justifyContent: 'center',
          gap: Spacing.xs,
          backgroundColor: filled ? colors.primary : undefined,
          borderWidth: filled ? 0 : 1,
          borderColor: colors.border,
        },
        style,
      ]}>
      <AppText variant="baseMedium" color={fg}>
        {title}
      </AppText>
      {icon ? <KitIcon name={icon} size={16} color={fg} /> : null}
    </PressableScale>
  );
}

/** Light selection haptic that never throws. */
export function selectionHaptic() {
  Haptics.selectionAsync().catch(() => {});
}

/** Success haptic that never throws. */
export function successHaptic() {
  Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => {});
}

/** Impact haptic that never throws. */
export function impactHaptic(style: Haptics.ImpactFeedbackStyle = Haptics.ImpactFeedbackStyle.Light) {
  Haptics.impactAsync(style).catch(() => {});
}
