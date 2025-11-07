import { Image } from 'expo-image';
import * as Haptics from 'expo-haptics';
import * as ImagePicker from 'expo-image-picker';
import { Stack } from 'expo-router';
import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { Alert, Keyboard, KeyboardAvoidingView, Platform, ScrollView, TextInput, View } from 'react-native';
import Animated, {
  Easing,
  FadeIn,
  FadeInDown,
  useAnimatedStyle,
  useSharedValue,
  withDelay,
  withRepeat,
  withSequence,
  withTiming,
} from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { player, usePlayer } from '@/core/player';
import { fonts, p3Hex, Radius, Spacing, useColors } from '@/theme';
import { AppText, HeaderIconButton, KitIcon, KitImage, PressableScale, ScreenHeader } from '@/ui';

import { ActionMenuHost, useShowMenu } from './ActionMenu';
import { FeedVerifiedBadge } from './FeedComponents';
import { DirectAvatar } from './MessagesScreen';
import {
  directContacts,
  makeMessage,
  messagesActions,
  useMessagesStore,
  type DirectContact,
  type DirectMessage,
} from './messagesModels';

export type ChatScreenProps = { conversationId: string };

/** A single chat thread with a composer and a mocked auto-reply. */
export function ChatScreen({ conversationId }: ChatScreenProps) {
  useEffect(() => player.suppressMiniPlayer(), []);
  return (
    <ActionMenuHost>
      <ChatContent conversationId={conversationId} />
    </ActionMenuHost>
  );
}

type Item = { type: 'day'; id: string; label: string } | { type: 'message'; id: string; message: DirectMessage; tail: boolean };

function dayLabel(date: Date): string {
  const today = new Date();
  const yesterday = new Date();
  yesterday.setDate(today.getDate() - 1);
  if (date.toDateString() === today.toDateString()) return 'Today';
  if (date.toDateString() === yesterday.toDateString()) return 'Yesterday';
  return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
}

function buildItems(messages: DirectMessage[]): Item[] {
  const result: Item[] = [];
  let lastDay = '';
  messages.forEach((message, index) => {
    const day = new Date(message.date).toDateString();
    if (day !== lastDay) {
      result.push({ type: 'day', id: `day-${day}`, label: dayLabel(new Date(message.date)) });
      lastDay = day;
    }
    const next = messages[index + 1];
    const tail = !next || next.isMine !== message.isMine || new Date(next.date).toDateString() !== day;
    result.push({ type: 'message', id: message.id, message, tail });
  });
  return result;
}

function ChatContent({ conversationId }: ChatScreenProps) {
  const colors = useColors();
  const insets = useSafeAreaInsets();
  const showMenu = useShowMenu();
  const currentBook = usePlayer((s) => s.book);

  const stored = useMessagesStore((s) => s.conversations.find((c) => c.id === conversationId));
  const contact: DirectContact = stored?.contact ?? directContacts.find((c) => c.id === conversationId) ?? directContacts[0];
  const messages = stored?.messages;

  useEffect(() => {
    if (!stored) messagesActions.open(contact);
  }, [stored, contact]);

  const list = useMemo(() => messages ?? [], [messages]);
  const items = useMemo(() => buildItems(list), [list]);
  const [initialIds] = useState(() => new Set(list.map((m) => m.id)));

  const [draft, setDraft] = useState('');
  const [typing, setTyping] = useState(false);
  const [keyboardShown, setKeyboardShown] = useState(false);
  const scroll = useRef<{ scrollToEnd: (options?: { animated?: boolean }) => void } | null>(null);
  const replyCount = useRef(0);
  const timers = useRef<ReturnType<typeof setTimeout>[]>([]);

  useEffect(() => {
    const show = Keyboard.addListener(Platform.OS === 'ios' ? 'keyboardWillShow' : 'keyboardDidShow', () => {
      setKeyboardShown(true);
      setTimeout(() => scroll.current?.scrollToEnd({ animated: true }), 60);
    });
    const hide = Keyboard.addListener(Platform.OS === 'ios' ? 'keyboardWillHide' : 'keyboardDidHide', () => setKeyboardShown(false));
    const pending = timers.current;
    return () => {
      show.remove();
      hide.remove();
      pending.forEach(clearTimeout);
    };
  }, []);

  const scrollToEnd = useCallback(() => scroll.current?.scrollToEnd({ animated: true }), []);

  const append = (message: DirectMessage) => messagesActions.append(conversationId, message);

  /** Shows the typing indicator, then delivers a canned reply. */
  const scheduleReply = () => {
    timers.current.forEach(clearTimeout);
    timers.current = [];
    timers.current.push(
      setTimeout(() => {
        setTyping(true);
        timers.current.push(
          setTimeout(() => {
            const replies = contact.replies.length > 0 ? contact.replies : ['Sounds good!'];
            const text = replies[replyCount.current % replies.length];
            replyCount.current += 1;
            setTyping(false);
            append(makeMessage({ type: 'text', text }, false));
          }, 1800),
        );
      }, 700),
    );
  };

  const send = () => {
    const text = draft.trim();
    if (!text) return;
    setDraft('');
    append(makeMessage({ type: 'text', text }, true));
    scheduleReply();
  };

  const sendPhoto = (uri: string) => {
    append(makeMessage({ type: 'photo', uri }, true));
    scheduleReply();
  };

  const pickPhoto = async () => {
    const result = await ImagePicker.launchImageLibraryAsync({ mediaTypes: ['images'], quality: 0.9 });
    if (!result.canceled && result.assets[0]) sendPhoto(result.assets[0].uri);
  };

  const takePhoto = async () => {
    try {
      const permission = await ImagePicker.requestCameraPermissionsAsync();
      if (!permission.granted) {
        Alert.alert('Camera unavailable', 'Allow camera access in Settings to take photos.');
        return;
      }
      const result = await ImagePicker.launchCameraAsync({ mediaTypes: ['images'], quality: 0.9 });
      if (!result.canceled && result.assets[0]) sendPhoto(result.assets[0].uri);
    } catch {
      // No camera on this device (for example a simulator): choose from the library instead.
      await pickPhoto();
    }
  };

  const shareCurrentBook = () => {
    if (!currentBook) return;
    append(makeMessage({ type: 'book', coverImage: currentBook.coverImage }, true));
    scheduleReply();
  };

  const onAdd = () => {
    if (!currentBook) {
      void pickPhoto();
      return;
    }
    showMenu([
      { label: 'Photo library', icon: 'photo', onPress: () => void pickPhoto() },
      { label: 'Share current book', icon: 'book.closed', onPress: shareCurrentBook },
    ]);
  };

  return (
    <KeyboardAvoidingView behavior="padding" style={{ flex: 1, backgroundColor: colors.background }}>
      <ScreenHeader
        right={
          <HeaderIconButton
            icon="ellipsis"
            accessibilityLabel="More"
            onPress={() =>
              showMenu([{ label: 'Clear chat', icon: 'trash', destructive: true, onPress: () => messagesActions.clear(conversationId) }])
            }
          />
        }
      />
      <Stack.Screen
        options={{
          headerTitle: () => (
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
              <DirectAvatar contact={contact} size={28} />
              <AppText variant="lgMedium" numberOfLines={1}>
                {contact.name}
              </AppText>
              {contact.isVerified ? <FeedVerifiedBadge /> : null}
            </View>
          ),
        }}
      />
      <ScrollView
        ref={(node) => {
          scroll.current = node;
        }}
        contentInsetAdjustmentBehavior="automatic"
        keyboardDismissMode="interactive"
        keyboardShouldPersistTaps="handled"
        showsVerticalScrollIndicator={false}
        onContentSizeChange={scrollToEnd}
        contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.xs, paddingBottom: Spacing.xs, gap: 6, flexGrow: 1, justifyContent: 'flex-end' }}
        style={{ flex: 1 }}>
        {items.map((item) =>
          item.type === 'day' ? (
            <View key={item.id} style={{ alignSelf: 'center', marginVertical: Spacing.xs, paddingHorizontal: Spacing.xs, paddingVertical: 4, borderRadius: Radius.sm, backgroundColor: colors.elevated }}>
              <AppText variant="xs" color={colors.foregroundMuted}>
                {item.label}
              </AppText>
            </View>
          ) : (
            <Animated.View key={item.id} entering={initialIds.has(item.id) ? undefined : FadeInDown.duration(260).easing(Easing.out(Easing.cubic))}>
              <MessageRow message={item.message} contact={contact} tail={item.tail} />
            </Animated.View>
          ),
        )}
        {typing ? (
          <Animated.View entering={FadeIn.duration(200)}>
            <TypingIndicator contact={contact} />
          </Animated.View>
        ) : null}
      </ScrollView>

      <View
        style={{
          flexDirection: 'row',
          alignItems: 'center',
          gap: Spacing.xs,
          paddingHorizontal: Spacing.md,
          paddingTop: Spacing.xs,
          paddingBottom: Spacing.xs + (keyboardShown ? 0 : insets.bottom),
        }}>
        <RoundButton icon="icon-plus" label="Add" onPress={onAdd} />
        <View style={{ flex: 1, height: 48, borderRadius: 24, backgroundColor: colors.elevated, justifyContent: 'center', paddingHorizontal: Spacing.md + Spacing.xxs }}>
          <TextInput
            value={draft}
            onChangeText={setDraft}
            placeholder="Message..."
            placeholderTextColor={colors.foregroundMuted}
            selectionColor={colors.foreground}
            returnKeyType="send"
            submitBehavior="submit"
            onSubmitEditing={send}
            enablesReturnKeyAutomatically
            style={[fonts.base, { color: colors.foreground, paddingVertical: 0 }]}
          />
        </View>
        <RoundButton icon="icon-camera" label="Camera" onPress={() => void takePhoto()} />
      </View>
    </KeyboardAvoidingView>
  );
}

function RoundButton({ icon, label, onPress }: { icon: string; label: string; onPress: () => void }) {
  const colors = useColors();
  return (
    <PressableScale
      onPress={() => {
        void Haptics.selectionAsync();
        onPress();
      }}
      accessibilityRole="button"
      accessibilityLabel={label}
      style={{ width: 48, height: 48, borderRadius: 24, alignItems: 'center', justifyContent: 'center', backgroundColor: colors.elevated }}>
      <KitIcon name={icon} size={16} color={colors.fg(0.7)} />
    </PressableScale>
  );
}

// MARK: Message row

function MessageRow({ message, contact, tail }: { message: DirectMessage; contact: DirectContact; tail: boolean }) {
  const colors = useColors();
  const mine = message.isMine;
  const kind = message.kind;
  return (
    <View
      style={{
        flexDirection: 'row',
        alignItems: 'flex-end',
        gap: Spacing.xs,
        justifyContent: mine ? 'flex-end' : 'flex-start',
        paddingLeft: mine ? 56 : 0,
        paddingRight: mine ? 0 : 56,
      }}>
      {!mine ? tail ? <DirectAvatar contact={contact} size={28} /> : <View style={{ width: 28, height: 28 }} /> : null}
      {kind.type === 'text' ? (
        <View
          style={{
            flexShrink: 1,
            paddingHorizontal: Spacing.md,
            paddingVertical: Spacing.sm,
            backgroundColor: mine ? p3Hex('#F43F5E') : colors.elevated,
            ...bubbleRadii(mine, tail),
          }}>
          <AppText variant="base" color={mine ? '#FFFFFF' : colors.foreground}>
            {kind.text}
          </AppText>
        </View>
      ) : kind.type === 'book' ? (
        <View style={{ width: 96, height: 128, borderRadius: Radius.md, overflow: 'hidden' }}>
          <KitImage name={kind.coverImage} style={{ width: 96, height: 128 }} />
        </View>
      ) : (
        <Image source={{ uri: kind.uri }} contentFit="cover" style={{ width: 200, height: 240, borderRadius: Radius.md, overflow: 'hidden' }} />
      )}
    </View>
  );
}

/** Rounded bubble with a tighter corner on the tail side. */
function bubbleRadii(mine: boolean, tail: boolean) {
  const small = tail ? 6 : 20;
  return {
    borderTopLeftRadius: 20,
    borderTopRightRadius: 20,
    borderBottomLeftRadius: mine ? 20 : small,
    borderBottomRightRadius: mine ? small : 20,
    borderCurve: 'continuous' as const,
  };
}

// MARK: Typing indicator

function Dot({ index }: { index: number }) {
  const colors = useColors();
  const t = useSharedValue(0);
  useEffect(() => {
    t.value = withDelay(
      index * 160,
      withRepeat(withSequence(withTiming(1, { duration: 360 }), withTiming(0, { duration: 360 })), -1),
    );
  }, [index, t]);
  const style = useAnimatedStyle(() => ({ opacity: 0.5 + t.value * 0.5, transform: [{ translateY: -t.value * 4 }] }));
  return <Animated.View style={[{ width: 7, height: 7, borderRadius: 3.5, backgroundColor: colors.foregroundMuted }, style]} />;
}

function TypingIndicator({ contact }: { contact: DirectContact }) {
  const colors = useColors();
  return (
    <View accessibilityLabel={`${contact.name} is typing`} style={{ flexDirection: 'row', alignItems: 'flex-end', gap: Spacing.xs }}>
      <DirectAvatar contact={contact} size={28} />
      <View
        style={{
          flexDirection: 'row',
          alignItems: 'center',
          gap: 5,
          height: 40,
          paddingHorizontal: 14,
          backgroundColor: colors.elevated,
          ...bubbleRadii(false, true),
        }}>
        {[0, 1, 2].map((i) => (
          <Dot key={i} index={i} />
        ))}
      </View>
    </View>
  );
}
