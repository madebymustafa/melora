import { useLocalSearchParams } from 'expo-router';
import { AuthorProfileScreen } from '@/features/people/AuthorProfileScreen';

export default function Route() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  return <AuthorProfileScreen authorId={id ?? ''} />;
}
