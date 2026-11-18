import SwiftUI

/// Holds the conversation state and drives streaming replies.
@Observable
final class AIChatSession {
    private(set) var messages: [AIChatMessage]
    private(set) var isReplying = false
    /// Increments for every completed reply (haptics trigger).
    private(set) var completedReplies = 0

    let persona: AIPersona
    private let responder: any AIChatResponding
    private var task: Task<Void, Never>?

    init(persona: AIPersona, responder: any AIChatResponding = MockAIResponder()) {
        self.persona = persona
        self.responder = responder
        if persona.history.isEmpty {
            self.messages = [AIChatMessage(role: .assistant, text: persona.greeting, dayLabel: "Today")]
        } else {
            self.messages = persona.history.map {
                AIChatMessage(role: $0.role, text: $0.text, dayLabel: $0.dayLabel)
            }
        }
    }

    /// Sends a user message and streams the reply.
    func send(_ text: String) {
        let prompt = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty, !isReplying else { return }
        let history = messages
        messages.append(AIChatMessage(role: .user, text: prompt))
        reply(to: prompt, history: history)
    }

    /// Sends a photo (from the library or the camera) and streams a reply to it.
    func send(imageData: Data) {
        guard !isReplying else { return }
        messages.append(AIChatMessage(role: .user, text: "", imageData: imageData))
        reply(to: "photo", history: messages)
    }

    private func reply(to prompt: String, history: [AIChatMessage]) {
        messages.append(AIChatMessage(role: .assistant, text: "", isStreaming: true))
        isReplying = true
        task = Task { [responder, persona] in
            for await chunk in responder.reply(to: prompt, as: persona, history: history) {
                messages[messages.count - 1].text += chunk
            }
            messages[messages.count - 1].isStreaming = false
            isReplying = false
            completedReplies += 1
        }
    }

    /// Stops any in-flight reply.
    func cancel() {
        task?.cancel()
        if isReplying, !messages.isEmpty { messages[messages.count - 1].isStreaming = false }
        isReplying = false
    }
}
