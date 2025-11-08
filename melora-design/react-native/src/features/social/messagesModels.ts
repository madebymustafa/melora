import { create } from 'zustand';

/** A mock person you can chat with. */
export type DirectContact = {
  id: string;
  name: string;
  symbol: string;
  image?: string;
  isVerified?: boolean;
  isOnline?: boolean;
  /** Canned replies used by the mock auto-responder. */
  replies: string[];
};

export type DirectMessageKind =
  | { type: 'text'; text: string }
  | { type: 'book'; coverImage: string }
  | { type: 'photo'; uri: string };

export type DirectMessage = {
  id: string;
  kind: DirectMessageKind;
  isMine: boolean;
  /** Epoch milliseconds. */
  date: number;
};

export type DirectConversation = {
  id: string;
  contact: DirectContact;
  messages: DirectMessage[];
  isUnread: boolean;
  isMuted: boolean;
};

let counter = 0;
/** Creates a message with a unique id. */
export function makeMessage(kind: DirectMessageKind, isMine: boolean, date = Date.now()): DirectMessage {
  counter += 1;
  return { id: `message-${date}-${counter}`, kind, isMine, date };
}

/** One-line description of a message for the conversation list. */
export function messagePreview(message: DirectMessage): string {
  switch (message.kind.type) {
    case 'text':
      return message.kind.text;
    case 'book':
      return 'Shared a book';
    case 'photo':
      return 'Sent a photo';
  }
}

/** Compact relative time: "now", "2m", "8h", "3d". */
export function directShortAgo(date: number): string {
  const seconds = Math.max(0, (Date.now() - date) / 1000);
  if (seconds < 60) return 'now';
  if (seconds < 3600) return `${Math.floor(seconds / 60)}m`;
  if (seconds < 86_400) return `${Math.floor(seconds / 3600)}h`;
  return `${Math.floor(seconds / 86_400)}d`;
}

const emily: DirectContact = {
  id: 'emily',
  name: 'Emily Carter',
  symbol: 'person.crop.circle.fill',
  image: 'avatar-person-10',
  isVerified: true,
  isOnline: true,
  replies: ["Ha, I knew you'd say that!", 'Send me your next pick.', "Let's listen together tonight.", 'That chapter was wild.'],
};
const sophia: DirectContact = {
  id: 'sophia',
  name: 'Sophia Bennett',
  symbol: 'leaf.fill',
  image: 'avatar-person-12',
  replies: ['Try a short story collection.', "I'll dig up a few titles."],
};
const olivia: DirectContact = {
  id: 'olivia',
  name: 'Olivia Turner',
  symbol: 'headphones',
  image: 'avatar-olivia',
  replies: ['Chapter nine is the best so far.', "Join me, I'm halfway through."],
};
const hannah: DirectContact = {
  id: 'hannah',
  name: 'Hannah Collins',
  symbol: 'sun.max.fill',
  image: 'avatar-person-11',
  isVerified: true,
  replies: ['Morning!', 'Coffee and an audiobook, perfect.'],
};

export const directContacts = [emily, sophia, olivia, hannah];

const MINUTE = 60_000;
const DAY = 86_400_000;

/** Mock conversations, dated relative to now. */
function samples(): DirectConversation[] {
  const now = Date.now();
  const yesterday = now - DAY;
  const text = (value: string, mine: boolean, date: number) => makeMessage({ type: 'text', text: value }, mine, date);
  const base = { isUnread: false, isMuted: false };
  return [
    {
      id: 'emily',
      contact: emily,
      isUnread: true,
      isMuted: false,
      messages: [
        text('Hey!', false, yesterday),
        text('👋', false, yesterday),
        text('What are you listening to these days?', false, yesterday),
        text('Hey!', true, yesterday),
        text('Sapiens right now, super intense.', true, yesterday),
        makeMessage({ type: 'book', coverImage: 'cover-sapiens' }, true, yesterday),
        text('Haha perfect match for your vibe 😄', false, now - 10 * MINUTE),
        text("Finished Dune, world-building's insane!", false, now - 2 * MINUTE),
      ],
    },
    { id: 'sophia', contact: sophia, ...base, messages: [text('Any recommendations for short audiobooks?', false, yesterday)] },
    { id: 'olivia', contact: olivia, ...base, messages: [text('Listening to Oblomov right now, and you?', false, now - 480 * MINUTE)] },
    { id: 'hannah', contact: hannah, ...base, messages: [text('Good morning 🥰', false, now - 3 * DAY)] },
  ];
}

type MessagesState = { conversations: DirectConversation[] };

/** Session state for the conversation list and chats, so both stay in sync. */
export const useMessagesStore = create<MessagesState>(() => ({ conversations: samples() }));

const patch = (id: string, change: (c: DirectConversation) => DirectConversation) =>
  useMessagesStore.setState((s) => ({ conversations: s.conversations.map((c) => (c.id === id ? change(c) : c)) }));

export const messagesActions = {
  remove: (id: string) => useMessagesStore.setState((s) => ({ conversations: s.conversations.filter((c) => c.id !== id) })),
  toggleMute: (id: string) => patch(id, (c) => ({ ...c, isMuted: !c.isMuted })),
  toggleUnread: (id: string) => patch(id, (c) => ({ ...c, isUnread: !c.isUnread })),
  append: (id: string, message: DirectMessage) => patch(id, (c) => ({ ...c, messages: [...c.messages, message] })),
  clear: (id: string) => patch(id, (c) => ({ ...c, messages: [] })),
  /** Returns the conversation with a contact, starting an empty one when needed. */
  open(contact: DirectContact): DirectConversation {
    const existing = useMessagesStore.getState().conversations.find((c) => c.id === contact.id);
    if (existing) return existing;
    const created: DirectConversation = { id: contact.id, contact, messages: [], isUnread: false, isMuted: false };
    useMessagesStore.setState((s) => ({ conversations: [created, ...s.conversations] }));
    return created;
  },
};
