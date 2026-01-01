import { LinearGradient } from 'expo-linear-gradient';
import { useState } from 'react';
import { Share, View } from 'react-native';

import { repo } from '@/core/repository';
import { AppText, BookCover, SegmentedControl } from '@/ui';
import { Radius, Spacing, useColors, withAlpha } from '@/theme';

import { selectionHaptic, SheetCapsuleButton, SheetHeader } from './shared';

export type ShareBookSheetProps = { bookId: string; onClose: () => void };

const formats = ['Reels', 'Story', 'TikTok', 'Post'] as const;

/** Share card preview with a format picker, plus system sharing. Present with detents `['large']`. */
export function ShareBookSheet({ bookId, onClose }: ShareBookSheetProps) {
  const colors = useColors();
  const book = repo.book(bookId) ?? repo.books[0];
  const [format, setFormat] = useState(0);
  if (!book) return null;
  const author = repo.author(book.authorId);
  const message = `I just finished listening to ${book.title}`;
  const formatName = formats[format];

  return (
    <View style={{ flex: 1 }}>
      <SheetHeader title="Share" onClose={onClose} />
      <View style={{ flex: 1, paddingHorizontal: Spacing.md, paddingBottom: Spacing.md, gap: Spacing.md }}>
        <SegmentedControl
          options={[...formats]}
          selectedIndex={format}
          onChange={(i) => {
            selectionHaptic();
            setFormat(i);
          }}
        />

        <View style={{ flex: 1, borderRadius: Radius.xl, overflow: 'hidden' }}>
          <LinearGradient
            colors={[withAlpha(book.coverColor, 0.6), colors.cardInner]}
            style={{ flex: 1, alignItems: 'center', justifyContent: 'center' }}>
            <View
              style={{
                shadowColor: '#000',
                shadowOpacity: 0.3,
                shadowRadius: 16,
                shadowOffset: { width: 0, height: 8 },
              }}>
              <BookCover book={book} width={formatName === 'Post' ? 150 : 256} cornerRadius={Radius.sm} />
            </View>
            <View style={{ alignItems: 'center', gap: Spacing.xs, paddingTop: Spacing.md }}>
              <AppText variant="smMedium">{book.title}</AppText>
              <AppText variant="sm" color={colors.fg(0.8)}>
                {author?.name ?? ''}
              </AppText>
            </View>
            <AppText style={{ fontSize: 24, paddingTop: Spacing.lg }}>{'\u{1F389}'}</AppText>
            <AppText style={{ fontSize: 24, fontWeight: '500', textAlign: 'center', paddingHorizontal: Spacing.xl, paddingTop: Spacing.xs }}>
              {message}
            </AppText>
          </LinearGradient>
        </View>

        <SheetCapsuleButton
          title={`Share as ${formatName.toLowerCase()}`}
          icon="square.and.arrow.up"
          onPress={() => {
            Share.share({ message, title: book.title }).catch(() => {});
          }}
        />
      </View>
    </View>
  );
}
