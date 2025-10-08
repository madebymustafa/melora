import { useLocalSearchParams } from 'expo-router';
import { FeedScreen } from '@/features/social/FeedScreen';

export default function Route() {
  const { empty } = useLocalSearchParams<{ empty?: string }>();
  return <FeedScreen startEmpty={empty === '1'} />;
}
