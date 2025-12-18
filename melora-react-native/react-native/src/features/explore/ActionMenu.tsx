import { useCallback, useRef, useState, type ReactNode } from 'react';
import { ActionSheetIOS, Platform, Share, View } from 'react-native';

import type { Book } from '@/core/models';
import { player } from '@/core/player';
import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Spacing, useColors } from '@/theme';
import { AppText, KitIcon, PressableScale, Sheet } from '@/ui';

export type MenuItem = {
  label: string;
  icon?: string;
  destructive?: boolean;
  checked?: boolean;
  onPress: () => void;
};

/**
 * A native action menu: an action sheet on iOS, a small bottom sheet with rows
 * on Android. Render `element` once in the screen.
 *
 * ```tsx
 * const menu = useActionMenu();
 * menu.open('Sort by', [{ label: 'Title', onPress }]);
 * return <>{…}{menu.element}</>;
 * ```
 */
export function useActionMenu(): { open: (title: string | undefined, items: MenuItem[]) => void; element: ReactNode } {
  const colors = useColors();
  const [visible, setVisible] = useState(false);
  const [state, setState] = useState<{ title?: string; items: MenuItem[] }>({ items: [] });
  const pending = useRef<(() => void) | null>(null);

  const open = useCallback((title: string | undefined, items: MenuItem[]) => {
    if (Platform.OS === 'ios') {
      const destructive = items.flatMap((item, i) => (item.destructive ? [i] : []));
      ActionSheetIOS.showActionSheetWithOptions(
        {
          title,
          options: [...items.map((item) => (item.checked ? `✓  ${item.label}` : item.label)), 'Cancel'],
          cancelButtonIndex: items.length,
          destructiveButtonIndex: destructive,
        },
        (index) => items[index]?.onPress(),
      );
      return;
    }
    setState({ title, items });
    setVisible(true);
  }, []);

  const close = () => {
    setVisible(false);
    const action = pending.current;
    pending.current = null;
    action?.();
  };

  const element =
    Platform.OS === 'ios' ? null : (
      <Sheet visible={visible} onClose={() => setVisible(false)}>
        <View style={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.sm, paddingBottom: Spacing.lg }}>
          {state.title ? (
            <AppText variant="baseMedium" color={colors.fg(0.6)} style={{ paddingVertical: Spacing.xs }}>
              {state.title}
            </AppText>
          ) : null}
          {state.items.map((item) => (
            <PressableScale
              key={item.label}
              pressedScale={0.98}
              onPress={() => {
                pending.current = item.onPress;
                close();
              }}
              style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm, height: 48 }}>
              {item.icon ? (
                <KitIcon name={item.icon} size={18} color={item.destructive ? colors.destructive : colors.foreground} />
              ) : null}
              <AppText variant="base" color={item.destructive ? colors.destructive : colors.foreground} style={{ flex: 1 }}>
                {item.label}
              </AppText>
              {item.checked ? <KitIcon name="icon-check" size={16} color={colors.foreground} /> : null}
            </PressableScale>
          ))}
        </View>
      </Sheet>
    );

  return { open, element };
}

/** The shared "more" menu of a book row: Play, Share and profile shortcuts. */
export function bookMenuItems(book: Book, extra: MenuItem[] = []): MenuItem[] {
  const author = repo.author(book.authorId);
  const narrator = repo.narrator(book.narratorId);
  return [
    { label: 'Play', icon: 'play.fill', onPress: () => player.play(book) },
    ...extra,
    {
      label: 'Share',
      icon: 'square.and.arrow.up',
      onPress: () => {
        void Share.share({ message: `${book.title} by ${author?.name ?? ''}` });
      },
    },
    ...(author ? [{ label: 'View Author', icon: 'person', onPress: () => nav.author(author.id) }] : []),
    ...(narrator ? [{ label: 'View Narrator', icon: 'mic', onPress: () => nav.narrator(narrator.id) }] : []),
  ];
}
