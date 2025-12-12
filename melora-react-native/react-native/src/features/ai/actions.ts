import { router, type Href } from 'expo-router';
import { Alert, Share } from 'react-native';

import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';

import type { AIPersona } from './models';

/** Opens the voice screen for a persona. `fromChat` lets its transcript button return to the chat. */
export function openTalk(bookId: string, personaId: string, fromChat = false) {
  const query = `characterId=${encodeURIComponent(personaId)}${fromChat ? '&from=chat' : ''}`;
  router.push(`/ai-talk/${bookId}?${query}` as Href);
}

/** Opens the text chat of a persona. */
export function openChat(bookId: string, persona: AIPersona) {
  if (persona.kind === 'author') nav.askAuthor(bookId);
  else nav.characterChat(bookId, persona.id);
}

/** Invites a friend to chat with a persona through the native share sheet. */
export function sharePersona(bookId: string, persona: AIPersona) {
  const title = repo.book(bookId)?.title ?? '';
  void Share.share({
    message: `I'm chatting with ${persona.name} from ${title}. Ask them anything: https://example.com/book/${bookId}/chat/${persona.id}`,
  });
}

/** "More" menu of the chat screens. */
export function showChatMenu(bookId: string, persona: AIPersona, onClear: () => void) {
  Alert.alert(persona.name, undefined, [
    { text: 'View Book', onPress: () => nav.bookDetail(bookId) },
    { text: 'Clear Conversation', style: 'destructive', onPress: onClear },
    { text: 'Cancel', style: 'cancel' },
  ]);
}

/** "More" menu of the voice screen. */
export function showTalkMenu(bookId: string, persona: AIPersona) {
  Alert.alert(persona.name, undefined, [
    { text: 'View Book', onPress: () => nav.bookDetail(bookId) },
    { text: 'Share', onPress: () => sharePersona(bookId, persona) },
    { text: 'Cancel', style: 'cancel' },
  ]);
}
