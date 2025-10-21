import { useState } from 'react';
import { View } from 'react-native';
import Animated, { FadeOut, LinearTransition } from 'react-native-reanimated';

import type { Book, Series } from '@/core/models';
import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Spacing, useColors } from '@/theme';
import { Appear, AppText, BookCover, Format } from '@/ui';

import { bookMenuItems, useActionMenu } from '../explore/ActionMenu';
import { MoreButton, ResultRow, SeriesTag } from '../explore/components';
import { BookshelfEmptyState, shelfListStyle } from './components';
import { emptyMessages } from './models';

/** The Series section of the Bookshelf: one row per series with stacked covers. */
export function BookshelfSeriesList({ onExplore }: { onExplore: () => void }) {
  const [removed, setRemoved] = useState<Set<string>>(new Set());
  const menu = useActionMenu();
  const items = repo.series.filter((s) => !removed.has(s.id));

  if (items.length === 0) return <BookshelfEmptyState message={emptyMessages.Series} onExplore={onExplore} />;

  return (
    <View style={shelfListStyle}>
      {items.map((series, index) => {
        const books = repo.booksByIds(series.bookIds);
        const first = books[0];
        if (!first) return null;
        const remove = () => setRemoved((current) => new Set(current).add(series.id));
        return (
          <Animated.View key={series.id} layout={LinearTransition} exiting={FadeOut.duration(200)}>
            <Appear delay={Math.min(index * 60, 400)}>
              <SeriesRow
                series={series}
                books={books}
                author={repo.author(first.authorId)?.name ?? ''}
                showsDivider={index < items.length - 1}
                onMore={() =>
                  menu.open(series.title, [
                    { label: 'Open Series', icon: 'books.vertical', onPress: () => nav.series(series.id) },
                    { label: 'Play First Book', icon: 'play.fill', onPress: () => bookMenuItems(first)[0].onPress() },
                    { label: 'Remove Series', icon: 'trash', destructive: true, onPress: remove },
                  ])
                }
              />
            </Appear>
          </Animated.View>
        );
      })}
      {menu.element}
    </View>
  );
}

/** A series row: stacked covers with a "Series" tag, author and total length. */
function SeriesRow({
  series,
  books,
  author,
  showsDivider,
  onMore,
}: {
  series: Series;
  books: Book[];
  author: string;
  showsDivider: boolean;
  onMore: () => void;
}) {
  const colors = useColors();
  return (
    <ResultRow
      showsDivider={showsDivider}
      onPress={() => nav.series(series.id)}
      onLongPress={onMore}
      leading={
        <View style={{ width: 72, height: 64 }}>
          {books.length > 1 ? (
            <View style={{ position: 'absolute', left: 8, opacity: 0.6 }}>
              <BookCover book={books[1]} width={64} />
            </View>
          ) : null}
          <BookCover book={books[0]} width={64} />
          <View style={{ position: 'absolute', left: 0, width: 64, bottom: Spacing.xxs, alignItems: 'center' }}>
            <SeriesTag />
          </View>
        </View>
      }>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md }}>
        <AppText variant="smMedium" color={colors.fg(0.9)} numberOfLines={1} style={{ flex: 1 }}>
          {series.title}
        </AppText>
        <MoreIcon onPress={onMore} />
      </View>
      <AppText variant="sm" color={colors.fg(0.7)} numberOfLines={1}>
        {author}
      </AppText>
      <AppText variant="xs" color={colors.fg(0.6)}>
        {Format.duration(books.reduce((sum, b) => sum + b.durationSeconds, 0))}
      </AppText>
    </ResultRow>
  );
}

function MoreIcon({ onPress }: { onPress: () => void }) {
  return <MoreButton size={18} onPress={onPress} />;
}
