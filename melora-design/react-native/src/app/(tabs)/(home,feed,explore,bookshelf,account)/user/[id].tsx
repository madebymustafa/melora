import { useLocalSearchParams } from 'expo-router';
import { PublicProfileScreen } from '@/features/social/PublicProfileScreen';

export default function Route() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  return <PublicProfileScreen userId={id ?? ''} />;
}
