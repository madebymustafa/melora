import { useLocalSearchParams } from 'expo-router';
import { MeetCharactersScreen } from '@/features/ai/MeetCharactersScreen';

export default function Route() {
  const { bookId } = useLocalSearchParams<{ bookId?: string }>();
  return <MeetCharactersScreen bookId={bookId ?? ''} />;
}
