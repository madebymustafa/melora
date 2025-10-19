import { useHeaderHeight } from 'expo-router/react-navigation';
import { useEffect, useMemo, useState } from 'react';
import { Alert, KeyboardAvoidingView, Platform, ScrollView, View } from 'react-native';

import { player } from '@/core/player';
import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Appear, Motion, PressableScale, ScreenHeader } from '@/ui';
import { Spacing, useColors } from '@/theme';

import { openTalk } from './actions';
import { AIComposer, AIDetailItem, AIPersonaName, AIPortrait, AIStatTag } from './components';
import { charactersFor, type AIPersona } from './models';
import { MoreButton } from './PersonaChat';
import { sessionFor } from './session';

export type MeetCharactersScreenProps = { bookId: string };

function CharacterCard({ character, onPress }: { character: AIPersona; onPress: () => void }) {
  return (
    <PressableScale
      onPress={onPress}
      accessibilityRole="button"
      accessibilityLabel={`Chat with ${character.name}`}
      style={{ alignItems: 'center', gap: Spacing.xs, paddingHorizontal: Spacing.xs, paddingBottom: Spacing.lg }}>
      <AIPortrait persona={character} size={64} />
      <View style={{ alignItems: 'center', gap: Spacing.xxs, maxWidth: '100%' }}>
        <AIPersonaName name={character.name} shrink />
        <View style={{ alignItems: 'center', gap: Spacing.xs, maxWidth: '100%' }}>
          <AIDetailItem icon="icon-map-pin" text={character.location} />
          <AIDetailItem icon="icon-book-open" text={character.booksLabel} />
        </View>
        <View style={{ paddingTop: Spacing.xs }}>
          <AIStatTag value={character.fans} label="Fans" />
        </View>
      </View>
    </PressableScale>
  );
}

/** "Meet the Characters": a two-column directory of the book's characters with a message composer. */
export function MeetCharactersScreen({ bookId }: MeetCharactersScreenProps) {
  const colors = useColors();
  const headerHeight = useHeaderHeight();
  const book = repo.book(bookId);
  const characters = useMemo(() => (book ? charactersFor(book) : []), [book]);
  const [draft, setDraft] = useState('');

  useEffect(() => player.suppressMiniPlayer(), []);

  const first = characters[0];
  const rows: AIPersona[][] = [];
  for (let i = 0; i < characters.length; i += 2) rows.push(characters.slice(i, i + 2));

  const submit = () => {
    const text = draft.trim();
    if (!text || !first) return;
    sessionFor(first).send(text);
    setDraft('');
    nav.characterChat(bookId, first.id);
  };

  const showMenu = () =>
    Alert.alert('Meet the Characters', undefined, [
      { text: 'Ask the Author', onPress: () => nav.askAuthor(bookId) },
      { text: 'View Book', onPress: () => nav.bookDetail(bookId) },
      { text: 'Cancel', style: 'cancel' },
    ]);

  return (
    <KeyboardAvoidingView
      style={{ flex: 1, backgroundColor: colors.background }}
      behavior="padding"
      keyboardVerticalOffset={Platform.OS === 'ios' ? 0 : headerHeight}>
      <ScreenHeader title="Meet the Characters" right={<MoreButton onPress={showMenu} />} />
      <ScrollView
        style={{ flex: 1 }}
        contentInsetAdjustmentBehavior="automatic"
        keyboardDismissMode="interactive"
        keyboardShouldPersistTaps="handled"
        showsVerticalScrollIndicator={false}
        contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.xs, paddingBottom: Spacing.md, gap: Spacing.sm }}>
        {rows.map((row, r) => (
          <View key={row[0].id} style={{ flexDirection: 'row', alignItems: 'flex-start', gap: Spacing.md }}>
            {row.map((character, c) => (
              <Appear key={character.id} delay={Math.min(r * 2 + c, 5) * Motion.stagger} style={{ flex: 1 }}>
                <CharacterCard character={character} onPress={() => nav.characterChat(bookId, character.id)} />
              </Appear>
            ))}
            {row.length === 1 ? <View style={{ flex: 1 }} /> : null}
          </View>
        ))}
      </ScrollView>
      <AIComposer
        text={draft}
        onChangeText={setDraft}
        onSubmit={submit}
        onVoice={() => first && openTalk(bookId, first.id)}
        onPhoto={(image) => {
          if (!first) return;
          sessionFor(first).sendImage(image);
          nav.characterChat(bookId, first.id);
        }}
      />
    </KeyboardAvoidingView>
  );
}
