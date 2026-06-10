import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// The user's books with listening progress (content of the profile's Bookshelf tab).
class ProfileBookshelfList extends StatelessWidget {
  const ProfileBookshelfList({super.key});

  List<_ShelfItem> get _items {
    final repo = AppServices.repo;
    final books = repo.books.take(8).toList();
    return [
      for (var i = 0; i < books.length; i++)
        _ShelfItem(
          book: books[i],
          authorName: repo.author(books[i].authorId)?.name ?? '',
          listened: repo.user?.progress[books[i].id] ?? (i % 3 == 2 ? books[i].durationSeconds : i % 3 * 1800),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          _ShelfRow(item: items[i]),
          if (i < items.length - 1)
            Padding(
              padding: const EdgeInsets.only(left: 80),
              child: Container(height: 0.5, color: context.colors.border),
            ),
        ],
      ],
    );
  }
}

class _ShelfItem {
  const _ShelfItem({required this.book, required this.authorName, required this.listened});
  final Book book;
  final String authorName;
  final int listened;

  bool get isFinished => listened >= book.durationSeconds;
  double get fraction => math.min(1, listened / math.max(1, book.durationSeconds));
  int get remaining => math.max(0, book.durationSeconds - listened);
}

class _ShelfRow extends StatelessWidget {
  const _ShelfRow({required this.item});
  final _ShelfItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduced = Motion.reduced(context);
    return Pressable(
      onTap: () => Routes.book(context, item.book),
      scale: 0.98,
      child: ColoredBox(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
          child: Row(
            children: [
              BookCover.book(item.book, width: 64, radius: Radii.sm),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      item.book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.smMedium.copyWith(color: c.foreground),
                    ),
                    Text(item.authorName, style: AppType.xs.copyWith(color: c.foregroundMuted)),
                    if (item.isFinished)
                      Row(
                        spacing: Spacing.xxs,
                        children: [
                          KitIcon('checkmark', size: 12, color: c.successBright),
                          Text('Finished', style: AppType.xs.copyWith(color: c.successBright)),
                        ],
                      )
                    else ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: reduced ? 1 : 0, end: 1),
                          duration: const Duration(milliseconds: 1050),
                          curve: const Interval(0.24, 1, curve: Curves.easeInOut),
                          builder: (_, t, _) => AppProgressBar(
                            value: item.fraction * t,
                            width: 100,
                            color: c.foreground,
                            trackColor: c.fg(0.12),
                          ),
                        ),
                      ),
                      Text('${Format.short(item.remaining)} left', style: AppType.xs.copyWith(color: c.fg(0.7))),
                    ],
                  ],
                ),
              ),
              RotatedBox(quarterTurns: 1, child: KitIcon('lucide-ellipsis', size: 16, color: c.fg(0.7))),
            ],
          ),
        ),
      ),
    );
  }
}
