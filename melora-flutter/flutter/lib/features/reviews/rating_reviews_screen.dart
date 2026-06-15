import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/nav.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'review_components.dart';
import 'write_review_flow_screen.dart';

enum _Sort {
  recent('Most Recent'),
  liked('Most Liked');

  const _Sort(this.title);
  final String title;
}

/// "Rating & Reviews" — average score, tag bars and the review list.
///
/// Reviews submitted from the write-review sheet are kept in local state only.
class RatingReviewsScreen extends StatefulWidget {
  const RatingReviewsScreen({super.key, required this.book});
  final Book book;

  @override
  State<RatingReviewsScreen> createState() => _RatingReviewsScreenState();
}

class _RatingReviewsScreenState extends State<RatingReviewsScreen> {
  final List<Review> _submitted = [];
  final Set<String> _liked = {};
  final Set<String> _saved = {};
  final Map<String, int> _extraComments = {};
  _Sort _sort = _Sort.recent;

  List<Review> get _all => [..._submitted, ...AppServices.repo.reviewsFor(widget.book.id)];

  List<Review> get _visible {
    final list = _all;
    if (_sort == _Sort.liked) {
      final indexed = list.asMap().entries.toList()
        ..sort((a, b) {
          final byLikes = b.value.likes.compareTo(a.value.likes);
          return byLikes != 0 ? byLikes : a.key.compareTo(b.key);
        });
      return [for (final e in indexed) e.value];
    }
    return list;
  }

  void _toggle(Set<String> set, String id) => setState(() => set.contains(id) ? set.remove(id) : set.add(id));

  Future<void> _writeReview() async {
    await showAppSheet(
      context,
      expand: true,
      builder: (ctx) => WriteReviewFlowScreen(
        book: widget.book,
        onSubmit: (review) {
          if (mounted) setState(() => _submitted.insert(0, review));
        },
        onFinish: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  Future<void> _comment(Review review) async {
    final sent = await showAppSheet<bool>(context, builder: (_) => _CommentSheet(review: review));
    if (sent == true && mounted) {
      setState(() => _extraComments[review.id] = (_extraComments[review.id] ?? 0) + 1);
      showToast(context, 'Comment posted');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottom = AppNav.bottomInset(context);
    final visible = _visible;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        title: Text(widget.book.title),
        actions: [
          PopupMenuButton<_Sort>(
            tooltip: 'Sort',
            icon: KitIcon('arrow.up.arrow.down', size: 20, color: c.foreground),
            color: c.elevated,
            initialValue: _sort,
            onSelected: (s) {
              HapticFeedback.selectionClick();
              setState(() => _sort = s);
            },
            itemBuilder: (_) => [
              for (final s in _Sort.values) CheckedPopupMenuItem(value: s, checked: s == _sort, child: Text(s.title)),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, bottom + 110),
            children: [
              Appear(
                child: _RatingSummaryCard(book: widget.book, reviews: _all),
              ),
              const SizedBox(height: Spacing.lg),
              Padding(
                padding: const EdgeInsets.only(top: Spacing.xs),
                child: AnimatedSwitcher(
                  duration: Motion.smoothDuration,
                  layoutBuilder: (current, previous) =>
                      Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
                  child: Text(
                    _sort.title,
                    key: ValueKey(_sort),
                    style: AppType.lgMedium.copyWith(color: c.foreground),
                  ),
                ),
              ),
              const SizedBox(height: Spacing.lg),
              AnimatedSwitcher(
                duration: Motion.smoothDuration,
                child: Column(
                  key: ValueKey(_sort),
                  children: [
                    for (var i = 0; i < visible.length; i++) ...[
                      if (i > 0) const SizedBox(height: Spacing.md),
                      Appear(
                        key: ValueKey(visible[i].id),
                        scale: 0.92,
                        child: _ReviewCard(
                          review: visible[i],
                          isLiked: _liked.contains(visible[i].id),
                          isSaved: _saved.contains(visible[i].id),
                          extraComments: _extraComments[visible[i].id] ?? 0,
                          onLike: () => _toggle(_liked, visible[i].id),
                          onSave: () => _toggle(_saved, visible[i].id),
                          onComment: () => _comment(visible[i]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottom + Spacing.sm,
            child: Center(
              child: Appear(
                delay: const Duration(milliseconds: 400),
                child: Pressable(
                  onTap: _writeReview,
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                    decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KitIcon('icon-feather-plus', size: 16, color: c.primaryForeground),
                        const SizedBox(width: Spacing.xs),
                        Text('Write Review', style: AppType.baseMedium.copyWith(color: c.primaryForeground)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// MARK: - Summary card

/// Average score badge, star display and the three most mentioned reaction tags.
class _RatingSummaryCard extends StatefulWidget {
  const _RatingSummaryCard({required this.book, required this.reviews});
  final Book book;
  final List<Review> reviews;

  @override
  State<_RatingSummaryCard> createState() => _RatingSummaryCardState();
}

class _RatingSummaryCardState extends State<_RatingSummaryCard> {
  /// Bar lengths from the design, applied in rank order.
  static const _barFractions = [0.73, 0.55, 0.35];

  /// The most mentioned tags, humanized ("PageTurner" becomes "Page Turner").
  List<String> get _topTags {
    final counts = <String, int>{};
    for (final r in widget.reviews) {
      for (final t in r.tags) {
        counts[t] = (counts[t] ?? 0) + 1;
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => a.value == b.value ? a.key.compareTo(b.key) : b.value.compareTo(a.value));
    return [for (final e in sorted.take(3)) _humanize(e.key)];
  }

  static String _humanize(String tag) {
    final b = StringBuffer();
    final chars = tag.characters.toList();
    for (var i = 0; i < chars.length; i++) {
      final ch = chars[i];
      if (i > 0 && ch != ch.toLowerCase() && ch == ch.toUpperCase()) b.write(' ');
      b.write(ch);
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final book = widget.book;
    final tags = _topTags;
    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      width: double.infinity,
      decoration: ShapeDecoration(
        color: c.elevated,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
          side: BorderSide(color: c.border, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _RatingBadge(rating: book.rating),
              const SizedBox(width: Spacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StarRatingDisplay(rating: book.rating, size: 16, spacing: 2),
                  const SizedBox(height: 2),
                  Text(
                    'Based on ${Format.count(book.ratingCount)} ratings',
                    style: AppType.xs.copyWith(color: c.fg(0.8)),
                  ),
                ],
              ),
            ],
          ),
          for (var i = 0; i < tags.length; i++) ...[
            const SizedBox(height: Spacing.md),
            Text(tags[i], style: AppType.xs.copyWith(color: c.fg(0.8))),
            const SizedBox(height: 10),
            _GrowingBar(
              fraction: _barFractions[i],
              delay: Duration(milliseconds: 200 + i * Motion.stagger.inMilliseconds),
            ),
          ],
        ],
      ),
    );
  }
}

/// Progress bar that grows to [fraction] after [delay].
class _GrowingBar extends StatefulWidget {
  const _GrowingBar({required this.fraction, required this.delay});
  final double fraction;
  final Duration delay;

  @override
  State<_GrowingBar> createState() => _GrowingBarState();
}

class _GrowingBarState extends State<_GrowingBar> {
  double _target = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) setState(() => _target = widget.fraction);
    });
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: _target),
    duration: Motion.springDuration,
    curve: Motion.spring,
    builder: (context, v, _) => AppProgressBar(value: v, color: context.colors.primary),
  );
}

/// 68 pt disc with soft colored glows and the average score in an inner circle.
class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});
  final double rating;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget glow(String hex, double opacity, double x, double y) => Positioned(
      left: x,
      top: y,
      width: 115.6,
      height: 95,
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 17, sigmaY: 17, tileMode: TileMode.decal),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: const OvalBorder(),
            color: hexColor(hex).withValues(alpha: opacity),
          ),
        ),
      ),
    );
    final text = rating.toStringAsFixed(1);
    return Semantics(
      label: 'Average rating $text',
      child: ExcludeSemantics(
        child: ClipOval(
          child: SizedBox.square(
            dimension: 68,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Positioned.fill(child: ColoredBox(color: Colors.white.withValues(alpha: 0.1))),
                glow('#FF1B58', 0.4, 2, 1.5),
                glow('#AF3EFF', 0.3, -18, 31.5),
                glow('#D52062', 0.3, -58, -32.5),
                Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [c.elevated, c.layout],
                    ),
                  ),
                  child: Text(text, style: AppType.xl.copyWith(color: c.foreground)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// MARK: - Review card

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.review,
    required this.isLiked,
    required this.isSaved,
    required this.extraComments,
    required this.onLike,
    required this.onSave,
    required this.onComment,
  });

  final Review review;
  final bool isLiked;
  final bool isSaved;
  final int extraComments;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onComment;

  /// Stable mock bookmark count so the same review always shows the same number.
  int get _baseSaves => review.id.runes.fold<int>(0, (a, b) => a + b) % 3;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: ShapeDecoration(
        color: c.elevated,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
          side: BorderSide(color: c.border, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ReviewAvatar(name: review.userName, size: 32),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StarRatingDisplay(rating: review.rating.toDouble(), size: 12),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            review.userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.baseMedium.copyWith(color: c.foreground),
                          ),
                        ),
                        const SizedBox(width: Spacing.xxs),
                        const PersonVerifiedBadge(),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md + Spacing.xxs),
          Padding(
            padding: const EdgeInsets.only(left: 44),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(review.text, style: AppType.sm.copyWith(color: c.fg(0.9))),
                if (review.tags.isNotEmpty) ...[
                  const SizedBox(height: Spacing.sm),
                  Text(review.tags.map((t) => '#$t').join(' '), style: AppType.sm.copyWith(color: c.fg(0.9))),
                ],
                const SizedBox(height: Spacing.md),
                _actions(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions(BuildContext context) {
    final c = context.colors;
    final muted = c.fg(0.7);
    return Padding(
      padding: const EdgeInsets.only(left: Spacing.xs),
      child: Row(
        children: [
          Expanded(
            child: _ActionItem(
              icon: 'icon-chat',
              label: 'Comment',
              count: review.comments + extraComments,
              tint: muted,
              onTap: onComment,
            ),
          ),
          Expanded(
            child: _ActionItem(
              icon: isLiked ? 'icon-heart-filled' : 'icon-heart',
              label: isLiked ? 'Unlike' : 'Like',
              count: review.likes + (isLiked ? 1 : 0),
              tint: isLiked ? c.destructive : muted,
              onTap: () {
                HapticFeedback.lightImpact();
                onLike();
              },
            ),
          ),
          Expanded(
            child: _ActionItem(
              icon: isSaved ? 'icon-bookmark-filled' : 'icon-bookmark',
              label: isSaved ? 'Remove bookmark' : 'Bookmark',
              count: _baseSaves + (isSaved ? 1 : 0),
              tint: muted,
              onTap: onSave,
            ),
          ),
          Builder(
            builder: (ctx) => Pressable(
              semanticLabel: 'Share',
              onTap: () {
                final box = ctx.findRenderObject() as RenderBox?;
                SharePlus.instance.share(
                  ShareParams(
                    text: review.text,
                    sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
                  ),
                );
              },
              child: KitIcon('icon-share', size: 16, color: muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  const _ActionItem({
    required this.icon,
    required this.label,
    required this.count,
    required this.tint,
    required this.onTap,
  });
  final String icon;
  final String label;
  final int count;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Pressable(
      semanticLabel: label,
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
            child: KitIcon(icon, key: ValueKey(icon), size: 16, color: tint),
          ),
          const SizedBox(width: Spacing.xxs),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(a),
                child: child,
              ),
            ),
            child: Text(
              '$count',
              key: ValueKey(count),
              style: AppType.xs.copyWith(color: tint, fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
        ],
      ),
    ),
  );
}

// MARK: - Comment sheet

/// Short reply composer opened from a review's comment action.
class _CommentSheet extends StatefulWidget {
  const _CommentSheet({required this.review});
  final Review review;

  @override
  State<_CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<_CommentSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SheetScaffold(
        title: 'Reply to ${widget.review.userName}',
        child: ListenableBuilder(
          listenable: _text,
          builder: (context, _) {
            final canSend = _text.text.trim().isNotEmpty;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    autofocus: true,
                    minLines: 1,
                    maxLines: 4,
                    cursorColor: c.foreground,
                    style: AppType.base.copyWith(color: c.foreground),
                    decoration: InputDecoration(
                      hintText: 'Add a comment…',
                      hintStyle: AppType.base.copyWith(color: c.foregroundMuted),
                      filled: true,
                      fillColor: c.muted,
                      contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(Radii.xl),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.xs),
                AnimatedOpacity(
                  opacity: canSend ? 1 : 0.4,
                  duration: const Duration(milliseconds: 200),
                  child: Pressable(
                    semanticLabel: 'Send',
                    onTap: canSend ? () => Navigator.of(context).pop(true) : null,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: KitIcon('lucide-send', size: 16, color: c.primaryForeground),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
