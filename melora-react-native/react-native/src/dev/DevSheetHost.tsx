import { useState, type ReactNode } from 'react';
import { View } from 'react-native';

import { nav } from '@/navigation/nav';
import { useColors } from '@/theme';
import { Sheet } from '@/ui';

/** Presents sheet content over an empty screen (gallery only). */
export function DevSheetHost({
  render,
  detents = 'fit',
}: {
  render: (close: () => void) => ReactNode;
  detents?: 'fit' | ('medium' | 'large')[];
}) {
  const colors = useColors();
  const [visible, setVisible] = useState(true);
  const close = () => {
    setVisible(false);
    setTimeout(nav.back, 350);
  };
  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <Sheet visible={visible} onClose={close} detents={detents}>
        {render(close)}
      </Sheet>
    </View>
  );
}
