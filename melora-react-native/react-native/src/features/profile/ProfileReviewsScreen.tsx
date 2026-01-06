import { View } from 'react-native';

import { Spacing } from '@/theme';
import { ScreenHeader, ScreenScroll } from '@/ui';

import { ProfileReviewsList } from './ProfileTabs';

export type ProfileReviewsScreenProps = Record<string, never>;

/** "My Reviews": the reviews the user has written, in their own scrolling page. */
export function ProfileReviewsScreen(_props: ProfileReviewsScreenProps) {
  return (
    <>
      <ScreenHeader title="My Reviews" />
      <ScreenScroll contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingBottom: 110 }}>
        <View>
          <ProfileReviewsList />
        </View>
      </ScreenScroll>
    </>
  );
}
