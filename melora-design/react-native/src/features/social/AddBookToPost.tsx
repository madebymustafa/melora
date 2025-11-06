import { useMemo, useState } from 'react';
import { ScrollView, Share, StyleSheet, Text, View } from 'react-native';
import Animated, { FadeIn, FadeOut } from 'react-native-reanimated';

import { repo } from '@/core/repository';
import type { Book } from '@/core/models';
import { Spacing, useColors } from '@/theme';
import { Appear, AppText, BookCover, KitIcon, PressableScale, PrimaryButton } from '@/ui';

import { ActionMenuHost, useShowMenu } from './ActionMenu';
import { FeedBookStatus, FeedSegmented } from './FeedComponents';
import { SearchEmpty, SearchField, SelectCircle } from './SocialShared';

const scopes = ['Finished', 'Books', 'Author', 'Narrators', 'Series'] as const;
type Scope = (typeof scopes)[number];

/** Searchable book picker used to attach a book to a post. */
export function AddBookToPost({
  selectedId,
  onSelect,
  onClose,
}: {
  selectedId?: string;
  onSelect: (bookId: string) => void;
  onClose: () => void;
}) {
  return (
    <ActionMenuHost>
      <Picker selectedId={selectedId} onSelect={onSelect} onClose={onClose} />
    </ActionMenuHost>
  );
}

function Picker({ selectedId, onSelect, onClose }: { selectedId?: string; onSelect: (bookId: string) => void; onClose: () => void }) {
  const colors = useColors();
  const [query, setQuery] = useState('');
  const [scope, setScope] = useState<Scope>('Finished');
  const [choice, setChoice] = useState<string | undefined>(selectedId);

  const books = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q) return repo.books;
    const has = (value?: string) => !!value && value.toLowerCase().includes(q);
    return repo.books.filter((book) => {
      const title = has(book.title);
      const author = has(repo.author(book.authorId)?.name);
      switch (scope) {
        case 'Books':
          return title;
        case 'Author':
          return author;
        case 'Narrators':
          return has(repo.narrator(book.narratorId)?.name) || title;
        case 'Series':
          return has(repo.seriesOf(book)?.title) || title;
        default:
          return title || author;
      }
    });
  }, [query, scope]);

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm, paddingHorizontal: Spacing.md, paddingTop: Spacing.md, paddingBottom: Spacing.md }}>
        <SearchField value={query} onChangeText={setQuery} />
        <PressableScale onPress={onClose} accessibilityRole="button" hitSlop={8}>
          <AppText variant="sm">Cancel</AppText>
        </PressableScale>
      </View>

      <View
        style={{
          flex: 1,
          backgroundColor: colors.elevated,
          borderTopWidth: StyleSheet.hairlineWidth,
          borderTopColor: colors.border,
          padding: Spacing.md,
          gap: Spacing.lg,
        }}>
        <FeedSegmented options={scopes} title={(s) => s} selection={scope} onChange={setScope} />
        <ScrollView
          style={{ flex: 1 }}
          showsVerticalScrollIndicator={false}
          keyboardShouldPersistTaps="handled"
          keyboardDismissMode="on-drag"
          contentContainerStyle={{ gap: Spacing.sm, paddingBottom: Spacing.md }}>
          {books.length === 0 ? <SearchEmpty query={query} /> : null}
          {books.map((book, index) => (
            <View key={book.id} style={{ gap: Spacing.sm }}>
              {index > 0 ? <View style={{ height: StyleSheet.hairlineWidth, marginLeft: 82, backgroundColor: colors.border }} /> : null}
              <Appear delay={Math.min(index, 6) * 80}>
                <BookRow book={book} chosen={choice === book.id} onToggle={() => setChoice(choice === book.id ? undefined : book.id)} />
              </Appear>
            </View>
          ))}
        </ScrollView>
        {choice ? (
          <Animated.View entering={FadeIn.duration(200)} exiting={FadeOut.duration(150)}>
            <PrimaryButton
              title="Add book"
              onPress={() => {
                onSelect(choice);
                onClose();
              }}
            />
          </Animated.View>
        ) : null}
      </View>
    </View>
  );
}

function BookRow({ book, chosen, onToggle }: { book: Book; chosen: boolean; onToggle: () => void }) {
  const colors = useColors();
  const showMenu = useShowMenu();
  return (
    <PressableScale onPress={onToggle} accessibilityRole="button" accessibilityState={{ selected: chosen }} pressedScale={0.98}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md }}>
        <SelectCircle selected={chosen} />
        <BookCover book={book} width={64} />
        <View style={{ flex: 1, gap: Spacing.xxs }}>
          <View style={{ flexDirection: 'row', alignItems: 'center' }}>
            <Text numberOfLines={1} style={{ flex: 1, fontSize: 12, fontWeight: '500', color: colors.foreground }}>
              {book.title}
            </Text>
            <PressableScale
              hitSlop={10}
              accessibilityLabel="More"
              onPress={() =>
                showMenu(
                  [
                    { label: chosen ? 'Remove from post' : 'Select book', onPress: onToggle },
                    { label: 'Share book', icon: 'square.and.arrow.up', onPress: () => void Share.share({ message: book.title }) },
                  ],
                  book.title,
                )
              }>
              <View style={{ transform: [{ rotate: '90deg' }] }}>
                <KitIcon name="ellipsis" size={12} color={colors.fg(0.7)} />
              </View>
            </PressableScale>
          </View>
          <AppText variant="xs" color={colors.fg(0.7)} numberOfLines={1}>
            {repo.author(book.authorId)?.name ?? ''}
          </AppText>
          <FeedBookStatus bookId={book.id} />
        </View>
      </View>
    </PressableScale>
  );
}
