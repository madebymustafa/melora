import { router, type Href } from 'expo-router';
import { useState } from 'react';
import { View } from 'react-native';
import Animated, { FadeIn, FadeOut, SlideInRight } from 'react-native-reanimated';

import { getFlag, setFlag } from '@/core/settings';
import { AuthFlow } from '@/features/onboarding/AuthFlow';
import { PersonalizationFlow } from '@/features/onboarding/PersonalizationFlow';
import { SplashScreen } from '@/features/onboarding/SplashScreen';
import { WalkthroughScreen } from '@/features/onboarding/WalkthroughScreen';
import { useColors } from '@/theme';

type Stage = 'splash' | 'walkthrough' | 'auth' | 'personalization';

/**
 * Top-level flow: splash → walkthrough → sign in → personalization → main tabs.
 *
 * Walkthrough, sign-in and personalization are shown until completed once
 * (stored on the device). Reset them by deleting the app or clearing its storage.
 */
export default function AppFlow() {
  const colors = useColors();
  const [stage, setStage] = useState<Stage>('splash');

  const next = (after: Stage) => {
    const order: Stage[] = ['splash', 'walkthrough', 'auth', 'personalization'];
    for (const candidate of order.slice(order.indexOf(after) + 1)) {
      if (candidate === 'walkthrough' && !getFlag('hasSeenWalkthrough')) return setStage(candidate);
      if (candidate === 'auth' && !getFlag('isSignedIn')) return setStage(candidate);
      if (candidate === 'personalization' && !getFlag('hasPersonalized')) return setStage(candidate);
    }
    router.replace('/(tabs)/(home)/home' as Href);
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      {stage === 'splash' && (
        <Animated.View key="splash" style={{ flex: 1 }} exiting={FadeOut.duration(500)}>
          <SplashScreen onFinish={() => next('splash')} />
        </Animated.View>
      )}
      {stage === 'walkthrough' && (
        <Animated.View key="walkthrough" style={{ flex: 1 }} entering={FadeIn.duration(500)} exiting={FadeOut.duration(300)}>
          <WalkthroughScreen
            onFinish={() => {
              setFlag('hasSeenWalkthrough', true);
              next('walkthrough');
            }}
          />
        </Animated.View>
      )}
      {stage === 'auth' && (
        <Animated.View key="auth" style={{ flex: 1 }} entering={SlideInRight.duration(500)} exiting={FadeOut.duration(300)}>
          <AuthFlow
            onFinish={() => {
              setFlag('isSignedIn', true);
              next('auth');
            }}
          />
        </Animated.View>
      )}
      {stage === 'personalization' && (
        <Animated.View key="personalization" style={{ flex: 1 }} entering={SlideInRight.duration(500)} exiting={FadeOut.duration(300)}>
          <PersonalizationFlow
            onFinish={() => {
              setFlag('hasPersonalized', true);
              next('personalization');
            }}
          />
        </Animated.View>
      )}
    </View>
  );
}
