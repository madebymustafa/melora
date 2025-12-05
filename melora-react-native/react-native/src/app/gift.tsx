import { useLocalSearchParams } from 'expo-router';
import { nav } from '@/navigation/nav';
import { GiftScreen } from '@/features/account/GiftScreen';

export default function Route() {
  const { bookId } = useLocalSearchParams<{ bookId?: string }>();
  return <GiftScreen bookId={bookId} onClose={nav.back} />;
}
