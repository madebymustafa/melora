import * as Haptics from 'expo-haptics';
import { useState } from 'react';
import { RefreshControl, View } from 'react-native';

import type { Book } from '@/core/models';
import { repo } from '@/core/repository';
import { BookDetailMenuSheet } from '@/features/player/BookDetailMenuSheet';
import { nav } from '@/navigation/nav';
import { Radius, Spacing, useColors } from '@/theme';
import { Appear, AppText, BookCover, Format, KitIcon, PressableScale, ProgressBar, ScreenHeader, ScreenScroll, Sheet } from '@/ui';

import { authorName } from './components';

export type CategoryDetailScreenProps = { categoryId: string };

/** Lists the books of one category with progress and a follow toggle. */
export function CategoryDetailScreen({ categoryId }: CategoryDetailScreenProps) {
  const colors = useColors();
  const category = repo.category(categoryId);
  const books = repo.booksInCategory(categoryId);
  const [isFollowing, setFollowing] = useState(false);
  const [refreshing, setRefreshing] = useState(false);
  const [menuBookId, setMenuBookId] = useState<string | null>(null);

  const refresh = () => {
    setRefreshing(true);
    setTimeout(() => setRefreshing(false), 1000);
  };

  return (
    <>
      <ScreenHeader
        title={category?.name ?? ''}
        right={
          <PressableScale
            onPress={() => {
              setFollowing((v) => !v);
              void Haptics.selectionAsync();
            }}
            accessibilityRole="button"
            style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs, paddingHorizontal: Spacing.xs }}>
            <KitIcon name={isFollowing ? 'checkmark' : 'plus'} size={16} color={colors.foreground} />
            <AppText style={{ fontSize: 14, fontWeight: '500' }}>{isFollowing ? 'Following' : 'Follow'}</AppText>
          </PressableScale>
        }
      />
      <ScreenScroll refreshControl={<RefreshControl refreshing={refreshing} onRefresh={refresh} tintColor={colors.foregroundMuted} />}>
        <View style={{ paddingHorizontal: Spacing.md }}>
          {books.map((book, index) => (
            <Appear key={book.id} delay={Math.min(index * 50, 400)}>
              <PressableScale onPress={() => nav.book(book.id)} pressedScale={0.98} accessibilityRole="button">
                <CategoryBookRow book={book} listened={repo.user.progress[book.id] ?? 0} onMore={() => setMenuBookId(book.id)} />
              </PressableScale>
              {index < books.length - 1 ? <View style={{ height: 0.5, backgroundColor: colors.border, marginLeft: 80 }} /> : null}
            </Appear>
          ))}
        </View>
      </ScreenScroll>
      <Sheet visible={menuBookId != null} onClose={() => setMenuBookId(null)}>
        {menuBookId ? <BookDetailMenuSheet bookId={menuBookId} onClose={() => setMenuBookId(null)} /> : null}
      </Sheet>
    </>
  );
}

/** One book row: cover, title, author and progress / duration. */
function CategoryBookRow({ book, listened, onMore }: { book: Book; listened: number; onMore: () => void }) {
  const colors = useColors();
  const isFinished = listened > 0 && listened >= book.durationSeconds;
  const progress = book.durationSeconds > 0 ? Math.min(1, listened / book.durationSeconds) : 0;
  return (
    <View style={{ height: 64 + Spacing.sm * 2, paddingVertical: Spacing.sm, flexDirection: 'row', gap: Spacing.md }}>
      <BookCover book={book} width={64} cornerRadius={Radius.sm} />
      <View style={{ flex: 1, gap: Spacing.xs, justifyContent: 'center' }}>
        <AppText style={{ fontSize: 14, fontWeight: '500' }} numberOfLines={1}>
          {book.title}
        </AppText>
        <AppText style={{ fontSize: 12 }} color={colors.fg(0.7)} numberOfLines={1}>
          {authorName(book)}
        </AppText>
        {isFinished ? (
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
            <KitIcon name="checkmark" size={12} color={colors.successBright} />
            <AppText style={{ fontSize: 12 }} color={colors.successBright}>
              Finished
            </AppText>
          </View>
        ) : listened > 0 ? (
          <View style={{ gap: Spacing.xxs }}>
            <View style={{ width: 100 }}>
              <ProgressBar progress={progress} tint={colors.primary} />
            </View>
            <AppText style={{ fontSize: 12 }} color={colors.fg(0.6)}>
              {Format.duration(book.durationSeconds - listened)} left
            </AppText>
          </View>
        ) : (
          <AppText style={{ fontSize: 12 }} color={colors.fg(0.6)}>
            {Format.duration(book.durationSeconds)}
          </AppText>
        )}
      </View>
      <PressableScale onPress={onMore} hitSlop={10} accessibilityRole="button" accessibilityLabel="More options">
        <KitIcon name="icon-ellipsis-vertical" size={16} color={colors.fg(0.8)} />
      </PressableScale>
    </View>
  );
}
