import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// Lists the books of one category with progress and a follow toggle.
class CategoryDetailScreen extends StatefulWidget {
  const CategoryDetailScreen({super.key, required this.category});
  final Category category;

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  bool _isFollowing = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final repo = AppServices.repo;
    final books = repo.booksInCategory(widget.category.id);
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        title: Text(widget.category.name),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: Spacing.xs),
            child: Pressable(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _isFollowing = !_isFollowing);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.xs, vertical: Spacing.xs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    KitIcon(_isFollowing ? 'checkmark' : 'plus', size: 16, color: c.foreground),
                    const SizedBox(width: Spacing.xs),
                    Text(
                      _isFollowing ? 'Following' : 'Follow',
                      style: AppType.baseMedium.copyWith(color: c.foreground),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator.adaptive(
        onRefresh: () => Future.delayed(const Duration(seconds: 1)),
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, AppNav.bottomInset(context)),
          itemCount: books.length,
          itemBuilder: (context, index) {
            final book = books[index];
            return Appear(
              delay: Duration(milliseconds: (index * 50).clamp(0, 400)),
              child: Column(
                children: [
                  Pressable(
                    onTap: () => Routes.book(context, book),
                    child: _CategoryBookRow(
                      book: book,
                      authorName: repo.author(book.authorId)?.name ?? '',
                      listened: repo.user?.progress[book.id] ?? 0,
                    ),
                  ),
                  if (index < books.length - 1)
                    Padding(
                      padding: const EdgeInsets.only(left: 80),
                      child: Container(height: 0.5, color: c.border),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// One book row: cover, title, author and progress / duration.
class _CategoryBookRow extends StatelessWidget {
  const _CategoryBookRow({required this.book, required this.authorName, required this.listened});
  final Book book;
  final String authorName;
  final int listened;

  bool get _isFinished => listened >= book.durationSeconds && listened > 0;
  double get _progress => book.durationSeconds > 0 ? (listened / book.durationSeconds).clamp(0, 1).toDouble() : 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Row(
          children: [
            BookCover.book(book, width: 64),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.baseMedium.copyWith(color: c.foreground),
                  ),
                  const SizedBox(height: Spacing.xs),
                  Text(
                    authorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.xs.copyWith(color: c.fg(0.7)),
                  ),
                  const SizedBox(height: Spacing.xs),
                  _status(context),
                ],
              ),
            ),
            SizedBox(
              height: 64,
              child: Align(
                alignment: Alignment.topCenter,
                child: KitIcon('icon-ellipsis-vertical', size: 16, color: c.fg(0.8)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _status(BuildContext context) {
    final c = context.colors;
    if (_isFinished) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KitIcon('checkmark', size: 12, color: c.successBright),
          const SizedBox(width: Spacing.xxs),
          Text('Finished', style: AppType.xs.copyWith(color: c.successBright)),
        ],
      );
    }
    if (listened > 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExploreProgressBar(fraction: _progress),
          const SizedBox(height: Spacing.xxs),
          Text('${Format.short(book.durationSeconds - listened)} left', style: AppType.xs.copyWith(color: c.fg(0.6))),
        ],
      );
    }
    return Text(Format.short(book.durationSeconds), style: AppType.xs.copyWith(color: c.fg(0.6)));
  }
}
