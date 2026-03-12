import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/services.dart';
import 'person_profile_scaffold.dart';

/// Profile of a narrator: bio, follower stats and every title they have voiced.
class NarratorProfileScreen extends StatelessWidget {
  const NarratorProfileScreen({super.key, required this.narrator});
  final Narrator narrator;

  @override
  Widget build(BuildContext context) {
    final repo = AppServices.repo;
    return PersonProfileScaffold(
      name: narrator.name,
      roleLabel: 'Narrator',
      avatarSymbol: narrator.avatarSymbol,
      avatarImage: narrator.avatarImage,
      bio: narrator.bio,
      followers: narrator.followers,
      books: repo.booksNarratedBy(narrator.id),
      caption: (book) => 'Written by: ${repo.author(book.authorId)?.name ?? ''}',
    );
  }
}
