import { useEffect, useState, type ReactNode } from 'react';
import { ActivityIndicator, Pressable, ScrollView, View } from 'react-native';

import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { AppText, KitIcon, Sheet } from '@/ui';
import { Radius, Spacing, useColors } from '@/theme';

import { impactHaptic, SheetHeader, successHaptic } from './shared';
import { ShareBookSheet } from './ShareBookSheet';

export type BookDetailMenuSheetProps = { bookId: string; onClose: () => void };

type DownloadState = 'idle' | 'downloading' | 'done';

/** The "..." menu of the book detail screen: a grouped list of actions. Present with detents `['medium']`. */
export function BookDetailMenuSheet({ bookId, onClose }: BookDetailMenuSheetProps) {
  const colors = useColors();
  const book = repo.book(bookId) ?? repo.books[0];
  const [onShelf, setOnShelf] = useState(true);
  const [finished, setFinished] = useState(true);
  const [download, setDownload] = useState<DownloadState>('idle');
  const [showShare, setShowShare] = useState(false);

  useEffect(() => {
    if (download !== 'downloading') return;
    const t = setTimeout(() => {
      setDownload('done');
      successHaptic();
    }, 1800);
    return () => clearTimeout(t);
  }, [download]);

  if (!book) return null;

  const rows: { key: string; title: string; icon: string; tint?: string; trailing?: ReactNode; action: () => void }[] = [
    {
      key: 'shelf',
      title: onShelf ? 'Remove from Shelf' : 'Add to Bookshelf',
      icon: 'icon-heart-filled',
      tint: onShelf ? colors.destructive : undefined,
      action: () => setOnShelf((v) => !v),
    },
    {
      key: 'finished',
      title: finished ? 'Mark as Unread' : 'Mark as Finished',
      icon: 'icon-check',
      tint: finished ? colors.successBright : undefined,
      action: () => setFinished((v) => !v),
    },
    {
      key: 'download',
      title: download === 'done' ? 'Downloaded' : download === 'downloading' ? 'Downloading...' : 'Download for Offline',
      icon: download === 'done' ? 'icon-check' : 'icon-download',
      tint: download === 'done' ? colors.successBright : undefined,
      trailing: download === 'downloading' ? <ActivityIndicator /> : null,
      action: () => setDownload((d) => (d === 'idle' ? 'downloading' : d === 'done' ? 'idle' : d)),
    },
    {
      key: 'author',
      title: 'View author',
      icon: 'icon-feather',
      action: () => {
        onClose();
        nav.author(book.authorId);
      },
    },
    {
      key: 'narrator',
      title: 'View narrator',
      icon: 'icon-microphone',
      action: () => {
        onClose();
        nav.narrator(book.narratorId);
      },
    },
    { key: 'share', title: 'Share with Friends', icon: 'icon-share', action: () => setShowShare(true) },
  ];

  return (
    <View style={{ flex: 1 }}>
      <SheetHeader title={book.title} onClose={onClose} />
      <ScrollView style={{ flex: 1 }} contentContainerStyle={{ padding: Spacing.md, paddingTop: Spacing.xs }} showsVerticalScrollIndicator={false}>
        <View style={{ borderRadius: Radius.xl, backgroundColor: colors.isDark ? colors.muted : colors.elevated, overflow: 'hidden' }}>
          {rows.map((row, index) => (
            <View key={row.key}>
              <Pressable
                onPress={() => {
                  impactHaptic();
                  row.action();
                }}
                accessibilityRole="button"
                style={({ pressed }) => ({
                  minHeight: 52,
                  flexDirection: 'row',
                  alignItems: 'center',
                  gap: Spacing.sm,
                  paddingHorizontal: Spacing.md,
                  backgroundColor: pressed ? colors.fg(0.06) : undefined,
                })}>
                <KitIcon name={row.icon} size={20} color={row.tint ?? colors.fg(0.8)} />
                <AppText variant="base" style={{ flex: 1 }}>
                  {row.title}
                </AppText>
                {row.trailing}
              </Pressable>
              {index < rows.length - 1 ? (
                <View style={{ height: 0.5, marginLeft: Spacing.md + 20 + Spacing.sm, backgroundColor: colors.border }} />
              ) : null}
            </View>
          ))}
        </View>
      </ScrollView>

      <Sheet visible={showShare} onClose={() => setShowShare(false)} detents={['large']}>
        <ShareBookSheet bookId={book.id} onClose={() => setShowShare(false)} />
      </Sheet>
    </View>
  );
}
