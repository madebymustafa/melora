import * as Haptics from 'expo-haptics';
import { useEffect, useRef, useState } from 'react';
import { View } from 'react-native';
import Animated, { FadeOut, LinearTransition } from 'react-native-reanimated';

import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { useColors } from '@/theme';
import { Appear, KitIcon, PressableScale, RingProgress } from '@/ui';

import { bookMenuItems, useActionMenu } from '../explore/ActionMenu';
import { BookshelfEmptyState, BookshelfRow, shelfListStyle } from './components';
import { emptyMessages, shelfStatus } from './models';

/** Download lifecycle of a single book: not started, a 0…1 fraction, or done. */
type DownloadState = { kind: 'idle' } | { kind: 'downloading'; value: number } | { kind: 'done' };

const demoBooks = repo.books.slice(0, 3);

/** The Downloads section of the Bookshelf, with animated (simulated) download progress. */
export function BookshelfDownloads({ onExplore }: { onExplore: () => void }) {
  const [states, setStates] = useState<Record<string, DownloadState>>(() => {
    const initial: Record<string, DownloadState> = {};
    if (demoBooks[0]) initial[demoBooks[0].id] = { kind: 'done' };
    if (demoBooks[1]) initial[demoBooks[1].id] = { kind: 'downloading', value: 0 };
    return initial;
  });
  const [removed, setRemoved] = useState<Set<string>>(new Set());
  const menu = useActionMenu();
  const books = demoBooks.filter((b) => !removed.has(b.id));

  const downloading = Object.values(states).some((s) => s.kind === 'downloading');
  const completed = Object.values(states).filter((s) => s.kind === 'done').length;
  const lastCompleted = useRef(completed);

  useEffect(() => {
    if (!downloading) return;
    const timer = setInterval(() => {
      setStates((current) => {
        const next = { ...current };
        for (const [id, state] of Object.entries(current)) {
          if (state.kind !== 'downloading') continue;
          const value = state.value + 0.015 + Math.random() * 0.025;
          next[id] = value >= 1 ? { kind: 'done' } : { kind: 'downloading', value };
        }
        return next;
      });
    }, 80);
    return () => clearInterval(timer);
  }, [downloading]);

  useEffect(() => {
    if (completed > lastCompleted.current) void Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success);
    lastCompleted.current = completed;
  }, [completed]);

  const toggle = (id: string) => {
    const state = states[id] ?? { kind: 'idle' };
    if (state.kind === 'idle') setStates((s) => ({ ...s, [id]: { kind: 'downloading', value: 0 } }));
    else if (state.kind === 'downloading') setStates((s) => ({ ...s, [id]: { kind: 'idle' } }));
    else nav.book(id);
  };

  const remove = (id: string) => {
    setStates((s) => {
      const next = { ...s };
      delete next[id];
      return next;
    });
    setRemoved((current) => new Set(current).add(id));
  };

  if (books.length === 0) return <BookshelfEmptyState message={emptyMessages.Downloads} onExplore={onExplore} />;

  return (
    <View style={shelfListStyle}>
      {books.map((book, index) => {
        const author = repo.author(book.authorId)?.name ?? '';
        const openMenu = () =>
          menu.open(book.title, [
            ...bookMenuItems(book).slice(0, 1),
            { label: 'Remove Download', icon: 'trash', destructive: true, onPress: () => remove(book.id) },
          ]);
        return (
          <Animated.View key={book.id} layout={LinearTransition} exiting={FadeOut.duration(200)}>
            <Appear delay={Math.min(index * 40, 400)}>
              <BookshelfRow
                book={book}
                author={author}
                status={shelfStatus(book, repo.user.progress[book.id] ?? 0, false)}
                showsDivider={index < books.length - 1}
                onPress={() => nav.book(book.id)}
                onMore={openMenu}
                trailing={<DownloadIcon state={states[book.id] ?? { kind: 'idle' }} onPress={() => toggle(book.id)} />}
              />
            </Appear>
          </Animated.View>
        );
      })}
      {menu.element}
    </View>
  );
}

/** Download state glyph: arrow when idle, progress ring while downloading, check when done. */
function DownloadIcon({ state, onPress }: { state: DownloadState; onPress: () => void }) {
  const colors = useColors();
  return (
    <PressableScale onPress={onPress} hitSlop={14} accessibilityRole="button" accessibilityLabel="Download" style={{ width: 18, height: 18 }}>
      {state.kind === 'idle' ? <KitIcon name="icon-download" size={18} color={colors.destructive} /> : null}
      {state.kind === 'downloading' ? (
        <View style={{ padding: 2 }}>
          <RingProgress progress={state.value} size={14} stroke={2} color={colors.destructive} track="transparent" />
        </View>
      ) : null}
      {state.kind === 'done' ? <KitIcon name="icon-check" size={18} color={colors.successBright} /> : null}
    </PressableScale>
  );
}
