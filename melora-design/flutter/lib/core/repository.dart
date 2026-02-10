import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

/// Loads the bundled mock data and exposes simple lookups.
///
/// This is the single data source for the whole app (`AppServices.repo`).
/// To connect a real backend, keep this API and replace the loading code
/// with network calls.
class MockRepository {
  List<Book> books = const [];
  List<Author> authors = const [];
  List<Narrator> narrators = const [];
  List<Series> series = const [];
  List<Category> categories = const [];
  List<Review> reviews = const [];
  List<Shelf> shelves = const [];
  UserProfile? user;

  Future<void> load({AssetBundle? bundle}) async {
    final b = bundle ?? rootBundle;
    Future<dynamic> read(String name) async => jsonDecode(await b.loadString('assets/mock-data/$name.json'));
    List<T> list<T>(dynamic json, T Function(Map<String, dynamic>) f) => [
      for (final e in json as List) f(e as Map<String, dynamic>),
    ];

    books = list(await read('books'), Book.fromJson);
    authors = list(await read('authors'), Author.fromJson);
    narrators = list(await read('narrators'), Narrator.fromJson);
    series = list(await read('series'), Series.fromJson);
    categories = list(await read('categories'), Category.fromJson);
    reviews = list(await read('reviews'), Review.fromJson);
    shelves = list(await read('shelves'), Shelf.fromJson);
    user = UserProfile.fromJson(await read('user'));
  }

  // MARK: Lookups

  Book? book(String id) => _first(books, (b) => b.id == id);
  Author? author(String id) => _first(authors, (a) => a.id == id);
  Narrator? narrator(String id) => _first(narrators, (n) => n.id == id);
  Category? category(String id) => _first(categories, (c) => c.id == id);
  Series? seriesById(String id) => _first(series, (s) => s.id == id);
  Shelf? shelf(String id) => _first(shelves, (s) => s.id == id);
  List<Book> booksIn(Shelf shelf) => [for (final id in shelf.bookIds) ?book(id)];
  List<Book> booksByIds(Iterable<String> ids) => [for (final id in ids) ?book(id)];
  List<Book> booksBy(String authorId) => books.where((b) => b.authorId == authorId).toList();
  List<Book> booksNarratedBy(String narratorId) => books.where((b) => b.narratorId == narratorId).toList();
  List<Book> booksInCategory(String id) => books.where((b) => b.categoryIds.contains(id)).toList();
  List<Review> reviewsFor(String bookId) => reviews.where((r) => r.bookId == bookId).toList();
  Series? seriesOf(Book book) => _first(series, (s) => s.bookIds.contains(book.id));

  /// Book Dune is used as the sample for many single-book screens.
  Book get sampleBook => book('book-dune') ?? books.first;

  static T? _first<T>(List<T> list, bool Function(T) test) {
    for (final e in list) {
      if (test(e)) return e;
    }
    return null;
  }
}
