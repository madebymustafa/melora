import 'package:flutter/material.dart';

import '../../core/models.dart';
import 'ai_chat_models.dart';
import 'persona_chat_screen.dart';

/// "Ask a Character": chat with one character from the book.
class CharacterChatScreen extends StatelessWidget {
  const CharacterChatScreen({super.key, required this.book, required this.character, this.initialMessage});
  final Book book;
  final AIPersona character;

  /// Sent as soon as the chat opens (from the "Meet the Characters" composer).
  final String? initialMessage;

  @override
  Widget build(BuildContext context) =>
      AIPersonaChatScreen(book: book, persona: character, initialMessage: initialMessage);
}
