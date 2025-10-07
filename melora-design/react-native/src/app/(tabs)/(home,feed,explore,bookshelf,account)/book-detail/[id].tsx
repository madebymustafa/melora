import { useLocalSearchParams } from 'expo-router';
import { BookDetailScreen } from '@/features/book/BookDetailScreen';

export default function Route() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  return <BookDetailScreen bookId={id ?? ''} />;
}
