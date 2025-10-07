import { useLocalSearchParams } from 'expo-router';
import { parseIds } from '@/navigation/nav';
import { BookListScreen } from '@/features/home/BookListScreen';

export default function Route() {
  const { title, ids } = useLocalSearchParams<{ title?: string; ids?: string }>();
  return <BookListScreen title={title ?? ''} bookIds={parseIds(ids)} />;
}
