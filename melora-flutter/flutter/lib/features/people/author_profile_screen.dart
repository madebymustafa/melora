import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/services.dart';
import 'person_profile_scaffold.dart';

/// Profile of an author: bio, follower stats and all of their titles.
class AuthorProfileScreen extends StatelessWidget {
  const AuthorProfileScreen({super.key, required this.author});
  final Author author;

  @override
  Widget build(BuildContext context) {
    final repo = AppServices.repo;
    return PersonProfileScaffold(
      name: author.name,
      roleLabel: 'Author',
      avatarSymbol: author.avatarSymbol,
      avatarImage: author.avatarImage,
      bio: author.bio,
      followers: author.followers,
      books: repo.booksBy(author.id),
      caption: (book) => 'Narrated by: ${repo.narrator(book.narratorId)?.name ?? ''}',
      showsAskAI: true,
      releaseNote: 'New Release Coming: “Nexus”',
    );
  }
}
