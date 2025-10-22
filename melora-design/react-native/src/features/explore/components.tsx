import { BlurView } from 'expo-blur';
import type { ReactNode } from 'react';
import { StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';

import { nav } from '@/navigation/nav';
import { Radius, Spacing, useColors } from '@/theme';
import { AppText, HeaderIconButton, KitIcon, PressableScale, ProgressBar } from '@/ui';

/** Messages and notifications buttons shown at the trailing end of tab navigation bars. */
export function InboxActions() {
  const colors = useColors();
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center' }}>
      <HeaderIconButton icon="envelope" accessibilityLabel="Messages" onPress={nav.messages} />
      <View>
        <HeaderIconButton icon="bell" accessibilityLabel="Notifications" onPress={nav.notifications} />
        <View
          pointerEvents="none"
          style={{ position: 'absolute', top: 8, right: 8, width: 4, height: 4, borderRadius: 2, backgroundColor: colors.destructive }}
        />
      </View>
    </View>
  );
}

/** Filter and sort controls shown above a list. */
export function ListToolbar({
  onFilter,
  onSort,
  sortLabel = 'Sort',
}: {
  onFilter: () => void;
  onSort: () => void;
  sortLabel?: string;
}) {
  const colors = useColors();
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', height: 16 }}>
      <PressableScale onPress={onFilter} hitSlop={12} accessibilityRole="button" accessibilityLabel="Filter" style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
        <KitIcon name="icon-filter" size={16} color={colors.fg(0.9)} />
        <AppText variant="smMedium" color={colors.fg(0.9)}>
          Filter
        </AppText>
      </PressableScale>
      <PressableScale onPress={onSort} hitSlop={12} accessibilityRole="button" accessibilityLabel={sortLabel}>
        <KitIcon name="icon-sort" size={16} color={colors.fg(0.9)} />
      </PressableScale>
    </View>
  );
}

/** Small vertical "more" glyph at the trailing end of a row title; opens the row menu. */
export function MoreButton({ size = 12, onPress }: { size?: number; onPress: () => void }) {
  const colors = useColors();
  return (
    <PressableScale onPress={onPress} hitSlop={14} accessibilityRole="button" accessibilityLabel="More">
      <KitIcon name="icon-ellipsis-vertical" size={size} color={colors.fg(0.9)} />
    </PressableScale>
  );
}

/**
 * Result row chrome: leading visual, content column and a hairline divider
 * that starts at the content edge.
 */
export function ResultRow({
  leading,
  children,
  spacing = Spacing.xxs,
  showsDivider = true,
  onPress,
  onLongPress,
  style,
}: {
  leading: ReactNode;
  children: ReactNode;
  spacing?: number;
  showsDivider?: boolean;
  onPress?: () => void;
  onLongPress?: () => void;
  style?: StyleProp<ViewStyle>;
}) {
  const colors = useColors();
  return (
    <PressableScale onPress={onPress} onLongPress={onLongPress} pressedScale={0.98} style={style}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md, paddingVertical: Spacing.sm }}>
        {leading}
        <View style={{ flex: 1, gap: spacing }}>{children}</View>
      </View>
      {showsDivider ? (
        <View
          pointerEvents="none"
          style={{ position: 'absolute', left: 80, right: 0, bottom: 0, height: StyleSheet.hairlineWidth, backgroundColor: colors.border }}
        />
      ) : null}
    </PressableScale>
  );
}

/** Title line with the trailing more button. */
export function TitleLine({ children, iconSize = 12, onMore }: { children: ReactNode; iconSize?: number; onMore: () => void }) {
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md }}>
      <View style={{ flex: 1 }}>{children}</View>
      <MoreButton size={iconSize} onPress={onMore} />
    </View>
  );
}

/** Capsule button used in empty states and sheets. */
export function PillButton({
  title,
  height = 40,
  fillsWidth = false,
  onPress,
}: {
  title: string;
  height?: number;
  fillsWidth?: boolean;
  onPress: () => void;
}) {
  const colors = useColors();
  return (
    <PressableScale
      onPress={onPress}
      accessibilityRole="button"
      style={{
        height,
        borderRadius: height / 2,
        paddingHorizontal: Spacing.lg,
        backgroundColor: colors.primary,
        alignItems: 'center',
        justifyContent: 'center',
        alignSelf: fillsWidth ? 'stretch' : 'center',
      }}>
      <AppText variant="baseMedium" color={colors.primaryForeground}>
        {title}
      </AppText>
    </PressableScale>
  );
}

type IllustrationCard = {
  x: number;
  y: number;
  w: number;
  h: number;
  icon: number;
  iconX: number;
  iconY: number;
  barX: number;
  barY: number;
  barH: number;
  bar1: number;
  bar2: number;
  isFront: boolean;
  opacity: number;
};

const illustrationCards: IllustrationCard[] = [
  { x: 100.5, y: -5.5, w: 140.9, h: 47.7, icon: 19.9, iconX: 11.6, iconY: 13.1, barX: 40.9, barY: 14.8, barH: 5.7, bar1: 46.6, bar2: 80.6, isFront: false, opacity: 0.45 },
  { x: 85.6, y: 17.7, w: 170.7, h: 57.8, icon: 20.1, iconX: 15.8, iconY: 16.4, barX: 49.5, barY: 17.9, barH: 6.9, bar1: 56.4, bar2: 97.7, isFront: false, opacity: 1 },
  { x: 85.6, y: 92, w: 170.7, h: 57.8, icon: 20.1, iconX: 18.8, iconY: 18, barX: 49.5, barY: 17.9, barH: 6.9, bar1: 56.4, bar2: 97.7, isFront: false, opacity: 1 },
  { x: 66.5, y: 48.3, w: 208.9, h: 70.7, icon: 21.3, iconX: 24.4, iconY: 24.7, barX: 66, barY: 21.9, barH: 8.4, bar1: 69, bar2: 119.5, isFront: true, opacity: 1 },
];

/** Stacked placeholder cards shown when a search finds nothing. */
export function EmptyIllustration({ frontIcon }: { frontIcon?: string }) {
  const colors = useColors();
  return (
    <View style={{ width: 342, height: 149 }}>
      {illustrationCards.map((card, index) => {
        const radius = card.h * 0.3;
        return (
          <View
            key={index}
            style={{
              position: 'absolute',
              left: card.x,
              top: card.y,
              width: card.w,
              height: card.h,
              opacity: card.opacity,
              borderRadius: radius,
              borderCurve: 'continuous',
              borderWidth: 0.5,
              borderColor: colors.border,
              backgroundColor: card.isFront ? colors.background : colors.elevated,
            }}>
            {card.isFront && frontIcon ? (
              <View style={{ position: 'absolute', left: card.iconX, top: card.iconY }}>
                <KitIcon name={frontIcon} size={card.icon} color={colors.fg(0.5)} />
              </View>
            ) : (
              <View
                style={{
                  position: 'absolute',
                  left: card.iconX,
                  top: card.iconY,
                  width: card.icon * 0.85,
                  height: card.icon * 0.85,
                  borderRadius: 4,
                  borderWidth: 1.5,
                  borderStyle: 'dashed',
                  borderColor: colors.fg(0.35),
                }}
              />
            )}
            <View style={{ position: 'absolute', left: card.barX, top: card.barY, gap: card.barH * 1.2 }}>
              <View style={{ width: card.bar1, height: card.barH, borderRadius: card.barH / 2, backgroundColor: colors.fg(0.12) }} />
              <View style={{ width: card.bar2, height: card.barH, borderRadius: card.barH / 2, backgroundColor: colors.fg(0.08) }} />
            </View>
          </View>
        );
      })}
    </View>
  );
}

/** 100 pt native progress bar used under in-progress book rows. */
export function ListProgressBar({ fraction }: { fraction: number }) {
  const colors = useColors();
  return <ProgressBar progress={Math.min(Math.max(fraction, 0), 1)} tint={colors.primary} trackColor={colors.muted} style={{ width: 100 }} />;
}

/** Solid verified seal with the check cut out, as drawn for authors and narrators. */
export function PersonVerifiedBadge({ size = 18 }: { size?: number }) {
  const colors = useColors();
  return (
    <View accessibilityLabel="Verified" style={{ width: size, height: size, alignItems: 'center', justifyContent: 'center' }}>
      <KitIcon name="icon-badge-check" size={size} color={colors.foreground} style={StyleSheet.absoluteFill} />
      <KitIcon name="icon-check" size={size * 0.5} color={colors.background} />
    </View>
  );
}

/** "Series" tag drawn on top of a cover. */
export function SeriesTag() {
  return (
    <View style={{ height: 20, borderRadius: 10, overflow: 'hidden', borderWidth: 0.5, borderColor: 'rgba(255,255,255,0.2)' }}>
      <BlurView intensity={30} tint="dark" style={StyleSheet.absoluteFill} />
      <View style={{ flex: 1, paddingHorizontal: Spacing.xs, justifyContent: 'center' }}>
        <AppText style={{ fontSize: 11, fontWeight: '500' }} color="#FFFFFF">
          Series
        </AppText>
      </View>
    </View>
  );
}

/** Captions under a title in result rows. */
export function CaptionText({ children, color, size = 11 }: { children: ReactNode; color?: string; size?: number }) {
  const colors = useColors();
  return (
    <AppText style={{ fontSize: size, fontWeight: '500' }} color={color ?? colors.fg(0.6)}>
      {children}
    </AppText>
  );
}

export const FieldRadius = Radius.lg - 4;
