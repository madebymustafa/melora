import * as Haptics from 'expo-haptics';
import { useState, type ReactNode } from 'react';
import { StyleSheet, View } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withSpring } from 'react-native-reanimated';

import type { Book } from '@/core/models';
import { nav } from '@/navigation/nav';
import { Motion, Appear, AppText, BookCover, Format, Glass, KitIcon, PressableScale } from '@/ui';
import { Spacing, useColors } from '@/theme';

/** Outlined capsule tag, e.g. "24.1k Followers". */
export function ProfileTag({ children }: { children: ReactNode }) {
  const colors = useColors();
  return (
    <View
      style={{
        height: 24,
        paddingHorizontal: Spacing.xs,
        borderRadius: 12,
        backgroundColor: colors.elevated,
        borderWidth: 1,
        borderColor: colors.border,
        flexDirection: 'row',
        alignItems: 'center',
        gap: Spacing.xxs,
      }}>
      {children}
    </View>
  );
}

/** Follow / Following pill used in the navigation bar of person profiles. */
export function FollowButton({ isFollowing, onToggle }: { isFollowing: boolean; onToggle: () => void }) {
  const colors = useColors();
  const label = (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs, height: 34, paddingHorizontal: Spacing.md }}>
      {!isFollowing ? <KitIcon name="icon-plus" size={14} color={colors.primaryForeground} /> : null}
      <AppText variant="baseMedium" color={isFollowing ? colors.foreground : colors.primaryForeground}>
        {isFollowing ? 'Following' : 'Follow'}
      </AppText>
    </View>
  );
  return (
    <PressableScale
      onPress={() => {
        void Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Soft);
        onToggle();
      }}
      accessibilityRole="button"
      accessibilityState={{ selected: isFollowing }}>
      {isFollowing ? (
        <Glass interactive style={{ borderRadius: 17 }}>
          {label}
        </Glass>
      ) : (
        <View style={{ borderRadius: 17, backgroundColor: colors.primary }}>{label}</View>
      )}
    </PressableScale>
  );
}

function Heart({ active, onPress }: { active: boolean; onPress: () => void }) {
  const colors = useColors();
  const pop = useSharedValue(1);
  const style = useAnimatedStyle(() => ({ transform: [{ scale: pop.value }] }));
  return (
    <PressableScale
      hitSlop={14}
      accessibilityRole="button"
      accessibilityLabel="Favorite"
      accessibilityState={{ selected: active }}
      onPress={() => {
        void Haptics.selectionAsync();
        pop.set(0.6);
        pop.set(withSpring(1, Motion.pop));
        onPress();
      }}>
      <Animated.View style={style}>
        <KitIcon name={active ? 'icon-heart-filled' : 'icon-heart'} size={16} color={active ? colors.destructive : colors.fg(0.7)} />
      </Animated.View>
    </PressableScale>
  );
}

/** Tappable book row: cover, title, a caption line, duration and an optional favorite heart. */
export function ProfileBookRow({
  book,
  caption,
  isFavorite,
  onToggleFavorite,
  showsDivider = true,
}: {
  book: Book;
  caption: string;
  isFavorite?: boolean;
  onToggleFavorite?: () => void;
  showsDivider?: boolean;
}) {
  const colors = useColors();
  return (
    <PressableScale onPress={() => nav.book(book.id)} pressedScale={0.98}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md, paddingVertical: Spacing.sm }}>
        <BookCover book={book} width={64} />
        <View style={{ flex: 1, gap: Spacing.xxs }}>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md }}>
            <AppText variant="smMedium" numberOfLines={1} style={{ flex: 1 }}>
              {book.title}
            </AppText>
            {onToggleFavorite ? <Heart active={!!isFavorite} onPress={onToggleFavorite} /> : null}
          </View>
          <AppText variant="xs" color={colors.fg(0.7)} numberOfLines={1}>
            {caption}
          </AppText>
          <AppText variant="xs" color={colors.fg(0.6)}>
            {Format.duration(book.durationSeconds)}
          </AppText>
        </View>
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

/** Vertical list of tappable book rows with staggered entrance. */
export function ProfileBookList({
  books,
  favorites,
  onToggleFavorite,
  caption,
}: {
  books: Book[];
  favorites: Set<string>;
  onToggleFavorite: (id: string) => void;
  caption: (book: Book) => string;
}) {
  return (
    <View>
      {books.map((book, index) => (
        <Appear key={book.id} delay={Math.min(index * Motion.stagger, 500)}>
          <ProfileBookRow
            book={book}
            caption={caption(book)}
            isFavorite={favorites.has(book.id)}
            onToggleFavorite={() => onToggleFavorite(book.id)}
            showsDivider={index < books.length - 1}
          />
        </Appear>
      ))}
    </View>
  );
}

/** A set of values with a toggle function, e.g. favorites. */
export function useSet<T>(initial: T[] = []) {
  const [set, setSet] = useState(() => new Set(initial));
  const toggle = (value: T) =>
    setSet((current) => {
      const next = new Set(current);
      if (!next.delete(value)) next.add(value);
      return next;
    });
  return [set, toggle] as const;
}
