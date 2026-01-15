import { useRef, useState } from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import ReanimatedSwipeable, { type SwipeableMethods } from 'react-native-gesture-handler/ReanimatedSwipeable';
import Animated, { FadeOut, LinearTransition } from 'react-native-reanimated';

import { nav } from '@/navigation/nav';
import { Spacing, useColors } from '@/theme';
import { Appear, AppText, Avatar, HeaderIconButton, KitIcon, ScreenHeader, ScreenScroll, Sheet } from '@/ui';

import { ActionMenuHost, useShowMenu } from './ActionMenu';
import { FeedVerifiedBadge } from './FeedComponents';
import {
  directContacts,
  directShortAgo,
  messagePreview,
  messagesActions,
  useMessagesStore,
  type DirectContact,
  type DirectConversation,
} from './messagesModels';
import { SearchEmpty, SearchField } from './SocialShared';

export type MessagesScreenProps = Record<string, never>;

/** Conversation list with search and swipe actions. Tapping a row opens the chat. */
export function MessagesScreen(_props: MessagesScreenProps) {
  return (
    <ActionMenuHost>
      <MessagesContent />
    </ActionMenuHost>
  );
}

function MessagesContent() {
  const colors = useColors();
  const conversations = useMessagesStore((s) => s.conversations);
  const [query, setQuery] = useState('');
  const [picking, setPicking] = useState(false);

  const q = query.trim().toLowerCase();
  const filtered = q
    ? conversations.filter(
        (c) =>
          c.contact.name.toLowerCase().includes(q) ||
          (c.messages.length > 0 && messagePreview(c.messages[c.messages.length - 1]).toLowerCase().includes(q)),
      )
    : conversations;

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <ScreenHeader
        title="Messages"
        right={<HeaderIconButton icon="icon-square-pen" accessibilityLabel="New message" onPress={() => setPicking(true)} />}
      />
      <ScreenScroll keyboardShouldPersistTaps="handled" contentContainerStyle={{ paddingTop: Spacing.xs, flexGrow: 1 }}>
        <View style={{ flexDirection: 'row', paddingHorizontal: Spacing.md, paddingBottom: Spacing.sm }}>
          <SearchField value={query} onChangeText={setQuery} />
        </View>
        {filtered.length === 0 ? (
          q ? (
            <SearchEmpty query={query} />
          ) : (
            <View style={{ alignItems: 'center', gap: Spacing.xs, paddingHorizontal: Spacing.lg, paddingVertical: 120 }}>
              <KitIcon name="bubble.left.and.bubble.right" size={40} color={colors.foregroundMuted} />
              <AppText variant="xlSemibold">No messages</AppText>
              <AppText variant="base" color={colors.foregroundMuted} style={{ textAlign: 'center' }}>
                Start a chat with a friend.
              </AppText>
            </View>
          )
        ) : (
          filtered.map((conversation, index) => (
            <Animated.View key={conversation.id} layout={LinearTransition.duration(250)} exiting={FadeOut.duration(200)}>
              <Appear delay={Math.min(index, 8) * 80} scale={0.97} offset={10}>
                <ConversationItem conversation={conversation} />
                {index < filtered.length - 1 ? (
                  <View style={{ height: StyleSheet.hairlineWidth, marginLeft: Spacing.md + 44 + Spacing.md, backgroundColor: colors.border }} />
                ) : null}
              </Appear>
            </Animated.View>
          ))
        )}
      </ScreenScroll>

      <Sheet visible={picking} onClose={() => setPicking(false)}>
        <NewMessagePicker
          onPick={(contact) => {
            setPicking(false);
            messagesActions.open(contact);
            nav.chat(contact.id);
          }}
        />
      </Sheet>
    </View>
  );
}

function SwipeAction({ color, icon, label, onPress }: { color: string; icon: string; label: string; onPress: () => void }) {
  return (
    <Pressable
      onPress={onPress}
      accessibilityRole="button"
      accessibilityLabel={label}
      style={{ width: 80, alignItems: 'center', justifyContent: 'center', gap: 2, backgroundColor: color }}>
      <KitIcon name={icon} size={20} color="#FFFFFF" />
      <AppText variant="xsMedium" color="#FFFFFF">
        {label}
      </AppText>
    </Pressable>
  );
}

function ConversationItem({ conversation }: { conversation: DirectConversation }) {
  const colors = useColors();
  const showMenu = useShowMenu();
  const swipe = useRef<SwipeableMethods>(null);
  const { id, contact, isUnread, isMuted } = conversation;
  const last = conversation.messages[conversation.messages.length - 1];

  const close = (fn: () => void) => () => {
    swipe.current?.close();
    fn();
  };

  return (
    <ReanimatedSwipeable
      ref={swipe}
      overshootLeft={false}
      overshootRight={false}
      friction={1.6}
      renderRightActions={() => (
        <View style={{ flexDirection: 'row' }}>
          <SwipeAction
            color={colors.warning}
            icon={isMuted ? 'bell' : 'bell.slash'}
            label={isMuted ? 'Unmute' : 'Mute'}
            onPress={close(() => messagesActions.toggleMute(id))}
          />
          <SwipeAction color={colors.destructive} icon="trash" label="Delete" onPress={close(() => messagesActions.remove(id))} />
        </View>
      )}
      renderLeftActions={() => (
        <SwipeAction
          color={colors.info}
          icon={isUnread ? 'envelope.open' : 'envelope.badge'}
          label={isUnread ? 'Read' : 'Unread'}
          onPress={close(() => messagesActions.toggleUnread(id))}
        />
      )}>
      <Pressable
        onPress={() => nav.chat(id)}
        onLongPress={() =>
          showMenu(
            [
              { label: isUnread ? 'Mark as read' : 'Mark as unread', icon: isUnread ? 'envelope.open' : 'envelope.badge', onPress: () => messagesActions.toggleUnread(id) },
              { label: isMuted ? 'Unmute' : 'Mute', icon: isMuted ? 'bell' : 'bell.slash', onPress: () => messagesActions.toggleMute(id) },
              { label: 'Delete', icon: 'trash', destructive: true, onPress: () => messagesActions.remove(id) },
            ],
            contact.name,
          )
        }
        delayLongPress={350}
        accessibilityRole="button"
        style={({ pressed }) => ({
          flexDirection: 'row',
          alignItems: 'center',
          gap: Spacing.md,
          paddingHorizontal: Spacing.md,
          paddingVertical: Spacing.sm,
          backgroundColor: pressed ? colors.fg(0.05) : colors.background,
        })}>
        <DirectAvatar contact={contact} size={44} />
        <View style={{ flex: 1, gap: Spacing.xs }}>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
            <AppText variant="smMedium" color={colors.fg(0.9)} numberOfLines={1} style={{ flexShrink: 1 }}>
              {contact.name}
            </AppText>
            {contact.isVerified ? <FeedVerifiedBadge /> : null}
            {isMuted ? <KitIcon name="bell" size={12} color={colors.foregroundMuted} /> : null}
            <View style={{ flex: 1 }} />
            <KitIcon name="chevron.right" size={14} color={colors.fg(0.7)} />
          </View>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
            <AppText
              variant="xs"
              numberOfLines={1}
              color={colors.fg(isUnread ? 0.9 : 0.6)}
              style={{ flexShrink: 1, fontWeight: isUnread ? '500' : '400' }}>
              {last ? messagePreview(last) : ''}
            </AppText>
            {last ? (
              <>
                <AppText variant="xs" color={colors.fg(0.5)}>
                  {'•'}
                </AppText>
                <AppText variant="xs" color={colors.fg(0.5)}>
                  {directShortAgo(last.date)}
                </AppText>
              </>
            ) : null}
          </View>
        </View>
      </Pressable>
    </ReanimatedSwipeable>
  );
}

/** Circular avatar with an optional online dot. */
export function DirectAvatar({ contact, size = 56 }: { contact: DirectContact; size?: number }) {
  const colors = useColors();
  return (
    <View style={{ width: size, height: size }}>
      <Avatar image={contact.image} symbol={contact.symbol} size={size} />
      {contact.isOnline ? (
        <View
          style={{
            position: 'absolute',
            right: 0,
            bottom: 0,
            width: size * 0.24,
            height: size * 0.24,
            borderRadius: size * 0.12,
            backgroundColor: colors.success,
            borderWidth: 2,
            borderColor: colors.background,
          }}
        />
      ) : null}
    </View>
  );
}

function NewMessagePicker({ onPick }: { onPick: (contact: DirectContact) => void }) {
  const colors = useColors();
  return (
    <View style={{ paddingBottom: Spacing.lg }}>
      <AppText variant="lgMedium" style={{ paddingHorizontal: Spacing.md, paddingVertical: Spacing.sm }}>
        New message
      </AppText>
      {directContacts.map((contact) => (
        <Pressable
          key={contact.id}
          onPress={() => onPick(contact)}
          accessibilityRole="button"
          style={({ pressed }) => ({
            flexDirection: 'row',
            alignItems: 'center',
            gap: Spacing.md,
            paddingHorizontal: Spacing.md,
            paddingVertical: Spacing.sm,
            backgroundColor: pressed ? colors.fg(0.05) : 'transparent',
          })}>
          <DirectAvatar contact={contact} size={44} />
          <AppText variant="baseMedium">{contact.name}</AppText>
          {contact.isVerified ? <FeedVerifiedBadge /> : null}
        </Pressable>
      ))}
    </View>
  );
}
