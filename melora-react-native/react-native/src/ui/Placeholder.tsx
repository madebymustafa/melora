import { View } from 'react-native';

import { useColors } from '@/theme';

import { AppText } from './Text';

/** Temporary content for a screen under construction. */
export function Placeholder({ title }: { title: string }) {
  const colors = useColors();
  return (
    <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: colors.background }}>
      <AppText variant="base" color={colors.fg(0.5)}>
        {title}
      </AppText>
    </View>
  );
}
