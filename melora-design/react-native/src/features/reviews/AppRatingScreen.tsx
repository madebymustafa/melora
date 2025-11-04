import * as Haptics from 'expo-haptics';
import { useEffect, useRef, useState } from 'react';
import { Stack } from 'expo-router';
import { StyleSheet, View } from 'react-native';
import Animated, { FadeIn } from 'react-native-reanimated';

import { AppText, PressableScale } from '@/ui';
import { Radius, Spacing, useColors } from '@/theme';

import { PillButton, StarRatingInput } from './components';

export type AppRatingScreenProps = { onClose: () => void };

/** "Enjoying your listening journey?" prompt asking for an App Store rating, centered over a dimmed screen. */
export function AppRatingScreen({ onClose }: AppRatingScreenProps) {
  const colors = useColors();
  const [rating, setRating] = useState(5);
  const [thanked, setThanked] = useState(false);
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null);

  useEffect(() => () => {
    if (timer.current) clearTimeout(timer.current);
  }, []);

  const rateNow = () => {
    setThanked(true);
    Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => {});
    timer.current = setTimeout(onClose, 1100);
  };

  return (
    <View style={[StyleSheet.absoluteFill, { backgroundColor: 'rgba(0,0,0,0.6)', justifyContent: 'center', paddingHorizontal: Spacing.xl }]}>
      <Stack.Screen options={{ contentStyle: { backgroundColor: 'transparent' } }} />
      <View
        style={{
          padding: Spacing.lg,
          gap: Spacing.lg,
          alignItems: 'center',
          borderRadius: Radius.xl,
          borderCurve: 'continuous',
          backgroundColor: colors.elevated,
          borderWidth: 0.5,
          borderColor: colors.border,
        }}>
        <Animated.View key={thanked ? 'thanks' : 'ask'} entering={FadeIn.duration(250)}>
          <AppText style={{ fontSize: 28, fontWeight: '500', textAlign: 'center' }}>
            {thanked ? 'Thank you!' : 'Enjoying your\nlistening journey?'}
          </AppText>
        </Animated.View>

        <StarRatingInput rating={rating} onChange={setRating} size={34} spacing={4} filledColor="#F48B3E" />

        <Animated.View key={thanked ? 'thanks-body' : 'ask-body'} entering={FadeIn.duration(250)}>
          <AppText variant="base" color={colors.fg(0.8)} style={{ textAlign: 'center' }}>
            {thanked
              ? 'Your feedback means a lot to us.'
              : "If you're having a good experience, would you mind rating us in the App Store? It only takes a few seconds and helps us a lot."}
          </AppText>
        </Animated.View>

        <View style={{ alignSelf: 'stretch', gap: Spacing.sm, opacity: thanked ? 0.4 : 1 }} pointerEvents={thanked ? 'none' : 'auto'}>
          <PillButton title="Rate Now" height={48} fillsWidth onPress={rateNow} />
          <PressableScale
            onPress={onClose}
            accessibilityRole="button"
            style={{ height: 48, borderRadius: 24, borderWidth: 1, borderColor: colors.border, alignItems: 'center', justifyContent: 'center' }}>
            <AppText variant="baseMedium" color={colors.fg(0.7)}>
              Maybe later
            </AppText>
          </PressableScale>
          <PressableScale onPress={onClose} accessibilityRole="button" style={{ height: 40, alignItems: 'center', justifyContent: 'center' }}>
            <AppText variant="baseMedium">No, Thanks</AppText>
          </PressableScale>
        </View>
      </View>
    </View>
  );
}
