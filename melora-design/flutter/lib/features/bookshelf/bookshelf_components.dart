import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/nav.dart';
import '../../core/models.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

// MARK: - Filter

/// Top-level filters shown in the Bookshelf segmented control.
enum BookshelfFilter {
  all('All', "You don't have any books yet"),
  started('Started', "You haven't started a book yet"),
  finished('Finished', 'No finished books yet'),
  series('Series', 'No series on your shelf yet'),
  downloads('Downloads', 'Nothing downloaded yet');

  const BookshelfFilter(this.title, this.emptyMessage);
  final String title;

  /// Message shown by the empty state when this filter has no books.
  final String emptyMessage;
}

/// Sort orders offered by the sort menu.
enum BookshelfSort {
  recent('Recently Added'),
  title('Title'),
  author('Author'),
  duration('Duration');

  const BookshelfSort(this.label);
  final String label;
}

// MARK: - Filter bar

/// Native segmented control for the top-level shelf filters, with a smaller
/// type size so all five options stay visible.
class BookshelfFilterBar extends StatelessWidget {
  const BookshelfFilterBar({super.key, required this.selection, required this.onChanged});
  final BookshelfFilter selection;
  final ValueChanged<BookshelfFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.segmentedButtonTheme.style ?? const ButtonStyle();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: Theme(
        data: theme.copyWith(
          segmentedButtonTheme: SegmentedButtonThemeData(
            style: base.copyWith(
              textStyle: WidgetStatePropertyAll(AppType.xsMedium),
              padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ),
        child: AppSegmented<BookshelfFilter>(
          segments: {for (final f in BookshelfFilter.values) f: f.title},
          value: selection,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// MARK: - Status

/// Listening state of a book on the shelf.
sealed class ShelfStatus {
  const ShelfStatus();

  factory ShelfStatus.of(Book book, {required int listened, required bool isFinished}) {
    if (isFinished) return const ShelfFinished();
    if (listened > 0) {
      final total = book.durationSeconds < 1 ? 1 : book.durationSeconds;
      return ShelfInProgress(listened / total, (book.durationSeconds - listened).clamp(0, book.durationSeconds));
    }
    return const ShelfFresh();
  }
}

class ShelfFresh extends ShelfStatus {
  const ShelfFresh();
}

class ShelfInProgress extends ShelfStatus {
  const ShelfInProgress(this.fraction, this.secondsLeft);
  final double fraction;
  final int secondsLeft;
}

class ShelfFinished extends ShelfStatus {
  const ShelfFinished();
}

// MARK: - Rows

/// Caption lines under a book title: duration, progress or finished state.
class BookshelfStatusLines extends StatelessWidget {
  const BookshelfStatusLines({super.key, required this.book, required this.status});
  final Book book;
  final ShelfStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return switch (status) {
      ShelfFresh() => Text(Format.short(book.durationSeconds), style: AppType.xs.copyWith(color: c.fg(0.6))),
      ShelfInProgress(:final fraction, :final secondsLeft) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExploreProgressBar(fraction: fraction),
          const SizedBox(height: Spacing.xxs),
          Text('${Format.short(secondsLeft)} left', style: AppType.xs.copyWith(color: c.fg(0.6))),
        ],
      ),
      ShelfFinished() => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KitIcon('icon-check', size: 12, color: c.successBright),
          const SizedBox(width: Spacing.xxs),
          Text('Finished', style: AppType.xsMedium.copyWith(color: c.successBright)),
        ],
      ),
    };
  }
}

/// A list row: cover, title, author and listening status.
class BookshelfRow extends StatelessWidget {
  const BookshelfRow({
    super.key,
    required this.book,
    required this.author,
    required this.status,
    this.showsDivider = true,
    this.trailing,
    this.onTap,
    this.onMore,
  });

  final Book book;
  final String author;
  final ShelfStatus status;
  final bool showsDivider;

  /// Trailing control shown on the title line; the "more" glyph when `null`.
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Opens the row's actions from the "more" glyph.
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExploreRow(
      showsDivider: showsDivider,
      onTap: onTap,
      leading: BookCover.book(book, width: 64),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                book.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.smMedium.copyWith(color: c.fg(0.9)),
              ),
            ),
            const SizedBox(width: Spacing.md),
            trailing ??
                (onMore == null
                    ? const ExploreMoreIcon(size: 18)
                    : Pressable(onTap: onMore, semanticLabel: 'More', child: const ExploreMoreIcon(size: 18))),
          ],
        ),
        Text(
          author,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppType.sm.copyWith(color: c.fg(0.7)),
        ),
        BookshelfStatusLines(book: book, status: status),
      ],
    );
  }
}

/// Context-menu preview card for a book.
class BookshelfPreviewCard extends StatelessWidget {
  const BookshelfPreviewCard({super.key, required this.book, required this.author});
  final Book book;
  final String author;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 272,
      padding: const EdgeInsets.all(Spacing.md),
      color: c.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          BookCover.book(book, width: 240, radius: Radii.md),
          const SizedBox(height: Spacing.sm),
          Text(
            book.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppType.xlSemibold.copyWith(color: c.foreground),
          ),
          const SizedBox(height: Spacing.sm),
          Text(author, style: AppType.base.copyWith(color: c.foregroundMuted)),
          const SizedBox(height: Spacing.sm),
          RatingLabel(rating: book.rating, count: book.ratingCount),
        ],
      ),
    );
  }
}

/// "Series" capsule drawn over a cover on frosted material.
class SeriesTag extends StatelessWidget {
  const SeriesTag({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: Container(
        height: 20,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: Colors.black.withValues(alpha: 0.25),
          shape: StadiumBorder(side: BorderSide(color: Colors.white.withValues(alpha: 0.2), width: 0.5)),
        ),
        child: const Text(
          'Series',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white, height: 1),
        ),
      ),
    ),
  );
}

// MARK: - Empty state

/// Illustration, message and CTA shown when a filter yields no books.
class BookshelfEmptyState extends StatelessWidget {
  const BookshelfEmptyState({super.key, this.message = "You don't have any books yet", required this.onExplore});
  final String message;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, AppNav.bottomInset(context)),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Appear(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 28),
                  child: ExploreEmptyIllustration(frontIcon: 'icon-bookshelf'),
                ),
              ),
              Appear(
                delay: const Duration(milliseconds: 100),
                child: Column(
                  children: [
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: AppType.baseMedium.copyWith(color: c.fg(0.9)),
                    ),
                    const SizedBox(height: Spacing.xxs),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: Text(
                        'Add your first one by searching or exploring the library.',
                        textAlign: TextAlign.center,
                        style: AppType.xs.copyWith(color: c.foregroundMuted),
                      ),
                    ),
                  ],
                ),
              ),
              Appear(
                delay: const Duration(milliseconds: 200),
                child: Padding(
                  padding: const EdgeInsets.only(top: Spacing.lg + Spacing.xs),
                  child: ExplorePillButton('Explore Library', onPressed: onExplore),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// MARK: - Row actions

/// One entry of a row's action menu.
class ShelfAction {
  const ShelfAction(this.label, this.icon, this.onSelected, {this.destructive = false});
  final String label;

  /// Symbol name for [KitIcon].
  final String icon;
  final VoidCallback onSelected;
  final bool destructive;
}

/// Shows a book's actions with a preview card above them (long press or the
/// "more" glyph): an action sheet on iOS, a bottom sheet on Android.
Future<void> showShelfMenu(BuildContext context, {required Widget preview, required List<ShelfAction> actions}) async {
  final c = context.colors;
  final previewBox = ClipRRect(borderRadius: BorderRadius.circular(Radii.md), child: preview);
  ShelfAction? chosen;
  if (context.isCupertino) {
    await showCupertinoModalPopup<void>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => CupertinoActionSheet(
        message: Center(child: previewBox),
        actions: [
          for (final a in actions)
            CupertinoActionSheetAction(
              isDestructiveAction: a.destructive,
              onPressed: () {
                chosen = a;
                Navigator.of(ctx).pop();
              },
              child: Text(a.label),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
      ),
    );
  } else {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              previewBox,
              const SizedBox(height: Spacing.xs),
              for (final a in actions)
                ListTile(
                  leading: KitIcon(a.icon, size: 20, color: a.destructive ? c.destructive : c.foreground),
                  title: Text(
                    a.label,
                    style: AppType.base.copyWith(color: a.destructive ? c.destructive : c.foreground),
                  ),
                  onTap: () {
                    chosen = a;
                    Navigator.of(ctx).pop();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
  chosen?.onSelected();
}

/// Swipe background for a shelf row action.
class ShelfSwipeBackground extends StatelessWidget {
  const ShelfSwipeBackground({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.leading,
  });
  final String label;
  final String icon;
  final Color color;
  final bool leading;

  @override
  Widget build(BuildContext context) => Container(
    color: color,
    alignment: leading ? Alignment.centerLeft : Alignment.centerRight,
    padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        KitIcon(icon, size: 20, color: Colors.white),
        const SizedBox(height: Spacing.xxs),
        Text(label, style: AppType.xsMedium.copyWith(color: Colors.white)),
      ],
    ),
  );
}
