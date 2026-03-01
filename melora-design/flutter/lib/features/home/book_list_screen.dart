import 'package:flutter/material.dart';

import '../../app/nav.dart';
import '../../core/services.dart';
import '../../design/theme.dart';
import '../people/profile_components.dart';

/// Full list behind a Home shelf's "Show All" or section chevron.
class BookListScreen extends StatelessWidget {
  const BookListScreen({super.key, required this.title, required this.bookIds});
  final String title;
  final List<String> bookIds;

  @override
  Widget build(BuildContext context) {
    final repo = AppServices.repo;
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, Spacing.xl + AppNav.bottomInset(context)),
        child: ProfileBookList(
          books: repo.booksByIds(bookIds),
          caption: (book) => repo.author(book.authorId)?.name ?? '',
        ),
      ),
    );
  }
}
