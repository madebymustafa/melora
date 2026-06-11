import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/nav.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/theme.dart';
import 'profile_shared.dart';

/// "My Reviews" opened from Account: the user's reviews in their own scrolling page.
class ProfileReviewsScreen extends StatelessWidget {
  const ProfileReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My Reviews')),
    body: ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.md + AppNav.bottomInset(context)),
        child: const ProfileReviewsList(),
      ),
    ),
  );
}

/// The reviews the user has written, with local like toggles
/// (content of the profile's Reviews tab and of [ProfileReviewsScreen]).
class ProfileReviewsList extends StatefulWidget {
  const ProfileReviewsList({super.key});

  @override
  State<ProfileReviewsList> createState() => _ProfileReviewsListState();
}

class _ProfileReviewsListState extends State<ProfileReviewsList> {
  final _liked = <String>{};

  /// One review per book, so the user's list spans different titles.
  List<(Review, Book)> get _entries {
    final repo = AppServices.repo;
    final seen = <String>{};
    final unique = repo.reviews.where((r) => seen.add(r.bookId)).take(6);
    return [
      for (final r in unique)
        if (repo.book(r.bookId) case final book?) (r, book),
    ];
  }

  void _toggle(String id) {
    HapticFeedback.lightImpact();
    setState(() => _liked.contains(id) ? _liked.remove(id) : _liked.add(id));
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    if (entries.isEmpty) return const ProfileEmptyState(icon: 'star.bubble', title: 'No reviews yet');
    return Column(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          _ReviewRow(
            review: entries[i].$1,
            book: entries[i].$2,
            isLiked: _liked.contains(entries[i].$1.id),
            onLike: () => _toggle(entries[i].$1.id),
          ),
          if (i < entries.length - 1)
            Padding(
              padding: const EdgeInsets.only(left: 44),
              child: Container(height: 0.5, color: context.colors.border),
            ),
        ],
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.review, required this.book, required this.isLiked, required this.onLike});
  final Review review;
  final Book book;
  final bool isLiked;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipOval(child: KitImage(book.coverImage, width: 28, height: 28)),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Spacing.xs,
              children: [
                Row(
                  children: [
                    for (var star = 1; star <= 5; star++)
                      Padding(
                        padding: const EdgeInsets.only(right: 2),
                        child: KitIcon('star.fill', size: 10, color: star <= review.rating ? c.foreground : c.fg(0.2)),
                      ),
                    const Spacer(),
                    Text(review.date, style: AppType.xs.copyWith(color: c.foregroundMuted)),
                  ],
                ),
                Text(book.title, style: AppType.smMedium.copyWith(color: c.foreground)),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(width: 2, color: c.fg(0.3)),
                      const SizedBox(width: Spacing.xs),
                      Expanded(
                        child: Text('“${review.text}”', style: AppType.xs.copyWith(color: c.fg(0.7))),
                      ),
                    ],
                  ),
                ),
                if (review.tags.isNotEmpty)
                  Text(review.tags.join(', '), style: AppType.xs.copyWith(color: c.foregroundMuted)),
                Padding(
                  padding: const EdgeInsets.only(top: Spacing.xxs),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onLike,
                    child: ProfileActionsRow(
                      comments: review.comments,
                      likes: review.likes + (isLiked ? 1 : 0),
                      isLiked: isLiked,
                      bookmarks: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
