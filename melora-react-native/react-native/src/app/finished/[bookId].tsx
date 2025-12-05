import { useLocalSearchParams } from 'expo-router';
import { nav } from '@/navigation/nav';
import { FinishedListeningScreen } from '@/features/player/FinishedListeningScreen';

export default function Route() {
  const { bookId } = useLocalSearchParams<{ bookId?: string }>();
  return <FinishedListeningScreen bookId={bookId ?? ''} onClose={nav.back} />;
}
