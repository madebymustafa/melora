import { useLocalSearchParams } from 'expo-router';
import { AITalkScreen } from '@/features/ai/AITalkScreen';

export default function Route() {
  const { bookId, characterId, from } = useLocalSearchParams<{ bookId?: string; characterId?: string; from?: string }>();
  return <AITalkScreen bookId={bookId ?? ''} characterId={characterId ?? ''} fromChat={from === 'chat'} />;
}
