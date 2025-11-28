import { useLocalSearchParams } from 'expo-router';
import { ChatScreen } from '@/features/social/ChatScreen';

export default function Route() {
  const { id } = useLocalSearchParams<{ id?: string }>();
  return <ChatScreen conversationId={id ?? ''} />;
}
