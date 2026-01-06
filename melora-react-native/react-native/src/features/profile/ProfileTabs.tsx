import { useEffect, useState } from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import * as Haptics from 'expo-haptics';

import { repo } from '@/core/repository';
import type { Book, Review } from '@/core/models';
import { nav } from '@/navigation/nav';
import { Spacing, Radius, useColors } from '@/theme';
import { Appear, AppText, Avatar, BookCover, Format, KitIcon, KitImage, PressableScale, ProgressBar } from '@/ui';

import { nightOwl, noteDateLabel, swatchById, type ProfileNote } from './models';
import { ActionMenu, ActionsRow, BadgeArt, EmptyState, shareText, useTween, type MenuAction } from './shared';

// Timeline

type Post = {
  id: string;
  time: string;
  liked: boolean;
  bookmarks: number;
  shareMessage: string;
  commentBookId: string;
  text?: readonly { text: string; bold?: boolean }[];
  media?: 'photo' | 'badge';
};

const posts: Post[] = [
  {
    id: 'finished',
    time: '15:24',
    liked: true,
    bookmarks: 2,
    shareMessage: 'Finished reading War and Peace by Leo Tolstoy.',
    commentBookId: 'book-oblomov',
    text: [{ text: 'Finished reading ' }, { text: 'War and Peace', bold: true }, { text: ' by ' }, { text: 'Leo Tolstoy', bold: true }, { text: '.' }],
  },
  {
    id: 'photo',
    time: 'Yesterday',
    liked: false,
    bookmarks: 2,
    shareMessage: 'Halfway through 1984 and I’m both hooked and uncomfortable… in a good way.',
    commentBookId: 'book-1984',
    text: [{ text: 'Halfway through 1984 and I’m both hooked and uncomfortable… in a good way. \u{1F605}' }],
    media: 'photo',
  },
  {
    id: 'badge',
    time: 'Jul 27',
    liked: true,
    bookmarks: 2,
    shareMessage: 'Achieved the Night Owl milestone for staying up late with a book.',
    commentBookId: 'book-oblomov',
    media: 'badge',
  },
];

function Divider({ inset }: { inset: number }) {
  const colors = useColors();
  return <View style={{ height: StyleSheet.hairlineWidth, backgroundColor: colors.border, marginLeft: inset }} />;
}

/** The user's activity feed: a finished-book post, a photo post and an achievement. */
export function ProfileTimeline() {
  const [hidden, setHidden] = useState<string[]>([]);
  const visible = posts.filter((p) => !hidden.includes(p.id));
  return (
    <View>
      {visible.map((post, index) => (
        <View key={post.id}>
          {index > 0 ? (
            <View style={{ paddingVertical: Spacing.md }}>
              <Divider inset={44} />
            </View>
          ) : null}
          <TimelineActivity post={post} onHide={() => setHidden((h) => [...h, post.id])} />
        </View>
      ))}
      {visible.length === 0 ? <EmptyState icon="square.stack" title="No activity" message="Hidden posts won't show up here." /> : null}
    </View>
  );
}

function TimelineActivity({ post, onHide }: { post: Post; onHide: () => void }) {
  const colors = useColors();
  const user = repo.user;
  const [menu, setMenu] = useState(false);
  const [liked, setLiked] = useState(post.liked);
  const [bookmarked, setBookmarked] = useState(false);
  const actions: MenuAction[] = [
    { label: 'Share', icon: 'square.and.arrow.up', onPress: () => shareText(post.shareMessage) },
    { label: 'Hide', icon: 'eye.slash', onPress: onHide },
  ];
  return (
    <View style={{ flexDirection: 'row', alignItems: 'flex-start', gap: Spacing.sm }}>
      <Avatar image={user.avatarImage} symbol={user.avatarSymbol} size={28} />
      <View style={{ flex: 1, gap: Spacing.xs }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
          <AppText variant="xsMedium" color={colors.fg(0.9)} style={{ flex: 1 }}>
            {user.name}
          </AppText>
          <AppText variant="xs" color={colors.foregroundMuted}>
            {post.time}
          </AppText>
          <Pressable onPress={() => setMenu(true)} hitSlop={12} accessibilityRole="button" accessibilityLabel="More">
            <KitIcon name="lucide-ellipsis" size={14} color={colors.fg(0.7)} />
          </Pressable>
        </View>
        {post.text ? (
          <AppText variant="base" color={colors.fg(0.9)} leading>
            {post.text.map((run, i) => (
              <AppText key={i} variant={run.bold ? 'baseSemibold' : 'base'} color={colors.fg(0.9)}>
                {run.text}
              </AppText>
            ))}
          </AppText>
        ) : null}
        {post.media === 'photo' ? (
          <KitImage
            name="profile-post-photo"
            style={{ width: '100%', height: 339, borderRadius: Radius.md, marginTop: Spacing.xs }}
          />
        ) : null}
        {post.media === 'badge' ? (
          <View
            style={{
              flexDirection: 'row',
              alignItems: 'center',
              gap: Spacing.xs,
              padding: Spacing.xs,
              borderRadius: Radius.md,
              backgroundColor: colors.cardInner,
            }}>
            <BadgeArt badge={nightOwl} size={72} />
            <AppText variant="sm" color={colors.fg(0.7)} style={{ flex: 1 }}>
              {'“Achieved the Night Owl milestone for staying up late with a book.”'}
            </AppText>
          </View>
        ) : null}
        <View style={{ paddingTop: Spacing.xxs }}>
          <ActionsRow
            comments={3}
            likes={18 + (liked && !post.liked ? 1 : 0) - (!liked && post.liked ? 1 : 0)}
            isLiked={liked}
            bookmarks={post.bookmarks + (bookmarked ? 1 : 0)}
            isBookmarked={bookmarked}
            onComment={() => nav.reviews(post.commentBookId)}
            onLike={() => setLiked((v) => !v)}
            onBookmark={() => setBookmarked((v) => !v)}
            onShare={() => shareText(post.shareMessage)}
          />
        </View>
      </View>
      <ActionMenu visible={menu} onClose={() => setMenu(false)} actions={actions} />
    </View>
  );
}

// Bookshelf

type ShelfItem = { book: Book; authorName: string; listened: number };

function shelfItems(): ShelfItem[] {
  return repo.books.slice(0, 8).map((book, index) => ({
    book,
    authorName: repo.author(book.authorId)?.name ?? '',
    listened: repo.user.progress[book.id] ?? (index % 3 === 2 ? book.durationSeconds : (index % 3) * 1800),
  }));
}

/** The user's books with listening progress. */
export function ProfileBookshelf() {
  const items = shelfItems();
  return (
    <View>
      {items.map((item, index) => (
        <View key={item.book.id}>
          <ShelfRow item={item} />
          {index < items.length - 1 ? <Divider inset={80} /> : null}
        </View>
      ))}
    </View>
  );
}

function ShelfRow({ item }: { item: ShelfItem }) {
  const colors = useColors();
  const [menu, setMenu] = useState(false);
  const finished = item.listened >= item.book.durationSeconds;
  const fraction = Math.min(1, item.listened / Math.max(1, item.book.durationSeconds));
  const progress = useTween(fraction, 250, 800);
  const remaining = Math.max(0, item.book.durationSeconds - item.listened);
  const actions: MenuAction[] = [
    { label: 'Open Book', icon: 'book', onPress: () => nav.book(item.book.id) },
    { label: 'Share', icon: 'square.and.arrow.up', onPress: () => shareText(`I'm listening to “${item.book.title}” by ${item.authorName}.`) },
  ];
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md, paddingVertical: Spacing.sm }}>
      <PressableScale
        onPress={() => nav.book(item.book.id)}
        accessibilityRole="button"
        style={{ flex: 1, flexDirection: 'row', alignItems: 'center', gap: Spacing.md }}>
        <BookCover book={item.book} width={64} cornerRadius={Radius.sm} />
        <View style={{ flex: 1, gap: 4 }}>
          <AppText variant="smMedium" numberOfLines={1}>
            {item.book.title}
          </AppText>
          <AppText variant="xs" color={colors.foregroundMuted}>
            {item.authorName}
          </AppText>
          {finished ? (
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
              <KitIcon name="checkmark" size={12} color={colors.successBright} />
              <AppText variant="xs" color={colors.successBright}>
                Finished
              </AppText>
            </View>
          ) : (
            <>
              <View style={{ paddingTop: 4 }}>
                <ProgressBar progress={progress} tint={colors.foreground} trackColor={colors.fg(0.12)} style={{ width: 100 }} />
              </View>
              <AppText variant="xs" color={colors.fg(0.7)}>
                {Format.duration(remaining)} left
              </AppText>
            </>
          )}
        </View>
      </PressableScale>
      <Pressable onPress={() => setMenu(true)} hitSlop={12} accessibilityRole="button" accessibilityLabel="More">
        <KitIcon name="lucide-ellipsis" size={16} color={colors.fg(0.7)} style={{ transform: [{ rotate: '90deg' }] }} />
      </Pressable>
      <ActionMenu visible={menu} onClose={() => setMenu(false)} actions={actions} />
    </View>
  );
}

// Notes

/** Colorful sticky notes. Tap to edit, long-press (or the star) for more. */
export function ProfileNotes({
  notes,
  onEdit,
  onToggleStar,
  onDelete,
}: {
  notes: ProfileNote[];
  onEdit: (note: ProfileNote) => void;
  onToggleStar: (note: ProfileNote) => void;
  onDelete: (note: ProfileNote) => void;
}) {
  const [menuNote, setMenuNote] = useState<ProfileNote | null>(null);
  const actions: MenuAction[] = menuNote
    ? [
        {
          label: menuNote.isStarred ? 'Unstar' : 'Star',
          icon: menuNote.isStarred ? 'star.slash' : 'star',
          onPress: () => onToggleStar(menuNote),
        },
        { label: 'Delete', icon: 'trash', destructive: true, onPress: () => onDelete(menuNote) },
      ]
    : [];
  if (notes.length === 0) {
    return <EmptyState icon="note.text" title="No notes yet" message="Jot down a thought while you listen." />;
  }
  return (
    <View style={{ gap: Spacing.md }}>
      {notes.map((note) => (
        <NoteCard
          key={note.id}
          note={note}
          onPress={() => onEdit(note)}
          onLongPress={() => {
            Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Medium).catch(() => undefined);
            setMenuNote(note);
          }}
          onToggleStar={() => onToggleStar(note)}
        />
      ))}
      <ActionMenu visible={menuNote != null} onClose={() => setMenuNote(null)} actions={actions} />
    </View>
  );
}

function NoteCard({
  note,
  onPress,
  onLongPress,
  onToggleStar,
}: {
  note: ProfileNote;
  onPress: () => void;
  onLongPress: () => void;
  onToggleStar: () => void;
}) {
  const swatch = swatchById(note.swatch);
  return (
    <Appear delay={0}>
      <PressableScale
        onPress={onPress}
        onLongPress={onLongPress}
        pressedScale={0.98}
        accessibilityRole="button"
        style={{ backgroundColor: swatch.fill, borderRadius: Radius.lg, padding: Spacing.md, gap: Spacing.sm }}>
        <AppText variant="sm" color={swatch.ink} numberOfLines={5} style={{ paddingRight: note.isStarred ? Spacing.lg : 0 }}>
          {note.text}
        </AppText>
        <AppText variant="xs" color={swatch.ink} style={{ opacity: 0.7 }}>
          {noteDateLabel(note.date)}
        </AppText>
        {note.isStarred ? (
          <Pressable
            onPress={onToggleStar}
            accessibilityRole="button"
            accessibilityLabel="Starred"
            style={{
              position: 'absolute',
              top: Spacing.xs,
              right: Spacing.xs,
              width: 28,
              height: 28,
              borderRadius: 14,
              backgroundColor: '#FCD34D',
              alignItems: 'center',
              justifyContent: 'center',
            }}>
            <KitIcon name="star.fill" size={12} color="#B45309" />
          </Pressable>
        ) : null}
      </PressableScale>
    </Appear>
  );
}

// Reviews

type ReviewEntry = { review: Review; book: Book };

function reviewEntries(): ReviewEntry[] {
  // One review per book, so the list spans different titles.
  const seen = new Set<string>();
  const result: ReviewEntry[] = [];
  for (const review of repo.reviews) {
    if (seen.has(review.bookId)) continue;
    seen.add(review.bookId);
    const book = repo.book(review.bookId);
    if (book) result.push({ review, book });
    if (result.length === 6) break;
  }
  return result;
}

/** The reviews the user has written, with like and bookmark toggles. */
export function ProfileReviewsList() {
  const entries = reviewEntries();
  if (entries.length === 0) return <EmptyState icon="star.bubble" title="No reviews yet" />;
  return (
    <View>
      {entries.map((entry, index) => (
        <View key={entry.review.id}>
          <ReviewRow entry={entry} />
          {index < entries.length - 1 ? <Divider inset={44} /> : null}
        </View>
      ))}
    </View>
  );
}

function ReviewRow({ entry: { review, book } }: { entry: ReviewEntry }) {
  const colors = useColors();
  const [liked, setLiked] = useState(false);
  const [bookmarked, setBookmarked] = useState(false);
  useEffect(() => {
    if (liked) Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light).catch(() => undefined);
  }, [liked]);
  return (
    <View style={{ flexDirection: 'row', alignItems: 'flex-start', gap: Spacing.sm, paddingVertical: Spacing.md }}>
      <View style={{ width: 28, height: 28, borderRadius: 14, overflow: 'hidden' }}>
        <KitImage name={book.coverImage} style={{ width: 28, height: 28 }} />
      </View>
      <View style={{ flex: 1, gap: Spacing.xs }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
          <View style={{ flexDirection: 'row', gap: 2 }}>
            {[1, 2, 3, 4, 5].map((star) => (
              <KitIcon key={star} name="star.fill" size={10} color={star <= review.rating ? colors.foreground : colors.fg(0.2)} />
            ))}
          </View>
          <AppText variant="xs" color={colors.foregroundMuted}>
            {review.date}
          </AppText>
        </View>
        <AppText variant="smMedium">{book.title}</AppText>
        <View style={{ flexDirection: 'row', gap: Spacing.xs }}>
          <View style={{ width: 2, backgroundColor: colors.fg(0.3) }} />
          <AppText variant="xs" color={colors.fg(0.7)} style={{ flex: 1 }}>
            {`“${review.text}”`}
          </AppText>
        </View>
        {review.tags.length > 0 ? (
          <AppText variant="xs" color={colors.foregroundMuted}>
            {review.tags.join(', ')}
          </AppText>
        ) : null}
        <View style={{ paddingTop: Spacing.xxs }}>
          <ActionsRow
            comments={review.comments}
            likes={review.likes + (liked ? 1 : 0)}
            isLiked={liked}
            bookmarks={bookmarked ? 1 : 0}
            isBookmarked={bookmarked}
            onComment={() => nav.reviews(book.id)}
            onLike={() => setLiked((v) => !v)}
            onBookmark={() => setBookmarked((v) => !v)}
            onShare={() => shareText(`My review of “${book.title}”: ${review.text}`)}
          />
        </View>
      </View>
    </View>
  );
}

