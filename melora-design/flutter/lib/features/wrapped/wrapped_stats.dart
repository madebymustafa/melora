import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/repository.dart';
import '../../design/theme.dart';

/// A ranked row (author, narrator or genre).
class WrappedEntry {
  const WrappedEntry({required this.id, required this.name, required this.value, required this.symbol});
  final String id;
  final String name;
  final int value;
  final String symbol;
}

/// Aggregated listening statistics shown across the Wrapped slides.
///
/// Everything is derived from [MockRepository]; swap the constructor's source
/// for real listening history to power the screens with live data.
class WrappedStats {
  WrappedStats._({
    required this.year,
    required this.userSymbol,
    required this.userImage,
    required this.totalMinutes,
    required this.yearlyGoalMinutes,
    required this.completedCount,
    required this.topCategoryName,
    required this.topCategoryCount,
    required this.coverBooks,
    required this.authors,
    required this.genres,
    required this.narrators,
    required this.dataColors,
  });

  final int year;
  final String userSymbol;
  final String? userImage;
  final int totalMinutes;
  final int yearlyGoalMinutes;
  final int completedCount;
  final String topCategoryName;
  final int topCategoryCount;
  final List<Book> coverBooks;
  final List<WrappedEntry> authors;

  /// Genres ranked by listening hours (`value` is hours).
  final List<WrappedEntry> genres;

  /// Narrators ranked by number of books (`value` is the count).
  final List<WrappedEntry> narrators;

  /// Decorative colors taken from the most listened covers.
  final List<Color> dataColors;

  int get hours => totalMinutes ~/ 60;

  /// Plain-text summary used by the share sheet.
  String get shareText =>
      'My $year Wrapped: $hours hours of audiobooks, $completedCount books finished. Top genre: ${genres.isNotEmpty ? genres.first.name : topCategoryName}.';

  factory WrappedStats.from(MockRepository repo) {
    final user = repo.user;

    // Listening time
    final listened = user?.progress.values.fold<int>(0, (a, b) => a + b) ?? 0;
    final catalogue = repo.books.fold<int>(0, (a, b) => a + b.durationSeconds);
    final seconds = listened > 0 ? listened : catalogue;
    final goal = (user?.dailyGoalMinutes ?? 0) * 365;
    final finished = repo.books.where((b) {
      final done = user?.progress[b.id];
      return done != null && done >= b.durationSeconds * 0.9;
    }).length;

    // Top category by number of books
    final byCount = [for (final c in repo.categories) (c, repo.booksInCategory(c.id))]
      ..sort((a, b) => b.$2.length.compareTo(a.$2.length));
    final top = byCount.isEmpty ? null : byCount.first;

    final covers = [...?top?.$2]..sort((a, b) => b.rating.compareTo(a.rating));
    for (final book in repo.books) {
      if (covers.length >= 6) break;
      if (!covers.contains(book)) covers.add(book);
    }
    final coverBooks = covers.take(6).toList();

    // Genres by hours
    final hoursByCategory = <WrappedEntry>[
      for (final category in repo.categories)
        if (repo.booksInCategory(category.id).fold<int>(0, (a, b) => a + b.durationSeconds) case final total
            when total > 0)
          WrappedEntry(
            id: category.id,
            name: category.name,
            value: (total / 3600).round().clamp(1, 1 << 31),
            symbol: category.symbol,
          ),
    ]..sort((a, b) => b.value.compareTo(a.value));

    // Authors by number of books
    final rankedAuthors = <WrappedEntry>[
      for (final author in repo.authors)
        if (repo.booksBy(author.id).length case final count when count > 0)
          WrappedEntry(id: author.id, name: author.name, value: count, symbol: author.avatarSymbol),
    ]..sort((a, b) => b.value.compareTo(a.value));

    // Narrators by number of books
    final rankedNarrators = <WrappedEntry>[
      for (final narrator in repo.narrators)
        if (repo.booksNarratedBy(narrator.id).length case final count when count > 0)
          WrappedEntry(id: narrator.id, name: narrator.name, value: count, symbol: narrator.avatarSymbol),
    ]..sort((a, b) => b.value.compareTo(a.value));

    final palette = [for (final b in coverBooks.take(3)) hexColor(b.coverColor)];

    return WrappedStats._(
      year: DateTime.now().year,
      userSymbol: user?.avatarSymbol ?? 'person.fill',
      userImage: user?.avatarImage,
      totalMinutes: seconds > 0 ? seconds ~/ 60 : 14208,
      yearlyGoalMinutes: goal > 0 ? goal : 18000,
      completedCount: finished > 0 ? finished : (repo.books.isEmpty ? 18 : repo.books.length),
      topCategoryName: top?.$1.name ?? 'Classics',
      topCategoryCount: (top != null && top.$2.isNotEmpty) ? top.$2.length : 18,
      coverBooks: coverBooks,
      genres: hoursByCategory.isEmpty ? _fallbackGenres : hoursByCategory.take(6).toList(),
      authors: rankedAuthors.isEmpty ? _fallbackAuthors : rankedAuthors.take(7).toList(),
      narrators: rankedNarrators.isEmpty ? _fallbackNarrators : rankedNarrators.take(6).toList(),
      dataColors: palette.isEmpty ? const [Colors.purple, Colors.orange, Colors.teal] : palette,
    );
  }

  // MARK: Fallbacks (used when the repository is empty)

  static List<WrappedEntry> _entries(List<(String, int)> rows, String symbol) => [
    for (final r in rows) WrappedEntry(id: r.$1, name: r.$1, value: r.$2, symbol: symbol),
  ];

  static final _fallbackGenres = _entries(const [
    ('Fantasy', 184),
    ('Classics', 49),
    ('Sci-Fi', 30),
    ('Non-Fiction', 18),
    ('Philosophy', 16),
    ('Adventure', 2),
  ], 'book.fill');

  static final _fallbackAuthors = _entries(const [
    ('Fyodor Dostoevsky', 8),
    ('Yuval Noah Harari', 5),
    ('Frank Herbert', 4),
    ('George Orwell', 3),
    ('Ivan Goncharov', 3),
    ('J.R.R. Tolkien', 2),
    ('Leo Tolstoy', 2),
  ], 'person.fill');

  static final _fallbackNarrators = _entries(const [
    ('Marisol Quinn', 8),
    ('Theo Harlan', 5),
    ('Priya Desai', 3),
    ('Gideon Ashford', 3),
    ('Lena Okafor', 2),
    ('Nova', 1),
  ], 'person.fill');
}
