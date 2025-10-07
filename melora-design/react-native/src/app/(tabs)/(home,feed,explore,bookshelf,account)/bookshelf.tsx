import { useLocalSearchParams } from 'expo-router';
import { BookshelfScreen } from '@/features/bookshelf/BookshelfScreen';

export default function Route() {
  const { empty } = useLocalSearchParams<{ empty?: string }>();
  return <BookshelfScreen forceEmpty={empty === '1'} />;
}
