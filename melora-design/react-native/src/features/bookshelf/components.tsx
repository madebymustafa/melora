import * as Haptics from 'expo-haptics';
import type { ReactNode } from 'react';
import { useWindowDimensions, View } from 'react-native';

import type { Book } from '@/core/models';
import { Spacing, useColors } from '@/theme';
import { Appear, AppText, BookCover, Format, KitIcon, SegmentedControl } from '@/ui';

import { EmptyIllustration, ListProgressBar, MoreButton, PillButton, ResultRow } from '../explore/components';
import { BookshelfFilters, type BookshelfFilter, type ShelfStatus } from './models';

/** Native segmented control for the top-level shelf filters. */
export function BookshelfFilterBar({ selection, onChange }: { selection: BookshelfFilter; onChange: (filter: BookshelfFilter) => void }) {
  return (
    <View style={{ height: 44, paddingHorizontal: Spacing.md, justifyContent: 'center' }}>
      <SegmentedControl
        options={[...BookshelfFilters]}
        selectedIndex={BookshelfFilters.indexOf(selection)}
        onChange={(i) => {
          void Haptics.selectionAsync();
          onChange(BookshelfFilters[i]);
        }}
      />
    </View>
  );
}

/** Caption lines under a book title: duration, progress or finished state. */
export function BookshelfStatusLines({ book, status }: { book: Book; status: ShelfStatus }) {
  const colors = useColors();
  switch (status.kind) {
    case 'fresh':
      return (
        <AppText variant="xs" color={colors.fg(0.6)}>
          {Format.duration(book.durationSeconds)}
        </AppText>
      );
    case 'inProgress':
      return (
        <View style={{ gap: Spacing.xxs }}>
          <ListProgressBar fraction={status.fraction} />
          <AppText variant="xs" color={colors.fg(0.6)}>{`${Format.duration(status.secondsLeft)} left`}</AppText>
        </View>
      );
    case 'finished':
      return (
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
          <KitIcon name="icon-check" size={12} color={colors.successBright} />
          <AppText variant="xsMedium" color={colors.successBright}>
            Finished
          </AppText>
        </View>
      );
  }
}

/** A list row: cover, title, author and listening status. */
export function BookshelfRow({
  book,
  author,
  status,
  showsDivider = true,
  trailing,
  onPress,
  onMore,
}: {
  book: Book;
  author: string;
  status: ShelfStatus;
  showsDivider?: boolean;
  /** Trailing control on the title line; the "more" glyph when omitted. */
  trailing?: ReactNode;
  onPress: () => void;
  onMore: () => void;
}) {
  const colors = useColors();
  return (
    <ResultRow showsDivider={showsDivider} onPress={onPress} onLongPress={onMore} leading={<BookCover book={book} width={64} />}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md }}>
        <AppText variant="smMedium" color={colors.fg(0.9)} numberOfLines={1} style={{ flex: 1 }}>
          {book.title}
        </AppText>
        {trailing ?? <MoreButton size={18} onPress={onMore} />}
      </View>
      <AppText variant="sm" color={colors.fg(0.7)} numberOfLines={1}>
        {author}
      </AppText>
      <BookshelfStatusLines book={book} status={status} />
    </ResultRow>
  );
}

/** Illustration, message and CTA shown when a filter yields no books. */
export function BookshelfEmptyState({ message, onExplore }: { message: string; onExplore: () => void }) {
  const colors = useColors();
  const { height } = useWindowDimensions();
  return (
    <View style={{ minHeight: height * 0.6, alignItems: 'center', justifyContent: 'center', paddingHorizontal: Spacing.md }}>
      <Appear style={{ marginBottom: 28 }}>
        <EmptyIllustration frontIcon="icon-bookshelf" />
      </Appear>
      <Appear delay={100} style={{ alignItems: 'center', gap: Spacing.xxs }}>
        <AppText variant="baseMedium" color={colors.fg(0.9)} style={{ textAlign: 'center' }}>
          {message}
        </AppText>
        <AppText variant="xs" color={colors.foregroundMuted} style={{ textAlign: 'center', maxWidth: 260 }}>
          Add your first one by searching or exploring the library.
        </AppText>
      </Appear>
      <Appear delay={200} style={{ marginTop: Spacing.lg + Spacing.xs }}>
        <PillButton title="Explore Library" onPress={onExplore} />
      </Appear>
    </View>
  );
}

/** Horizontal padding shared by all shelf lists. */
export const shelfListStyle = { paddingHorizontal: Spacing.md } as const;

