import { useLocalSearchParams } from 'expo-router';
import { PostDetailScreen } from '@/features/social/PostDetailScreen';

export default function Route() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  return <PostDetailScreen postId={id ?? ''} />;
}
