import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/glass.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../notifications/notifications_screen.dart';
import 'home_cards.dart';
import 'home_shelf_items.dart';

/// Home tab, laid out exactly like the design: navigation row, week goals,
/// Wrapped entry, editor's pick card, then the shelves in design order.
///
/// Book order, progress and the "Book of the Week" placement are mock data
/// (`_HomeSection.design`); swap them for your own recommendation feed.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Duration _ms(num v) => Duration(milliseconds: v.round());

  @override
  Widget build(BuildContext context) {
    final repo = AppServices.repo;
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: MediaQuery.paddingOf(context).top,
          bottom: Spacing.md + AppNav.bottomInset(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Appear(child: _navigation(context)),
            const SizedBox(height: Spacing.md),
            Appear(
              delay: _ms(50),
              child: WeekGoals(books: repo.books),
            ),
            const SizedBox(height: Spacing.md),
            Appear(
              delay: _ms(80),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                child: WrappedBanner(
                  books: repo.booksByIds(const ['book-oblomov', 'book-dune', 'book-1984']),
                  onTap: () => Routes.wrapped(context),
                ),
              ),
            ),
            const SizedBox(height: Spacing.md),
            Appear(
              delay: _ms(100),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                child: EditorsPickCard(
                  books: repo.booksByIds(const [
                    'book-sapiens',
                    'book-the-antidote-for-everything',
                    'book-the-burning-island',
                  ]),
                ),
              ),
            ),
            const SizedBox(height: Spacing.md),
            for (var i = 0; i < _HomeSection.design.length; i++) ...[
              if (i > 0) const SizedBox(height: 44),
              Appear(delay: _ms(math.min(150 + i * 40, 400)), child: _section(context, _HomeSection.design[i])),
            ],
          ],
        ),
      ),
    );
  }

  // MARK: Navigation row

  /// Avatar on the left, mail and bell on the right (56 pt row).
  Widget _navigation(BuildContext context) {
    final c = context.colors;
    final user = AppServices.repo.user;
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: Row(
        children: [
          Container(
            foregroundDecoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.background, width: 2),
            ),
            child: Avatar(image: user?.avatarImage, symbol: user?.avatarSymbol ?? 'person.fill', size: 32),
          ),
          const Spacer(),
          // Mail and bell share one glass capsule.
          Glass(
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Pressable(
                    onTap: () => Routes.messages(context),
                    semanticLabel: 'Messages',
                    child: KitIcon('envelope', size: 20, color: c.foreground),
                  ),
                  const SizedBox(width: Spacing.md),
                  Pressable(
                    onTap: () => _showNotifications(context),
                    semanticLabel: 'Notifications',
                    child: SizedBox.square(
                      dimension: 20,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          KitIcon('bell', size: 20, color: c.foreground),
                          Positioned(
                            top: -1,
                            right: -1,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: c.destructive),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Notifications open as a sheet; opening a book closes it first.
  void _showNotifications(BuildContext context) {
    showAppSheet<void>(
      context,
      expand: true,
      builder: (sheet) => NotificationsScreen(
        onClose: () => Navigator.of(sheet).pop(),
        onSelectBook: (book) {
          Navigator.of(sheet).pop();
          Routes.book(context, book);
        },
      ),
    );
  }

  // MARK: Sections

  Widget _section(BuildContext context, _HomeSection section) {
    final repo = AppServices.repo;
    switch (section.kind) {
      case _Kind.categories:
        return HomeCategoryGrid(names: section.names);
      case _Kind.featured:
        final book = repo.book(section.bookIds.first);
        if (book == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeSectionHeader(title: section.title, subtitle: section.subtitle),
              const SizedBox(height: Spacing.sm),
              FeaturedBookCard(book: book),
            ],
          ),
        );
      case _Kind.progress:
      case _Kind.ranked:
      case _Kind.cover:
        final books = [
          for (final (i, id) in section.bookIds.indexed)
            if (repo.book(id) case final book?) (i, book),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
              child: Pressable(
                onTap: () => Routes.bookList(context, section.title, section.bookIds),
                scale: 0.98,
                child: HomeSectionHeader(title: section.title, subtitle: section.subtitle),
              ),
            ),
            const SizedBox(height: Spacing.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var j = 0; j < books.length; j++) ...[
                    if (j > 0) const SizedBox(width: Spacing.md),
                    Pressable(
                      onTap: () => Routes.book(context, books[j].$2),
                      child: _item(section, books[j].$2, books[j].$1),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
    }
  }

  Widget _item(_HomeSection section, Book book, int index) => switch (section.kind) {
    _Kind.progress => KeepListeningItem(
      book: book,
      fraction: _HomeSection.progress[index % _HomeSection.progress.length],
    ),
    _Kind.ranked => RankedItem(book: book, rank: index + 1),
    _ => CoverItem(book: book),
  };
}

// MARK: - Section data

enum _Kind { progress, ranked, featured, categories, cover }

/// One block of the home feed, in design order.
class _HomeSection {
  const _HomeSection(this.title, this.kind, {this.subtitle, this.bookIds = const [], this.names = const []});
  final String title;
  final String? subtitle;
  final _Kind kind;
  final List<String> bookIds;
  final List<String> names;

  /// Listening progress of the "Keep Listening" items.
  static const progress = [0.18, 0.62, 0.87, 0.05, 0.92, 0.88, 0.56];

  static const design = <_HomeSection>[
    _HomeSection(
      'Keep Listening',
      _Kind.progress,
      bookIds: [
        'book-ikigai', 'book-the-lord-of-the-rings', 'book-1984', 'book-the-art-of-war', //
        'book-oblomov', 'book-happy-you-know-it', 'book-the-queen-of-hearts',
      ],
    ),
    _HomeSection(
      'Trending Now',
      _Kind.ranked,
      bookIds: [
        'book-sapiens', 'book-dune', 'book-the-queen-of-hearts', 'book-oblomov', 'book-1984', //
      ],
    ),
    _HomeSection('Book of the Week', _Kind.featured, bookIds: ['book-oblomov']),
    _HomeSection(
      'Categories',
      _Kind.categories,
      names: [
        'Non-fiction', 'Classics', 'Mystery & Crime', 'Psychology', 'Fantasy', 'Historical Fiction', //
      ],
    ),
    _HomeSection(
      "Editor's Pick",
      _Kind.cover,
      bookIds: [
        'book-the-queen-of-hearts', 'book-the-lord-of-the-rings', 'book-the-art-of-war', //
        'book-sapiens', 'book-ikigai', 'book-dune',
      ],
    ),
    _HomeSection(
      'Just for You',
      _Kind.cover,
      bookIds: [
        'book-dune', 'book-1984', 'book-the-art-of-war', 'book-oblomov', 'book-ikigai', //
        'book-the-lord-of-the-rings',
      ],
    ),
    _HomeSection('Coming Next Week', _Kind.featured, bookIds: ['book-dune']),
    _HomeSection(
      'Book of the Week',
      _Kind.cover,
      bookIds: [
        'book-the-art-of-war', 'book-sapiens', 'book-dune', 'book-the-queen-of-hearts', 'book-1984', //
        'book-ikigai',
      ],
    ),
    _HomeSection(
      'Because You Finished',
      _Kind.cover,
      subtitle: 'Dune - Part Two',
      bookIds: [
        'book-1984', 'book-the-lord-of-the-rings', 'book-ikigai', 'book-happy-you-know-it', 'book-oblomov', //
      ],
    ),
    _HomeSection(
      'You Might Also Like',
      _Kind.cover,
      bookIds: [
        'book-dune', 'book-happy-you-know-it', 'book-the-art-of-war', 'book-the-queen-of-hearts', //
        'book-oblomov',
      ],
    ),
    _HomeSection(
      'Discover New Reads',
      _Kind.cover,
      bookIds: [
        'book-the-queen-of-hearts', 'book-the-art-of-war', 'book-sapiens', 'book-ikigai', //
        'book-the-burning-island',
      ],
    ),
    _HomeSection(
      'Short Reads (Under 3 Hours)',
      _Kind.cover,
      bookIds: [
        'book-the-burning-island', 'book-the-antidote-for-everything', 'book-sapiens', 'book-1984', //
      ],
    ),
  ];
}
