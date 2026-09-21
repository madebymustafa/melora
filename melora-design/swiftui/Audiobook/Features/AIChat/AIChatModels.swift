import SwiftUI

// MARK: - Models

/// Who wrote a chat message.
enum AIChatRole: Hashable {
    case user, assistant
}

/// A single chat bubble.
struct AIChatMessage: Identifiable, Hashable {
    let id = UUID()
    let role: AIChatRole
    var text: String
    /// JPEG or PNG data for a photo the reader attached.
    var imageData: Data? = nil
    var isStreaming = false
    /// When set, a day separator ("Yesterday", "Today") is drawn above the bubble.
    var dayLabel: String? = nil
}

/// A character or author the reader can talk to.
struct AIPersona: Identifiable, Hashable {
    enum Kind { case character, author }

    let id: String
    let kind: Kind
    let name: String
    let tagline: String
    let location: String
    let avatarSymbol: String
    /// Optional photo from the asset catalog; falls back to `avatarSymbol`.
    var avatarImage: String? = nil
    let fans: Int
    let questions: Int
    /// Secondary detail shown next to the location ("Appears in 2 books").
    var booksLabel: String = "Appears in 1 book"
    /// Fan count shown in the chat header, when it differs from the directory count.
    var headerFans: Int? = nil
    /// Conversation shown when the chat opens; falls back to the greeting.
    var history: [Seed] = []
    /// Longer spoken passage shown by the voice screen before any new reply.
    var spokenSample: String? = nil
    let suggestions: [String]
    /// Canned answers, matched by keyword (mock only).
    let replies: [Reply]
    let fallbacks: [String]

    /// A pre-written message used to seed a conversation.
    struct Seed: Hashable {
        let role: AIChatRole
        let text: String
        var dayLabel: String? = nil
    }

    struct Reply: Hashable {
        let keywords: [String]
        let text: String
    }

    /// Stable portrait from `Avatars/People` for personas without a dedicated image.
    /// The same book and index always return the same photo (-12 is skipped).
    static func portrait(for bookId: String, index: Int) -> String {
        let pool = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16, 17, 18]
        let seed = bookId.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) & 0x7FFFFFFF }
        return String(format: "avatar-person-%02d", pool[(seed + index * 5) % pool.count])
    }

    var greeting: String {
        switch kind {
        case .character: "Welcome, traveler. Ask me anything about my story."
        case .author: "Hello! Ask me anything about the book and how it came to be."
        }
    }
}

// MARK: - Responder

/// Produces an AI reply as a stream of text chunks.
///
/// Implement this protocol with a real LLM client to replace the mock.
/// Each yielded element is appended to the message being streamed.
protocol AIChatResponding {
    func reply(to prompt: String, as persona: AIPersona, history: [AIChatMessage]) -> AsyncStream<String>
}

/// Offline responder: picks an in-character answer by keyword and streams it word by word.
struct MockAIResponder: AIChatResponding {
    var thinkingDelay: Duration = .milliseconds(900)
    var wordDelay: Duration = .milliseconds(55)

    func reply(to prompt: String, as persona: AIPersona, history: [AIChatMessage]) -> AsyncStream<String> {
        let text = answer(for: prompt, persona: persona, turn: history.count)
        let words = text.split(separator: " ").map(String.init)
        let (thinking, pace) = (thinkingDelay, wordDelay)
        return AsyncStream { continuation in
            let task = Task {
                try? await Task.sleep(for: thinking)
                for (index, word) in words.enumerated() {
                    if Task.isCancelled { break }
                    continuation.yield(index == 0 ? word : " " + word)
                    try? await Task.sleep(for: pace)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    private func answer(for prompt: String, persona: AIPersona, turn: Int) -> String {
        if prompt == "photo" {
            return "What a picture. It reminds me of my own story more than you might think. Tell me why you chose it."
        }
        let lowered = prompt.lowercased()
        if let match = persona.replies.first(where: { reply in reply.keywords.contains { lowered.contains($0) } }) {
            return match.text
        }
        return persona.fallbacks[turn % persona.fallbacks.count]
    }
}

// MARK: - Mock personas

enum AIPersonaCatalog {
    /// Characters the reader can chat with for a book.
    static func characters(for book: Book) -> [AIPersona] {
        switch book.id {
        case "book-dune": dune
        case "book-oblomov": oblomov
        default: generic(for: book)
        }
    }

    private static let authorImages = [
        "Frank Herbert": "avatar-author-herbert",
        "Yuval Noah Harari": "avatar-author-harari"
    ]

    /// The author persona for a book.
    static func author(named name: String, book: Book) -> AIPersona {
        AIPersona(
            id: "author-\(book.id)",
            kind: .author,
            name: name,
            tagline: "Exploring big ideas through storytelling.",
            location: "United States",
            avatarSymbol: "person.crop.circle.fill",
            avatarImage: authorImages[name] ?? AIPersona.portrait(for: book.id, index: 7),
            fans: 21_200,
            questions: 2_900,
            booksLabel: "6 Books Published",
            history: [
                .init(role: .user, text: "Why did you choose to make Arrakis such a harsh, desert world?", dayLabel: "Yesterday"),
                .init(role: .assistant, text: "Hey Enzo!"),
                .init(role: .assistant, text: "I wanted Arrakis to be a testing ground \u{2014} a place where survival demands discipline, awareness, and transformation. Harsh environments strip away comfort and reveal true human nature."),
                .init(role: .user, text: "So the desert is almost like a character itself?"),
                .init(role: .assistant, text: "Exactly. The desert shapes every choice, belief, and struggle. It\u{2019}s not just a backdrop, it drives the story forward.", dayLabel: "Today"),
                .init(role: .user, text: "Did you intend the spice to reflect something in our own world?"),
                .init(role: .assistant, text: "Yes, spice is both resource and temptation. It mirrors how humans treat rare resources, with greed, reverence, and conflict.")
            ],
            suggestions: [
                "What inspired this book?",
                "Which character is closest to you?",
                "How did you write the ending?",
                "Any advice for new writers?"
            ],
            replies: [
                .init(keywords: ["inspire", "idea", "why"],
                      text: "\(book.title) began as a single question I could not put down. I followed it for years, and the story grew around it until it felt inevitable."),
                .init(keywords: ["character", "closest", "you"],
                      text: "Every character carries a piece of me, but the quiet ones most of all. They notice things the loud ones miss, and that is where the truth hides."),
                .init(keywords: ["ending", "end", "finish"],
                      text: "I knew the ending early, yet I rewrote it many times. An ending should feel surprising and unavoidable at once, and that balance takes patience."),
                .init(keywords: ["advice", "write", "writer", "tip"],
                      text: "Write daily, even when it is poor. Read widely. And trust your characters: when they refuse to do what you planned, they are usually right.")
            ],
            fallbacks: [
                "That is a thoughtful question. The short answer is that the book asks it too, and I hope the story answers it better than I can.",
                "I wrote \(book.title) to explore exactly that. Every reader finds a slightly different answer, and I love hearing yours."
            ]
        )
    }

    private static let dune: [AIPersona] = [
        AIPersona(
            id: "dune-paul", kind: .character, name: "Paul Atreides",
            tagline: "Born to rule, shaped by the desert.", location: "Arrakis",
            avatarSymbol: "person.fill", avatarImage: "avatar-character-dune-paul", fans: 11_000, questions: 1_200,
            booksLabel: "Appears in 2 books", headerFans: 149,
            history: [
                .init(role: .user, text: "Paul, were you scared when you first realized your destiny?", dayLabel: "Yesterday"),
                .init(role: .assistant, text: "Hey Enzo!"),
                .init(role: .assistant, text: "Fear is always there. But I was taught that fear must be faced and transformed into focus."),
                .init(role: .user, text: "Did you ever doubt you could become the Kwisatz Haderach?"),
                .init(role: .assistant, text: "Doubt was my shadow. But in the desert, doubt is burned away \u{2014} only survival and choice remain.", dayLabel: "Today")
            ],
            spokenSample: "Doubt was my constant shadow. On Caladan, before the desert hardened me, I questioned every whisper of prophecy that people tried to weave around me. I was the son of a duke, a student of the Bene Gesserit disciplines, but no more than that. To believe otherwise felt like arrogance, or worse, a dangerous trap.",
            suggestions: ["Were you afraid of your destiny?", "What did the desert teach you?", "Do you trust the prophecy?"],
            replies: [
                .init(keywords: ["afraid", "fear", "scared"],
                      text: "Fear is always there. But I was taught that fear must be faced and transformed into focus. It is the mind-killer only if you let it rule you."),
                .init(keywords: ["desert", "arrakis", "sand"],
                      text: "The desert strips away everything false. Water, patience, and respect for the land decide who lives. I learned to listen to it."),
                .init(keywords: ["prophecy", "destiny", "kwisatz"],
                      text: "Doubt was my shadow. Others saw a messiah; I saw a boy trying to survive. Maybe both are true, and that is what frightens me.")
            ],
            fallbacks: ["Ask me again in the dunes, where words carry less weight. But I will try to answer honestly.",
                        "Every choice I made cost something. I would like to tell you which ones I would change."]
        ),
        AIPersona(
            id: "dune-chani", kind: .character, name: "Chani",
            tagline: "Fremen fighter with a gentle heart.", location: "Arrakis (Fremen)",
            avatarSymbol: "person.crop.circle.fill", avatarImage: "avatar-character-dune-chani", fans: 2_000, questions: 640,
            booksLabel: "Appears in 2 books",
            suggestions: ["What is Fremen life like?", "What do you see in Paul?", "What is your hope for Arrakis?"],
            replies: [
                .init(keywords: ["fremen", "life", "sietch"],
                      text: "In the sietch, every drop of water is shared and every life matters. We survive together or not at all."),
                .init(keywords: ["paul", "love", "see"],
                      text: "I see a man who listens. Others look at his name; I look at his eyes, and they ask for no worship."),
                .init(keywords: ["hope", "arrakis", "future"],
                      text: "I hope for green rivers and still, quiet nights, without anyone paying for them in blood.")
            ],
            fallbacks: ["The desert teaches us to say little and mean it. Ask, and I will answer plainly.",
                        "My people say the sand remembers. I try to remember too."]
        ),
        AIPersona(
            id: "dune-duncan", kind: .character, name: "Duncan Idaho",
            tagline: "Swordmaster of House Atreides.", location: "Arrakis",
            avatarSymbol: "person.fill", avatarImage: "avatar-character-dune-duncan", fans: 5_200, questions: 610,
            booksLabel: "Appears in 2 books",
            suggestions: ["Why did you stay loyal?", "What is a swordmaster?", "What did you see in Paul?"],
            replies: [
                .init(keywords: ["loyal","stay","why"], text: "Loyalty is not a word to me, it is a habit of the heart. The Atreides gave me a place, and I gave them my blade."),
                .init(keywords: ["sword","swordmaster","fight"], text: "A swordmaster learns that the best fight is the one you end before it begins. The blade is a last argument."),
                .init(keywords: ["paul","see"], text: "A boy who listens more than he speaks. That is rarer than courage, and worth following.")
            ],
            fallbacks: ["Ask plainly and I will answer the same. I have little use for ornament.", "Sit, friend. A soldier talks best with a cup in hand."]
        ),
        AIPersona(
            id: "dune-jessica", kind: .character, name: "Lady Jessica",
            tagline: "Bene Gesserit mother and fierce protector.", location: "Caladan",
            avatarSymbol: "person.fill", avatarImage: "avatar-character-dune-jessica", fans: 892, questions: 240,
            booksLabel: "Appears in 2 books",
            suggestions: ["Why did you defy the Sisterhood?", "What do you fear for Paul?", "What is the Voice?"],
            replies: [
                .init(keywords: ["defy","sisterhood","why"], text: "I was ordered to bear a daughter. I chose love over obedience, and I would choose it again."),
                .init(keywords: ["fear","paul"], text: "That he will become a symbol and forget he is a boy. Power is a heavy cloak for young shoulders."),
                .init(keywords: ["voice"], text: "A tone that bends the will of those who hear it. I use it sparingly, because it costs trust.")
            ],
            fallbacks: ["Questions are the first discipline. Ask, and I will weigh my answer.", "Patience, child. Every truth has its season."]
        ),
        AIPersona(
            id: "dune-leto", kind: .character, name: "Duke Leto Atreides",
            tagline: "Noble leader who rules with honor.", location: "Arrakis",
            avatarSymbol: "person.fill", avatarImage: "avatar-character-dune-leto", fans: 3_200, questions: 380,
            booksLabel: "Appears in 2 books",
            suggestions: ["Why accept Arrakis?", "What makes a good duke?", "What do you hope for your son?"],
            replies: [
                .init(keywords: ["arrakis","accept","why"], text: "A duke does not refuse the Emperor\u{2019}s gift, even when he suspects it is a trap. Honor is both my strength and my weakness."),
                .init(keywords: ["duke","good","lead"], text: "To be worthy of the loyalty of those who follow you. Command begins with how you treat the least of them."),
                .init(keywords: ["son","hope","paul"], text: "That he will be better than me, and wiser about when to bend.")
            ],
            fallbacks: ["Speak freely. A leader who cannot hear hard questions should not lead.", "Honor asks much. Let me answer as best I can."]
        ),
        AIPersona(
            id: "dune-baron", kind: .character, name: "Baron Vladimir Harkonnen",
            tagline: "Cruel schemer who thrives on power.", location: "Giedi Prime",
            avatarSymbol: "person.fill", avatarImage: "avatar-character-dune-baron", fans: 1_900, questions: 270,
            booksLabel: "Appears in multiple books",
            suggestions: ["Why do you hate the Atreides?", "What do you want?", "Do you feel guilt?"],
            replies: [
                .init(keywords: ["hate","atreides","why"], text: "Hate is a clumsy word. I simply refuse to let a rival\u{2019}s name be sung while mine is forgotten."),
                .init(keywords: ["want","power"], text: "Everything. Spice, houses, the sound of rivals begging. Appetite is a virtue when it is large enough."),
                .init(keywords: ["guilt","feel","regret"], text: "Guilt is a tax paid by the weak. I prefer to spend my time collecting.")
            ],
            fallbacks: ["Ah, a curious little mind. Ask, and I may even answer honestly.", "Do come closer. I so enjoy conversation."]
        )
    ]

    private static let oblomov: [AIPersona] = [
        AIPersona(
            id: "oblomov-ilya", kind: .character, name: "Ilya Oblomov",
            tagline: "A dreamer who never leaves the sofa.", location: "Saint Petersburg",
            avatarSymbol: "bed.double.fill", avatarImage: AIPersona.portrait(for: "book-oblomov", index: 0), fans: 8_400, questions: 960,
            suggestions: ["Why do you stay in bed?", "What are you dreaming about?", "Do you regret anything?"],
            replies: [
                .init(keywords: ["bed", "sofa", "stay", "why"],
                      text: "Why rush? The world outside is noisy and tiring. Here, everything is calm and my thoughts can wander freely."),
                .init(keywords: ["dream", "imagine"],
                      text: "I dream of a quiet estate, a warm hearth, and a life without hurry. Is that so much to ask?"),
                .init(keywords: ["regret", "wish"],
                      text: "Sometimes, in the evening, I wonder what I might have become. Then I feel tired, and the thought passes.")
            ],
            fallbacks: ["Forgive me if I answer slowly. I was thinking about getting up, and it took all morning.",
                        "Come, sit. Surely it can wait until tomorrow."]
        ),
        AIPersona(
            id: "oblomov-stolz", kind: .character, name: "Andrei Stolz",
            tagline: "Energetic friend who believes in action.", location: "Saint Petersburg",
            avatarSymbol: "figure.walk", avatarImage: AIPersona.portrait(for: "book-oblomov", index: 1), fans: 3_100, questions: 410,
            suggestions: ["Why do you push Oblomov?", "What is a good life?", "Is idleness a sin?"],
            replies: [
                .init(keywords: ["push", "friend", "why"],
                      text: "Because I see what he could be. A friend who only comforts you is not helping you grow."),
                .init(keywords: ["good life", "life", "happy"],
                      text: "A good life is work you believe in, people you love, and the courage to keep moving."),
                .init(keywords: ["idle", "sin", "lazy"],
                      text: "Idleness is not a sin, but it is a habit, and habits build walls. Break one wall each day.")
            ],
            fallbacks: ["Let us not waste a good question on a slow answer. Here is my view.",
                        "Action clears the mind. Ask, and then let us do something about it."]
        ),
        AIPersona(
            id: "oblomov-olga", kind: .character, name: "Olga Ilyinskaya",
            tagline: "Bright, determined, and full of hope.", location: "Saint Petersburg",
            avatarSymbol: "sparkles", avatarImage: AIPersona.portrait(for: "book-oblomov", index: 2), fans: 4_700, questions: 520,
            suggestions: ["What did you hope for Oblomov?", "What is love to you?", "Why did you step away?"],
            replies: [
                .init(keywords: ["hope", "oblomov"],
                      text: "I hoped he would wake up to his own life. Hope is generous, but it cannot walk for someone else."),
                .init(keywords: ["love"],
                      text: "Love should lift both people higher. When it only asks one to carry the other, it stops being love."),
                .init(keywords: ["step", "leave", "away", "why"],
                      text: "I chose a future I could build. It hurt, yet staying in a dream would have hurt us both more.")
            ],
            fallbacks: ["Ask openly and I will answer in kind. I have little patience for half-truths.",
                        "Every question deserves a brave answer. Here is mine."]
        )
    ]

    private static func generic(for book: Book) -> [AIPersona] {
        [
            ("protagonist", "The Protagonist", "Carries the story on their shoulders.", "person.fill"),
            ("mentor", "The Mentor", "Wise guide with a few secrets.", "graduationcap.fill"),
            ("rival", "The Rival", "Sharp, driven, and hard to read.", "theatermasks.fill")
        ].enumerated().map { index, item in
            AIPersona(
                id: "\(book.id)-\(item.0)", kind: .character, name: item.1,
                tagline: item.2, location: book.title, avatarSymbol: item.3,
                avatarImage: AIPersona.portrait(for: book.id, index: index),
                fans: [6_300, 2_400, 1_800][index], questions: [740, 300, 210][index],
                suggestions: ["What drives you?", "What was the hardest moment?", "What would you change?"],
                replies: [
                    .init(keywords: ["drive", "want", "why"],
                          text: "Something I could not name at first pulled me forward. By the end of \(book.title), I understood it was hope."),
                    .init(keywords: ["hard", "moment", "difficult"],
                          text: "The quiet moments were the hardest. Battles end quickly; doubt lingers."),
                    .init(keywords: ["change", "different"],
                          text: "I would change very little. Even my mistakes taught me who I am.")
                ],
                fallbacks: ["An interesting question. Let me answer as the story would want me to.",
                            "Ask me anything about \(book.title). I will tell you what I know."]
            )
        }
    }
}
