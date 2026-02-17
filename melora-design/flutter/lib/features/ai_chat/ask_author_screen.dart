import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/services.dart';
import 'ai_chat_models.dart';
import 'persona_chat_screen.dart';

/// "Ask the Author": Q&A with the author persona, with suggested questions and streamed answers.
class AskAuthorScreen extends StatelessWidget {
  const AskAuthorScreen({super.key, required this.book});
  final Book book;

  @override
  Widget build(BuildContext context) {
    final name = AppServices.repo.author(book.authorId)?.name ?? 'The Author';
    return AIPersonaChatScreen(book: book, persona: AIPersonaCatalog.author(name, book));
  }
}
