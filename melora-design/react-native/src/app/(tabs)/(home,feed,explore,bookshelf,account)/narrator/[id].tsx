import { useLocalSearchParams } from 'expo-router';
import { NarratorProfileScreen } from '@/features/people/NarratorProfileScreen';

export default function Route() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  return <NarratorProfileScreen narratorId={id ?? ''} />;
}
