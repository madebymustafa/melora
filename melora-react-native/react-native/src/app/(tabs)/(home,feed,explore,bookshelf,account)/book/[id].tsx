import { useLocalSearchParams } from 'expo-router';

import { BookDetailScreen } from '@/features/book/BookDetailScreen';
import { SeriesDetailScreen } from '@/features/book/SeriesDetailScreen';
import { bookEntryTarget } from '@/navigation/nav';

/**
 * Opening a book: books that belong to a series open the series page first
 * (its Listen button continues to the book detail); others open the detail.
 */
export default function Route() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  const target = bookEntryTarget(id ?? '');
  return target.kind === 'series' ? <SeriesDetailScreen seriesId={target.id} /> : <BookDetailScreen bookId={target.id} />;
}
