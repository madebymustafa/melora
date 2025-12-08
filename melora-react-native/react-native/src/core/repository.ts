import authorsJson from '@/data/mock/authors.json';
import booksJson from '@/data/mock/books.json';
import categoriesJson from '@/data/mock/categories.json';
import narratorsJson from '@/data/mock/narrators.json';
import reviewsJson from '@/data/mock/reviews.json';
import seriesJson from '@/data/mock/series.json';
import shelvesJson from '@/data/mock/shelves.json';
import userJson from '@/data/mock/user.json';

import type { Author, Book, Category, Narrator, Review, Series, Shelf, UserProfile } from './models';

/**
 * The single data source for the whole app, backed by the bundled mock data.
 * To connect a real backend, keep this API and replace the loading code with
 * network calls (or wrap it in your data-fetching library of choice).
 */
class MockRepository {
  readonly books = booksJson as Book[];
  readonly authors = authorsJson as Author[];
  readonly narrators = narratorsJson as Narrator[];
  readonly series = seriesJson as Series[];
  readonly categories = categoriesJson as Category[];
  readonly reviews = reviewsJson as Review[];
  readonly shelves = shelvesJson as Shelf[];
  readonly user = userJson as UserProfile;

  book(id: string | undefined | null): Book | undefined {
    return this.books.find((b) => b.id === id);
  }
  author(id: string | undefined | null): Author | undefined {
    return this.authors.find((a) => a.id === id);
  }
  narrator(id: string | undefined | null): Narrator | undefined {
    return this.narrators.find((n) => n.id === id);
  }
  category(id: string | undefined | null): Category | undefined {
    return this.categories.find((c) => c.id === id);
  }
  seriesById(id: string | undefined | null): Series | undefined {
    return this.series.find((s) => s.id === id);
  }
  /** The series a book belongs to, if any. */
  seriesOf(book: Book): Series | undefined {
    return this.series.find((s) => s.bookIds.includes(book.id));
  }
  booksIn(shelf: Shelf): Book[] {
    return this.booksByIds(shelf.bookIds);
  }
  booksByIds(ids: string[]): Book[] {
    return ids.map((id) => this.book(id)).filter((b): b is Book => !!b);
  }
  booksByAuthor(authorId: string): Book[] {
    return this.books.filter((b) => b.authorId === authorId);
  }
  booksByNarrator(narratorId: string): Book[] {
    return this.books.filter((b) => b.narratorId === narratorId);
  }
  booksInCategory(categoryId: string): Book[] {
    return this.books.filter((b) => b.categoryIds.includes(categoryId));
  }
  reviewsFor(bookId: string): Review[] {
    return this.reviews.filter((r) => r.bookId === bookId);
  }
}

export const repo = new MockRepository();
