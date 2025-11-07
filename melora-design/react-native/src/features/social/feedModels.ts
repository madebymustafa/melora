/**
 * Feed models and mock data. Replace `FeedMock` with your own API client to
 * connect a backend. Posts reference real book ids from the repository.
 */

export type FeedUser = {
  id: string;
  name: string;
  handle: string;
  bio: string;
  avatarSymbol: string;
  /** Optional photo from the kit; falls back to `avatarSymbol`. */
  avatarImage?: string;
  /** Larger portrait shown on the public profile; falls back to `avatarImage`. */
  profileImage?: string;
  isVerified?: boolean;
  /** Whether the verified badge is drawn next to the name in the timeline. */
  showsBadgeOnPosts?: boolean;
  location: string;
  joined: string;
  followers: number;
  bookshelfCount: number;
  following: number;
  /** Book id the user is currently listening to. */
  nowListeningBookId?: string;
};

/** Media shown below the text of a post. */
export type FeedAttachment =
  | { kind: 'book'; bookId: string }
  | { kind: 'badge'; title: string; image: string }
  | { kind: 'photo'; name: string }
  | { kind: 'image'; uri: string };

export type FeedPost = {
  id: string;
  author: FeedUser;
  text: string;
  dateText: string;
  attachment?: FeedAttachment;
  likes: number;
  comments: number;
  saves: number;
  isLiked: boolean;
  isSaved: boolean;
  isBold?: boolean;
  isItalic?: boolean;
  isUnderlined?: boolean;
};

export type FeedComment = {
  id: string;
  author: FeedUser;
  text: string;
  likes: number;
  saves: number;
  commentCount: number;
  isLiked: boolean;
  isSaved: boolean;
  replies: FeedComment[];
};

const user = (u: Partial<FeedUser> & Pick<FeedUser, 'id' | 'name' | 'handle' | 'bio' | 'avatarSymbol' | 'location' | 'joined' | 'followers' | 'following'>): FeedUser => ({
  bookshelfCount: 49,
  ...u,
});

const me = user({
  id: 'me',
  name: 'Mia Carter',
  handle: '@miacarter',
  bio: 'Night owl. Always one chapter more.',
  avatarSymbol: 'person.fill',
  avatarImage: 'avatar-person-06',
  location: 'Canada',
  joined: 'March 2025',
  followers: 86,
  following: 120,
  nowListeningBookId: 'book-dune',
});
const enzo = user({
  id: 'enzo',
  name: 'Enzo Santi',
  handle: '@enzosanti',
  bio: 'Dostoevsky for depth, Gogol for grin.',
  avatarSymbol: 'figure.mind.and.body',
  avatarImage: 'avatar-person-06',
  profileImage: 'avatar-person-09',
  isVerified: true,
  showsBadgeOnPosts: true,
  location: 'Italy',
  joined: 'July 2025',
  followers: 149,
  following: 311,
  nowListeningBookId: 'book-oblomov',
});
const daniel = user({
  id: 'daniel',
  name: 'Daniel Kim',
  handle: '@danielkim',
  bio: 'Sci-fi, dystopias and strong coffee.',
  avatarSymbol: 'headphones',
  avatarImage: 'avatar-person-08',
  isVerified: true,
  location: 'South Korea',
  joined: 'January 2025',
  followers: 412,
  following: 98,
  nowListeningBookId: 'book-1984',
});
const ethan = user({
  id: 'ethan',
  name: 'Ethan Brown',
  handle: '@ethanbrown',
  bio: 'Listening on every commute.',
  avatarSymbol: 'moon.stars.fill',
  avatarImage: 'avatar-person-07',
  location: 'United Kingdom',
  joined: 'May 2025',
  followers: 57,
  following: 143,
  nowListeningBookId: 'book-sapiens',
});
const mark = user({
  id: 'mark',
  name: 'Mark Davis',
  handle: '@markdavis',
  bio: 'Slow reader, fast talker.',
  avatarSymbol: 'bolt.fill',
  avatarImage: 'avatar-person-01',
  isVerified: true,
  location: 'United States',
  joined: 'February 2025',
  followers: 230,
  following: 75,
  nowListeningBookId: 'book-ikigai',
});

const post = (p: Partial<FeedPost> & Pick<FeedPost, 'id' | 'author' | 'text' | 'dateText'>): FeedPost => ({
  likes: 0,
  comments: 0,
  saves: 0,
  isLiked: false,
  isSaved: false,
  ...p,
});

const comment = (c: Partial<FeedComment> & Pick<FeedComment, 'id' | 'author' | 'text'>): FeedComment => ({
  likes: 0,
  saves: 0,
  commentCount: 1,
  isLiked: false,
  isSaved: false,
  replies: [],
  ...c,
});

export const FeedMock = {
  me,
  enzo,
  daniel,
  ethan,
  mark,
  users: [enzo, daniel, ethan, mark],

  /** Looks a user up by id (including the signed-in user). */
  user(id: string): FeedUser | undefined {
    return [me, enzo, daniel, ethan, mark].find((u) => u.id === id);
  },

  posts(): FeedPost[] {
    return [
      post({
        id: 'post-1',
        author: enzo,
        text: 'Finished reading **War and Peace** by **Leo Tolstoy.**',
        dateText: '15:24',
        likes: 18,
        comments: 3,
        saves: 2,
        isLiked: true,
      }),
      post({
        id: 'post-2',
        author: daniel,
        text: 'Halfway through 1984 and I’m both hooked and uncomfortable… in a good way. 😅',
        dateText: 'Yesterday',
        attachment: { kind: 'photo', name: 'post-photo-barbed' },
        likes: 18,
        comments: 3,
        saves: 2,
      }),
      post({
        id: 'post-3',
        author: ethan,
        text: '',
        dateText: 'Jul 27',
        attachment: { kind: 'badge', title: 'Night Owl', image: 'badge-night-owl' },
        likes: 18,
        comments: 3,
        saves: 2,
        isLiked: true,
      }),
      post({
        id: 'post-4',
        author: mark,
        text: 'Dune hits different at 1.2x speed. #NowListening',
        dateText: 'Jul 25',
        attachment: { kind: 'book', bookId: 'book-dune' },
        likes: 42,
        comments: 7,
        saves: 9,
      }),
    ];
  },

  comments(): FeedComment[] {
    return [
      comment({
        id: 'comment-1',
        author: daniel,
        text: 'Same here, I always end up listening way past midnight 😅',
        likes: 1,
        replies: [
          comment({ id: 'comment-1a', author: enzo, text: 'Exactly! Midnight sessions hit different ✨', likes: 1 }),
          comment({ id: 'comment-1b', author: daniel, text: "That's when stories sound the best, no distractions.", likes: 1 }),
        ],
      }),
      comment({ id: 'comment-2', author: ethan, text: 'Night owl gang ✌️ best time to keep listening.', likes: 1 }),
      comment({ id: 'comment-3', author: mark, text: 'Which book were you listening to when you got this badge?', likes: 1 }),
    ];
  },
};

// MARK: Text styling

export type TextSegment = { text: string; strong?: boolean; hashtag?: boolean };

/** Text without the `**highlight**` markers. */
export function feedPlain(text: string): string {
  return text.replace(/\*\*(.+?)\*\*/g, '$1');
}

/** Splits post text into runs: `**highlights**` become strong, `#hashtags` are marked. */
export function feedSegments(text: string): TextSegment[] {
  const segments: TextSegment[] = [];
  const pattern = /\*\*(.+?)\*\*|(#\w+)/g;
  let last = 0;
  for (const match of text.matchAll(pattern)) {
    const index = match.index ?? 0;
    if (index > last) segments.push({ text: text.slice(last, index) });
    if (match[1] != null) segments.push({ text: match[1], strong: true });
    else segments.push({ text: match[2], hashtag: true });
    last = index + match[0].length;
  }
  if (last < text.length) segments.push({ text: text.slice(last) });
  return segments;
}
