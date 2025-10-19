import * as Haptics from 'expo-haptics';
import { useHeaderHeight } from 'expo-router/react-navigation';
import { useEffect, useRef, useState, type ComponentRef } from 'react';
import { KeyboardAvoidingView, Platform, ScrollView, View } from 'react-native';
import Animated, { FadeIn, LayoutAnimationConfig } from 'react-native-reanimated';

import { player } from '@/core/player';
import { Appear, AppText, HeaderIconButton, ScreenHeader } from '@/ui';
import { Spacing, useColors } from '@/theme';

import { openTalk, showChatMenu } from './actions';
import { AIChatBubble, AIComposer, AIDaySeparator, AIDetailItem, AIPersonaName, AIPortrait, AIStatTag } from './components';
import type { AIChatMessage, AIPersona } from './models';
import { sessionFor, useChatSession } from './session';

/** Vertical "more" button for the navigation bar. */
export function MoreButton({ onPress }: { onPress: () => void }) {
  return (
    <View style={{ transform: [{ rotate: '90deg' }] }}>
      <HeaderIconButton icon="ellipsis" accessibilityLabel="More" onPress={onPress} />
    </View>
  );
}

/** An assistant bubble carries the portrait when it is the last of a run of assistant replies. */
function endsGroup(messages: AIChatMessage[], index: number): boolean {
  const message = messages[index];
  if (message.role !== 'assistant' || (message.text.startsWith('Hey ') && message.text.length < 20)) return false;
  return index + 1 >= messages.length || messages[index + 1].role !== 'assistant';
}

function ChatHeader({ persona }: { persona: AIPersona }) {
  const colors = useColors();
  return (
    <Appear style={{ alignItems: 'center', gap: Spacing.xs, paddingTop: Spacing.xs, paddingBottom: Spacing.sm }}>
      <AIPortrait persona={persona} size={64} />
      <View style={{ alignItems: 'center', gap: Spacing.xxs }}>
        <AIPersonaName name={persona.name} />
        <AppText variant="sm" color={colors.fg(0.8)} style={{ textAlign: 'center' }}>
          {persona.tagline}
        </AppText>
        <View style={{ flexDirection: 'row', gap: Spacing.sm }}>
          <AIDetailItem icon="icon-map-pin" text={persona.location} />
          <AIDetailItem icon="icon-book-open" text={persona.booksLabel} />
        </View>
      </View>
      <View style={{ flexDirection: 'row', gap: Spacing.xs, paddingTop: Spacing.xxs }}>
        <AIStatTag value={persona.headerFans ?? persona.fans} label={persona.kind === 'author' ? 'Followers' : 'Fans'} />
        <AIStatTag value={persona.questions} label="Questions" />
      </View>
    </Appear>
  );
}

/** Shared chat screen used for characters ("Ask a Character") and the author persona. */
export function PersonaChat({ bookId, persona }: { bookId: string; persona: AIPersona }) {
  const colors = useColors();
  const headerHeight = useHeaderHeight();
  const session = sessionFor(persona);
  const { messages } = useChatSession(session);
  const [draft, setDraft] = useState('');
  const scroll = useRef<ComponentRef<typeof ScrollView>>(null);
  const didLayout = useRef(false);
  const count = useRef(messages.length);

  useEffect(() => player.suppressMiniPlayer(), []);
  // Stop a reply that is still streaming when the chat closes.
  useEffect(() => () => session.cancel(), [session]);

  useEffect(() => {
    if (messages.length !== count.current) {
      count.current = messages.length;
      void Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
    }
  }, [messages.length]);

  const send = () => {
    if (session.isReplying || !draft.trim()) return;
    session.send(draft);
    setDraft('');
  };

  const scrollToEnd = () => {
    scroll.current?.scrollToEnd({ animated: didLayout.current });
    didLayout.current = true;
  };

  return (
    <KeyboardAvoidingView
      style={{ flex: 1, backgroundColor: colors.background }}
      behavior="padding"
      keyboardVerticalOffset={Platform.OS === 'ios' ? 0 : headerHeight}>
      <ScreenHeader title="" right={<MoreButton onPress={() => showChatMenu(bookId, persona, () => session.reset())} />} />
      <ScrollView
        ref={scroll}
        style={{ flex: 1 }}
        contentInsetAdjustmentBehavior="automatic"
        keyboardDismissMode="interactive"
        keyboardShouldPersistTaps="handled"
        showsVerticalScrollIndicator={false}
        onContentSizeChange={scrollToEnd}
        contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingBottom: Spacing.xs, gap: Spacing.xs }}>
        <ChatHeader persona={persona} />
        <LayoutAnimationConfig skipEntering>
          {messages.map((message, index) => (
            <Animated.View key={message.id} entering={FadeIn.duration(260)}>
              {message.dayLabel ? <AIDaySeparator text={message.dayLabel} /> : null}
              <AIChatBubble message={message} persona={persona} showsAvatar={endsGroup(messages, index)} />
            </Animated.View>
          ))}
        </LayoutAnimationConfig>
      </ScrollView>
      <AIComposer
        text={draft}
        onChangeText={setDraft}
        onSubmit={send}
        onVoice={() => openTalk(bookId, persona.id, true)}
        onPhoto={(image) => session.sendImage(image)}
        onFocus={() => setTimeout(() => scroll.current?.scrollToEnd({ animated: true }), 250)}
      />
    </KeyboardAvoidingView>
  );
}
