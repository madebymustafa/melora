import { useEffect, useRef, useState, type ReactNode } from 'react';
import { Pressable, Share, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import Animated, { useAnimatedStyle, useReducedMotion, useSharedValue, withDelay, withSpring } from 'react-native-reanimated';
import Svg, { Path } from 'react-native-svg';

import { Avatar, AppText, Glass, GlassIconButton, KitIcon, KitImage, PressableScale, Sheet } from '@/ui';
import { p3, Spacing, useColors } from '@/theme';

import type { ProfileBadge } from './models';

// Avatar

/** Profile photo with an optional "online" dot. */
export function ProfileAvatar({
  symbol,
  image,
  size = 96,
  showsOnlineDot = false,
}: {
  symbol: string;
  image?: string | null;
  size?: number;
  showsOnlineDot?: boolean;
}) {
  const colors = useColors();
  const dot = size * 0.16;
  return (
    <View style={{ width: size, height: size }}>
      <Avatar image={image} symbol={symbol} size={size} />
      {showsOnlineDot ? (
        <View
          style={{
            position: 'absolute',
            right: size * 0.06,
            bottom: size * 0.06,
            width: dot,
            height: dot,
            borderRadius: dot / 2,
            backgroundColor: colors.successBright,
            borderWidth: 2,
            borderColor: colors.background,
          }}
        />
      ) : null}
    </View>
  );
}

// Count-up text

/** Eases a number toward `target` (used for count-ups and progress fills). */
export function useTween(target: number, delay = 0, duration = 800): number {
  const [value, setValue] = useState(0);
  const from = useRef(0);
  useEffect(() => {
    const start = from.current;
    let frame = 0;
    let begin = 0;
    const tick = (now: number) => {
      if (!begin) begin = now;
      const t = Math.min(1, (now - begin) / duration);
      const eased = 1 - Math.pow(1 - t, 3);
      const next = start + (target - start) * eased;
      from.current = next;
      setValue(next);
      if (t < 1) frame = requestAnimationFrame(tick);
    };
    const timer = setTimeout(() => {
      frame = requestAnimationFrame(tick);
    }, delay);
    return () => {
      clearTimeout(timer);
      cancelAnimationFrame(frame);
    };
  }, [target, delay, duration]);
  return value;
}

/** Integer that counts up from zero when it appears. */
export function CountText({ value }: { value: number }) {
  const shown = useTween(value, 250, 700);
  return <AppText variant="xsMedium" style={{ fontVariant: ['tabular-nums'] }}>{Math.round(shown).toLocaleString('en-US')}</AppText>;
}

// Medal shape

/** A rounded, scalloped medal outline. */
export function MedalShape({ size, color, lobes = 8 }: { size: number; color: string; lobes?: number }) {
  const radius = size / 2;
  const amplitude = radius * 0.05;
  const steps = 120;
  let d = '';
  for (let step = 0; step <= steps; step += 1) {
    const angle = (step / steps) * 2 * Math.PI;
    const r = radius - amplitude + amplitude * Math.cos(lobes * angle);
    const x = radius + Math.cos(angle) * r;
    const y = radius + Math.sin(angle) * r;
    d += `${step === 0 ? 'M' : 'L'}${x.toFixed(2)} ${y.toFixed(2)} `;
  }
  return (
    <Svg width={size} height={size} style={StyleSheet.absoluteFill}>
      <Path d={`${d}Z`} fill={color} />
    </Svg>
  );
}

// Badges

/** The 3D badge artwork. */
export function BadgeArt({ badge, size = 100 }: { badge: ProfileBadge; size?: number }) {
  return (
    <View style={{ width: size, height: size, opacity: badge.isUnlocked ? 1 : 0.55 }}>
      <KitImage name={badge.imageName} style={{ width: size, height: size }} contentFit="contain" />
    </View>
  );
}

/** Badge accent colors (Display P3), matched to the badge artwork. */
function badgeTint(title: string): string {
  switch (title.toLowerCase()) {
    case 'page turner':
    case 'early bird':
      return p3(0.93, 0.52, 0.36, 0.55);
    case 'classics':
    case 'sci-fi voyager':
      return p3(0.68, 0.45, 0.92, 0.55);
    case 'golden ear':
    case 'marathoner':
      return p3(0.35, 0.68, 0.95, 0.55);
    case '100 club':
      return p3(0.96, 0.5, 0.55, 0.55);
    case 'night owl':
      return p3(0.5, 0.46, 0.82, 0.55);
    case 'russian classics':
      return p3(0.72, 0.32, 0.32, 0.55);
    case 'the historian':
    case 'reviewer':
      return p3(0.85, 0.66, 0.32, 0.55);
    case 'recommender':
      return p3(0.4, 0.78, 0.5, 0.55);
    default:
      return p3(0.6, 0.6, 0.65, 0.55);
  }
}

/** Label pill under a badge: clear glass tinted with the badge's color. */
export function BadgeLabel({ title, large = false }: { title: string; large?: boolean }) {
  return (
    <Glass
      variant="clear"
      tint={badgeTint(title)}
      style={{ height: 24, borderRadius: 12, paddingHorizontal: Spacing.sm, alignItems: 'center', justifyContent: 'center' }}>
      <AppText
        variant={large ? 'lg' : 'xs'}
        color="#FFFFFF"
        numberOfLines={1}
        style={{ textShadowColor: 'rgba(0,0,0,0.25)', textShadowOffset: { width: 0, height: 1 }, textShadowRadius: 2 }}>
        {title}
      </AppText>
    </Glass>
  );
}

// Actions

/** Shares a piece of text with the native share sheet. */
export function shareText(message: string) {
  Share.share({ message }).catch(() => undefined);
}

/** Comment, like, bookmark and share counters under a post or review. */
export function ActionsRow({
  comments,
  likes,
  isLiked,
  bookmarks,
  isBookmarked,
  onComment,
  onLike,
  onBookmark,
  onShare,
}: {
  comments: number;
  likes: number;
  isLiked: boolean;
  bookmarks: number;
  isBookmarked: boolean;
  onComment: () => void;
  onLike: () => void;
  onBookmark: () => void;
  onShare: () => void;
}) {
  const colors = useColors();
  const tint = colors.fg(0.7);
  const item = (icon: ReactNode, count: number, onPress: () => void, label: string) => (
    <Pressable onPress={onPress} hitSlop={8} accessibilityRole="button" accessibilityLabel={label} style={styles.actionItem}>
      {icon}
      <AppText variant="xs" color={tint}>
        {count}
      </AppText>
    </Pressable>
  );
  return (
    <View style={styles.actionsRow}>
      {item(<KitIcon name="lucide-message-circle" size={16} color={tint} />, comments, onComment, 'Comments')}
      {item(
        isLiked ? <KitIcon name="heart.fill" size={14} color={p3(0.88, 0.12, 0.32)} /> : <KitIcon name="lucide-heart" size={16} color={tint} />,
        likes,
        onLike,
        'Like',
      )}
      {item(
        <KitIcon name={isBookmarked ? 'bookmark.fill' : 'lucide-bookmark'} size={isBookmarked ? 14 : 16} color={tint} />,
        bookmarks,
        onBookmark,
        'Bookmark',
      )}
      <Pressable onPress={onShare} hitSlop={8} accessibilityRole="button" accessibilityLabel="Share">
        <KitIcon name="icon-share-small" size={16} color={tint} />
      </Pressable>
    </View>
  );
}

// Menus

export type MenuAction = { label: string; icon: string; destructive?: boolean; onPress: () => void };

/** A "more" menu presented as a compact bottom sheet. */
export function ActionMenu({ visible, onClose, actions }: { visible: boolean; onClose: () => void; actions: MenuAction[] }) {
  const colors = useColors();
  return (
    <Sheet visible={visible} onClose={onClose}>
      <View style={{ backgroundColor: colors.elevated, paddingTop: Spacing.lg, paddingBottom: Spacing.xl, paddingHorizontal: Spacing.md }}>
        {actions.map((action) => {
          const tint = action.destructive ? colors.destructive : colors.foreground;
          return (
            <PressableScale
              key={action.label}
              accessibilityRole="button"
              pressedScale={0.98}
              onPress={() => {
                onClose();
                // Let the sheet finish dismissing before presenting anything else.
                setTimeout(action.onPress, 350);
              }}
              style={styles.menuRow}>
              <KitIcon name={action.icon} size={18} color={tint} />
              <AppText variant="lg" color={tint}>
                {action.label}
              </AppText>
            </PressableScale>
          );
        })}
      </View>
    </Sheet>
  );
}

// Empty state

export function EmptyState({ icon, title, message }: { icon: string; title: string; message?: string }) {
  const colors = useColors();
  return (
    <View style={{ alignItems: 'center', gap: Spacing.xs, paddingVertical: Spacing.xl }}>
      <KitIcon name={icon} size={32} color={colors.fg(0.4)} />
      <AppText variant="lgMedium">{title}</AppText>
      {message ? (
        <AppText variant="sm" color={colors.fg(0.6)}>
          {message}
        </AppText>
      ) : null}
    </View>
  );
}

// Sheet header

/** Header of goal and badge sheets: centered title and a close button. */
export function SheetHeader({ title, onClose }: { title: string; onClose: () => void }) {
  return (
    <View style={{ height: 40, alignItems: 'center', justifyContent: 'center' }}>
      <AppText variant="baseMedium">{title}</AppText>
      <View style={{ position: 'absolute', right: 0 }}>
        <GlassIconButton icon="xmark" onPress={onClose} accessibilityLabel="Close" />
      </View>
    </View>
  );
}

// Entrance

/** Pops a view in from a smaller scale (leaderboard podium). */
export function Rise({ delay = 0, style, children }: { delay?: number; style?: StyleProp<ViewStyle>; children: ReactNode }) {
  const reduce = useReducedMotion();
  const p = useSharedValue(reduce ? 1 : 0);
  useEffect(() => {
    if (!reduce) p.value = withDelay(delay, withSpring(1, { duration: 650, dampingRatio: 0.7 }));
  }, [delay, reduce, p]);
  const animated = useAnimatedStyle(() => ({ opacity: Math.min(1, p.value), transform: [{ scale: 0.6 + 0.4 * p.value }] }));
  return <Animated.View style={[style, animated]}>{children}</Animated.View>;
}

const styles = StyleSheet.create({
  actionsRow: { flexDirection: 'row', alignItems: 'center' },
  actionItem: { flex: 1, flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs },
  menuRow: { flexDirection: 'row', alignItems: 'center', gap: Spacing.sm, height: 52 },
});
