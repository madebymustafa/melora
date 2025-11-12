import { router, type Href } from 'expo-router';

import { repo } from '@/core/repository';

/**
 * App-wide navigation. Destinations inside a tab are pushed onto the current
 * tab's stack (every tab shares the same set of screens, see
 * `src/app/(tabs)/(home,feed,explore,bookshelf,account)`); presentations
 * (player, paywall, story, sheets) open over the tabs.
 *
 * ```tsx
 * <PressableScale onPress={() => nav.book(book.id)}>…</PressableScale>
 * ```
 */
const push = (href: string) => router.push(href as Href);

export const nav = {
  // Inside the current tab
  /** Opens a book: books in a series open the series page first, others the detail. */
  book: (id: string) => push(`/book/${id}`),
  /** Always the book detail, even for books in a series. */
  bookDetail: (id: string) => push(`/book-detail/${id}`),
  author: (id: string) => push(`/author/${id}`),
  narrator: (id: string) => push(`/narrator/${id}`),
  series: (id: string) => push(`/series/${id}`),
  category: (id: string) => push(`/category/${id}`),
  categories: () => push('/categories'),
  /** "Show All" list for a shelf or section. */
  bookList: (title: string, bookIds: string[]) =>
    push(`/book-list?title=${encodeURIComponent(title)}&ids=${encodeURIComponent(bookIds.join(','))}`),
  reviews: (bookId: string) => push(`/reviews/${bookId}`),
  characters: (bookId: string) => push(`/characters/${bookId}`),
  characterChat: (bookId: string, characterId: string) => push(`/character-chat/${bookId}/${characterId}`),
  askAuthor: (bookId: string) => push(`/ask-author/${bookId}`),
  messages: () => push('/messages'),
  chat: (conversationId: string) => push(`/chat/${conversationId}`),
  post: (postId: string) => push(`/post/${postId}`),
  publicProfile: (userId: string) => push(`/user/${userId}`),
  listenTogether: () => push('/listen-together'),
  profile: () => push('/profile'),
  goals: () => push('/goals'),
  kidsMode: () => push('/kids'),
  leaderboards: () => push('/leaderboards'),
  offline: () => push('/offline'),
  myReviews: () => push('/my-reviews'),
  accountDetail: () => push('/account-detail'),
  preferences: () => push('/preferences'),
  notificationSettings: () => push('/notification-settings'),

  // Presented over the tabs
  player: () => push('/player'),
  premium: () => push('/premium'),
  purchaseSuccess: () => push('/purchase-success'),
  wrapped: () => push('/wrapped'),
  writeReview: (bookId: string) => push(`/write-review/${bookId}`),
  appRating: () => push('/app-rating'),
  notifications: () => push('/notifications'),
  feedback: () => push('/feedback'),
  gift: (bookId?: string) => push(bookId ? `/gift?bookId=${bookId}` : '/gift'),
  finished: (bookId: string) => push(`/finished/${bookId}`),
  chooseNarrator: (bookId: string) => push(`/choose-narrator/${bookId}`),
  badge: () => push('/badge'),

  back: () => (router.canGoBack() ? router.back() : router.replace('/' as Href)),
};

/** Splits the `ids` param of the book list route. */
export function parseIds(ids: string | string[] | undefined): string[] {
  const raw = Array.isArray(ids) ? ids.join(',') : (ids ?? '');
  return raw.split(',').filter(Boolean);
}

/** Resolves the screen a book opens with (series page or book detail). */
export function bookEntryTarget(bookId: string): { kind: 'series'; id: string } | { kind: 'detail'; id: string } {
  const book = repo.book(bookId);
  const series = book ? repo.seriesOf(book) : undefined;
  return series ? { kind: 'series', id: series.id } : { kind: 'detail', id: bookId };
}
