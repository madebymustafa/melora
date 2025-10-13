/**
 * Domain models, decoded from the bundled mock JSON files in `src/data/mock`.
 * Replace `core/repository.ts` with your own API client to connect a real
 * backend; the screens only depend on these types.
 */

export type Chapter = {
  id: string;
  title: string;
  durationSeconds: number;
};

export type Book = {
  id: string;
  title: string;
  subtitle: string | null;
  authorId: string;
  narratorId: string;
  seriesId: string | null;
  categoryIds: string[];
  synopsis: string;
  durationSeconds: number;
  releaseYear: number;
  language: string;
  rating: number;
  ratingCount: number;
  tags: string[];
  /** Kit image name of the cover (e.g. "cover-dune"), see `ui/KitImage`. */
  coverImage: string;
  /** Dominant cover color ("#RRGGBB"), used for tinted backgrounds such as the player. */
  coverColor: string;
  chapters: Chapter[];
  isPremium: boolean;
};

export type Author = {
  id: string;
  name: string;
  bio: string;
  born: string;
  avatarSymbol: string;
  /** Optional photo; falls back to `avatarSymbol`. */
  avatarImage?: string | null;
  followers: number;
};

export type Narrator = {
  id: string;
  name: string;
  bio: string;
  avatarSymbol: string;
  avatarImage?: string | null;
  followers: number;
};

export type Series = {
  id: string;
  title: string;
  bookIds: string[];
};

export type Category = {
  id: string;
  name: string;
  symbol: string;
  /** "#RRGGBB", interpreted in Display P3 for vivid accents (`p3Hex`). */
  color: string;
};

export type Review = {
  id: string;
  bookId: string;
  userName: string;
  rating: number;
  text: string;
  tags: string[];
  likes: number;
  comments: number;
  date: string;
};

/** A named horizontal shelf on the Home screen ("Trending Now", "Just for You", ...). */
export type Shelf = {
  id: string;
  title: string;
  style: 'cover' | 'ranked' | 'featured' | 'wide' | string;
  bookIds: string[];
};

export type UserProfile = {
  name: string;
  handle: string;
  avatarSymbol: string;
  avatarImage?: string | null;
  isPremium: boolean;
  listeningStreakDays: number;
  minutesListenedThisWeek: number;
  dailyGoalMinutes: number;
  /** Book id → seconds listened. */
  progress: Record<string, number>;
};
