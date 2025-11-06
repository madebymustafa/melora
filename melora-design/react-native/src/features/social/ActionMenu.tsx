import { createContext, useCallback, useContext, useMemo, useState, type ReactNode } from 'react';
import { ActionSheetIOS, Platform, View } from 'react-native';

import { PressableScale, Sheet, AppText, KitIcon } from '@/ui';
import { Spacing, useColors } from '@/theme';

export type ActionMenuItem = {
  label: string;
  /** Symbol name shown next to the label (Android sheet). */
  icon?: string;
  destructive?: boolean;
  disabled?: boolean;
  onPress: () => void;
};

type ShowMenu = (items: ActionMenuItem[], title?: string) => void;

const MenuContext = createContext<ShowMenu>(() => {});

/** Opens the screen's action menu: a system action sheet on iOS, a bottom sheet on Android. */
export function useShowMenu(): ShowMenu {
  return useContext(MenuContext);
}

/** Hosts the action menu for everything below it. Wrap a screen's content once. */
export function ActionMenuHost({ children }: { children: ReactNode }) {
  const colors = useColors();
  const [menu, setMenu] = useState<{ title?: string; items: ActionMenuItem[] } | null>(null);

  const show = useCallback<ShowMenu>((items, title) => {
    const enabled = items.filter((i) => !i.disabled);
    if (Platform.OS === 'ios') {
      const destructiveIndex = enabled.findIndex((i) => i.destructive);
      ActionSheetIOS.showActionSheetWithOptions(
        {
          title,
          options: [...enabled.map((i) => i.label), 'Cancel'],
          cancelButtonIndex: enabled.length,
          destructiveButtonIndex: destructiveIndex >= 0 ? destructiveIndex : undefined,
        },
        (index) => enabled[index]?.onPress(),
      );
    } else {
      setMenu({ title, items: enabled });
    }
  }, []);

  const value = useMemo(() => show, [show]);
  const close = () => setMenu(null);

  return (
    <MenuContext.Provider value={value}>
      {children}
      {Platform.OS === 'android' ? (
        <Sheet visible={menu != null} onClose={close}>
          <View style={{ paddingBottom: Spacing.lg }}>
            {menu?.title ? (
              <AppText variant="smMedium" color={colors.foregroundMuted} style={{ paddingHorizontal: Spacing.md, paddingVertical: Spacing.xs }}>
                {menu.title}
              </AppText>
            ) : null}
            {menu?.items.map((item) => (
              <PressableScale
                key={item.label}
                pressedScale={0.98}
                onPress={() => {
                  close();
                  item.onPress();
                }}
                style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md, paddingHorizontal: Spacing.md, height: 52 }}>
                {item.icon ? <KitIcon name={item.icon} size={20} color={item.destructive ? colors.destructive : colors.foreground} /> : null}
                <AppText variant="base" color={item.destructive ? colors.destructive : colors.foreground}>
                  {item.label}
                </AppText>
              </PressableScale>
            ))}
          </View>
        </Sheet>
      ) : null}
    </MenuContext.Provider>
  );
}
