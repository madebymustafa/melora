import { BottomSheet, RNHostView } from '@expo/ui';
import type { ReactNode } from 'react';
import { Modal, Platform, View, type StyleProp, type ViewStyle } from 'react-native';
import { SafeAreaProvider } from 'react-native-safe-area-context';

import { useColors } from '@/theme';

/**
 * A native bottom sheet: SwiftUI `.sheet` on iOS (system corner radius, drag
 * indicator, Liquid Glass at partial heights) and Material 3
 * `ModalBottomSheet` on Android. Visibility is controlled from React state.
 *
 * ```tsx
 * const [show, setShow] = useState(false);
 * <Sheet visible={show} onClose={() => setShow(false)} detents={['medium', 'large']}>
 *   <BookmarksSheet onClose={() => setShow(false)} />
 * </Sheet>
 * ```
 *
 * - `detents`: `'fit'` (default) sizes the sheet to its content; `['medium']`,
 *   `['large']` or `['medium', 'large']` give fixed resting heights (then fill
 *   the height with a `flex: 1` layout and put long content in a ScrollView).
 * - To open a sheet from inside a sheet, render the inner `<Sheet>` inside the
 *   outer sheet's content (an iOS requirement).
 */
export function Sheet({
  visible,
  onClose,
  detents = 'fit',
  showDragIndicator = true,
  style,
  children,
}: {
  visible: boolean;
  onClose: () => void;
  detents?: 'fit' | ('medium' | 'large')[];
  showDragIndicator?: boolean;
  style?: StyleProp<ViewStyle>;
  children: ReactNode;
}) {
  const colors = useColors();
  const fit = detents === 'fit';
  return (
    <BottomSheet
      isPresented={visible}
      onDismiss={onClose}
      showDragIndicator={showDragIndicator}
      snapPoints={fit ? undefined : detents.map((d) => (d === 'medium' ? 'half' : 'full'))}
      contentPadding={0}
      containerColor={Platform.OS === 'android' ? colors.elevated : undefined}>
      <RNHostView matchContents={fit ? { vertical: true } : undefined}>
        <View style={[fit ? { width: '100%' } : { flex: 1 }, style]}>{visible ? children : null}</View>
      </RNHostView>
    </BottomSheet>
  );
}

/**
 * A full-screen presentation over the current screen (SwiftUI
 * `.fullScreenCover`). Use routes (`nav.player()`, `nav.premium()`…) for
 * app-level presentations; this is for local, screen-owned covers.
 */
export function FullScreenCover({
  visible,
  onClose,
  animation = 'slide',
  children,
}: {
  visible: boolean;
  onClose: () => void;
  animation?: 'slide' | 'fade' | 'none';
  children: ReactNode;
}) {
  const colors = useColors();
  return (
    <Modal
      visible={visible}
      onRequestClose={onClose}
      animationType={animation}
      presentationStyle="fullScreen"
      statusBarTranslucent
      navigationBarTranslucent>
      <SafeAreaProvider>
        <View style={{ flex: 1, backgroundColor: colors.background }}>{children}</View>
      </SafeAreaProvider>
    </Modal>
  );
}
