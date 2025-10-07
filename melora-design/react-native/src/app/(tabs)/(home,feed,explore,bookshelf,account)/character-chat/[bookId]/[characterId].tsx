import { useLocalSearchParams } from 'expo-router';
import { CharacterChatScreen } from '@/features/ai/CharacterChatScreen';

export default function Route() {
  const { bookId, characterId } = useLocalSearchParams<{ bookId?: string; characterId?: string }>();
  return <CharacterChatScreen bookId={bookId ?? ''} characterId={characterId ?? ''} />;
}
