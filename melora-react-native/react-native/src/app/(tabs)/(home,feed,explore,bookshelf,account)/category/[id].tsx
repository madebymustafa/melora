import { useLocalSearchParams } from 'expo-router';
import { CategoryDetailScreen } from '@/features/home/CategoryDetailScreen';

export default function Route() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  return <CategoryDetailScreen categoryId={id ?? ''} />;
}
