import { useEffect, useState, type ReactNode } from 'react';
import { Alert, Pressable, Share, Text, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import type { Book } from '@/core/models';
import { chapterProgress, player, usePlayer } from '@/core/player';
import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Radius, Spacing, useColors } from '@/theme';
import { Appear, AppText, BookCover, Format, HeaderIconButton, KitIcon, PressableScale, ProgressBar, ScreenHeader, Sheet } from '@/ui';

import { ActionMenuHost, useShowMenu } from './ActionMenu';
import type { ListenFriend, SessionOptions } from './listenModels';
import { ChooseBookForSession, InviteListeners, ListenersOptionsSheet } from './ListenSheets';
import { ProfileAvatar } from './FeedComponents';

type SheetKind = 'choose' | 'listeners' | null;

/**
 * Shared listening: pick a book with a friend, then a live session that drives
 * the app's player. `chrome="native"` uses the navigation bar of the hosting
 * route; `"custom"` draws its own top bar (for local full-screen covers).
 */
export function ListenTogetherFlow({
  friendName = 'Anna',
  closesWhenCancelled = false,
  chrome = 'custom',
  backdrop,
  onClose,
}: {
  friendName?: string;
  /** Dismisses the whole flow when the book sheet is closed without a choice. */
  closesWhenCancelled?: boolean;
  chrome?: 'native' | 'custom';
  /** Shown behind the book sheet before a session starts; receives a function that reopens the sheet. */
  backdrop?: (openSheet: () => void) => ReactNode;
  onClose?: () => void;
}) {
  const colors = useColors();
  const [book, setBook] = useState<Book | null>(null);
  const [listeners, setListeners] = useState<ListenFriend[]>([]);
  const [options, setOptions] = useState<SessionOptions>({ allowReactions: true, allowMessages: true });
  const [sheet, setSheet] = useState<SheetKind>(null);
  const [pending, setPending] = useState<Book | null>(null);

  // Present the book sheet once the screen is on screen.
  useEffect(() => {
    const timer = setTimeout(() => setSheet((current) => current ?? 'choose'), closesWhenCancelled ? 450 : 250);
    return () => clearTimeout(timer);
  }, [closesWhenCancelled]);

  const closeChoose = () => {
    setSheet(null);
    setPending(null);
    if (!book && closesWhenCancelled) onClose?.();
  };

  const start = (chosen: Book, friends: ListenFriend[]) => {
    setBook(chosen);
    setListeners(friends);
    setSheet(null);
    setPending(null);
    if (usePlayer.getState().book?.id !== chosen.id) player.play(chosen);
  };

  const leave = () => {
    player.pause();
    setBook(null);
    setListeners([]);
    setPending(null);
    if (closesWhenCancelled) {
      setSheet(null);
      onClose?.();
    } else {
      setSheet('choose');
    }
  };

  return (
    <ActionMenuHost>
      <View style={{ flex: 1, backgroundColor: colors.background }}>
        {book ? (
          <Session book={book} listeners={listeners} chrome={chrome} onLeave={leave} onShowListeners={() => setSheet('listeners')} onClose={onClose} closesWhenCancelled={closesWhenCancelled} />
        ) : (
          backdrop?.(() => setSheet('choose'))
        )}

        <Sheet visible={sheet === 'choose'} onClose={closeChoose} detents={['medium', 'large']} style={{ backgroundColor: colors.elevated }}>
          {pending ? (
            <InviteListeners book={pending} friendName={friendName} onClose={() => setPending(null)} onStart={start} />
          ) : (
            <ChooseBookForSession friendName={friendName} onClose={closeChoose} onNext={setPending} />
          )}
        </Sheet>

        <Sheet visible={sheet === 'listeners'} onClose={() => setSheet(null)} detents={['medium', 'large']} style={{ backgroundColor: colors.elevated }}>
          <ListenersOptionsSheet
            listeners={listeners}
            options={options}
            onOptionsChange={setOptions}
            onRemove={(friend) => setListeners((list) => list.filter((f) => f.id !== friend.id))}
            onLeave={leave}
            onClose={() => setSheet(null)}
          />
        </Sheet>
      </View>
    </ActionMenuHost>
  );
}

// MARK: Session

function Session({
  book,
  listeners,
  chrome,
  closesWhenCancelled,
  onLeave,
  onShowListeners,
  onClose,
}: {
  book: Book;
  listeners: ListenFriend[];
  chrome: 'native' | 'custom';
  closesWhenCancelled: boolean;
  onLeave: () => void;
  onShowListeners: () => void;
  onClose?: () => void;
}) {
  const colors = useColors();
  const insets = useSafeAreaInsets();
  const showMenu = useShowMenu();
  const isCurrent = usePlayer((s) => s.book?.id === book.id);
  const isPlaying = usePlayer((s) => s.isPlaying);
  const currentTime = usePlayer((s) => s.currentTime);
  const duration = usePlayer((s) => s.duration);
  const chapterIndex = usePlayer((s) => s.chapterIndex);
  const fraction = usePlayer((s) => (s.book?.id === book.id ? chapterProgress(s) : 0.4));
  const sleepSet = usePlayer((s) => s.sleepDeadline != null);
  const [downloaded, setDownloaded] = useState(false);
  const [bookmarked, setBookmarked] = useState(false);

  const playing = isCurrent && isPlaying;
  const togglePlayback = () => (isCurrent ? player.togglePlayPause() : player.play(book));
  const share = () => void Share.share({ message: `Listen to ${book.title} with me.` });
  const gift = () => {
    if (closesWhenCancelled) onClose?.();
    nav.gift(book.id);
  };
  const chapters = () =>
    showMenu(
      book.chapters.map((chapter, index) => ({
        label: chapter.title,
        onPress: () => (isCurrent ? player.selectChapter(index) : player.play(book, index)),
      })),
      'Chapters',
    );

  const bar =
    chrome === 'native' ? (
      <ScreenHeader
        title={book.title}
        left={<HeaderIconButton icon="chevron.down" accessibilityLabel="Leave session" onPress={onLeave} />}
        right={
          <View style={{ flexDirection: 'row' }}>
            <HeaderIconButton icon="gift" accessibilityLabel="Gift" onPress={gift} />
            <HeaderIconButton icon="square.and.arrow.up" accessibilityLabel="Share" onPress={share} />
          </View>
        }
      />
    ) : (
      <View style={{ paddingTop: insets.top, flexDirection: 'row', alignItems: 'center', height: 56 + insets.top, paddingHorizontal: Spacing.xs }}>
        <HeaderIconButton icon="chevron.down" accessibilityLabel="Leave session" onPress={onLeave} />
        <AppText variant="lgMedium" numberOfLines={1} style={{ flex: 1, textAlign: 'center' }}>
          {book.title}
        </AppText>
        <HeaderIconButton icon="gift" accessibilityLabel="Gift" onPress={gift} />
        <HeaderIconButton icon="square.and.arrow.up" accessibilityLabel="Share" onPress={share} />
      </View>
    );

  return (
    <View style={{ flex: 1 }}>
      {bar}
      <View style={{ flex: 1, paddingHorizontal: Spacing.md, paddingBottom: Spacing.md + (chrome === 'custom' ? insets.bottom : 0), gap: Spacing.md }}>
        <View style={{ flex: 1 }} />
        <View style={{ alignItems: 'center', gap: Spacing.md }}>
          <Appear delay={50} scale={0.9} offset={16} style={{ width: '100%', maxWidth: 256 }}>
            <BookCover book={book} cornerRadius={Radius.sm} />
          </Appear>
          <View style={{ alignItems: 'center', gap: Spacing.xs }}>
            <AppText variant="smMedium">{book.title}</AppText>
            <AppText variant="sm" color={colors.fg(0.7)}>
              {repo.author(book.authorId)?.name ?? ''}
            </AppText>
          </View>
          <PressableScale onPress={onShowListeners} accessibilityRole="button" accessibilityLabel="Listeners">
            <View style={{ alignItems: 'center', gap: Spacing.xs }}>
              <View style={{ flexDirection: 'row' }}>
                {listeners.slice(0, 4).map((friend, index) => (
                  <View key={friend.id} style={{ marginLeft: index === 0 ? 0 : -8 }}>
                    <ProfileAvatar symbol={friend.symbol} image={friend.image} size={32} />
                  </View>
                ))}
                <View
                  style={{
                    marginLeft: listeners.length > 0 ? -8 : 0,
                    width: 32,
                    height: 32,
                    borderRadius: 16,
                    alignItems: 'center',
                    justifyContent: 'center',
                    backgroundColor: colors.card,
                    borderWidth: 2,
                    borderColor: colors.background,
                  }}>
                  <Text style={{ fontSize: 11, fontWeight: '500', color: colors.foreground }}>+99</Text>
                </View>
              </View>
              <AppText variant="xs" color={colors.fg(0.7)}>
                124 people are listening now
              </AppText>
            </View>
          </PressableScale>
        </View>
        <View style={{ flex: 1 }} />

        <Appear delay={150} style={{ gap: Spacing.md }}>
          <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
            <AppText variant="lgMedium">{`Chapter ${isCurrent ? chapterIndex + 1 : 4}`}</AppText>
            <Pressable onPress={chapters} hitSlop={10} accessibilityRole="button" accessibilityLabel="Chapters">
              <KitIcon name="list.bullet" size={20} color={colors.foreground} />
            </Pressable>
          </View>
          <View style={{ gap: Spacing.xs }}>
            <ProgressBar progress={Math.min(Math.max(fraction, 0), 1)} tint={colors.foreground} trackColor={colors.muted} />
            <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
              <AppText variant="xs" color={colors.fg(0.7)} style={{ fontVariant: ['tabular-nums'] }}>
                {Format.clock(isCurrent ? currentTime : 0)}
              </AppText>
              <AppText variant="xs" color={colors.fg(0.7)} style={{ fontVariant: ['tabular-nums'] }}>
                {Format.clock(isCurrent ? duration : book.durationSeconds)}
              </AppText>
            </View>
          </View>
          <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
            <PressableScale onPress={() => setDownloaded((v) => !v)} accessibilityRole="button" accessibilityLabel="Download">
              <KitIcon name={downloaded ? 'checkmark.circle.fill' : 'arrow.down.circle'} size={24} color={colors.foreground} />
            </PressableScale>
            <PressableScale onPress={() => player.skip(-15)} accessibilityRole="button" accessibilityLabel="Back 15 seconds">
              <KitIcon name="gobackward.15" size={28} color={colors.foreground} />
            </PressableScale>
            <PressableScale
              onPress={togglePlayback}
              accessibilityRole="button"
              accessibilityLabel={playing ? 'Pause' : 'Play'}
              style={{ width: 56, height: 56, borderRadius: 28, backgroundColor: colors.primary, alignItems: 'center', justifyContent: 'center' }}>
              <KitIcon name={playing ? 'pause.fill' : 'play.fill'} size={24} color={colors.primaryForeground} />
            </PressableScale>
            <PressableScale onPress={() => player.skip(15)} accessibilityRole="button" accessibilityLabel="Forward 15 seconds">
              <KitIcon name="goforward.15" size={28} color={colors.foreground} />
            </PressableScale>
            <PressableScale onPress={() => setBookmarked((v) => !v)} accessibilityRole="button" accessibilityLabel="Bookmark">
              <KitIcon name={bookmarked ? 'bookmark.fill' : 'bookmark'} size={24} color={colors.foreground} />
            </PressableScale>
          </View>
        </Appear>
        <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingTop: Spacing.xs }}>
          <Pressable
            onPress={() => Alert.alert('AirPlay', 'No other audio devices found nearby.')}
            hitSlop={10}
            accessibilityRole="button"
            accessibilityLabel="Audio output">
            <KitIcon name="airplayaudio" size={18} color={colors.fg(0.6)} />
          </Pressable>
          <Pressable
            onPress={() => player.setSleepTimer(sleepSet ? null : 30)}
            hitSlop={10}
            accessibilityRole="button"
            accessibilityLabel="Sleep timer">
            <KitIcon name={sleepSet ? 'moon.fill' : 'moon'} size={18} color={sleepSet ? colors.foreground : colors.fg(0.6)} />
          </Pressable>
        </View>
      </View>
    </View>
  );
}
