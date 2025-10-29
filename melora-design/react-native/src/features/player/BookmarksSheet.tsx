import { useEffect, useRef, useState, type ComponentRef } from 'react';
import { ScrollView, TextInput, View } from 'react-native';
import { GestureHandlerRootView } from 'react-native-gesture-handler';
import Swipeable from 'react-native-gesture-handler/ReanimatedSwipeable';
import Animated, { FadeIn, FadeOut, LinearTransition } from 'react-native-reanimated';

import type { Book } from '@/core/models';
import { player, usePlayer } from '@/core/player';
import { repo } from '@/core/repository';
import { AppText, Format, KitIcon, KitImage, PressableScale, Sheet } from '@/ui';
import { fonts, Spacing, useColors } from '@/theme';

import { selectionHaptic, SheetCapsuleButton, SheetHeader, successHaptic } from './shared';

export type BookmarksSheetProps = { startEmpty?: boolean; onClose: () => void };

/** Color tag attached to a bookmark. */
export type BookmarkTag = 'favorite' | 'funny' | 'insight' | 'quote';

/** A saved moment inside a book. */
export type PlayerBookmark = {
  id: string;
  chapterIndex: number;
  /** Seconds from the start of the chapter. */
  time: number;
  note: string;
  tag: BookmarkTag;
};

let nextId = 0;
const makeId = () => `bookmark-${Date.now()}-${nextId++}`;

/** Mock bookmarks for a book. */
function mockBookmarks(book: Book): PlayerBookmark[] {
  const last = Math.max(0, book.chapters.length - 1);
  const samples: [number, number, string, BookmarkTag][] = [
    [0, 765, 'His morning laziness is just too real.', 'favorite'],
    [1, 2230, 'Zakhar cracks me up here. \u{1F605}', 'funny'],
    [2, 4462, "He's finally talking about love.", 'insight'],
    [3, 7508, 'That childhood dream scene is beautiful.', 'quote'],
    [4, 12171, 'Wow... this letter hits hard.', 'favorite'],
  ];
  return samples.map(([chapter, time, note, tag]) => ({ id: makeId(), chapterIndex: Math.min(chapter, last), time, note, tag }));
}

/**
 * Bookmarks of the current book. Tapping one jumps to that moment; swipe to
 * delete. "Add Bookmark" opens a nested sheet for a note. Present with
 * detents `['medium', 'large']`.
 */
export function BookmarksSheet({ startEmpty = false, onClose }: BookmarksSheetProps) {
  const colors = useColors();
  const playerBook = usePlayer((s) => s.book);
  const book = playerBook ?? repo.books[0];
  const [bookmarks, setBookmarks] = useState<PlayerBookmark[]>(() => (!startEmpty && book ? mockBookmarks(book) : []));
  const [showAdd, setShowAdd] = useState(false);

  const add = (note: string, tag: BookmarkTag) => {
    const { chapterIndex, currentTime } = usePlayer.getState();
    setBookmarks((list) => [{ id: makeId(), chapterIndex, time: currentTime, note, tag }, ...list]);
    successHaptic();
  };

  const jump = (bookmark: PlayerBookmark) => {
    selectionHaptic();
    const { chapterIndex } = usePlayer.getState();
    if (bookmark.chapterIndex !== chapterIndex) {
      player.selectChapter(bookmark.chapterIndex);
      setTimeout(() => player.seek(bookmark.time), 400);
    } else {
      player.seek(bookmark.time);
    }
    onClose();
  };

  const chapterTitle = (b: PlayerBookmark) => book?.chapters[b.chapterIndex]?.title ?? '';

  return (
    <GestureHandlerRootView style={{ flex: 1 }}>
      <SheetHeader title="Bookmarks" onClose={onClose} />
      <View style={{ flex: 1, paddingHorizontal: Spacing.md, paddingBottom: Spacing.md, gap: Spacing.md }}>
        {bookmarks.length === 0 ? (
          <EmptyState />
        ) : (
          <ScrollView style={{ flex: 1 }} showsVerticalScrollIndicator={false}>
            {bookmarks.map((bookmark, index) => (
              <Animated.View key={bookmark.id} layout={LinearTransition.springify()} entering={FadeIn} exiting={FadeOut}>
                <Swipeable
                  friction={2}
                  rightThreshold={40}
                  renderRightActions={() => (
                    <PressableScale
                      onPress={() => setBookmarks((list) => list.filter((b) => b.id !== bookmark.id))}
                      accessibilityLabel="Delete bookmark"
                      style={{ width: 80, alignItems: 'center', justifyContent: 'center', backgroundColor: colors.destructive }}>
                      <AppText variant="baseMedium" color="#FFFFFF">
                        Delete
                      </AppText>
                    </PressableScale>
                  )}>
                  <PressableScale pressedScale={0.98} onPress={() => jump(bookmark)} accessibilityRole="button" style={{ backgroundColor: colors.elevated }}>
                    <View style={{ flexDirection: 'row', alignItems: 'flex-start', gap: Spacing.sm, paddingVertical: Spacing.md }}>
                      <KitIcon name="bookmark" size={20} color={colors.fg(0.8)} style={{ marginTop: 2 }} />
                      <View style={{ flex: 1, gap: Spacing.xs }}>
                        <AppText variant="base">{bookmark.note || chapterTitle(bookmark)}</AppText>
                        <AppText variant="xs" color={colors.fg(0.6)} style={{ fontVariant: ['tabular-nums'] }}>
                          {Format.clock(bookmark.time)}
                        </AppText>
                      </View>
                    </View>
                  </PressableScale>
                </Swipeable>
                {index < bookmarks.length - 1 ? <View style={{ height: 0.5, backgroundColor: colors.border }} /> : null}
              </Animated.View>
            ))}
          </ScrollView>
        )}
        <SheetCapsuleButton title="Add Bookmark" onPress={() => setShowAdd(true)} />
      </View>

      <Sheet visible={showAdd} onClose={() => setShowAdd(false)}>
        <AddBookmarkSheet onSave={add} onClose={() => setShowAdd(false)} />
      </Sheet>
    </GestureHandlerRootView>
  );
}

function EmptyState() {
  const colors = useColors();
  return (
    <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', gap: Spacing.xxs }}>
      <KitImage name="bookmarks-empty" contentFit="contain" style={{ width: 342, maxWidth: '100%', aspectRatio: 1014 / 450, marginBottom: Spacing.lg }} />
      <AppText variant="baseMedium">You don&apos;t have any bookmarks</AppText>
      <AppText variant="xs" color={colors.fg(0.6)} style={{ textAlign: 'center' }}>
        Save your favorite moments to revisit anytime.
      </AppText>
    </View>
  );
}

/** Captures a note for the current playback position. Sized to fit. */
export function AddBookmarkSheet({ onSave, onClose }: { onSave: (note: string, tag: BookmarkTag) => void; onClose: () => void }) {
  const colors = useColors();
  const [note, setNote] = useState('');
  const saved = useRef(false);
  const input = useRef<ComponentRef<typeof TextInput>>(null);

  useEffect(() => {
    const t = setTimeout(() => input.current?.focus(), 350);
    return () => clearTimeout(t);
  }, []);

  const save = () => {
    if (saved.current) return;
    saved.current = true;
    onSave(note.trim(), 'favorite');
    setTimeout(onClose, 300);
  };

  return (
    <View>
      <SheetHeader title="" onClose={onClose} />
      <View style={{ height: 198, padding: Spacing.md, paddingTop: 0, gap: Spacing.md }}>
        <TextInput
          ref={input}
          value={note}
          onChangeText={setNote}
          placeholder="Note this moment..."
          placeholderTextColor={colors.fg(0.4)}
          multiline
          submitBehavior="blurAndSubmit"
          returnKeyType="done"
          onSubmitEditing={save}
          style={[fonts.base, { flex: 1, color: colors.foreground, textAlignVertical: 'top', padding: 0 }]}
        />
        <SheetCapsuleButton title="Add Bookmark" filled={false} onPress={save} />
      </View>
    </View>
  );
}
