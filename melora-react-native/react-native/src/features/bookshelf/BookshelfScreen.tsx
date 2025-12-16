import * as Haptics from 'expo-haptics';
import { router, type Href } from 'expo-router';
import { useState } from 'react';
import { View } from 'react-native';
import Animated, { FadeIn, FadeOut, LinearTransition } from 'react-native-reanimated';

import type { Book } from '@/core/models';
import { player } from '@/core/player';
import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Spacing, useColors } from '@/theme';
import { Appear, AppText, ScreenHeader, ScreenScroll } from '@/ui';

import { useActionMenu } from '../explore/ActionMenu';
import { InboxActions, ListToolbar } from '../explore/components';
import { BookshelfEmptyState, BookshelfFilterBar, BookshelfRow, shelfListStyle } from './components';
import { BookshelfDownloads } from './Downloads';
import { BookshelfSeriesList } from './SeriesList';
import { BookshelfSorts, emptyMessages, shelfStatus, type BookshelfFilter, type BookshelfSort } from './models';

export type BookshelfScreenProps = { forceEmpty?: boolean };

/**
 * The Bookshelf tab: filterable list of the user's books with embedded Series
 * and Downloads sections and an empty state.
 */
export function BookshelfScreen({ forceEmpty = false }: BookshelfScreenProps) {
  const colors = useColors();
  const [filter, setFilter] = useState<BookshelfFilter>('All');
  const [sort, setSort] = useState<BookshelfSort>('Recently Added');
  const [reversed, setReversed] = useState(false);
  const [removed, setRemoved] = useState<Set<string>>(new Set());
  const [finished, setFinished] = useState<Set<string>>(new Set(['book-1984']));
  const menu = useActionMenu();

  const listened = (book: Book) => repo.user.progress[book.id] ?? 0;
  const authorName = (book: Book) => repo.author(book.authorId)?.name ?? '';
  const status = (book: Book) => shelfStatus(book, listened(book), finished.has(book.id));
  const explore = () => router.navigate('/(tabs)/(explore)' as Href);

  const visibleBooks = (() => {
    if (forceEmpty) return [];
    const filtered = repo.books
      .filter((b) => !removed.has(b.id))
      .filter((b) => {
        switch (status(b).kind) {
          case 'fresh':
            return filter === 'All';
          case 'inProgress':
            return filter === 'All' || filter === 'Started';
          case 'finished':
            return filter === 'All' || filter === 'Finished';
        }
      });
    const sorted = [...filtered];
    switch (sort) {
      case 'Recently Added':
        sorted.sort((a, b) => listened(b) - listened(a));
        break;
      case 'Title':
        sorted.sort((a, b) => a.title.localeCompare(b.title));
        break;
      case 'Author':
        sorted.sort((a, b) => authorName(a).localeCompare(authorName(b)));
        break;
      case 'Duration':
        sorted.sort((a, b) => b.durationSeconds - a.durationSeconds);
        break;
    }
    return reversed ? sorted.reverse() : sorted;
  })();

  const toggleFinished = (book: Book) => {
    void Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success);
    setFinished((current) => {
      const next = new Set(current);
      if (!next.delete(book.id)) next.add(book.id);
      return next;
    });
  };

  const openMenu = (book: Book) =>
    menu.open(book.title, [
      { label: 'Play', icon: 'play.fill', onPress: () => player.play(book) },
      {
        label: finished.has(book.id) ? 'Mark as Unfinished' : 'Mark as Finished',
        icon: 'checkmark.circle',
        onPress: () => toggleFinished(book),
      },
      { label: 'View Details', icon: 'info.circle', onPress: () => nav.bookDetail(book.id) },
      { label: 'Remove from Shelf', icon: 'trash', destructive: true, onPress: () => setRemoved((c) => new Set(c).add(book.id)) },
    ]);

  const chooseSort = () =>
    menu.open(
      'Sort by',
      BookshelfSorts.map((option) => ({
        label: option,
        checked: option === sort,
        onPress: () => setSort(option),
      })),
    );

  const message = forceEmpty ? emptyMessages.All : emptyMessages[filter];

  let content;
  if (!forceEmpty && filter === 'Series') content = <BookshelfSeriesList onExplore={explore} />;
  else if (!forceEmpty && filter === 'Downloads') content = <BookshelfDownloads onExplore={explore} />;
  else if (visibleBooks.length === 0) content = <BookshelfEmptyState message={message} onExplore={explore} />;
  else
    content = (
      <View style={shelfListStyle}>
        {visibleBooks.map((book, index) => (
          <Animated.View key={book.id} layout={LinearTransition} exiting={FadeOut.duration(200)}>
            <Appear delay={Math.min(index * 40, 400)}>
              <BookshelfRow
                book={book}
                author={authorName(book)}
                status={status(book)}
                showsDivider={index < visibleBooks.length - 1}
                onPress={() => nav.book(book.id)}
                onMore={() => openMenu(book)}
              />
            </Appear>
          </Animated.View>
        ))}
      </View>
    );

  return (
    <>
      <ScreenHeader title="" left={<AppText variant="xlSemibold">Bookshelf</AppText>} right={<InboxActions />} />
      <ScreenScroll style={{ backgroundColor: colors.layout }}>
        {!forceEmpty ? (
          <>
            <View style={{ paddingTop: Spacing.md }}>
              <BookshelfFilterBar selection={filter} onChange={setFilter} />
            </View>
            <View style={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.lg, paddingBottom: Spacing.sm }}>
              <ListToolbar
                sortLabel="Reverse order"
                onFilter={chooseSort}
                onSort={() => {
                  void Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Soft);
                  setReversed((r) => !r);
                }}
              />
            </View>
          </>
        ) : null}
        <Animated.View key={filter} entering={FadeIn.duration(300)}>
          {content}
        </Animated.View>
      </ScreenScroll>
      {menu.element}
    </>
  );
}
