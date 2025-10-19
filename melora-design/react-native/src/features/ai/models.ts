import type { Book } from '@/core/models';
import { repo } from '@/core/repository';

/** Who wrote a chat message. */
export type AIChatRole = 'user' | 'assistant';

/** A photo the reader attached to a message. */
export type AIChatImage = { uri: string; width: number; height: number };

/** A single chat bubble. */
export type AIChatMessage = {
  id: string;
  role: AIChatRole;
  text: string;
  image?: AIChatImage;
  isStreaming?: boolean;
  /** When set, a day separator ("Yesterday", "Today") is drawn above the bubble. */
  dayLabel?: string;
};

/** A pre-written message used to seed a conversation. */
export type AISeed = { role: AIChatRole; text: string; dayLabel?: string };

/** A canned answer, matched by keyword (mock only). */
export type AIReply = { keywords: string[]; text: string };

/** A character or author the reader can talk to. */
export type AIPersona = {
  id: string;
  kind: 'character' | 'author';
  name: string;
  tagline: string;
  location: string;
  avatarSymbol: string;
  /** Kit image; falls back to `avatarSymbol`. */
  avatarImage?: string;
  fans: number;
  questions: number;
  /** Secondary detail shown next to the location ("Appears in 2 books"). */
  booksLabel: string;
  /** Fan count shown in the chat header, when it differs from the directory count. */
  headerFans?: number;
  /** Conversation shown when the chat opens; falls back to the greeting. */
  history: AISeed[];
  /** Longer spoken passage shown by the voice screen before any new reply. */
  spokenSample?: string;
  suggestions: string[];
  replies: AIReply[];
  fallbacks: string[];
};

type PersonaInput = Omit<AIPersona, 'booksLabel' | 'history'> & Partial<Pick<AIPersona, 'booksLabel' | 'history'>>;

const persona = (p: PersonaInput): AIPersona => ({ booksLabel: 'Appears in 1 book', history: [], ...p });

/**
 * Stable portrait from the people avatars for personas without a dedicated image.
 * The same book and index always return the same photo (-12 is skipped).
 */
export function portraitFor(bookId: string, index: number): string {
  const pool = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16, 17, 18];
  let seed = 0;
  for (const ch of bookId) seed = (seed * 31 + (ch.codePointAt(0) ?? 0)) % 2147483648;
  return `avatar-person-${String(pool[(seed + index * 5) % pool.length]).padStart(2, '0')}`;
}

/** First message of a conversation without history. */
export function greeting(p: AIPersona): string {
  return p.kind === 'character'
    ? 'Welcome, traveler. Ask me anything about my story.'
    : 'Hello! Ask me anything about the book and how it came to be.';
}

// MARK: - Mock responder

/** Picks an in-character answer by keyword (mock). Replace with a real LLM client. */
export function mockAnswer(prompt: string, p: AIPersona, turn: number): string {
  if (prompt === 'photo') {
    return 'What a picture. It reminds me of my own story more than you might think. Tell me why you chose it.';
  }
  const lowered = prompt.toLowerCase();
  const match = p.replies.find((r) => r.keywords.some((k) => lowered.includes(k)));
  if (match) return match.text;
  return p.fallbacks[turn % p.fallbacks.length];
}

// MARK: - Mock personas

const authorImages: Record<string, string> = {
  'Frank Herbert': 'avatar-author-herbert',
  'Yuval Noah Harari': 'avatar-author-harari',
};

/** The author persona for a book. */
export function authorPersona(book: Book): AIPersona {
  const name = repo.author(book.authorId)?.name ?? 'The Author';
  return persona({
    id: `author-${book.id}`,
    kind: 'author',
    name,
    tagline: 'Exploring big ideas through storytelling.',
    location: 'United States',
    avatarSymbol: 'person.crop.circle.fill',
    avatarImage: authorImages[name] ?? portraitFor(book.id, 7),
    fans: 21_200,
    questions: 2_900,
    booksLabel: '6 Books Published',
    history: [
      { role: 'user', text: 'Why did you choose to make Arrakis such a harsh, desert world?', dayLabel: 'Yesterday' },
      { role: 'assistant', text: 'Hey Enzo!' },
      {
        role: 'assistant',
        text: 'I wanted Arrakis to be a testing ground — a place where survival demands discipline, awareness, and transformation. Harsh environments strip away comfort and reveal true human nature.',
      },
      { role: 'user', text: 'So the desert is almost like a character itself?' },
      {
        role: 'assistant',
        text: 'Exactly. The desert shapes every choice, belief, and struggle. It’s not just a backdrop, it drives the story forward.',
        dayLabel: 'Today',
      },
      { role: 'user', text: 'Did you intend the spice to reflect something in our own world?' },
      {
        role: 'assistant',
        text: 'Yes, spice is both resource and temptation. It mirrors how humans treat rare resources, with greed, reverence, and conflict.',
      },
    ],
    suggestions: [
      'What inspired this book?',
      'Which character is closest to you?',
      'How did you write the ending?',
      'Any advice for new writers?',
    ],
    replies: [
      {
        keywords: ['inspire', 'idea', 'why'],
        text: `${book.title} began as a single question I could not put down. I followed it for years, and the story grew around it until it felt inevitable.`,
      },
      {
        keywords: ['character', 'closest', 'you'],
        text: 'Every character carries a piece of me, but the quiet ones most of all. They notice things the loud ones miss, and that is where the truth hides.',
      },
      {
        keywords: ['ending', 'end', 'finish'],
        text: 'I knew the ending early, yet I rewrote it many times. An ending should feel surprising and unavoidable at once, and that balance takes patience.',
      },
      {
        keywords: ['advice', 'write', 'writer', 'tip'],
        text: 'Write daily, even when it is poor. Read widely. And trust your characters: when they refuse to do what you planned, they are usually right.',
      },
    ],
    fallbacks: [
      'That is a thoughtful question. The short answer is that the book asks it too, and I hope the story answers it better than I can.',
      `I wrote ${book.title} to explore exactly that. Every reader finds a slightly different answer, and I love hearing yours.`,
    ],
  });
}

const dune: AIPersona[] = [
  persona({
    id: 'dune-paul',
    kind: 'character',
    name: 'Paul Atreides',
    tagline: 'Born to rule, shaped by the desert.',
    location: 'Arrakis',
    avatarSymbol: 'person.fill',
    avatarImage: 'avatar-character-dune-paul',
    fans: 11_000,
    questions: 1_200,
    booksLabel: 'Appears in 2 books',
    headerFans: 149,
    history: [
      { role: 'user', text: 'Paul, were you scared when you first realized your destiny?', dayLabel: 'Yesterday' },
      { role: 'assistant', text: 'Hey Enzo!' },
      { role: 'assistant', text: 'Fear is always there. But I was taught that fear must be faced and transformed into focus.' },
      { role: 'user', text: 'Did you ever doubt you could become the Kwisatz Haderach?' },
      {
        role: 'assistant',
        text: 'Doubt was my shadow. But in the desert, doubt is burned away — only survival and choice remain.',
        dayLabel: 'Today',
      },
    ],
    spokenSample:
      'Doubt was my constant shadow. On Caladan, before the desert hardened me, I questioned every whisper of prophecy that people tried to weave around me. I was the son of a duke, a student of the Bene Gesserit disciplines, but no more than that. To believe otherwise felt like arrogance, or worse, a dangerous trap.',
    suggestions: ['Were you afraid of your destiny?', 'What did the desert teach you?', 'Do you trust the prophecy?'],
    replies: [
      {
        keywords: ['afraid', 'fear', 'scared'],
        text: 'Fear is always there. But I was taught that fear must be faced and transformed into focus. It is the mind-killer only if you let it rule you.',
      },
      {
        keywords: ['desert', 'arrakis', 'sand'],
        text: 'The desert strips away everything false. Water, patience, and respect for the land decide who lives. I learned to listen to it.',
      },
      {
        keywords: ['prophecy', 'destiny', 'kwisatz'],
        text: 'Doubt was my shadow. Others saw a messiah; I saw a boy trying to survive. Maybe both are true, and that is what frightens me.',
      },
    ],
    fallbacks: [
      'Ask me again in the dunes, where words carry less weight. But I will try to answer honestly.',
      'Every choice I made cost something. I would like to tell you which ones I would change.',
    ],
  }),
  persona({
    id: 'dune-chani',
    kind: 'character',
    name: 'Chani',
    tagline: 'Fremen fighter with a gentle heart.',
    location: 'Arrakis (Fremen)',
    avatarSymbol: 'person.crop.circle.fill',
    avatarImage: 'avatar-character-dune-chani',
    fans: 2_000,
    questions: 640,
    booksLabel: 'Appears in 2 books',
    suggestions: ['What is Fremen life like?', 'What do you see in Paul?', 'What is your hope for Arrakis?'],
    replies: [
      {
        keywords: ['fremen', 'life', 'sietch'],
        text: 'In the sietch, every drop of water is shared and every life matters. We survive together or not at all.',
      },
      {
        keywords: ['paul', 'love', 'see'],
        text: 'I see a man who listens. Others look at his name; I look at his eyes, and they ask for no worship.',
      },
      {
        keywords: ['hope', 'arrakis', 'future'],
        text: 'I hope for green rivers and still, quiet nights, without anyone paying for them in blood.',
      },
    ],
    fallbacks: [
      'The desert teaches us to say little and mean it. Ask, and I will answer plainly.',
      'My people say the sand remembers. I try to remember too.',
    ],
  }),
  persona({
    id: 'dune-duncan',
    kind: 'character',
    name: 'Duncan Idaho',
    tagline: 'Swordmaster of House Atreides.',
    location: 'Arrakis',
    avatarSymbol: 'person.fill',
    avatarImage: 'avatar-character-dune-duncan',
    fans: 5_200,
    questions: 610,
    booksLabel: 'Appears in 2 books',
    suggestions: ['Why did you stay loyal?', 'What is a swordmaster?', 'What did you see in Paul?'],
    replies: [
      {
        keywords: ['loyal', 'stay', 'why'],
        text: 'Loyalty is not a word to me, it is a habit of the heart. The Atreides gave me a place, and I gave them my blade.',
      },
      {
        keywords: ['sword', 'swordmaster', 'fight'],
        text: 'A swordmaster learns that the best fight is the one you end before it begins. The blade is a last argument.',
      },
      { keywords: ['paul', 'see'], text: 'A boy who listens more than he speaks. That is rarer than courage, and worth following.' },
    ],
    fallbacks: [
      'Ask plainly and I will answer the same. I have little use for ornament.',
      'Sit, friend. A soldier talks best with a cup in hand.',
    ],
  }),
  persona({
    id: 'dune-jessica',
    kind: 'character',
    name: 'Lady Jessica',
    tagline: 'Bene Gesserit mother and fierce protector.',
    location: 'Caladan',
    avatarSymbol: 'person.fill',
    avatarImage: 'avatar-character-dune-jessica',
    fans: 892,
    questions: 240,
    booksLabel: 'Appears in 2 books',
    suggestions: ['Why did you defy the Sisterhood?', 'What do you fear for Paul?', 'What is the Voice?'],
    replies: [
      {
        keywords: ['defy', 'sisterhood', 'why'],
        text: 'I was ordered to bear a daughter. I chose love over obedience, and I would choose it again.',
      },
      {
        keywords: ['fear', 'paul'],
        text: 'That he will become a symbol and forget he is a boy. Power is a heavy cloak for young shoulders.',
      },
      {
        keywords: ['voice'],
        text: 'A tone that bends the will of those who hear it. I use it sparingly, because it costs trust.',
      },
    ],
    fallbacks: [
      'Questions are the first discipline. Ask, and I will weigh my answer.',
      'Patience, child. Every truth has its season.',
    ],
  }),
  persona({
    id: 'dune-leto',
    kind: 'character',
    name: 'Duke Leto Atreides',
    tagline: 'Noble leader who rules with honor.',
    location: 'Arrakis',
    avatarSymbol: 'person.fill',
    avatarImage: 'avatar-character-dune-leto',
    fans: 3_200,
    questions: 380,
    booksLabel: 'Appears in 2 books',
    suggestions: ['Why accept Arrakis?', 'What makes a good duke?', 'What do you hope for your son?'],
    replies: [
      {
        keywords: ['arrakis', 'accept', 'why'],
        text: 'A duke does not refuse the Emperor’s gift, even when he suspects it is a trap. Honor is both my strength and my weakness.',
      },
      {
        keywords: ['duke', 'good', 'lead'],
        text: 'To be worthy of the loyalty of those who follow you. Command begins with how you treat the least of them.',
      },
      { keywords: ['son', 'hope', 'paul'], text: 'That he will be better than me, and wiser about when to bend.' },
    ],
    fallbacks: [
      'Speak freely. A leader who cannot hear hard questions should not lead.',
      'Honor asks much. Let me answer as best I can.',
    ],
  }),
  persona({
    id: 'dune-baron',
    kind: 'character',
    name: 'Baron Vladimir Harkonnen',
    tagline: 'Cruel schemer who thrives on power.',
    location: 'Giedi Prime',
    avatarSymbol: 'person.fill',
    avatarImage: 'avatar-character-dune-baron',
    fans: 1_900,
    questions: 270,
    booksLabel: 'Appears in multiple books',
    suggestions: ['Why do you hate the Atreides?', 'What do you want?', 'Do you feel guilt?'],
    replies: [
      {
        keywords: ['hate', 'atreides', 'why'],
        text: 'Hate is a clumsy word. I simply refuse to let a rival’s name be sung while mine is forgotten.',
      },
      {
        keywords: ['want', 'power'],
        text: 'Everything. Spice, houses, the sound of rivals begging. Appetite is a virtue when it is large enough.',
      },
      { keywords: ['guilt', 'feel', 'regret'], text: 'Guilt is a tax paid by the weak. I prefer to spend my time collecting.' },
    ],
    fallbacks: [
      'Ah, a curious little mind. Ask, and I may even answer honestly.',
      'Do come closer. I so enjoy conversation.',
    ],
  }),
];

const oblomov: AIPersona[] = [
  persona({
    id: 'oblomov-ilya',
    kind: 'character',
    name: 'Ilya Oblomov',
    tagline: 'A dreamer who never leaves the sofa.',
    location: 'Saint Petersburg',
    avatarSymbol: 'bed.double.fill',
    avatarImage: portraitFor('book-oblomov', 0),
    fans: 8_400,
    questions: 960,
    suggestions: ['Why do you stay in bed?', 'What are you dreaming about?', 'Do you regret anything?'],
    replies: [
      {
        keywords: ['bed', 'sofa', 'stay', 'why'],
        text: 'Why rush? The world outside is noisy and tiring. Here, everything is calm and my thoughts can wander freely.',
      },
      {
        keywords: ['dream', 'imagine'],
        text: 'I dream of a quiet estate, a warm hearth, and a life without hurry. Is that so much to ask?',
      },
      {
        keywords: ['regret', 'wish'],
        text: 'Sometimes, in the evening, I wonder what I might have become. Then I feel tired, and the thought passes.',
      },
    ],
    fallbacks: [
      'Forgive me if I answer slowly. I was thinking about getting up, and it took all morning.',
      'Come, sit. Surely it can wait until tomorrow.',
    ],
  }),
  persona({
    id: 'oblomov-stolz',
    kind: 'character',
    name: 'Andrei Stolz',
    tagline: 'Energetic friend who believes in action.',
    location: 'Saint Petersburg',
    avatarSymbol: 'figure.walk',
    avatarImage: portraitFor('book-oblomov', 1),
    fans: 3_100,
    questions: 410,
    suggestions: ['Why do you push Oblomov?', 'What is a good life?', 'Is idleness a sin?'],
    replies: [
      {
        keywords: ['push', 'friend', 'why'],
        text: 'Because I see what he could be. A friend who only comforts you is not helping you grow.',
      },
      {
        keywords: ['good life', 'life', 'happy'],
        text: 'A good life is work you believe in, people you love, and the courage to keep moving.',
      },
      {
        keywords: ['idle', 'sin', 'lazy'],
        text: 'Idleness is not a sin, but it is a habit, and habits build walls. Break one wall each day.',
      },
    ],
    fallbacks: [
      'Let us not waste a good question on a slow answer. Here is my view.',
      'Action clears the mind. Ask, and then let us do something about it.',
    ],
  }),
  persona({
    id: 'oblomov-olga',
    kind: 'character',
    name: 'Olga Ilyinskaya',
    tagline: 'Bright, determined, and full of hope.',
    location: 'Saint Petersburg',
    avatarSymbol: 'sparkles',
    avatarImage: portraitFor('book-oblomov', 2),
    fans: 4_700,
    questions: 520,
    suggestions: ['What did you hope for Oblomov?', 'What is love to you?', 'Why did you step away?'],
    replies: [
      {
        keywords: ['hope', 'oblomov'],
        text: 'I hoped he would wake up to his own life. Hope is generous, but it cannot walk for someone else.',
      },
      {
        keywords: ['love'],
        text: 'Love should lift both people higher. When it only asks one to carry the other, it stops being love.',
      },
      {
        keywords: ['step', 'leave', 'away', 'why'],
        text: 'I chose a future I could build. It hurt, yet staying in a dream would have hurt us both more.',
      },
    ],
    fallbacks: [
      'Ask openly and I will answer in kind. I have little patience for half-truths.',
      'Every question deserves a brave answer. Here is mine.',
    ],
  }),
];

function generic(book: Book): AIPersona[] {
  const items: [string, string, string, string][] = [
    ['protagonist', 'The Protagonist', 'Carries the story on their shoulders.', 'person.fill'],
    ['mentor', 'The Mentor', 'Wise guide with a few secrets.', 'graduationcap.fill'],
    ['rival', 'The Rival', 'Sharp, driven, and hard to read.', 'theatermasks.fill'],
  ];
  return items.map(([slug, name, tagline, symbol], index) =>
    persona({
      id: `${book.id}-${slug}`,
      kind: 'character',
      name,
      tagline,
      location: book.title,
      avatarSymbol: symbol,
      avatarImage: portraitFor(book.id, index),
      fans: [6_300, 2_400, 1_800][index],
      questions: [740, 300, 210][index],
      suggestions: ['What drives you?', 'What was the hardest moment?', 'What would you change?'],
      replies: [
        {
          keywords: ['drive', 'want', 'why'],
          text: `Something I could not name at first pulled me forward. By the end of ${book.title}, I understood it was hope.`,
        },
        {
          keywords: ['hard', 'moment', 'difficult'],
          text: 'The quiet moments were the hardest. Battles end quickly; doubt lingers.',
        },
        { keywords: ['change', 'different'], text: 'I would change very little. Even my mistakes taught me who I am.' },
      ],
      fallbacks: [
        'An interesting question. Let me answer as the story would want me to.',
        `Ask me anything about ${book.title}. I will tell you what I know.`,
      ],
    }),
  );
}

/** Characters the reader can chat with for a book. */
export function charactersFor(book: Book): AIPersona[] {
  switch (book.id) {
    case 'book-dune':
      return dune;
    case 'book-oblomov':
      return oblomov;
    default:
      return generic(book);
  }
}

/** Finds a character (or the author, for `author-<bookId>` ids) of a book. */
export function findPersona(bookId: string, personaId: string): AIPersona | undefined {
  const book = repo.book(bookId);
  if (!book) return undefined;
  if (personaId === `author-${book.id}`) return authorPersona(book);
  return charactersFor(book).find((c) => c.id === personaId);
}
