import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../player_extras/book_detail_menu_sheet.dart';
import 'book_detail_sections.dart';
import 'tilt_effect.dart';

/// Book detail: cover on a softly blurred backdrop, key facts, description,
/// tags, character chat teaser, reviews and recommendations. A floating
/// action bar above the tab bar starts playback.
class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({super.key, required this.book});
  final Book book;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  /// Vertical scroll offset (negative while overscrolling at the top).
  final _scrollY = ValueNotifier<double>(0);
  bool _expanded = false;
  bool _reviewed = false;
  final Set<String> _likedReviews = {};
  final Set<String> _savedReviews = {};

  Book get book => widget.book;

  @override
  void dispose() {
    _scrollY.dispose();
    super.dispose();
  }

  Future<void> _writeReview() async {
    final submitted = await Routes.writeReview(context, book);
    if (submitted == true && mounted) {
      HapticFeedback.mediumImpact();
      setState(() => _reviewed = true);
    }
  }

  void _toggle(Set<String> set, String id) => setState(() {
    if (!set.remove(id)) set.add(id);
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight;
    final bottomInset = AppNav.bottomInset(context);
    const listenBarHeight = Spacing.xs + 48 + Spacing.md;

    return Scaffold(
      backgroundColor: c.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        // Fades in a solid bar once content scrolls under it (the iOS scroll-edge effect).
        flexibleSpace: ValueListenableBuilder<double>(
          valueListenable: _scrollY,
          builder: (context, y, _) =>
              ColoredBox(color: c.background.withValues(alpha: ((y - 240) / 80).clamp(0.0, 1.0))),
        ),
        leading: BarIconButton(icon: 'chevron.left', size: 17, tooltip: 'Back', onPressed: () => AppNav.pop(context)),
        actions: [
          BarIconButton(
            icon: 'square.and.arrow.up',
            tooltip: 'Share',
            onPressed: () => SharePlus.instance.share(ShareParams(text: book.title)),
          ),
          BarIconButton(
            icon: 'icon-ellipsis-vertical',
            tooltip: 'More',
            onPressed: () => showAppSheet(context, builder: (_) => BookDetailMenuSheet(book: book)),
          ),
        ],
      ),
      body: Stack(
        children: [
          _Backdrop(book: book, scrollY: _scrollY),
          NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.depth == 0 && n.metrics.axis == Axis.vertical) _scrollY.value = n.metrics.pixels;
              return false;
            },
            child: SingleChildScrollView(
              padding: EdgeInsets.only(top: top + Spacing.md, bottom: Spacing.xl + listenBarHeight + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cover(),
                  const SizedBox(height: Spacing.lg),
                  Appear(delay: const Duration(milliseconds: 100), child: _info(context)),
                  const SizedBox(height: Spacing.lg),
                  Appear(delay: const Duration(milliseconds: 150), child: _facts(context)),
                  const SizedBox(height: Spacing.lg),
                  Appear(delay: const Duration(milliseconds: 200), child: _description(context)),
                  const SizedBox(height: Spacing.lg),
                  Appear(delay: const Duration(milliseconds: 250), child: _tags(context)),
                  const SizedBox(height: Spacing.lg),
                  _divider(context),
                  const SizedBox(height: Spacing.lg),
                  Appear(
                    delay: const Duration(milliseconds: 300),
                    child: BookCharactersSection(book: book),
                  ),
                  const SizedBox(height: Spacing.lg),
                  _divider(context),
                  const SizedBox(height: Spacing.lg),
                  Appear(delay: const Duration(milliseconds: 350), child: _reviews(context)),
                  const SizedBox(height: Spacing.lg),
                  Appear(
                    delay: const Duration(milliseconds: 400),
                    child: BookSimilarSection(book: book),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomInset,
            child: Appear(
              delay: const Duration(milliseconds: 300),
              child: _ListenBar(book: book, reviewed: _reviewed, onReview: _writeReview),
            ),
          ),
        ],
      ),
    );
  }

  // MARK: Hero

  /// The cover shrinks and fades a little as the page scrolls up.
  Widget _cover() {
    return ValueListenableBuilder<double>(
      valueListenable: _scrollY,
      child: SizedBox(
        width: 256,
        height: 256,
        child: TiltEffect(
          radius: Radii.sm,
          shadows: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.33), blurRadius: 54, offset: const Offset(0, 34)),
          ],
          child: BookCover.book(book, width: 256),
        ),
      ),
      builder: (context, y, child) {
        final progress = (y / 320).clamp(0.0, 1.0);
        return Center(
          child: Opacity(
            opacity: 1 - 0.5 * progress,
            child: Transform.scale(scale: 1 - 0.45 * progress, alignment: Alignment.bottomCenter, child: child),
          ),
        );
      },
    );
  }

  Widget _info(BuildContext context) {
    final c = context.colors;
    final repo = AppServices.repo;
    final author = repo.author(book.authorId);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 28),
            child: Text(
              book.title,
              style: AppType.xl.copyWith(fontWeight: FontWeight.w500, color: c.foreground),
            ),
          ),
          GestureDetector(
            onTap: author == null ? null : () => Routes.author(context, author),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 16),
              child: Text(author?.name ?? '', style: AppType.xs.copyWith(color: c.fg(0.6))),
            ),
          ),
          Pressable(
            onTap: () => Routes.reviews(context, book),
            child: Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KitIcon('star.fill', size: 12, color: c.fg(0.7)),
                  const SizedBox(width: 4),
                  Text(
                    '${book.rating.toStringAsFixed(1)} (${Format.compact(book.ratingCount).toUpperCase()})',
                    style: AppType.xs.copyWith(color: c.fg(0.7)),
                  ),
                  const SizedBox(width: 4),
                  KitIcon('chevron.right', size: 12, color: c.fg(0.7)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(BuildContext context) => Container(height: 0.5, color: context.colors.border);

  // MARK: Sections

  Widget _facts(BuildContext context) {
    final c = context.colors;
    final narrator = AppServices.repo.narrator(book.narratorId);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 120),
        padding: const EdgeInsets.all(Spacing.md),
        decoration: ShapeDecoration(
          color: c.elevated,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(Radii.lg),
            side: BorderSide(color: c.border, width: 0.5),
          ),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _fact(context, 'clock', 'Duration', Format.short(book.durationSeconds))),
                const SizedBox(width: Spacing.lg),
                Expanded(child: _fact(context, 'globe', 'Language', book.language)),
              ],
            ),
            const SizedBox(height: Spacing.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _fact(context, 'calendar', 'Released', '${book.releaseYear}')),
                const SizedBox(width: Spacing.lg),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: narrator == null ? null : () => Routes.narrator(context, narrator),
                    child: _fact(context, 'mic', 'Narrator', narrator?.name ?? ''),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _fact(BuildContext context, String symbol, String title, String value) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KitIcon(symbol, size: 16, color: c.fg(0.8)),
        const SizedBox(width: Spacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppType.xs.copyWith(color: c.fg(0.6))),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.xsMedium.copyWith(color: c.fg(0.8)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _description(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Book Description', style: AppType.smMedium.copyWith(color: c.fg(0.8))),
            const SizedBox(height: Spacing.xs),
            AnimatedSize(
              duration: Motion.springDuration,
              curve: Motion.spring,
              alignment: Alignment.topCenter,
              child: Text(
                book.synopsis,
                maxLines: _expanded ? null : 5,
                overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                style: AppType.sm.copyWith(color: c.fg(0.7)),
              ),
            ),
            const SizedBox(height: Spacing.xs),
            Pressable(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Text(_expanded ? 'See less' : 'See more', style: AppType.xs.copyWith(color: c.foreground)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tags(BuildContext context) {
    final c = context.colors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: Row(
        children: [
          for (var i = 0; i < book.tags.length; i++) ...[
            if (i > 0) const SizedBox(width: Spacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.xs, vertical: Spacing.xxs),
              decoration: ShapeDecoration(
                color: c.isDark ? const Color(0xFF26292D) : const Color(0xFFF5F5F5),
                shape: StadiumBorder(side: BorderSide(color: c.border, width: 1)),
              ),
              child: Text(book.tags[i], style: AppType.xsMedium.copyWith(color: c.foreground)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _reviews(BuildContext context) {
    final reviews = AppServices.repo.reviewsFor(book.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BookSectionTitle(title: 'Rating & reviews', onTap: () => Routes.reviews(context, book)),
        const SizedBox(height: Spacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < reviews.length; i++) ...[
                if (i > 0) const SizedBox(width: Spacing.md),
                BookReviewCard(
                  book: book,
                  review: reviews[i],
                  liked: _likedReviews.contains(reviews[i].id),
                  saved: _savedReviews.contains(reviews[i].id),
                  onLike: () => _toggle(_likedReviews, reviews[i].id),
                  onSave: () => _toggle(_savedReviews, reviews[i].id),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Blurred cover art behind the top of the page. It extends under the status
/// bar, grows with overscroll and fades out long before the facts card, so no
/// edge is ever visible.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.book, required this.scrollY});
  final Book book;
  final ValueListenable<double> scrollY;

  @override
  Widget build(BuildContext context) {
    final image = ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 3.5, sigmaY: 3.5),
      child: Opacity(opacity: 0.3, child: KitImage(book.coverImage, width: 704, fit: BoxFit.cover)),
    );
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ValueListenableBuilder<double>(
          valueListenable: scrollY,
          child: image,
          builder: (context, y, child) {
            final stretch = y < 0 ? -y : 0.0;
            final height = 760 + stretch;
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  top: -83 - (y > 0 ? y : 0),
                  left: 0,
                  right: 0,
                  height: height,
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (rect) => LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0, (300 + stretch) / height, (620 + stretch) / height],
                      colors: const [Colors.black, Colors.black, Colors.transparent],
                    ).createShader(rect),
                    child: ClipRect(
                      child: OverflowBox(
                        minWidth: 704,
                        maxWidth: 704,
                        minHeight: height,
                        maxHeight: height,
                        alignment: Alignment.topCenter,
                        child: SizedBox(width: 704, height: height, child: child),
                      ),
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

/// "Listen" capsule with the write-review button at the trailing edge.
class _ListenBar extends StatelessWidget {
  const _ListenBar({required this.book, required this.reviewed, required this.onReview});
  final Book book;
  final bool reviewed;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final player = AppServices.player;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, Spacing.md),
      child: SizedBox(
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ListenableBuilder(
              listenable: player,
              builder: (context, _) {
                final isCurrent = player.book?.id == book.id;
                final playing = isCurrent && player.isPlaying;
                return Pressable(
                  onTap: () {
                    if (!isCurrent) {
                      Routes.listen(context, book);
                    } else {
                      player.resume();
                      Routes.player(context);
                    }
                  },
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KitIcon(playing ? 'icon-pause-solid' : 'icon-play-solid', size: 16, color: c.primaryForeground),
                        const SizedBox(width: Spacing.xs),
                        Text(
                          playing ? 'Now Playing' : 'Listen',
                          style: AppType.baseMedium.copyWith(color: c.primaryForeground),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            // Write a review; shows a check once one was submitted.
            Align(
              alignment: Alignment.centerRight,
              child: Pressable(
                onTap: onReview,
                semanticLabel: reviewed ? 'Review submitted' : 'Write a review',
                child: Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: c.primary),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                    child: KitIcon(
                      reviewed ? 'checkmark' : 'icon-feather-plus',
                      key: ValueKey(reviewed),
                      size: 16,
                      color: c.primaryForeground,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
