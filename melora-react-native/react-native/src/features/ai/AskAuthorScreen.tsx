import { useMemo } from 'react';
import { View } from 'react-native';

import { repo } from '@/core/repository';
import { ScreenHeader } from '@/ui';

import { authorPersona } from './models';
import { PersonaChat } from './PersonaChat';

export type AskAuthorScreenProps = { bookId: string };

/** "Ask the Author": Q&A with the author persona, with suggested questions and streamed answers. */
export function AskAuthorScreen({ bookId }: AskAuthorScreenProps) {
  const persona = useMemo(() => {
    const book = repo.book(bookId);
    return book ? authorPersona(book) : undefined;
  }, [bookId]);
  if (!persona) {
    return (
      <View style={{ flex: 1 }}>
        <ScreenHeader title="" />
      </View>
    );
  }
  return <PersonaChat key={persona.id} bookId={bookId} persona={persona} />;
}
