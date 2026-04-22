import 'package:flutter/material.dart';

import '../core/models.dart';
import '../core/services.dart';
import '../design/controls.dart';
import '../features/ai_chat/ai_chat_models.dart';
import '../features/ai_chat/ask_author_screen.dart';
import '../features/ai_chat/character_chat_screen.dart';
import '../features/ai_chat/meet_characters_screen.dart';
import '../features/book_detail/book_detail_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/categories/category_detail_screen.dart';
import '../features/gift/gift_screen.dart';
import '../features/home/book_list_screen.dart';
import '../features/messages/messages_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/people/author_profile_screen.dart';
import '../features/people/narrator_profile_screen.dart';
import '../features/player/player_screen.dart';
import '../features/premium/get_premium_screen.dart';
import '../features/reviews/rating_reviews_screen.dart';
import '../features/reviews/write_review_flow_screen.dart';
import '../features/series/series_detail_screen.dart';
import '../features/wrapped/wrapped_screen.dart';
import 'nav.dart';

// App-wide destinations. Any screen can open a book, person, series or
// category from anywhere; feature-internal screens are pushed with `AppNav`.

class Routes {
  /// Opening a book: books that belong to a series open the full-screen
  /// series page first (its Listen button continues to the book detail);
  /// others open the book detail directly.
  static void book(BuildContext context, Book book) {
    final series = AppServices.repo.seriesOf(book);
    if (series != null) {
      AppNav.push(context, SeriesDetailScreen(series: series));
    } else {
      AppNav.push(context, BookDetailScreen(book: book));
    }
  }

  /// Always the book detail, even for books in a series.
  static void bookDetail(BuildContext context, Book book) => AppNav.push(context, BookDetailScreen(book: book));

  static void author(BuildContext context, Author author) => AppNav.push(context, AuthorProfileScreen(author: author));

  static void narrator(BuildContext context, Narrator narrator) =>
      AppNav.push(context, NarratorProfileScreen(narrator: narrator));

  static void series(BuildContext context, Series series) => AppNav.push(context, SeriesDetailScreen(series: series));

  static void categories(BuildContext context) => AppNav.push(context, const CategoriesScreen());

  static void category(BuildContext context, Category category) =>
      AppNav.push(context, CategoryDetailScreen(category: category));

  static void reviews(BuildContext context, Book book) => AppNav.push(context, RatingReviewsScreen(book: book));

  /// Write-a-review flow (full screen). Completes with `true` when submitted.
  static Future<bool?> writeReview(BuildContext context, Book book) {
    var submitted = false;
    return AppNav.present<bool>(
      context,
      Builder(
        builder: (ctx) => WriteReviewFlowScreen(
          book: book,
          onSubmit: (_) => submitted = true,
          onFinish: () => Navigator.of(ctx).pop(submitted),
        ),
      ),
    );
  }

  static void characters(BuildContext context, Book book) =>
      AppNav.push(context, MeetCharactersScreen(book: book), hideBars: true);

  static void askAuthor(BuildContext context, Book book) =>
      AppNav.push(context, AskAuthorScreen(book: book), hideBars: true);

  /// Chat with one character of a book.
  static void characterChat(BuildContext context, Book book, AIPersona persona) =>
      AppNav.push(context, CharacterChatScreen(book: book, character: persona), hideBars: true);

  /// "Show All" list for a shelf.
  static void bookList(BuildContext context, String title, List<String> bookIds) =>
      AppNav.push(context, BookListScreen(title: title, bookIds: bookIds));

  static void messages(BuildContext context) => AppNav.push(context, const MessagesScreen());

  static void notifications(BuildContext context) => AppNav.push(context, const NotificationsScreen());

  /// Full-screen player for the current book.
  static Future<void> player(BuildContext context) async {
    final player = AppServices.player;
    if (player.book == null || player.isExpanded) return;
    player.setExpanded(true);
    await AppNav.present(context, const PlayerScreen());
    player.setExpanded(false);
  }

  /// Starts [book] and opens the full-screen player.
  static Future<void> listen(BuildContext context, Book book) async {
    await AppServices.player.play(book);
    if (context.mounted) await player(context);
  }

  static void premium(BuildContext context) => AppNav.present(
    context,
    Builder(
      builder: (ctx) =>
          GetPremiumScreen(onPurchase: () => Navigator.of(ctx).pop(), onClose: () => Navigator.of(ctx).pop()),
    ),
  );

  static void wrapped(BuildContext context) => AppNav.present(context, const WrappedScreen());

  static void gift(BuildContext context, [Book? book]) =>
      showAppSheet(context, expand: true, builder: (_) => GiftScreen(book: book));
}
