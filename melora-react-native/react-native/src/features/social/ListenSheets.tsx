import { useEffect, useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import Animated, { Easing, useAnimatedStyle, useSharedValue, withRepeat, withTiming } from 'react-native-reanimated';

import type { Book } from '@/core/models';
import { repo } from '@/core/repository';
import { Radius, Spacing, useColors } from '@/theme';
import { Appear, AppSwitch, AppText, Avatar, BookCover, KitIcon, PressableScale } from '@/ui';

import { ActionMenuHost, useShowMenu } from './ActionMenu';
import { FeedBookStatus } from './FeedComponents';
import { listenFriends, type ListenFriend, type SessionOptions } from './listenModels';
import { SearchEmpty, SearchField, SelectCircle } from './SocialShared';

/** Sheet header: centered title with a round close button. */
export function ListenSheetHeader({ title, onClose }: { title: string; onClose: () => void }) {
  const colors = useColors();
  return (
    <View style={{ height: 56, justifyContent: 'center' }}>
      <AppText variant="smMedium" numberOfLines={2} style={{ textAlign: 'center', paddingHorizontal: 56 }}>
        {title}
      </AppText>
      <PressableScale
        onPress={onClose}
        accessibilityRole="button"
        accessibilityLabel="Close"
        style={{ position: 'absolute', right: 0, width: 40, height: 40, borderRadius: 20, backgroundColor: colors.card, alignItems: 'center', justifyContent: 'center' }}>
        <KitIcon name="xmark" size={14} color={colors.foreground} />
      </PressableScale>
    </View>
  );
}

/** Step one of a session: pick the book to listen to together. */
export function ChooseBookForSession({
  friendName,
  onClose,
  onNext,
}: {
  friendName: string;
  onClose: () => void;
  onNext: (book: Book) => void;
}) {
  const colors = useColors();
  const [query, setQuery] = useState('');
  const [selectedId, setSelectedId] = useState<string | undefined>();
  const [searching, setSearching] = useState(false);

  const q = query.trim().toLowerCase();
  const results = q
    ? repo.books.filter((b) => b.title.toLowerCase().includes(q) || (repo.author(b.authorId)?.name.toLowerCase().includes(q) ?? false))
    : repo.books;
  const selected = repo.books.find((b) => b.id === selectedId);
  const showsList = searching || !!selected || q.length > 0;

  return (
    <View style={{ flex: 1, gap: Spacing.sm, paddingHorizontal: Spacing.md, paddingTop: Spacing.xs }}>
      <ListenSheetHeader title={`Choose a book to listen with ${friendName}`} onClose={onClose} />
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm }}>
        <SearchField value={query} onChangeText={setQuery} background={colors.cardInner} onFocus={() => setSearching(true)} />
        {searching ? (
          <PressableScale
            onPress={() => {
              setSearching(false);
              setQuery('');
            }}
            accessibilityRole="button"
            hitSlop={8}>
            <AppText variant="sm">Cancel</AppText>
          </PressableScale>
        ) : null}
      </View>

      {showsList ? (
        results.length === 0 ? (
          <SearchEmpty query={query} />
        ) : (
          <ScrollView style={{ flex: 1 }} showsVerticalScrollIndicator={false} keyboardShouldPersistTaps="handled" contentContainerStyle={{ gap: Spacing.sm, paddingTop: Spacing.sm }}>
            {results.map((book, index) => (
              <View key={book.id} style={{ gap: Spacing.sm }}>
                {index > 0 ? <View style={{ height: StyleSheet.hairlineWidth, marginLeft: 82, backgroundColor: colors.border }} /> : null}
                <BookChoice
                  book={book}
                  selected={book.id === selectedId}
                  onToggle={() => setSelectedId(book.id === selectedId ? undefined : book.id)}
                />
              </View>
            ))}
          </ScrollView>
        )
      ) : (
        <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', gap: Spacing.sm }}>
          <KitIcon name="icon-book-open" size={32} color={colors.fg(0.6)} />
          <AppText variant="base">Choose a book to begin listening together.</AppText>
        </View>
      )}

      <PressableScale
        onPress={() => selected && onNext(selected)}
        disabled={!selected}
        accessibilityRole="button"
        style={{
          height: 48,
          borderRadius: 24,
          alignItems: 'center',
          justifyContent: 'center',
          marginBottom: Spacing.xs,
          backgroundColor: selected ? colors.primary : colors.card,
        }}>
        <AppText variant="baseMedium" color={selected ? colors.primaryForeground : colors.fg(0.6)}>
          Next
        </AppText>
      </PressableScale>
    </View>
  );
}

function BookChoice({ book, selected, onToggle }: { book: Book; selected: boolean; onToggle: () => void }) {
  const colors = useColors();
  return (
    <PressableScale onPress={onToggle} accessibilityRole="button" accessibilityState={{ selected }} pressedScale={0.98}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md }}>
        <SelectCircle selected={selected} />
        <BookCover book={book} width={64} />
        <View style={{ flex: 1, gap: Spacing.xxs }}>
          <Text numberOfLines={1} style={{ fontSize: 12, fontWeight: '500', color: colors.foreground }}>
            {book.title}
          </Text>
          <AppText variant="xs" color={colors.fg(0.7)} numberOfLines={1}>
            {repo.author(book.authorId)?.name ?? ''}
          </AppText>
          <FeedBookStatus bookId={book.id} />
        </View>
      </View>
    </PressableScale>
  );
}

/** Step two of a session: confirm the invite and start listening. */
export function InviteListeners({
  book,
  friendName,
  onClose,
  onStart,
}: {
  book: Book;
  friendName: string;
  onClose: () => void;
  onStart: (book: Book, friends: ListenFriend[]) => void;
}) {
  const colors = useColors();
  return (
    <View style={{ flex: 1, gap: Spacing.md, paddingHorizontal: Spacing.md, paddingTop: Spacing.xs }}>
      <ListenSheetHeader title={`Choose a book to listen with ${friendName}`} onClose={onClose} />
      <Appear delay={50} style={{ flex: 1, alignItems: 'center', justifyContent: 'center', gap: Spacing.lg }}>
        <View style={{ alignItems: 'center', gap: Spacing.xs }}>
          <BookCover book={book} width={160} cornerRadius={Radius.sm} />
          <AppText variant="smMedium" style={{ marginTop: Spacing.xs }}>
            {book.title}
          </AppText>
          <AppText variant="sm" color={colors.fg(0.7)}>
            {repo.author(book.authorId)?.name ?? ''}
          </AppText>
        </View>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md }}>
          <Avatar image={repo.user.avatarImage ?? 'avatar-person-06'} symbol="person.fill" size={64} />
          <KitIcon name="link" size={20} color={colors.fg(0.6)} />
          <Avatar image="avatar-person-09" symbol="person.fill" size={64} />
        </View>
      </Appear>
      <PressableScale
        onPress={() => onStart(book, listenFriends.slice(0, 3))}
        accessibilityRole="button"
        style={{
          height: 48,
          borderRadius: 24,
          marginBottom: Spacing.xs,
          backgroundColor: colors.primary,
          flexDirection: 'row',
          alignItems: 'center',
          justifyContent: 'center',
          gap: Spacing.xs,
        }}>
        <AppText variant="baseMedium" color={colors.primaryForeground}>
          Invite to Listen
        </AppText>
        <KitIcon name="paperplane" size={14} color={colors.primaryForeground} />
      </PressableScale>
    </View>
  );
}

/** Green dot with an expanding ring, used for "listening now". */
export function LiveDot({ size = 8 }: { size?: number }) {
  const colors = useColors();
  const pulse = useSharedValue(0);
  useEffect(() => {
    pulse.value = withRepeat(withTiming(1, { duration: 1400, easing: Easing.out(Easing.quad) }), -1, false);
  }, [pulse]);
  const ring = useAnimatedStyle(() => ({ opacity: 1 - pulse.value, transform: [{ scale: 1 + pulse.value * 1.6 }] }));
  return (
    <View style={{ width: size * 1.5, height: size * 1.5, alignItems: 'center', justifyContent: 'center' }}>
      <Animated.View style={[{ position: 'absolute', width: size, height: size, borderRadius: size / 2, backgroundColor: colors.successBright, opacity: 0.5 }, ring]} />
      <View style={{ width: size, height: size, borderRadius: size / 2, backgroundColor: colors.successBright }} />
    </View>
  );
}

/** Bottom sheet listing session listeners with moderation and session options. */
export function ListenersOptionsSheet({
  listeners,
  options,
  onOptionsChange,
  onRemove,
  onLeave,
  onClose,
}: {
  listeners: ListenFriend[];
  options: SessionOptions;
  onOptionsChange: (options: SessionOptions) => void;
  onRemove: (friend: ListenFriend) => void;
  onLeave: () => void;
  onClose: () => void;
}) {
  return (
    <ActionMenuHost>
      <ListenersContent listeners={listeners} options={options} onOptionsChange={onOptionsChange} onRemove={onRemove} onLeave={onLeave} onClose={onClose} />
    </ActionMenuHost>
  );
}

function ListenersContent({
  listeners,
  options,
  onOptionsChange,
  onRemove,
  onLeave,
  onClose,
}: {
  listeners: ListenFriend[];
  options: SessionOptions;
  onOptionsChange: (options: SessionOptions) => void;
  onRemove: (friend: ListenFriend) => void;
  onLeave: () => void;
  onClose: () => void;
}) {
  const colors = useColors();
  const showMenu = useShowMenu();
  const [muted, setMuted] = useState<string[]>([]);

  const toggleMute = (id: string) => setMuted((m) => (m.includes(id) ? m.filter((x) => x !== id) : [...m, id]));

  const group = (children: React.ReactNode) => (
    <View style={{ borderRadius: Radius.lg, backgroundColor: colors.card, overflow: 'hidden' }}>{children}</View>
  );
  const heading = (title: string) => (
    <AppText variant="xs" color={colors.foregroundMuted} style={{ textTransform: 'uppercase', paddingHorizontal: Spacing.md, paddingBottom: 6 }}>
      {title}
    </AppText>
  );
  const divider = <View style={{ height: StyleSheet.hairlineWidth, marginLeft: Spacing.md, backgroundColor: colors.border }} />;

  const person = (name: string, symbol: string, image: string | null | undefined, friend?: ListenFriend) => {
    const isMuted = friend ? muted.includes(friend.id) : false;
    return (
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm, paddingHorizontal: Spacing.md, paddingVertical: Spacing.xs }}>
        <Avatar image={image} symbol={symbol} size={40} />
        <View style={{ flex: 1, gap: 2 }}>
          <AppText variant="baseMedium">{name}</AppText>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: 2 }}>
            <View style={{ width: 12, height: 12, alignItems: 'center', justifyContent: 'center' }}>
              <View style={{ transform: [{ scale: 0.6 }] }}>
                <LiveDot />
              </View>
            </View>
            <AppText variant="xs" color={colors.foregroundMuted}>
              {isMuted ? 'Muted' : 'Listening'}
            </AppText>
          </View>
        </View>
        {friend ? (
          <Pressable
            onPress={() =>
              showMenu(
                [
                  { label: isMuted ? 'Unmute' : 'Mute', icon: isMuted ? 'speaker.wave.2' : 'speaker.slash', onPress: () => toggleMute(friend.id) },
                  { label: 'Remove', icon: 'person.badge.minus', destructive: true, onPress: () => onRemove(friend) },
                ],
                friend.name,
              )
            }
            accessibilityRole="button"
            accessibilityLabel={`More for ${friend.name}`}
            style={{ width: 32, height: 32, alignItems: 'center', justifyContent: 'center' }}>
            <KitIcon name="ellipsis" size={16} color={colors.foregroundMuted} />
          </Pressable>
        ) : null}
      </View>
    );
  };

  return (
    <View style={{ flex: 1 }}>
      <View style={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.xs }}>
        <ListenSheetHeader title="Listeners" onClose={onClose} />
      </View>
      <ScrollView style={{ flex: 1 }} showsVerticalScrollIndicator={false} contentContainerStyle={{ padding: Spacing.md, gap: Spacing.lg }}>
        <View>
          {heading('Listening now')}
          {group(
            <>
              {person('You', 'person.crop.circle.fill', repo.user.avatarImage)}
              {listeners.map((friend) => (
                <View key={friend.id}>
                  {divider}
                  {person(friend.name, friend.symbol, friend.image, friend)}
                </View>
              ))}
            </>,
          )}
        </View>
        <View>
          {heading('Session')}
          {group(
            <>
              <ToggleRow title="Allow reactions" value={options.allowReactions} onChange={(v) => onOptionsChange({ ...options, allowReactions: v })} />
              {divider}
              <ToggleRow title="Allow messages" value={options.allowMessages} onChange={(v) => onOptionsChange({ ...options, allowMessages: v })} />
            </>,
          )}
        </View>
        {group(
          <Pressable
            onPress={onLeave}
            accessibilityRole="button"
            style={({ pressed }) => ({ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs, paddingHorizontal: Spacing.md, height: 48, backgroundColor: pressed ? colors.fg(0.05) : 'transparent' })}>
            <KitIcon name="rectangle.portrait.and.arrow.right" size={18} color={colors.destructive} />
            <AppText variant="base" color={colors.destructive}>
              Leave session
            </AppText>
          </Pressable>,
        )}
      </ScrollView>
    </View>
  );
}

function ToggleRow({ title, value, onChange }: { title: string; value: boolean; onChange: (value: boolean) => void }) {
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: Spacing.md, minHeight: 48 }}>
      <AppText variant="base">{title}</AppText>
      <AppSwitch value={value} onValueChange={onChange} />
    </View>
  );
}
