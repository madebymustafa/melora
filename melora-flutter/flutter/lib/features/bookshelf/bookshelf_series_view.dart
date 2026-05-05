import 'package:flutter/material.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'bookshelf_components.dart';

/// The Series section of the Bookshelf: one row per series with stacked covers.
class BookshelfSeriesView extends StatefulWidget {
  const BookshelfSeriesView({super.key, required this.onExplore});
  final VoidCallback onExplore;

  @override
  State<BookshelfSeriesView> createState() => _BookshelfSeriesViewState();
}

class _BookshelfSeriesViewState extends State<BookshelfSeriesView> {
  final _repo = AppServices.repo;
  final Set<String> _removedIds = {};

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final s in _repo.series)
        if (!_removedIds.contains(s.id) && _repo.booksByIds(s.bookIds).isNotEmpty) s,
    ];
    if (items.isEmpty) {
      return BookshelfEmptyState(message: BookshelfFilter.series.emptyMessage, onExplore: widget.onExplore);
    }
    return ListView.builder(
      padding: EdgeInsets.only(bottom: AppNav.bottomInset(context)),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final series = items[index];
        final books = _repo.booksByIds(series.bookIds);
        final first = books.first;
        final author = _repo.author(first.authorId)?.name ?? '';
        void openMenu() => showShelfMenu(
          context,
          preview: BookshelfPreviewCard(book: first, author: author),
          actions: [
            ShelfAction('Play First Book', 'play.fill', () => AppServices.player.play(first)),
            ShelfAction('Remove Series', 'trash', () => _remove(series), destructive: true),
          ],
        );
        return Appear(
          key: ValueKey(series.id),
          delay: Duration(milliseconds: (index * 60).clamp(0, 400)),
          child: Dismissible(
            key: ValueKey('dismiss-${series.id}'),
            direction: DismissDirection.endToStart,
            background: ShelfSwipeBackground(
              label: 'Remove',
              icon: 'trash',
              color: context.colors.destructive,
              leading: false,
            ),
            onDismissed: (_) => _remove(series),
            child: GestureDetector(
              onLongPress: openMenu,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                child: _SeriesRow(
                  series: series,
                  books: books,
                  author: author,
                  showsDivider: index < items.length - 1,
                  onTap: () => Routes.series(context, series),
                  onMore: openMenu,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _remove(Series series) => setState(() => _removedIds.add(series.id));
}

/// A series row: stacked covers with a "Series" tag, author and total length.
class _SeriesRow extends StatelessWidget {
  const _SeriesRow({
    required this.series,
    required this.books,
    required this.author,
    required this.showsDivider,
    required this.onTap,
    required this.onMore,
  });

  final Series series;
  final List<Book> books;
  final String author;
  final bool showsDivider;
  final VoidCallback onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final total = books.fold<int>(0, (sum, b) => sum + b.durationSeconds);
    return ExploreRow(
      showsDivider: showsDivider,
      onTap: onTap,
      leading: SizedBox(
        width: 72,
        height: 64,
        child: Stack(
          children: [
            if (books.length > 1)
              Positioned(left: 8, top: 0, child: Opacity(opacity: 0.6, child: BookCover.book(books[1], width: 64))),
            BookCover.book(books[0], width: 64),
            const Positioned(
              left: 0,
              width: 64,
              bottom: Spacing.xxs,
              child: Center(child: SeriesTag()),
            ),
          ],
        ),
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                series.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.smMedium.copyWith(color: c.fg(0.9)),
              ),
            ),
            const SizedBox(width: Spacing.md),
            Pressable(onTap: onMore, semanticLabel: 'More', child: const ExploreMoreIcon(size: 18)),
          ],
        ),
        Text(
          author,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppType.sm.copyWith(color: c.fg(0.7)),
        ),
        Text(Format.short(total), style: AppType.xs.copyWith(color: c.fg(0.6))),
      ],
    );
  }
}
