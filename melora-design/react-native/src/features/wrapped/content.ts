import { repo } from '@/core/repository';

/** Wrapped slides, in playback order. */
export const slides = ['intro', 'topShelf', 'authors', 'genres', 'narrators', 'badges'] as const;
export type WrappedSlide = (typeof slides)[number];

/** Flat color and identity of a slide. The story art is always on these fixed colors. */
export type WrappedPalette = { background: string; ink: string; accent: string; surface: string };

export const palettes: Record<WrappedSlide, WrappedPalette> = {
  intro: { background: '#0F766E', ink: '#FFFFFF', accent: '#FACC15', surface: 'rgba(255,255,255,0.14)' },
  topShelf: { background: '#FEF3C7', ink: '#7C2D12', accent: '#B45309', surface: 'rgba(124,45,18,0.08)' },
  authors: { background: '#D8B4FE', ink: '#581C87', accent: '#FACC15', surface: '#FDE68A' },
  genres: { background: '#4C1D95', ink: '#FFFFFF', accent: '#E879F9', surface: 'rgba(255,255,255,0.12)' },
  narrators: { background: '#047857', ink: '#FFFFFF', accent: '#FBBF24', surface: 'rgba(255,255,255,0.12)' },
  badges: { background: '#FFEDD5', ink: '#7C2D12', accent: '#EA580C', surface: 'rgba(124,45,18,0.08)' },
};

export type WrappedRanked = { name: string; detail: string };
export type WrappedArt = { name: string; image: string };

/** Copy and artwork shown on the Wrapped slides (mock data). */
export const WrappedContent = {
  covers: [
    'wrapped-cover-oblomov',
    'wrapped-cover-war-and-peace',
    'wrapped-cover-diary-of-a-madman',
    'wrapped-cover-crime-and-punishment',
    'wrapped-cover-war-and-peace-audio',
    'wrapped-cover-notes-from-underground',
  ],
  topAuthor: { name: 'Fyodor Dostoevsky', image: 'wrapped-author-dostoevsky' } as WrappedArt,
  authors: [
    { name: 'Yuval Noah Harari', image: 'wrapped-author-harari' },
    { name: 'Frank Herbert', image: 'wrapped-author-herbert' },
    { name: 'George Orwell', image: 'wrapped-author-orwell' },
    { name: 'Ivan Goncharov', image: 'wrapped-author-goncharov' },
    { name: 'J.R.R. Tolkien', image: 'wrapped-author-tolkien' },
    { name: 'Leo Tolstoy', image: 'wrapped-author-tolstoy' },
  ] as WrappedArt[],
  genres: [
    { name: 'Fantasy', detail: '184 hours' },
    { name: 'Classics', detail: '49 hours' },
    { name: 'Sci-Fi', detail: '30 hours' },
    { name: 'Non-Fiction', detail: '18 hours' },
    { name: 'Philosophy', detail: '16 hours' },
    { name: 'Adventure', detail: '2 hours' },
  ] as WrappedRanked[],
  narrators: [
    { name: 'Marisol Quinn', detail: '8 Book' },
    { name: 'Theo Harlan', detail: '5 Book' },
    { name: 'Priya Desai', detail: '3 Book' },
    { name: 'Gideon Ashford', detail: '3 Book' },
    { name: 'Lena Okafor', detail: '2 Book' },
    { name: 'AI Voice – Nova', detail: '1 Book' },
  ] as WrappedRanked[],
  badges: [
    { name: 'Page Turner', image: 'badge-page-turner' },
    { name: 'Classics', image: 'badge-classics' },
    { name: 'Russian Classics', image: 'badge-russian-classics' },
    { name: 'The Historian', image: 'badge-the-historian' },
    { name: '100 Club', image: 'badge-100-club' },
  ] as WrappedArt[],
};

/** Aggregated listening statistics shown across the slides. */
export type WrappedStats = {
  year: number;
  userImage: string;
  userSymbol: string;
  hours: number;
  completedCount: number;
  topCategoryName: string;
  /** Plain-text summary used by the share buttons. */
  shareText: string;
};

/**
 * Derives the statistics from the repository; swap the source for real
 * listening history to power the story with live data.
 */
export function makeWrappedStats(): WrappedStats {
  const user = repo.user;
  const year = new Date().getFullYear();

  const listened = Object.values(user.progress).reduce((a, b) => a + b, 0);
  const catalogue = repo.books.reduce((a, b) => a + b.durationSeconds, 0);
  const seconds = listened > 0 ? listened : catalogue;
  const totalMinutes = seconds > 0 ? Math.floor(seconds / 60) : 14_208;
  const hours = Math.floor(totalMinutes / 60);

  const finished = repo.books.filter((b) => {
    const done = user.progress[b.id];
    return done != null && done >= b.durationSeconds * 0.9;
  }).length;
  const completedCount = finished > 0 ? finished : repo.books.length || 18;

  const byCount = repo.categories
    .map((c) => ({ category: c, count: repo.booksInCategory(c.id).length }))
    .sort((a, b) => b.count - a.count);
  const topCategoryName = byCount[0]?.category.name ?? 'Classics';

  const byHours = repo.categories
    .map((c) => ({ name: c.name, total: repo.booksInCategory(c.id).reduce((a, b) => a + b.durationSeconds, 0) }))
    .filter((g) => g.total > 0)
    .sort((a, b) => b.total - a.total);
  const topGenre = byHours[0]?.name ?? 'Fantasy';

  return {
    year,
    userImage: user.avatarImage ?? 'avatar-person-06',
    userSymbol: user.avatarSymbol || 'person.fill',
    hours,
    completedCount,
    topCategoryName,
    shareText: `My ${year} Wrapped: ${hours} hours of audiobooks, ${completedCount} books finished. Top genre: ${topGenre}.`,
  };
}
