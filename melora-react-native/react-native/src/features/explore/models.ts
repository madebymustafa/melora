import { repo } from '@/core/repository';
import type { Author, Book, Narrator, Series } from '@/core/models';

/** What the user is searching for. */
export const ExploreScopes = ['Books', 'Authors', 'Narrators', 'Series'] as const;
export type ExploreScope = (typeof ExploreScopes)[number];

/** Sort orders available for book results. */
export const ExploreSorts = [
  'Most Popular',
  'Top Rated',
  'Newest First',
  'Oldest First',
  'Shortest Duration',
  'Longest Duration',
  'A → Z (Title)',
  'Z → A (Title)',
] as const;
export type ExploreSort = (typeof ExploreSorts)[number];

/** Content format filter. */
export const ExploreFormats = ['Both', 'Audiobook', 'eBook'] as const;
export type ExploreFormat = (typeof ExploreFormats)[number];

export const LENGTH_BOUNDS: [number, number] = [0, 24];

/** Filters applied to book results. */
export type ExploreFilter = {
  categoryId: string | null;
  language: string | null;
  format: ExploreFormat;
  lengthHours: [number, number];
  friendsReading: boolean;
  mostListened: boolean;
};

export const defaultFilter = (): ExploreFilter => ({
  categoryId: null,
  language: null,
  format: 'Both',
  lengthHours: [...LENGTH_BOUNDS],
  friendsReading: false,
  mostListened: false,
});

const MOST_LISTENED_THRESHOLD = 1000;

/** Compact count formatting used in search rows ("24.1k", "9k"). */
export function compactCount(value: number): string {
  if (value < 1000) return String(value);
  const thousands = Math.round(value / 100) / 10;
  return `${Number.isInteger(thousands) ? thousands : thousands.toFixed(1)}k`;
}

/** Case- and diacritic-insensitive containment. */
function fold(text: string): string {
  return text.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
}

function matches(text: string, query: string): boolean {
  return query === '' || fold(text).includes(fold(query));
}

/** Local search, filter and sort over repository data. */
export const searchEngine = {
  books(query: string, filter: ExploreFilter, sort: ExploreSort): Book[] {
    const q = query.trim();
    const progress = repo.user.progress;
    const result = repo.books.filter((book) => {
      const haystack = [
        book.title,
        book.subtitle ?? '',
        repo.author(book.authorId)?.name ?? '',
        repo.narrator(book.narratorId)?.name ?? '',
        ...book.tags,
      ];
      if (q !== '' && !haystack.some((text) => matches(text, q))) return false;
      if (filter.categoryId && !book.categoryIds.includes(filter.categoryId)) return false;
      if (filter.language && book.language !== filter.language) return false;
      const hours = book.durationSeconds / 3600;
      const upper = filter.lengthHours[1] >= LENGTH_BOUNDS[1] ? Infinity : filter.lengthHours[1];
      if (hours < filter.lengthHours[0] || hours > upper) return false;
      if (filter.friendsReading && (progress[book.id] ?? 0) === 0) return false;
      if (filter.mostListened && book.ratingCount < MOST_LISTENED_THRESHOLD) return false;
      return true;
    });
    const byTitle = (a: Book, b: Book) => a.title.localeCompare(b.title, undefined, { sensitivity: 'base' });
    switch (sort) {
      case 'Most Popular':
        return result.sort((a, b) => b.ratingCount - a.ratingCount);
      case 'Top Rated':
        return result.sort((a, b) => b.rating - a.rating);
      case 'Newest First':
        return result.sort((a, b) => b.releaseYear - a.releaseYear);
      case 'Oldest First':
        return result.sort((a, b) => a.releaseYear - b.releaseYear);
      case 'Shortest Duration':
        return result.sort((a, b) => a.durationSeconds - b.durationSeconds);
      case 'Longest Duration':
        return result.sort((a, b) => b.durationSeconds - a.durationSeconds);
      case 'A → Z (Title)':
        return result.sort(byTitle);
      case 'Z → A (Title)':
        return result.sort((a, b) => byTitle(b, a));
    }
  },
  authors(query: string): Author[] {
    return repo.authors.filter((a) => matches(a.name, query));
  },
  narrators(query: string): Narrator[] {
    return repo.narrators.filter((n) => matches(n.name, query));
  },
  series(query: string): Series[] {
    return repo.series.filter((s) => matches(s.title, query));
  },
};
