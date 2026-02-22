import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/repository.dart';

/// What the user is searching for.
enum ExploreScope {
  books('Books'),
  authors('Authors'),
  narrators('Narrators'),
  series('Series');

  const ExploreScope(this.title);
  final String title;
}

/// Sort orders available for book results.
enum ExploreSort {
  popular('Most Popular'),
  rating('Top Rated'),
  newest('Newest First'),
  oldest('Oldest First'),
  shortest('Shortest Duration'),
  longest('Longest Duration'),
  titleAscending('A → Z (Title)'),
  titleDescending('Z → A (Title)');

  const ExploreSort(this.title);
  final String title;
}

/// Content format filter.
enum ExploreFormat {
  both('Both'),
  audiobook('Audiobook'),
  ebook('eBook');

  const ExploreFormat(this.title);
  final String title;
}

/// Filters applied to book results.
@immutable
class ExploreFilter {
  const ExploreFilter({
    this.categoryId,
    this.language,
    this.format = ExploreFormat.both,
    this.lengthHours = lengthBounds,
    this.friendsReading = false,
    this.mostListened = false,
  });

  static const lengthBounds = RangeValues(0, 24);

  final String? categoryId;
  final String? language;
  final ExploreFormat format;
  final RangeValues lengthHours;
  final bool friendsReading;
  final bool mostListened;

  /// Number of active criteria.
  int get activeCount => [
    categoryId != null,
    language != null,
    format != ExploreFormat.both,
    lengthHours != lengthBounds,
    friendsReading,
    mostListened,
  ].where((e) => e).length;

  bool get isActive => activeCount > 0;

  ExploreFilter copyWith({
    String? Function()? categoryId,
    String? Function()? language,
    ExploreFormat? format,
    RangeValues? lengthHours,
    bool? friendsReading,
    bool? mostListened,
  }) => ExploreFilter(
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    language: language == null ? this.language : language(),
    format: format ?? this.format,
    lengthHours: lengthHours ?? this.lengthHours,
    friendsReading: friendsReading ?? this.friendsReading,
    mostListened: mostListened ?? this.mostListened,
  );

  @override
  bool operator ==(Object other) =>
      other is ExploreFilter &&
      other.categoryId == categoryId &&
      other.language == language &&
      other.format == format &&
      other.lengthHours == lengthHours &&
      other.friendsReading == friendsReading &&
      other.mostListened == mostListened;

  @override
  int get hashCode => Object.hash(categoryId, language, format, lengthHours, friendsReading, mostListened);
}

/// Local search, filter and sort over repository data.
class ExploreSearchEngine {
  const ExploreSearchEngine(this.repo);
  final MockRepository repo;

  static const _mostListenedThreshold = 1000;
  static final _maxHours = ExploreFilter.lengthBounds.end;

  bool _matches(String text, String query) => query.isEmpty || text.toLowerCase().contains(query.toLowerCase());

  List<Book> books({required String query, required ExploreFilter filter, required ExploreSort sort}) {
    final q = query.trim();
    final progress = repo.user?.progress ?? const <String, int>{};
    final result = repo.books.where((book) {
      final haystack = [
        book.title,
        book.subtitle ?? '',
        repo.author(book.authorId)?.name ?? '',
        repo.narrator(book.narratorId)?.name ?? '',
        ...book.tags,
      ];
      if (q.isNotEmpty && !haystack.any((t) => _matches(t, q))) return false;
      if (filter.categoryId != null && !book.categoryIds.contains(filter.categoryId)) return false;
      if (filter.language != null && book.language != filter.language) return false;
      final hours = book.durationSeconds / 3600;
      final upper = filter.lengthHours.end >= _maxHours ? double.infinity : filter.lengthHours.end;
      if (hours < filter.lengthHours.start || hours > upper) return false;
      if (filter.friendsReading && (progress[book.id] ?? 0) == 0) return false;
      if (filter.mostListened && book.ratingCount < _mostListenedThreshold) return false;
      return true;
    }).toList();

    int byTitle(Book a, Book b) => a.title.toLowerCase().compareTo(b.title.toLowerCase());
    switch (sort) {
      case ExploreSort.popular:
        result.sort((a, b) => b.ratingCount.compareTo(a.ratingCount));
      case ExploreSort.rating:
        result.sort((a, b) => b.rating.compareTo(a.rating));
      case ExploreSort.newest:
        result.sort((a, b) => b.releaseYear.compareTo(a.releaseYear));
      case ExploreSort.oldest:
        result.sort((a, b) => a.releaseYear.compareTo(b.releaseYear));
      case ExploreSort.shortest:
        result.sort((a, b) => a.durationSeconds.compareTo(b.durationSeconds));
      case ExploreSort.longest:
        result.sort((a, b) => b.durationSeconds.compareTo(a.durationSeconds));
      case ExploreSort.titleAscending:
        result.sort(byTitle);
      case ExploreSort.titleDescending:
        result.sort((a, b) => byTitle(b, a));
    }
    return result;
  }

  List<Author> authors(String query) => repo.authors.where((a) => _matches(a.name, query.trim())).toList();

  List<Narrator> narrators(String query) => repo.narrators.where((n) => _matches(n.name, query.trim())).toList();

  List<Series> series(String query) => repo.series.where((s) => _matches(s.title, query.trim())).toList();
}
