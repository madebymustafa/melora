/** The answers collected while the user moves through the personalization steps. */
export type PersonalizationDraft = {
  genres: string[];
  format: number;
  kind: number;
  goalMode: GoalMode;
  periodDays: number;
  dailyMinutes: number;
  booksCount: number;
  chaptersPerDay: number;
  theme: DraftTheme;
  accentEnabled: boolean;
  accentIndex: number;
  autoBrightness: boolean;
  brightness: number;
  textSize: number;
};

export type GoalMode = 'period' | 'daily';
export type DraftTheme = 'dark' | 'light' | 'system';

export const formatOptions = ['All', 'Audio', 'Ebook'];
export const kindOptions = ['All', 'Stories', 'Novels'];
export const goalModes: { id: GoalMode; title: string }[] = [
  { id: 'period', title: 'Period' },
  { id: 'daily', title: 'Daily' },
];
export const themes: { id: DraftTheme; title: string }[] = [
  { id: 'dark', title: 'Dark' },
  { id: 'light', title: 'Light' },
  { id: 'system', title: 'System' },
];
export const periods = [30, 90, 180, 365];
export const minutes = [15, 30, 45, 60];

export const initialDraft = (theme: DraftTheme): PersonalizationDraft => ({
  genres: ['Sci-Fi', 'Mystery', 'Non-fiction'],
  format: 0,
  kind: 0,
  goalMode: 'period',
  periodDays: 30,
  dailyMinutes: 30,
  booksCount: 80,
  chaptersPerDay: 3,
  theme,
  accentEnabled: true,
  accentIndex: 0,
  autoBrightness: true,
  brightness: 0.42,
  textSize: 0.26,
});

/** Genre chips, three per row. */
export const genreRows: { name: string; emoji: string }[][] = [
  [
    { name: 'Classics', emoji: '📚' },
    { name: 'Sci-Fi', emoji: '🚀' },
    { name: 'Mystery', emoji: '🕵️‍♂️' },
  ],
  [
    { name: 'Fantasy', emoji: '🐉' },
    { name: 'Romance', emoji: '💖' },
    { name: 'Historical', emoji: '🏰' },
  ],
  [
    { name: 'Non-fiction', emoji: '📖' },
    { name: 'Thriller', emoji: '🔪' },
    { name: 'Horror', emoji: '👻' },
  ],
  [
    { name: 'Poetry', emoji: '✒️' },
    { name: 'Biography', emoji: '🧑‍🎤' },
    { name: 'Philosophy', emoji: '🧠' },
  ],
];

export const allGenres = genreRows.flat();

export const genreEmoji = (name: string) => allGenres.find((g) => g.name === name)?.emoji ?? '📚';

/** Picked genres in the order the chips are laid out. */
export const selectedGenres = (draft: PersonalizationDraft) =>
  allGenres.map((g) => g.name).filter((name) => draft.genres.includes(name));

/** Tailwind 500 accents in the order the design lays them out (two rows of eight). */
export const accentHexes = [
  '#EF4444', '#F97316', '#F59E0B', '#EAB308', '#84CC16', '#22C55E', '#10B981', '#14B8A6',
  '#06B6D4', '#0EA5E9', '#3B82F6', '#8B5CF6', '#A855F7', '#D946EF', '#EC4899', '#F43F5E',
];

/** Bubble slots around the center of the free area (offset and diameter). */
export const bubbleSlots = [
  { x: 0, y: 8, size: 104 },
  { x: -104, y: -40, size: 72 },
  { x: 100, y: -52, size: 76 },
  { x: -118, y: 70, size: 60 },
  { x: 112, y: 62, size: 64 },
  { x: -30, y: -96, size: 58 },
  { x: 46, y: 104, size: 56 },
];

export const bubbleTints = ['#8B5CF6', '#0EA5E9', '#F59E0B', '#EC4899', '#10B981', '#EF4444', '#6366F1'];
