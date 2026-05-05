import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/main_tabs.dart';
import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../explore/explore_screen.dart';
import 'bookshelf_components.dart';
import 'bookshelf_series_view.dart';
import 'downloads_view.dart';

/// The Bookshelf tab: filterable list of the user's books, with embedded
/// Series and Downloads sections and an empty state.
class BookshelfScreen extends StatefulWidget {
  const BookshelfScreen({super.key, this.forceEmpty = false});

  /// Shows the empty state regardless of the shelf contents.
  final bool forceEmpty;

  @override
  State<BookshelfScreen> createState() => _BookshelfScreenState();
}

class _BookshelfScreenState extends State<BookshelfScreen> {
  final _repo = AppServices.repo;

  BookshelfFilter _filter = BookshelfFilter.all;
  BookshelfSort _sort = BookshelfSort.recent;
  bool _isReversed = false;
  final Set<String> _removedIds = {};
  final Set<String> _finishedIds = {'book-1984'};

  /// Switches to the Explore tab (or opens Explore when shown outside the tabs).
  void _openExplore() {
    if (!MainTabsSelect.select(AppTab.explore)) AppNav.push(context, const ExploreScreen());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.layout,
      appBar: AppBar(
        backgroundColor: c.layout,
        centerTitle: false,
        titleSpacing: Spacing.md,
        title: Text('Bookshelf', style: AppType.xlSemibold.copyWith(color: c.foreground)),
        actions: [
          BarIconButton(icon: 'envelope', size: 17, tooltip: 'Messages', onPressed: () => Routes.messages(context)),
          _BellButton(onPressed: () => Routes.notifications(context)),
          const SizedBox(width: Spacing.xs),
        ],
      ),
      body: Column(
        children: [
          if (!widget.forceEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: Spacing.md),
              child: BookshelfFilterBar(
                selection: _filter,
                onChanged: (f) {
                  HapticFeedback.selectionClick();
                  setState(() => _filter = f);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: Spacing.lg, bottom: Spacing.sm),
              child: _controlsRow(),
            ),
          ],
          Expanded(
            child: AnimatedSwitcher(
              duration: Motion.reduced(context) ? Duration.zero : const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOut,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: ScaleTransition(scale: Tween(begin: 0.98, end: 1.0).animate(a), child: child),
              ),
              child: KeyedSubtree(key: ValueKey(_filter), child: _content()),
            ),
          ),
        ],
      ),
    );
  }

  // MARK: Content

  Widget _content() {
    if (!widget.forceEmpty) {
      if (_filter == BookshelfFilter.series) return BookshelfSeriesView(onExplore: _openExplore);
      if (_filter == BookshelfFilter.downloads) return DownloadsView(onExplore: _openExplore);
    }
    final books = _visibleBooks;
    if (books.isEmpty) {
      return BookshelfEmptyState(
        message: widget.forceEmpty ? BookshelfFilter.all.emptyMessage : _filter.emptyMessage,
        onExplore: _openExplore,
      );
    }
    return ListView.builder(
      padding: EdgeInsets.only(bottom: AppNav.bottomInset(context)),
      itemCount: books.length,
      itemBuilder: (context, i) => _row(books[i], i, books.length),
    );
  }

  /// "Filter" menu (sort order) on the left, reverse-order toggle on the right.
  Widget _controlsRow() {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: SizedBox(
        height: 24,
        child: Row(
          children: [
            PopupMenuButton<BookshelfSort>(
              tooltip: 'Sort by',
              initialValue: _sort,
              position: PopupMenuPosition.under,
              color: c.elevated,
              onSelected: (s) {
                HapticFeedback.selectionClick();
                setState(() => _sort = s);
              },
              itemBuilder: (_) => [
                for (final s in BookshelfSort.values)
                  CheckedPopupMenuItem(value: s, checked: s == _sort, child: Text(s.label)),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KitIcon('icon-filter', size: 16, color: c.fg(0.9)),
                  const SizedBox(width: Spacing.xs),
                  Text('Filter', style: AppType.smMedium.copyWith(color: c.fg(0.9))),
                ],
              ),
            ),
            const Spacer(),
            Pressable(
              semanticLabel: 'Reverse order',
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() => _isReversed = !_isReversed);
              },
              child: KitIcon('icon-sort', size: 16, color: c.fg(0.9)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(Book book, int index, int count) {
    final c = context.colors;
    final finished = _finishedIds.contains(book.id);
    void openMenu() => showShelfMenu(
      context,
      preview: BookshelfPreviewCard(book: book, author: _authorName(book)),
      actions: [
        ShelfAction('Play', 'play.fill', () => AppServices.player.play(book)),
        finished
            ? ShelfAction('Mark as Unfinished', 'arrow.uturn.backward.circle', () => _toggleFinished(book))
            : ShelfAction('Mark as Finished', 'checkmark.circle', () => _toggleFinished(book)),
        ShelfAction('Remove from Shelf', 'trash', () => _remove(book), destructive: true),
      ],
    );
    return Appear(
      key: ValueKey('${book.id}-$_sort-$_isReversed'),
      delay: Duration(milliseconds: (index * 40).clamp(0, 400)),
      child: Dismissible(
        key: ValueKey('dismiss-${book.id}'),
        background: ShelfSwipeBackground(
          label: finished ? 'Unfinished' : 'Finished',
          icon: 'checkmark.circle',
          color: c.success,
          leading: true,
        ),
        secondaryBackground: ShelfSwipeBackground(label: 'Remove', icon: 'trash', color: c.destructive, leading: false),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            _toggleFinished(book);
            return false;
          }
          return true;
        },
        onDismissed: (_) => _remove(book),
        child: GestureDetector(
          onLongPress: openMenu,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
            child: BookshelfRow(
              book: book,
              author: _authorName(book),
              status: _status(book),
              showsDivider: index < count - 1,
              onTap: () => Routes.book(context, book),
              onMore: openMenu,
            ),
          ),
        ),
      ),
    );
  }

  // MARK: Data

  List<Book> get _visibleBooks {
    if (widget.forceEmpty) return const [];
    final filtered = _repo.books.where((b) => !_removedIds.contains(b.id)).where((book) {
      return switch (_status(book)) {
        ShelfFresh() => _filter == BookshelfFilter.all,
        ShelfInProgress() => _filter == BookshelfFilter.all || _filter == BookshelfFilter.started,
        ShelfFinished() => _filter == BookshelfFilter.all || _filter == BookshelfFilter.finished,
      };
    }).toList();
    switch (_sort) {
      case BookshelfSort.recent:
        filtered.sort((a, b) => _listened(b).compareTo(_listened(a)));
      case BookshelfSort.title:
        filtered.sort((a, b) => a.title.compareTo(b.title));
      case BookshelfSort.author:
        filtered.sort((a, b) => _authorName(a).compareTo(_authorName(b)));
      case BookshelfSort.duration:
        filtered.sort((a, b) => b.durationSeconds.compareTo(a.durationSeconds));
    }
    return _isReversed ? filtered.reversed.toList() : filtered;
  }

  int _listened(Book book) => _repo.user?.progress[book.id] ?? 0;
  String _authorName(Book book) => _repo.author(book.authorId)?.name ?? '';

  ShelfStatus _status(Book book) =>
      ShelfStatus.of(book, listened: _listened(book), isFinished: _finishedIds.contains(book.id));

  void _remove(Book book) => setState(() => _removedIds.add(book.id));

  void _toggleFinished(Book book) {
    HapticFeedback.mediumImpact();
    setState(() {
      if (!_finishedIds.remove(book.id)) _finishedIds.add(book.id);
    });
  }
}

/// Bell toolbar button with the unread dot.
class _BellButton extends StatelessWidget {
  const _BellButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      BarIconButton(icon: 'bell', size: 17, tooltip: 'Notifications', onPressed: onPressed),
      Positioned(
        top: 12,
        right: 14,
        child: IgnorePointer(
          child: Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(shape: BoxShape.circle, color: context.colors.destructive),
          ),
        ),
      ),
    ],
  );
}
