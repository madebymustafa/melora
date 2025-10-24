/** Mock data for the Home feed: shelves in design order, progress values and art crops. */

export type HomeSectionKind = 'progress' | 'ranked' | 'featured' | 'categories' | 'cover';

export type HomeSection = {
  id: string;
  title: string;
  subtitle?: string;
  kind: HomeSectionKind;
  bookIds: string[];
  names: string[];
};

const section = (s: Partial<HomeSection> & Pick<HomeSection, 'id' | 'title' | 'kind'>): HomeSection => ({
  bookIds: [],
  names: [],
  ...s,
});

/** Listening progress of the "Keep Listening" items. */
export const keepListeningProgress = [0.18, 0.62, 0.87, 0.05, 0.92, 0.88, 0.56];

/** Books on the yearly Wrapped banner. */
export const wrappedBannerBookIds = ['book-oblomov', 'book-dune', 'book-1984'];

/** The three picks shown on the Editor's Pick card. */
export const editorsPickBookIds = ['book-sapiens', 'book-the-antidote-for-everything', 'book-the-burning-island'];

/** The full Editor's Pick shelf, shown by "Show All". */
export const editorsPickAllIds = [
  'book-sapiens',
  'book-the-antidote-for-everything',
  'book-the-burning-island',
  'book-1984',
  'book-the-art-of-war',
  'book-the-queen-of-hearts',
  'book-ikigai',
];

/** Mock daily goal progress for the week row (1 = reached). Index 4 is today. */
export const weekGoalProgress = [0.87, 1, 1, 0.25, 0.97, 0, 0];
export const weekGoalTodayIndex = 4;

export const homeSections: HomeSection[] = [
  section({
    id: 'keep',
    title: 'Keep Listening',
    kind: 'progress',
    bookIds: [
      'book-ikigai',
      'book-the-lord-of-the-rings',
      'book-1984',
      'book-the-art-of-war',
      'book-oblomov',
      'book-happy-you-know-it',
      'book-the-queen-of-hearts',
    ],
  }),
  section({
    id: 'trending',
    title: 'Trending Now',
    kind: 'ranked',
    bookIds: ['book-sapiens', 'book-dune', 'book-the-queen-of-hearts', 'book-oblomov', 'book-1984'],
  }),
  section({ id: 'botw', title: 'Book of the Week', kind: 'featured', bookIds: ['book-oblomov'] }),
  section({
    id: 'categories',
    title: 'Categories',
    kind: 'categories',
    names: ['Non-fiction', 'Classics', 'Mystery & Crime', 'Psychology', 'Fantasy', 'Historical Fiction'],
  }),
  section({
    id: 'editors',
    title: "Editor's Pick",
    kind: 'cover',
    bookIds: [
      'book-the-queen-of-hearts',
      'book-the-lord-of-the-rings',
      'book-the-art-of-war',
      'book-sapiens',
      'book-ikigai',
      'book-dune',
    ],
  }),
  section({
    id: 'for-you',
    title: 'Just for You',
    kind: 'cover',
    bookIds: ['book-dune', 'book-1984', 'book-the-art-of-war', 'book-oblomov', 'book-ikigai', 'book-the-lord-of-the-rings'],
  }),
  section({ id: 'next-week', title: 'Coming Next Week', kind: 'featured', bookIds: ['book-dune'] }),
  section({
    id: 'botw-2',
    title: 'Book of the Week',
    kind: 'cover',
    bookIds: ['book-the-art-of-war', 'book-sapiens', 'book-dune', 'book-the-queen-of-hearts', 'book-1984', 'book-ikigai'],
  }),
  section({
    id: 'finished',
    title: 'Because You Finished',
    subtitle: 'Dune - Part Two',
    kind: 'cover',
    bookIds: ['book-1984', 'book-the-lord-of-the-rings', 'book-ikigai', 'book-happy-you-know-it', 'book-oblomov'],
  }),
  section({
    id: 'might-like',
    title: 'You Might Also Like',
    kind: 'cover',
    bookIds: ['book-dune', 'book-happy-you-know-it', 'book-the-art-of-war', 'book-the-queen-of-hearts', 'book-oblomov'],
  }),
  section({
    id: 'discover',
    title: 'Discover New Reads',
    kind: 'cover',
    bookIds: ['book-the-queen-of-hearts', 'book-the-art-of-war', 'book-sapiens', 'book-ikigai', 'book-the-burning-island'],
  }),
  section({
    id: 'short',
    title: 'Short Reads (Under 3 Hours)',
    kind: 'cover',
    bookIds: ['book-the-burning-island', 'book-the-antidote-for-everything', 'book-sapiens', 'book-1984'],
  }),
];

/**
 * How a tile crops a shared art texture, in fractions of the tile size.
 * A negative width/height means the art is rotated by 180 degrees.
 */
export type ArtCrop = { art: string; width: number; height: number; left: number; top: number; opacity: number };

const crop = (art: string, opacity: number, width: number, height: number, left: number, top: number): ArtCrop => ({
  art,
  opacity,
  width,
  height,
  left,
  top,
});

/** Crops of the Home category chips. */
export const homeCategoryCrops: ArtCrop[] = [
  crop('home-category-art-1', 0.2, 1.6396, 5.2723, -0.5333, -0.8108),
  crop('home-category-art-1', 0.4, 1.4833, 5.1346, 0, -0.1731),
  crop('home-category-art-1', 0.2, 1.7722, 5.0979, -0.1889, -1.5402),
  crop('home-category-art-2', 0.2, 1.6396, 4.5416, -0.5333, -2.7339),
  crop('home-category-art-2', 0.2, 1.6146, 4.3639, 0, -1.3255),
  crop('home-category-art-2', 0.2, -1.2137, -3.9429, 1.0692, 3.2692),
];

/** Crops of the Categories grid tiles. */
export const categoryPatternCrops: ArtCrop[] = [
  crop('category-pattern-a', 0.2, 1.6396, 5.2723, -0.5333, -0.8108),
  crop('category-pattern-a', 0.4, 1.4833, 5.1346, 0, -0.1731),
  crop('category-pattern-a', 0.2, 1.7722, 5.0979, -0.1889, -1.5402),
  crop('category-pattern-b', 0.2, 1.6396, 4.5416, -0.5333, -2.7339),
  crop('category-pattern-b', 0.2, 1.6146, 4.3639, 0, -1.3255),
  crop('category-pattern-b', 0.2, -1.2137, -3.9429, 1.0692, 3.2692),
  crop('category-pattern-b', 0.2, 1.6146, 4.3639, -0.2849, -2.4019),
  crop('category-pattern-b', 0.2, -1.2137, -3.9429, 1.1512, 2.47),
  crop('category-pattern-b', 0.2, 1.6146, 4.3639, -0.607, -1.087),
  crop('category-pattern-b', 0.2, -1.2137, -3.9429, 1.2013, 1.4674),
];
