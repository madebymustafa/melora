import type { Book } from '@/core/models';

/** Top-level filters shown in the Bookshelf segmented control. */
export const BookshelfFilters = ['All', 'Started', 'Finished', 'Series', 'Downloads'] as const;
export type BookshelfFilter = (typeof BookshelfFilters)[number];

/** Message shown by the empty state when a filter has no books. */
export const emptyMessages: Record<BookshelfFilter, string> = {
  All: "You don't have any books yet",
  Started: "You haven't started a book yet",
  Finished: 'No finished books yet',
  Series: 'No series on your shelf yet',
  Downloads: 'Nothing downloaded yet',
};

/** Sort orders offered by the sort menu. */
export const BookshelfSorts = ['Recently Added', 'Title', 'Author', 'Duration'] as const;
export type BookshelfSort = (typeof BookshelfSorts)[number];

/** Listening state of a book on the shelf. */
export type ShelfStatus =
  | { kind: 'fresh' }
  | { kind: 'inProgress'; fraction: number; secondsLeft: number }
  | { kind: 'finished' };

export function shelfStatus(book: Book, listened: number, isFinished: boolean): ShelfStatus {
  if (isFinished) return { kind: 'finished' };
  if (listened > 0) {
    return {
      kind: 'inProgress',
      fraction: listened / Math.max(book.durationSeconds, 1),
      secondsLeft: Math.max(book.durationSeconds - listened, 0),
    };
  }
  return { kind: 'fresh' };
}
