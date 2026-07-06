package com.example.audiobook.feature.aichat

import androidx.compose.ui.graphics.ImageBitmap
import com.example.audiobook.core.AppServices
import com.example.audiobook.core.Book
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import java.util.Locale
import java.util.UUID

// region Models

/** Who wrote a chat message. */
enum class AIChatRole { User, Assistant }

/** A single chat bubble. */
data class AIChatMessage(
    val role: AIChatRole,
    val text: String,
    /** A photo the reader attached. */
    val image: ImageBitmap? = null,
    val isStreaming: Boolean = false,
    /** When set, a day separator ("Yesterday", "Today") is drawn above the bubble. */
    val dayLabel: String? = null,
    val id: String = UUID.randomUUID().toString(),
)

/** A character or author the reader can talk to. */
data class AIPersona(
    val id: String,
    val kind: Kind,
    val name: String,
    val tagline: String,
    val location: String,
    val avatarSymbol: String,
    /** Optional photo from the kit; falls back to [avatarSymbol]. */
    val avatarImage: String? = null,
    val fans: Int,
    val questions: Int,
    /** Secondary detail shown next to the location ("Appears in 2 books"). */
    val booksLabel: String = "Appears in 1 book",
    /** Fan count shown in the chat header, when it differs from the directory count. */
    val headerFans: Int? = null,
    /** Conversation shown when the chat opens; falls back to the greeting. */
    val history: List<Seed> = emptyList(),
    /** Longer spoken passage shown by the voice screen before any new reply. */
    val spokenSample: String? = null,
    val suggestions: List<String>,
    /** Canned answers, matched by keyword (mock only). */
    val replies: List<Reply>,
    val fallbacks: List<String>,
) {
    enum class Kind { Character, Author }

    /** A pre-written message used to seed a conversation. */
    data class Seed(val role: AIChatRole, val text: String, val dayLabel: String? = null)

    data class Reply(val keywords: List<String>, val text: String)

    val greeting: String
        get() = when (kind) {
            Kind.Character -> "Welcome, traveler. Ask me anything about my story."
            Kind.Author -> "Hello! Ask me anything about the book and how it came to be."
        }

    companion object {
        /**
         * Stable portrait from the people avatars for personas without a dedicated
         * image. The same book and index always return the same photo (12 is skipped).
         */
        fun portrait(bookId: String, index: Int): String {
            val pool = listOf(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16, 17, 18)
            val seed = bookId.fold(0L) { acc, c -> (acc * 31 + c.code) and 0x7FFFFFFF }
            val n = pool[((seed + index * 5) % pool.size).toInt()]
            return String.format(Locale.US, "avatar-person-%02d", n)
        }
    }
}

// endregion

// region Responder

/**
 * Produces an AI reply as a stream of text chunks.
 *
 * Implement this interface with a real LLM client to replace the mock.
 * Each emitted element is appended to the message being streamed.
 */
interface AIChatResponding {
    fun reply(prompt: String, persona: AIPersona, history: List<AIChatMessage>): Flow<String>
}

/** Offline responder: picks an in-character answer by keyword and streams it word by word. */
class MockAIResponder(
    private val thinkingDelayMillis: Long = 900,
    private val wordDelayMillis: Long = 55,
) : AIChatResponding {
    override fun reply(prompt: String, persona: AIPersona, history: List<AIChatMessage>): Flow<String> = flow {
        val words = answer(prompt, persona, history.size).split(" ").filter { it.isNotEmpty() }
        delay(thinkingDelayMillis)
        words.forEachIndexed { index, word ->
            emit(if (index == 0) word else " $word")
            delay(wordDelayMillis)
        }
    }

    private fun answer(prompt: String, persona: AIPersona, turn: Int): String {
        if (prompt == PHOTO_PROMPT) {
            return "What a picture. It reminds me of my own story more than you might think. Tell me why you chose it."
        }
        val lowered = prompt.lowercase()
        persona.replies.firstOrNull { reply -> reply.keywords.any { lowered.contains(it) } }?.let { return it.text }
        return persona.fallbacks[turn % persona.fallbacks.size]
    }

    companion object {
        const val PHOTO_PROMPT = "photo"
    }
}

// endregion

// region Mock personas

private typealias S = AIPersona.Seed
private typealias R = AIPersona.Reply

private val U = AIChatRole.User
private val A = AIChatRole.Assistant

object AIPersonaCatalog {
    /** Characters the reader can chat with for a book. */
    fun characters(book: Book): List<AIPersona> = when (book.id) {
        "book-dune" -> dune
        "book-oblomov" -> oblomov
        else -> generic(book)
    }

    /** The character or author persona with [personaId] for the book [bookId]. */
    fun persona(bookId: String, personaId: String): AIPersona? {
        val repo = AppServices.repository
        val book = repo.book(bookId) ?: return null
        if (personaId == "author-${book.id}") return author(book)
        return characters(book).firstOrNull { it.id == personaId }
    }

    /** The author persona for a book. */
    fun author(book: Book): AIPersona {
        val name = AppServices.repository.author(book.authorId)?.name ?: "The Author"
        return author(name, book)
    }

    private val authorImages = mapOf(
        "Frank Herbert" to "avatar-author-herbert",
        "Yuval Noah Harari" to "avatar-author-harari",
    )

    fun author(name: String, book: Book): AIPersona = AIPersona(
        id = "author-${book.id}",
        kind = AIPersona.Kind.Author,
        name = name,
        tagline = "Exploring big ideas through storytelling.",
        location = "United States",
        avatarSymbol = "person.crop.circle.fill",
        avatarImage = authorImages[name] ?: AIPersona.portrait(book.id, 7),
        fans = 21_200,
        questions = 2_900,
        booksLabel = "6 Books Published",
        history = listOf(
            S(U, "Why did you choose to make Arrakis such a harsh, desert world?", "Yesterday"),
            S(A, "Hey Enzo!"),
            S(A, "I wanted Arrakis to be a testing ground — a place where survival demands discipline, awareness, and transformation. Harsh environments strip away comfort and reveal true human nature."),
            S(U, "So the desert is almost like a character itself?"),
            S(A, "Exactly. The desert shapes every choice, belief, and struggle. It’s not just a backdrop, it drives the story forward.", "Today"),
            S(U, "Did you intend the spice to reflect something in our own world?"),
            S(A, "Yes, spice is both resource and temptation. It mirrors how humans treat rare resources, with greed, reverence, and conflict."),
        ),
        suggestions = listOf(
            "What inspired this book?",
            "Which character is closest to you?",
            "How did you write the ending?",
            "Any advice for new writers?",
        ),
        replies = listOf(
            R(listOf("inspire", "idea", "why"),
                "${book.title} began as a single question I could not put down. I followed it for years, and the story grew around it until it felt inevitable."),
            R(listOf("character", "closest", "you"),
                "Every character carries a piece of me, but the quiet ones most of all. They notice things the loud ones miss, and that is where the truth hides."),
            R(listOf("ending", "end", "finish"),
                "I knew the ending early, yet I rewrote it many times. An ending should feel surprising and unavoidable at once, and that balance takes patience."),
            R(listOf("advice", "write", "writer", "tip"),
                "Write daily, even when it is poor. Read widely. And trust your characters: when they refuse to do what you planned, they are usually right."),
        ),
        fallbacks = listOf(
            "That is a thoughtful question. The short answer is that the book asks it too, and I hope the story answers it better than I can.",
            "I wrote ${book.title} to explore exactly that. Every reader finds a slightly different answer, and I love hearing yours.",
        ),
    )

    private val dune: List<AIPersona> by lazy {
        listOf(
            AIPersona(
                id = "dune-paul", kind = AIPersona.Kind.Character, name = "Paul Atreides",
                tagline = "Born to rule, shaped by the desert.", location = "Arrakis",
                avatarSymbol = "person.fill", avatarImage = "avatar-character-dune-paul", fans = 11_000, questions = 1_200,
                booksLabel = "Appears in 2 books", headerFans = 149,
                history = listOf(
                    S(U, "Paul, were you scared when you first realized your destiny?", "Yesterday"),
                    S(A, "Hey Enzo!"),
                    S(A, "Fear is always there. But I was taught that fear must be faced and transformed into focus."),
                    S(U, "Did you ever doubt you could become the Kwisatz Haderach?"),
                    S(A, "Doubt was my shadow. But in the desert, doubt is burned away — only survival and choice remain.", "Today"),
                ),
                spokenSample = "Doubt was my constant shadow. On Caladan, before the desert hardened me, I questioned every whisper of prophecy that people tried to weave around me. I was the son of a duke, a student of the Bene Gesserit disciplines, but no more than that. To believe otherwise felt like arrogance, or worse, a dangerous trap.",
                suggestions = listOf("Were you afraid of your destiny?", "What did the desert teach you?", "Do you trust the prophecy?"),
                replies = listOf(
                    R(listOf("afraid", "fear", "scared"),
                        "Fear is always there. But I was taught that fear must be faced and transformed into focus. It is the mind-killer only if you let it rule you."),
                    R(listOf("desert", "arrakis", "sand"),
                        "The desert strips away everything false. Water, patience, and respect for the land decide who lives. I learned to listen to it."),
                    R(listOf("prophecy", "destiny", "kwisatz"),
                        "Doubt was my shadow. Others saw a messiah; I saw a boy trying to survive. Maybe both are true, and that is what frightens me."),
                ),
                fallbacks = listOf(
                    "Ask me again in the dunes, where words carry less weight. But I will try to answer honestly.",
                    "Every choice I made cost something. I would like to tell you which ones I would change.",
                ),
            ),
            AIPersona(
                id = "dune-chani", kind = AIPersona.Kind.Character, name = "Chani",
                tagline = "Fremen fighter with a gentle heart.", location = "Arrakis (Fremen)",
                avatarSymbol = "person.crop.circle.fill", avatarImage = "avatar-character-dune-chani", fans = 2_000, questions = 640,
                booksLabel = "Appears in 2 books",
                suggestions = listOf("What is Fremen life like?", "What do you see in Paul?", "What is your hope for Arrakis?"),
                replies = listOf(
                    R(listOf("fremen", "life", "sietch"),
                        "In the sietch, every drop of water is shared and every life matters. We survive together or not at all."),
                    R(listOf("paul", "love", "see"),
                        "I see a man who listens. Others look at his name; I look at his eyes, and they ask for no worship."),
                    R(listOf("hope", "arrakis", "future"),
                        "I hope for green rivers and still, quiet nights, without anyone paying for them in blood."),
                ),
                fallbacks = listOf(
                    "The desert teaches us to say little and mean it. Ask, and I will answer plainly.",
                    "My people say the sand remembers. I try to remember too.",
                ),
            ),
            AIPersona(
                id = "dune-duncan", kind = AIPersona.Kind.Character, name = "Duncan Idaho",
                tagline = "Swordmaster of House Atreides.", location = "Arrakis",
                avatarSymbol = "person.fill", avatarImage = "avatar-character-dune-duncan", fans = 5_200, questions = 610,
                booksLabel = "Appears in 2 books",
                suggestions = listOf("Why did you stay loyal?", "What is a swordmaster?", "What did you see in Paul?"),
                replies = listOf(
                    R(listOf("loyal", "stay", "why"), "Loyalty is not a word to me, it is a habit of the heart. The Atreides gave me a place, and I gave them my blade."),
                    R(listOf("sword", "swordmaster", "fight"), "A swordmaster learns that the best fight is the one you end before it begins. The blade is a last argument."),
                    R(listOf("paul", "see"), "A boy who listens more than he speaks. That is rarer than courage, and worth following."),
                ),
                fallbacks = listOf("Ask plainly and I will answer the same. I have little use for ornament.", "Sit, friend. A soldier talks best with a cup in hand."),
            ),
            AIPersona(
                id = "dune-jessica", kind = AIPersona.Kind.Character, name = "Lady Jessica",
                tagline = "Bene Gesserit mother and fierce protector.", location = "Caladan",
                avatarSymbol = "person.fill", avatarImage = "avatar-character-dune-jessica", fans = 892, questions = 240,
                booksLabel = "Appears in 2 books",
                suggestions = listOf("Why did you defy the Sisterhood?", "What do you fear for Paul?", "What is the Voice?"),
                replies = listOf(
                    R(listOf("defy", "sisterhood", "why"), "I was ordered to bear a daughter. I chose love over obedience, and I would choose it again."),
                    R(listOf("fear", "paul"), "That he will become a symbol and forget he is a boy. Power is a heavy cloak for young shoulders."),
                    R(listOf("voice"), "A tone that bends the will of those who hear it. I use it sparingly, because it costs trust."),
                ),
                fallbacks = listOf("Questions are the first discipline. Ask, and I will weigh my answer.", "Patience, child. Every truth has its season."),
            ),
            AIPersona(
                id = "dune-leto", kind = AIPersona.Kind.Character, name = "Duke Leto Atreides",
                tagline = "Noble leader who rules with honor.", location = "Arrakis",
                avatarSymbol = "person.fill", avatarImage = "avatar-character-dune-leto", fans = 3_200, questions = 380,
                booksLabel = "Appears in 2 books",
                suggestions = listOf("Why accept Arrakis?", "What makes a good duke?", "What do you hope for your son?"),
                replies = listOf(
                    R(listOf("arrakis", "accept", "why"), "A duke does not refuse the Emperor’s gift, even when he suspects it is a trap. Honor is both my strength and my weakness."),
                    R(listOf("duke", "good", "lead"), "To be worthy of the loyalty of those who follow you. Command begins with how you treat the least of them."),
                    R(listOf("son", "hope", "paul"), "That he will be better than me, and wiser about when to bend."),
                ),
                fallbacks = listOf("Speak freely. A leader who cannot hear hard questions should not lead.", "Honor asks much. Let me answer as best I can."),
            ),
            AIPersona(
                id = "dune-baron", kind = AIPersona.Kind.Character, name = "Baron Vladimir Harkonnen",
                tagline = "Cruel schemer who thrives on power.", location = "Giedi Prime",
                avatarSymbol = "person.fill", avatarImage = "avatar-character-dune-baron", fans = 1_900, questions = 270,
                booksLabel = "Appears in multiple books",
                suggestions = listOf("Why do you hate the Atreides?", "What do you want?", "Do you feel guilt?"),
                replies = listOf(
                    R(listOf("hate", "atreides", "why"), "Hate is a clumsy word. I simply refuse to let a rival’s name be sung while mine is forgotten."),
                    R(listOf("want", "power"), "Everything. Spice, houses, the sound of rivals begging. Appetite is a virtue when it is large enough."),
                    R(listOf("guilt", "feel", "regret"), "Guilt is a tax paid by the weak. I prefer to spend my time collecting."),
                ),
                fallbacks = listOf("Ah, a curious little mind. Ask, and I may even answer honestly.", "Do come closer. I so enjoy conversation."),
            ),
        )
    }

    private val oblomov: List<AIPersona> by lazy {
        listOf(
            AIPersona(
                id = "oblomov-ilya", kind = AIPersona.Kind.Character, name = "Ilya Oblomov",
                tagline = "A dreamer who never leaves the sofa.", location = "Saint Petersburg",
                avatarSymbol = "bed.double.fill", avatarImage = AIPersona.portrait("book-oblomov", 0), fans = 8_400, questions = 960,
                suggestions = listOf("Why do you stay in bed?", "What are you dreaming about?", "Do you regret anything?"),
                replies = listOf(
                    R(listOf("bed", "sofa", "stay", "why"),
                        "Why rush? The world outside is noisy and tiring. Here, everything is calm and my thoughts can wander freely."),
                    R(listOf("dream", "imagine"),
                        "I dream of a quiet estate, a warm hearth, and a life without hurry. Is that so much to ask?"),
                    R(listOf("regret", "wish"),
                        "Sometimes, in the evening, I wonder what I might have become. Then I feel tired, and the thought passes."),
                ),
                fallbacks = listOf(
                    "Forgive me if I answer slowly. I was thinking about getting up, and it took all morning.",
                    "Come, sit. Surely it can wait until tomorrow.",
                ),
            ),
            AIPersona(
                id = "oblomov-stolz", kind = AIPersona.Kind.Character, name = "Andrei Stolz",
                tagline = "Energetic friend who believes in action.", location = "Saint Petersburg",
                avatarSymbol = "figure.walk", avatarImage = AIPersona.portrait("book-oblomov", 1), fans = 3_100, questions = 410,
                suggestions = listOf("Why do you push Oblomov?", "What is a good life?", "Is idleness a sin?"),
                replies = listOf(
                    R(listOf("push", "friend", "why"),
                        "Because I see what he could be. A friend who only comforts you is not helping you grow."),
                    R(listOf("good life", "life", "happy"),
                        "A good life is work you believe in, people you love, and the courage to keep moving."),
                    R(listOf("idle", "sin", "lazy"),
                        "Idleness is not a sin, but it is a habit, and habits build walls. Break one wall each day."),
                ),
                fallbacks = listOf(
                    "Let us not waste a good question on a slow answer. Here is my view.",
                    "Action clears the mind. Ask, and then let us do something about it.",
                ),
            ),
            AIPersona(
                id = "oblomov-olga", kind = AIPersona.Kind.Character, name = "Olga Ilyinskaya",
                tagline = "Bright, determined, and full of hope.", location = "Saint Petersburg",
                avatarSymbol = "sparkles", avatarImage = AIPersona.portrait("book-oblomov", 2), fans = 4_700, questions = 520,
                suggestions = listOf("What did you hope for Oblomov?", "What is love to you?", "Why did you step away?"),
                replies = listOf(
                    R(listOf("hope", "oblomov"),
                        "I hoped he would wake up to his own life. Hope is generous, but it cannot walk for someone else."),
                    R(listOf("love"),
                        "Love should lift both people higher. When it only asks one to carry the other, it stops being love."),
                    R(listOf("step", "leave", "away", "why"),
                        "I chose a future I could build. It hurt, yet staying in a dream would have hurt us both more."),
                ),
                fallbacks = listOf(
                    "Ask openly and I will answer in kind. I have little patience for half-truths.",
                    "Every question deserves a brave answer. Here is mine.",
                ),
            ),
        )
    }

    private fun generic(book: Book): List<AIPersona> = listOf(
        listOf("protagonist", "The Protagonist", "Carries the story on their shoulders.", "person.fill"),
        listOf("mentor", "The Mentor", "Wise guide with a few secrets.", "graduationcap.fill"),
        listOf("rival", "The Rival", "Sharp, driven, and hard to read.", "theatermasks.fill"),
    ).mapIndexed { index, item ->
        AIPersona(
            id = "${book.id}-${item[0]}", kind = AIPersona.Kind.Character, name = item[1],
            tagline = item[2], location = book.title, avatarSymbol = item[3],
            avatarImage = AIPersona.portrait(book.id, index),
            fans = listOf(6_300, 2_400, 1_800)[index], questions = listOf(740, 300, 210)[index],
            suggestions = listOf("What drives you?", "What was the hardest moment?", "What would you change?"),
            replies = listOf(
                R(listOf("drive", "want", "why"),
                    "Something I could not name at first pulled me forward. By the end of ${book.title}, I understood it was hope."),
                R(listOf("hard", "moment", "difficult"),
                    "The quiet moments were the hardest. Battles end quickly; doubt lingers."),
                R(listOf("change", "different"),
                    "I would change very little. Even my mistakes taught me who I am."),
            ),
            fallbacks = listOf(
                "An interesting question. Let me answer as the story would want me to.",
                "Ask me anything about ${book.title}. I will tell you what I know.",
            ),
        )
    }
}

// endregion
