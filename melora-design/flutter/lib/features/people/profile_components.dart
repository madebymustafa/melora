import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/routes.dart';
import '../../core/models.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

// Shared building blocks for profile-style screens (authors, narrators and
// the "Show All" book lists).

/// Outlined capsule tag, e.g. "24.1k Followers".
class ProfileTag extends StatelessWidget {
  const ProfileTag({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: c.elevated,
        shape: StadiumBorder(side: BorderSide(color: c.border, width: 1)),
      ),
      child: DefaultTextStyle.merge(style: AppType.xsMedium, child: child),
    );
  }
}

/// Follow / Following pill used in the app bar of person profiles.
class FollowButton extends StatelessWidget {
  const FollowButton({super.key, required this.isFollowing, required this.onChanged});
  final bool isFollowing;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = isFollowing ? c.foreground : c.primaryForeground;
    return Pressable(
      onTap: () {
        HapticFeedback.lightImpact();
        onChanged(!isFollowing);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Motion.pop,
        decoration: ShapeDecoration(shape: const StadiumBorder(), color: isFollowing ? c.fg(0.1) : c.primary),
        child: _content(fg),
      ),
    );
  }

  Widget _content(Color fg) => Container(
    height: 34,
    padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isFollowing) ...[KitIcon('icon-plus', size: 14, color: fg), const SizedBox(width: Spacing.xs)],
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            isFollowing ? 'Following' : 'Follow',
            key: ValueKey(isFollowing),
            style: AppType.baseMedium.copyWith(color: fg),
          ),
        ),
      ],
    ),
  );
}

/// Book row: cover, title, a caption line, duration and an optional favorite heart.
class ProfileBookRow extends StatelessWidget {
  const ProfileBookRow({
    super.key,
    required this.book,
    required this.caption,
    this.index,
    this.isFavorite,
    this.showsDivider = true,
  });

  final Book book;
  final String caption;
  final int? index;

  /// When set, a heart is shown at the trailing edge.
  final bool? isFavorite;
  final bool showsDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: Row(
        children: [
          if (index != null) ...[
            SizedBox(
              width: 20,
              child: Text('$index', style: AppType.baseMedium.copyWith(color: c.foregroundMuted)),
            ),
            const SizedBox(width: Spacing.md),
          ],
          BookCover.book(book, width: 64),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.smMedium.copyWith(color: c.foreground),
                      ),
                    ),
                    if (isFavorite != null) ...[
                      const SizedBox(width: Spacing.md),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                        child: KitIcon(
                          isFavorite! ? 'icon-heart-filled' : 'icon-heart',
                          key: ValueKey(isFavorite),
                          size: 16,
                          color: isFavorite! ? c.destructive : c.fg(0.7),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: Spacing.xxs),
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.xs.copyWith(color: c.fg(0.7)),
                ),
                const SizedBox(height: Spacing.xxs),
                Text(Format.short(book.durationSeconds), style: AppType.xs.copyWith(color: c.fg(0.6))),
              ],
            ),
          ),
        ],
      ),
    );
    return _InsetDivider(inset: index == null ? 80 : 100, show: showsDivider, child: content);
  }
}

/// Vertical list of tappable book rows with a staggered entrance.
/// Tapping a row opens the book.
class ProfileBookList extends StatelessWidget {
  const ProfileBookList({
    super.key,
    required this.books,
    required this.caption,
    this.showsIndex = false,
    this.favorites,
    this.onToggleFavorite,
    this.onSelect,
  });

  final List<Book> books;
  final String Function(Book) caption;
  final bool showsIndex;

  /// Optional favorite state; tapping the trailing heart calls [onToggleFavorite].
  final Set<String>? favorites;
  final ValueChanged<Book>? onToggleFavorite;
  final ValueChanged<Book>? onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < books.length; i++)
          Appear(
            key: ValueKey(books[i].id),
            delay: Duration(milliseconds: (i * Motion.stagger.inMilliseconds).clamp(0, 500)),
            child: _row(context, i),
          ),
      ],
    );
  }

  Widget _row(BuildContext context, int i) {
    final book = books[i];
    final row = Pressable(
      onTap: () {
        onSelect?.call(book);
        Routes.book(context, book);
      },
      child: ProfileBookRow(
        book: book,
        caption: caption(book),
        index: showsIndex ? i + 1 : null,
        isFavorite: favorites?.contains(book.id),
        showsDivider: i < books.length - 1,
      ),
    );
    if (favorites == null) return row;
    return Stack(
      children: [
        row,
        Positioned(
          top: 0,
          right: 0,
          child: Semantics(
            button: true,
            label: 'Favorite',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                onToggleFavorite?.call(book);
              },
              child: const SizedBox(width: 44, height: 44),
            ),
          ),
        ),
      ],
    );
  }
}

/// Hairline at the bottom of a row, inset from the leading edge.
class _InsetDivider extends StatelessWidget {
  const _InsetDivider({required this.child, required this.inset, required this.show});
  final Widget child;
  final double inset;
  final bool show;

  @override
  Widget build(BuildContext context) {
    if (!show) return child;
    return Stack(
      children: [
        child,
        Positioned(
          left: inset,
          right: 0,
          bottom: 0,
          child: Container(height: 0.5, color: context.colors.border),
        ),
      ],
    );
  }
}
