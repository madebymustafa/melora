import { useLocalSearchParams } from 'expo-router';
import { AskAuthorScreen } from '@/features/ai/AskAuthorScreen';

export default function Route() {
  const { bookId } = useLocalSearchParams<{ bookId?: string }>();
  return <AskAuthorScreen bookId={bookId ?? ''} />;
}
