import 'dart:async';

import 'package:flutter/foundation.dart';

import 'ai_chat_models.dart';

/// Holds the conversation state and drives streaming replies.
class AIChatSession extends ChangeNotifier {
  AIChatSession(this.persona, {this.responder = const MockAIResponder()})
    : messages = persona.history.isEmpty
          ? [AIChatMessage(role: AIChatRole.assistant, text: persona.greeting, dayLabel: 'Today')]
          : [
              for (final seed in persona.history)
                AIChatMessage(role: seed.role, text: seed.text, dayLabel: seed.dayLabel),
            ];

  final AIPersona persona;
  final AIChatResponding responder;
  final List<AIChatMessage> messages;

  bool isReplying = false;

  /// Increments for every completed reply (haptics trigger).
  int completedReplies = 0;

  StreamSubscription<String>? _subscription;
  bool _disposed = false;

  /// Sends a user message and streams the reply.
  void send(String text) {
    final prompt = text.trim();
    if (prompt.isEmpty || isReplying) return;
    final history = List<AIChatMessage>.of(messages);
    messages.add(AIChatMessage(role: AIChatRole.user, text: prompt));
    _reply(prompt, history);
  }

  /// Sends a photo (from the library or the camera) and streams a reply to it.
  void sendImage(String path, {double aspect = 1}) {
    if (isReplying) return;
    messages.add(AIChatMessage(role: AIChatRole.user, imagePath: path, imageAspect: aspect));
    _reply('photo', List<AIChatMessage>.of(messages));
  }

  void _reply(String prompt, List<AIChatMessage> history) {
    final message = AIChatMessage(role: AIChatRole.assistant, isStreaming: true);
    messages.add(message);
    isReplying = true;
    _notify();
    _subscription = responder
        .reply(prompt, persona, history)
        .listen(
          (chunk) {
            message.text += chunk;
            _notify();
          },
          onDone: () {
            message.isStreaming = false;
            isReplying = false;
            completedReplies += 1;
            _subscription = null;
            _notify();
          },
        );
  }

  /// Stops any in-flight reply.
  void cancel() {
    _subscription?.cancel();
    _subscription = null;
    if (isReplying && messages.isNotEmpty) messages.last.isStreaming = false;
    isReplying = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _disposed = true;
    super.dispose();
  }
}
