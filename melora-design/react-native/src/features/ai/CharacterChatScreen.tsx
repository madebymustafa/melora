import { View } from 'react-native';

import { ScreenHeader } from '@/ui';

import { findPersona } from './models';
import { PersonaChat } from './PersonaChat';

export type CharacterChatScreenProps = { bookId: string; characterId: string };

/** "Ask a Character": chat with one character from the book. */
export function CharacterChatScreen({ bookId, characterId }: CharacterChatScreenProps) {
  const persona = findPersona(bookId, characterId);
  if (!persona) {
    return (
      <View style={{ flex: 1 }}>
        <ScreenHeader title="" />
      </View>
    );
  }
  return <PersonaChat key={persona.id} bookId={bookId} persona={persona} />;
}
