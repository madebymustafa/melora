import { View } from 'react-native';

import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Spacing } from '@/theme';
import { ScreenHeader, ScreenScroll } from '@/ui';

import { authorName, BookRowList } from './components';

export type BookListScreenProps = { title: string; bookIds: string[] };

/** Full list behind a Home shelf's "Show All" or section chevron. */
export function BookListScreen({ title, bookIds }: BookListScreenProps) {
  const books = repo.booksByIds(bookIds);
  return (
    <>
      <ScreenHeader title={title} />
      <ScreenScroll>
        <View style={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.xs, paddingBottom: Spacing.xl }}>
          <BookRowList books={books} caption={authorName} onSelect={(book) => nav.book(book.id)} />
        </View>
      </ScreenScroll>
    </>
  );
}
