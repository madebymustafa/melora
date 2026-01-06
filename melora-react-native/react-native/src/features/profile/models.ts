/** Mock data and types shared by the profile, goals, leaderboard and badge screens. */

import type { UserProfile } from '@/core/models';

// Badges

/** An achievement shown on the profile, the goals screen and in the unlock celebration. */
export type ProfileBadge = {
  id: string;
  name: string;
  /** Kit image name of the 3D badge art (`badge-<id>`). */
  imageName: string;
  message: string;
  isUnlocked: boolean;
};

function badge(id: string, name: string, message: string, isUnlocked = true): ProfileBadge {
  return { id, name, imageName: `badge-${id}`, message, isUnlocked };
}

export const sciFiVoyager = badge('sci-fi-voyager', 'Sci-Fi Voyager', 'Explore the stars, one story at a time.');
export const nightOwl = badge('night-owl', 'Night Owl', 'Late chapters make the best company.');

/** Achievements in the order they appear on the goals screen. */
export const badgeSamples: ProfileBadge[] = [
  badge('page-turner', 'Page Turner', 'Finish your first book.'),
  badge('classics', 'Classics', 'Listen to five timeless classics.'),
  badge('golden-ear', 'Golden Ear', 'Listen for a hundred hours.', false),
  sciFiVoyager,
  badge('100-club', '100 Club', 'Finish a hundred titles.'),
  nightOwl,
  badge('marathoner', 'Marathoner', 'Listen for ten hours in a week.'),
  badge('russian-classics', 'Russian Classics', 'Dive into the great Russian novels.'),
  badge('the-historian', 'The Historian', 'Explore history, one era at a time.', false),
  badge('early-bird', 'Early Bird', 'Start your day with a story.'),
  badge('recommender', 'Recommender', 'Share books your friends will love.'),
  badge('reviewer', 'Reviewer', 'Share thoughtful reviews.', false),
];

// Notes

export type NoteSwatchId = 'yellow' | 'green' | 'blue' | 'indigo' | 'violet' | 'pink' | 'red';

export type NoteSwatch = { id: NoteSwatchId; fill: string; ink: string; dot: string };

/** Pastel note colors (the same in dark and light mode, as in the design). */
export const noteSwatches: NoteSwatch[] = [
  { id: 'yellow', fill: '#FFF1B8', ink: '#92400E', dot: '#FDE68A' },
  { id: 'green', fill: '#CDF7E1', ink: '#065F46', dot: '#6EE7B7' },
  { id: 'blue', fill: '#C9E9FB', ink: '#075985', dot: '#7DD3FC' },
  { id: 'indigo', fill: '#DDE2FF', ink: '#3730A3', dot: '#A5B4FC' },
  { id: 'violet', fill: '#EAD9FB', ink: '#6B21A8', dot: '#D8B4FE' },
  { id: 'pink', fill: '#F9D4FA', ink: '#86198F', dot: '#F0ABFC' },
  { id: 'red', fill: '#FFD5DA', ink: '#9F1239', dot: '#FDA4AF' },
];

export function swatchById(id: NoteSwatchId): NoteSwatch {
  return noteSwatches.find((s) => s.id === id) ?? noteSwatches[0];
}

/** A short personal note. */
export type ProfileNote = {
  id: string;
  text: string;
  /** Milliseconds since epoch. */
  date: number;
  swatch: NoteSwatchId;
  isStarred: boolean;
};

const DAY = 86_400_000;

export function makeNoteId(): string {
  return `note-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 8)}`;
}

export function sampleNotes(): ProfileNote[] {
  const now = Date.now();
  return [
    {
      id: 'note-1',
      text: "Power is never given freely, it's always taken. The hero's transformation from a boy into a leader is both terrifying and fascinating. What struck me most is how destiny and personal choice blur.",
      date: now - DAY * 2,
      swatch: 'yellow',
      isStarred: true,
    },
    {
      id: 'note-2',
      text: 'Even the smallest person can change the course of the future, the journey proves it.',
      date: now - DAY * 9,
      swatch: 'indigo',
      isStarred: false,
    },
    {
      id: 'note-3',
      text: 'The tragedy of wasted potential. The endless hesitation felt both painful and familiar.',
      date: now - DAY * 16,
      swatch: 'green',
      isStarred: false,
    },
  ];
}

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/** "Mar 5" */
export function noteDateLabel(ms: number): string {
  const d = new Date(ms);
  return `${MONTHS[d.getMonth()]} ${d.getDate()}`;
}

export function monthLabel(date: Date): string {
  return MONTHS[date.getMonth()];
}

// Leaderboard

export type LeaderboardPeriod = 'week' | 'month' | 'allTime';

export const leaderboardPeriods: { id: LeaderboardPeriod; title: string }[] = [
  { id: 'week', title: 'This Week' },
  { id: 'month', title: 'This Month' },
  { id: 'allTime', title: 'All Time' },
];

export type LeaderboardEntry = {
  id: string;
  name: string;
  symbol: string;
  image: string | null;
  hours: number;
  /** Positions gained (positive) or lost (negative) since the previous period. */
  change: number;
  isCurrentUser: boolean;
};

const roster = [
  { name: 'Anna Kovács', symbol: 'leaf.fill', image: 'avatar-person-13' },
  { name: 'Liam Carter', symbol: 'moon.stars.fill', image: 'avatar-person-14' },
  { name: 'Sofia Mendes', symbol: 'sparkles', image: 'avatar-person-15' },
  { name: 'Mateo Rossi', symbol: 'headphones', image: 'avatar-person-16' },
  { name: 'Elena Petrova', symbol: 'book.fill', image: 'avatar-person-17' },
  { name: 'Jonas Müller', symbol: 'star.fill', image: 'avatar-person-10' },
  { name: 'Isabella Chen', symbol: 'flame.fill', image: 'avatar-person-11' },
  { name: 'David Kim', symbol: 'bolt.fill', image: 'avatar-person-09' },
  { name: 'Lucas Silva', symbol: 'cloud.sun.fill', image: 'avatar-person-08' },
];

const periodData: Record<LeaderboardPeriod, { hours: number[]; changes: number[]; user: number; userChange: number }> = {
  week: { hours: [23, 17, 16, 15, 15, 14, 13, 11, 9], changes: [1, 2, -2, 1, -1, 0, 2, 2, 2], user: 38, userChange: 3 },
  month: { hours: [96, 88, 81, 74, 70, 66, 61, 55, 49], changes: [0, 1, 2, -1, 1, 2, -2, 0, 1], user: 79, userChange: 2 },
  allTime: { hours: [412, 388, 361, 340, 322, 301, 280, 262, 240], changes: [0, 0, 1, -1, 0, 2, -1, 1, 0], user: 305, userChange: 1 },
};

/** Fictional leaderboard data. Replace with a backend response. */
export function leaderboardEntries(period: LeaderboardPeriod, user: UserProfile | undefined): LeaderboardEntry[] {
  const values = periodData[period];
  const result: LeaderboardEntry[] = roster.map((person, index) => ({
    id: person.name,
    name: person.name,
    symbol: person.symbol,
    image: person.image,
    hours: values.hours[index],
    change: values.changes[index],
    isCurrentUser: false,
  }));
  result.push({
    id: 'current-user',
    name: user?.name ?? 'You',
    symbol: user?.avatarSymbol ?? 'person.fill',
    image: user?.avatarImage ?? null,
    hours: values.user,
    change: values.userChange,
    isCurrentUser: true,
  });
  return result.sort((a, b) => b.hours - a.hours);
}
