import 'dart:async';

import '../../core/models.dart';

// MARK: - Models

/// Who wrote a chat message.
enum AIChatRole { user, assistant }

/// A single chat bubble.
class AIChatMessage {
  AIChatMessage({
    required this.role,
    this.text = '',
    this.imagePath,
    this.imageAspect = 1,
    this.isStreaming = false,
    this.dayLabel,
  }) : id = _nextId++;

  static int _nextId = 0;

  final int id;
  final AIChatRole role;
  String text;

  /// Local file path of a photo the reader attached.
  final String? imagePath;

  /// Height / width of the attached photo.
  final double imageAspect;
  bool isStreaming;

  /// When set, a day separator ("Yesterday", "Today") is drawn above the bubble.
  final String? dayLabel;
}

/// Whether a persona is one of the book's characters or its author.
enum AIPersonaKind { character, author }

/// A pre-written message used to seed a conversation.
class AIPersonaSeed {
  const AIPersonaSeed(this.role, this.text, {this.dayLabel});
  final AIChatRole role;
  final String text;
  final String? dayLabel;
}

/// A canned answer, picked when the prompt contains one of [keywords].
class AIPersonaReply {
  const AIPersonaReply(this.keywords, this.text);
  final List<String> keywords;
  final String text;
}

/// A character or author the reader can talk to.
class AIPersona {
  const AIPersona({
    required this.id,
    required this.name,
    this.avatarImage,
    this.kind = AIPersonaKind.character,
    this.tagline = '',
    this.location = '',
    this.avatarSymbol = 'person.fill',
    this.fans = 0,
    this.questions = 0,
    this.booksLabel = 'Appears in 1 book',
    this.headerFans,
    this.history = const [],
    this.spokenSample,
    this.suggestions = const [],
    this.replies = const [],
    this.fallbacks = const [],
  });

  final String id;
  final AIPersonaKind kind;
  final String name;
  final String tagline;
  final String location;
  final String avatarSymbol;

  /// Optional photo from the kit images; falls back to [avatarSymbol].
  final String? avatarImage;
  final int fans;
  final int questions;

  /// Secondary detail shown next to the location ("Appears in 2 books").
  final String booksLabel;

  /// Fan count shown in the chat header, when it differs from the directory count.
  final int? headerFans;

  /// Conversation shown when the chat opens; falls back to the greeting.
  final List<AIPersonaSeed> history;

  /// Longer spoken passage shown by the voice screen before any new reply.
  final String? spokenSample;
  final List<String> suggestions;

  /// Canned answers, matched by keyword (mock only).
  final List<AIPersonaReply> replies;
  final List<String> fallbacks;

  /// Stable portrait from the people avatars for personas without a dedicated image.
  /// The same book and index always return the same photo (-12 is skipped).
  static String portrait(String bookId, int index) {
    const pool = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16, 17, 18];
    var seed = 0;
    for (final r in bookId.runes) {
      seed = (seed * 31 + r) & 0x7FFFFFFF;
    }
    final n = pool[(seed + index * 5) % pool.length];
    return 'avatar-person-${n.toString().padLeft(2, '0')}';
  }

  String get greeting => switch (kind) {
    AIPersonaKind.character => 'Welcome, traveler. Ask me anything about my story.',
    AIPersonaKind.author => 'Hello! Ask me anything about the book and how it came to be.',
  };

  @override
  bool operator ==(Object other) => other is AIPersona && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

// MARK: - Responder

/// Produces an AI reply as a stream of text chunks.
///
/// Implement this with a real LLM client to replace the mock. Each emitted
/// element is appended to the message being streamed.
abstract class AIChatResponding {
  Stream<String> reply(String prompt, AIPersona persona, List<AIChatMessage> history);
}

/// Offline responder: picks an in-character answer by keyword and streams it word by word.
class MockAIResponder implements AIChatResponding {
  const MockAIResponder({
    this.thinkingDelay = const Duration(milliseconds: 900),
    this.wordDelay = const Duration(milliseconds: 55),
  });

  final Duration thinkingDelay;
  final Duration wordDelay;

  @override
  Stream<String> reply(String prompt, AIPersona persona, List<AIChatMessage> history) async* {
    final words = _answer(prompt, persona, history.length).split(' ').where((w) => w.isNotEmpty).toList();
    await Future<void>.delayed(thinkingDelay);
    for (var i = 0; i < words.length; i++) {
      yield i == 0 ? words[i] : ' ${words[i]}';
      await Future<void>.delayed(wordDelay);
    }
  }

  String _answer(String prompt, AIPersona persona, int turn) {
    if (prompt == 'photo') {
      return 'What a picture. It reminds me of my own story more than you might think. Tell me why you chose it.';
    }
    final lowered = prompt.toLowerCase();
    for (final reply in persona.replies) {
      if (reply.keywords.any(lowered.contains)) return reply.text;
    }
    if (persona.fallbacks.isEmpty) return persona.greeting;
    return persona.fallbacks[turn % persona.fallbacks.length];
  }
}

// MARK: - Mock personas

/// Characters and authors available for each book (mock data).
class AIPersonaCatalog {
  /// Characters the reader can chat with for a book.
  static List<AIPersona> characters(Book book) => switch (book.id) {
    'book-dune' => _dune,
    'book-oblomov' => _oblomov,
    _ => _generic(book),
  };

  static const _authorImages = {'Frank Herbert': 'avatar-author-herbert', 'Yuval Noah Harari': 'avatar-author-harari'};

  /// The author persona for a book.
  static AIPersona author(String name, Book book) => AIPersona(
    id: 'author-${book.id}',
    kind: AIPersonaKind.author,
    name: name,
    tagline: 'Exploring big ideas through storytelling.',
    location: 'United States',
    avatarSymbol: 'person.crop.circle.fill',
    avatarImage: _authorImages[name] ?? AIPersona.portrait(book.id, 7),
    fans: 21200,
    questions: 2900,
    booksLabel: '6 Books Published',
    history: const [
      AIPersonaSeed(
        AIChatRole.user,
        'Why did you choose to make Arrakis such a harsh, desert world?',
        dayLabel: 'Yesterday',
      ),
      AIPersonaSeed(AIChatRole.assistant, 'Hey Enzo!'),
      AIPersonaSeed(
        AIChatRole.assistant,
        'I wanted Arrakis to be a testing ground — a place where survival demands discipline, awareness, and transformation. Harsh environments strip away comfort and reveal true human nature.',
      ),
      AIPersonaSeed(AIChatRole.user, 'So the desert is almost like a character itself?'),
      AIPersonaSeed(
        AIChatRole.assistant,
        'Exactly. The desert shapes every choice, belief, and struggle. It’s not just a backdrop, it drives the story forward.',
        dayLabel: 'Today',
      ),
      AIPersonaSeed(AIChatRole.user, 'Did you intend the spice to reflect something in our own world?'),
      AIPersonaSeed(
        AIChatRole.assistant,
        'Yes, spice is both resource and temptation. It mirrors how humans treat rare resources, with greed, reverence, and conflict.',
      ),
    ],
    suggestions: const [
      'What inspired this book?',
      'Which character is closest to you?',
      'How did you write the ending?',
      'Any advice for new writers?',
    ],
    replies: [
      AIPersonaReply(
        const ['inspire', 'idea', 'why'],
        '${book.title} began as a single question I could not put down. I followed it for years, and the story grew around it until it felt inevitable.',
      ),
      const AIPersonaReply(
        ['character', 'closest', 'you'],
        'Every character carries a piece of me, but the quiet ones most of all. They notice things the loud ones miss, and that is where the truth hides.',
      ),
      const AIPersonaReply(
        ['ending', 'end', 'finish'],
        'I knew the ending early, yet I rewrote it many times. An ending should feel surprising and unavoidable at once, and that balance takes patience.',
      ),
      const AIPersonaReply(
        ['advice', 'write', 'writer', 'tip'],
        'Write daily, even when it is poor. Read widely. And trust your characters: when they refuse to do what you planned, they are usually right.',
      ),
    ],
    fallbacks: [
      'That is a thoughtful question. The short answer is that the book asks it too, and I hope the story answers it better than I can.',
      'I wrote ${book.title} to explore exactly that. Every reader finds a slightly different answer, and I love hearing yours.',
    ],
  );

  static const _dune = [
    AIPersona(
      id: 'dune-paul',
      name: 'Paul Atreides',
      tagline: 'Born to rule, shaped by the desert.',
      location: 'Arrakis',
      avatarSymbol: 'person.fill',
      avatarImage: 'avatar-character-dune-paul',
      fans: 11000,
      questions: 1200,
      booksLabel: 'Appears in 2 books',
      headerFans: 149,
      history: [
        AIPersonaSeed(
          AIChatRole.user,
          'Paul, were you scared when you first realized your destiny?',
          dayLabel: 'Yesterday',
        ),
        AIPersonaSeed(AIChatRole.assistant, 'Hey Enzo!'),
        AIPersonaSeed(
          AIChatRole.assistant,
          'Fear is always there. But I was taught that fear must be faced and transformed into focus.',
        ),
        AIPersonaSeed(AIChatRole.user, 'Did you ever doubt you could become the Kwisatz Haderach?'),
        AIPersonaSeed(
          AIChatRole.assistant,
          'Doubt was my shadow. But in the desert, doubt is burned away — only survival and choice remain.',
          dayLabel: 'Today',
        ),
      ],
      spokenSample: 'Doubt was my constant shadow. On Caladan, before the desert hardened me, I questioned every whisper of prophecy that people tried to weave around me. I was the son of a duke, a student of the Bene Gesserit disciplines, but no more than that. To believe otherwise felt like arrogance, or worse, a dangerous trap.',
      suggestions: ['Were you afraid of your destiny?', 'What did the desert teach you?', 'Do you trust the prophecy?'],
      replies: [
        AIPersonaReply(
          ['afraid', 'fear', 'scared'],
          'Fear is always there. But I was taught that fear must be faced and transformed into focus. It is the mind-killer only if you let it rule you.',
        ),
        AIPersonaReply(
          ['desert', 'arrakis', 'sand'],
          'The desert strips away everything false. Water, patience, and respect for the land decide who lives. I learned to listen to it.',
        ),
        AIPersonaReply(
          ['prophecy', 'destiny', 'kwisatz'],
          'Doubt was my shadow. Others saw a messiah; I saw a boy trying to survive. Maybe both are true, and that is what frightens me.',
        ),
      ],
      fallbacks: [
        'Ask me again in the dunes, where words carry less weight. But I will try to answer honestly.',
        'Every choice I made cost something. I would like to tell you which ones I would change.',
      ],
    ),
    AIPersona(
      id: 'dune-chani',
      name: 'Chani',
      tagline: 'Fremen fighter with a gentle heart.',
      location: 'Arrakis (Fremen)',
      avatarSymbol: 'person.crop.circle.fill',
      avatarImage: 'avatar-character-dune-chani',
      fans: 2000,
      questions: 640,
      booksLabel: 'Appears in 2 books',
      suggestions: ['What is Fremen life like?', 'What do you see in Paul?', 'What is your hope for Arrakis?'],
      replies: [
        AIPersonaReply([
          'fremen',
          'life',
          'sietch',
        ], 'In the sietch, every drop of water is shared and every life matters. We survive together or not at all.'),
        AIPersonaReply([
          'paul',
          'love',
          'see',
        ], 'I see a man who listens. Others look at his name; I look at his eyes, and they ask for no worship.'),
        AIPersonaReply([
          'hope',
          'arrakis',
          'future',
        ], 'I hope for green rivers and still, quiet nights, without anyone paying for them in blood.'),
      ],
      fallbacks: [
        'The desert teaches us to say little and mean it. Ask, and I will answer plainly.',
        'My people say the sand remembers. I try to remember too.',
      ],
    ),
    AIPersona(
      id: 'dune-duncan',
      name: 'Duncan Idaho',
      tagline: 'Swordmaster of House Atreides.',
      location: 'Arrakis',
      avatarSymbol: 'person.fill',
      avatarImage: 'avatar-character-dune-duncan',
      fans: 5200,
      questions: 610,
      booksLabel: 'Appears in 2 books',
      suggestions: ['Why did you stay loyal?', 'What is a swordmaster?', 'What did you see in Paul?'],
      replies: [
        AIPersonaReply(
          ['loyal', 'stay', 'why'],
          'Loyalty is not a word to me, it is a habit of the heart. The Atreides gave me a place, and I gave them my blade.',
        ),
        AIPersonaReply(
          ['sword', 'swordmaster', 'fight'],
          'A swordmaster learns that the best fight is the one you end before it begins. The blade is a last argument.',
        ),
        AIPersonaReply([
          'paul',
          'see',
        ], 'A boy who listens more than he speaks. That is rarer than courage, and worth following.'),
      ],
      fallbacks: [
        'Ask plainly and I will answer the same. I have little use for ornament.',
        'Sit, friend. A soldier talks best with a cup in hand.',
      ],
    ),
    AIPersona(
      id: 'dune-jessica',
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
        AIPersonaReply([
          'defy',
          'sisterhood',
          'why',
        ], 'I was ordered to bear a daughter. I chose love over obedience, and I would choose it again.'),
        AIPersonaReply([
          'fear',
          'paul',
        ], 'That he will become a symbol and forget he is a boy. Power is a heavy cloak for young shoulders.'),
        AIPersonaReply([
          'voice',
        ], 'A tone that bends the will of those who hear it. I use it sparingly, because it costs trust.'),
      ],
      fallbacks: [
        'Questions are the first discipline. Ask, and I will weigh my answer.',
        'Patience, child. Every truth has its season.',
      ],
    ),
    AIPersona(
      id: 'dune-leto',
      name: 'Duke Leto Atreides',
      tagline: 'Noble leader who rules with honor.',
      location: 'Arrakis',
      avatarSymbol: 'person.fill',
      avatarImage: 'avatar-character-dune-leto',
      fans: 3200,
      questions: 380,
      booksLabel: 'Appears in 2 books',
      suggestions: ['Why accept Arrakis?', 'What makes a good duke?', 'What do you hope for your son?'],
      replies: [
        AIPersonaReply(
          ['arrakis', 'accept', 'why'],
          'A duke does not refuse the Emperor’s gift, even when he suspects it is a trap. Honor is both my strength and my weakness.',
        ),
        AIPersonaReply([
          'duke',
          'good',
          'lead',
        ], 'To be worthy of the loyalty of those who follow you. Command begins with how you treat the least of them.'),
        AIPersonaReply(['son', 'hope', 'paul'], 'That he will be better than me, and wiser about when to bend.'),
      ],
      fallbacks: [
        'Speak freely. A leader who cannot hear hard questions should not lead.',
        'Honor asks much. Let me answer as best I can.',
      ],
    ),
    AIPersona(
      id: 'dune-baron',
      name: 'Baron Vladimir Harkonnen',
      tagline: 'Cruel schemer who thrives on power.',
      location: 'Giedi Prime',
      avatarSymbol: 'person.fill',
      avatarImage: 'avatar-character-dune-baron',
      fans: 1900,
      questions: 270,
      booksLabel: 'Appears in multiple books',
      suggestions: ['Why do you hate the Atreides?', 'What do you want?', 'Do you feel guilt?'],
      replies: [
        AIPersonaReply([
          'hate',
          'atreides',
          'why',
        ], 'Hate is a clumsy word. I simply refuse to let a rival’s name be sung while mine is forgotten.'),
        AIPersonaReply([
          'want',
          'power',
        ], 'Everything. Spice, houses, the sound of rivals begging. Appetite is a virtue when it is large enough.'),
        AIPersonaReply([
          'guilt',
          'feel',
          'regret',
        ], 'Guilt is a tax paid by the weak. I prefer to spend my time collecting.'),
      ],
      fallbacks: [
        'Ah, a curious little mind. Ask, and I may even answer honestly.',
        'Do come closer. I so enjoy conversation.',
      ],
    ),
  ];

  static final _oblomov = [
    AIPersona(
      id: 'oblomov-ilya',
      name: 'Ilya Oblomov',
      tagline: 'A dreamer who never leaves the sofa.',
      location: 'Saint Petersburg',
      avatarSymbol: 'bed.double.fill',
      avatarImage: AIPersona.portrait('book-oblomov', 0),
      fans: 8400,
      questions: 960,
      suggestions: const ['Why do you stay in bed?', 'What are you dreaming about?', 'Do you regret anything?'],
      replies: const [
        AIPersonaReply(
          ['bed', 'sofa', 'stay', 'why'],
          'Why rush? The world outside is noisy and tiring. Here, everything is calm and my thoughts can wander freely.',
        ),
        AIPersonaReply([
          'dream',
          'imagine',
        ], 'I dream of a quiet estate, a warm hearth, and a life without hurry. Is that so much to ask?'),
        AIPersonaReply([
          'regret',
          'wish',
        ], 'Sometimes, in the evening, I wonder what I might have become. Then I feel tired, and the thought passes.'),
      ],
      fallbacks: const [
        'Forgive me if I answer slowly. I was thinking about getting up, and it took all morning.',
        'Come, sit. Surely it can wait until tomorrow.',
      ],
    ),
    AIPersona(
      id: 'oblomov-stolz',
      name: 'Andrei Stolz',
      tagline: 'Energetic friend who believes in action.',
      location: 'Saint Petersburg',
      avatarSymbol: 'figure.walk',
      avatarImage: AIPersona.portrait('book-oblomov', 1),
      fans: 3100,
      questions: 410,
      suggestions: const ['Why do you push Oblomov?', 'What is a good life?', 'Is idleness a sin?'],
      replies: const [
        AIPersonaReply([
          'push',
          'friend',
          'why',
        ], 'Because I see what he could be. A friend who only comforts you is not helping you grow.'),
        AIPersonaReply([
          'good life',
          'life',
          'happy',
        ], 'A good life is work you believe in, people you love, and the courage to keep moving.'),
        AIPersonaReply([
          'idle',
          'sin',
          'lazy',
        ], 'Idleness is not a sin, but it is a habit, and habits build walls. Break one wall each day.'),
      ],
      fallbacks: const [
        'Let us not waste a good question on a slow answer. Here is my view.',
        'Action clears the mind. Ask, and then let us do something about it.',
      ],
    ),
    AIPersona(
      id: 'oblomov-olga',
      name: 'Olga Ilyinskaya',
      tagline: 'Bright, determined, and full of hope.',
      location: 'Saint Petersburg',
      avatarSymbol: 'sparkles',
      avatarImage: AIPersona.portrait('book-oblomov', 2),
      fans: 4700,
      questions: 520,
      suggestions: const ['What did you hope for Oblomov?', 'What is love to you?', 'Why did you step away?'],
      replies: const [
        AIPersonaReply([
          'hope',
          'oblomov',
        ], 'I hoped he would wake up to his own life. Hope is generous, but it cannot walk for someone else.'),
        AIPersonaReply([
          'love',
        ], 'Love should lift both people higher. When it only asks one to carry the other, it stops being love.'),
        AIPersonaReply([
          'step',
          'leave',
          'away',
          'why',
        ], 'I chose a future I could build. It hurt, yet staying in a dream would have hurt us both more.'),
      ],
      fallbacks: const [
        'Ask openly and I will answer in kind. I have little patience for half-truths.',
        'Every question deserves a brave answer. Here is mine.',
      ],
    ),
  ];

  static List<AIPersona> _generic(Book book) {
    const items = [
      ('protagonist', 'The Protagonist', 'Carries the story on their shoulders.', 'person.fill'),
      ('mentor', 'The Mentor', 'Wise guide with a few secrets.', 'graduationcap.fill'),
      ('rival', 'The Rival', 'Sharp, driven, and hard to read.', 'theatermasks.fill'),
    ];
    const fans = [6300, 2400, 1800];
    const questions = [740, 300, 210];
    return [
      for (var index = 0; index < items.length; index++)
        AIPersona(
          id: '${book.id}-${items[index].$1}',
          name: items[index].$2,
          tagline: items[index].$3,
          location: book.title,
          avatarSymbol: items[index].$4,
          avatarImage: AIPersona.portrait(book.id, index),
          fans: fans[index],
          questions: questions[index],
          suggestions: const ['What drives you?', 'What was the hardest moment?', 'What would you change?'],
          replies: [
            AIPersonaReply(
              const ['drive', 'want', 'why'],
              'Something I could not name at first pulled me forward. By the end of ${book.title}, I understood it was hope.',
            ),
            const AIPersonaReply([
              'hard',
              'moment',
              'difficult',
            ], 'The quiet moments were the hardest. Battles end quickly; doubt lingers.'),
            const AIPersonaReply([
              'change',
              'different',
            ], 'I would change very little. Even my mistakes taught me who I am.'),
          ],
          fallbacks: [
            'An interesting question. Let me answer as the story would want me to.',
            'Ask me anything about ${book.title}. I will tell you what I know.',
          ],
        ),
    ];
  }
}
