import { useLocalSearchParams } from 'expo-router';
import { nav } from '@/navigation/nav';
import { ChooseNarratorScreen } from '@/features/reviews/ChooseNarratorScreen';

export default function Route() {
  const { bookId } = useLocalSearchParams<{ bookId?: string }>();
  return <ChooseNarratorScreen bookId={bookId ?? ''} onClose={nav.back} />;
}
