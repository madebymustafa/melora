import 'dart:ui';

import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/theme.dart';
import 'animated_laurel.dart';

/// Section title (18 semibold) with a trailing chevron and optional subtitle.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 28,
          child: Row(
            children: [
              Expanded(
                child: Text(title, style: AppType.xlSemibold.copyWith(color: c.foreground)),
              ),
              KitIcon('chevron.right', size: 20, color: c.foreground),
            ],
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          SizedBox(
            height: 16,
            child: Text(subtitle!, style: AppType.sm.copyWith(color: c.fg(0.7))),
          ),
        ],
      ],
    );
  }
}

/// 158 pt cover with title and author.
class CoverItem extends StatelessWidget {
  const CoverItem({super.key, required this.book});
  final Book book;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: 158,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookCover.book(book, width: 158),
          const SizedBox(height: Spacing.xs),
          Text(
            book.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.smMedium.copyWith(color: c.foreground),
          ),
          const SizedBox(height: 4),
          Text(
            AppServices.repo.author(book.authorId)?.name ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.xs.copyWith(color: c.fg(0.6)),
          ),
        ],
      ),
    );
  }
}

/// Cover, thin progress bar, time left and title.
class KeepListeningItem extends StatefulWidget {
  const KeepListeningItem({super.key, required this.book, required this.fraction});
  final Book book;
  final double fraction;

  @override
  State<KeepListeningItem> createState() => _KeepListeningItemState();
}

class _KeepListeningItemState extends State<KeepListeningItem> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final book = widget.book;
    final left = (book.durationSeconds * (1 - widget.fraction)).toInt();
    return SizedBox(
      width: 158,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BookCover.book(book, width: 158),
          const SizedBox(height: Spacing.xs),
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) =>
                AppProgressBar(value: widget.fraction * Curves.easeOut.transform(_c.value), color: c.primary),
          ),
          const SizedBox(height: Spacing.xs),
          SizedBox(
            height: 16,
            child: Text(
              '${Format.short(left)} left',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.xs.copyWith(color: c.fg(0.6)),
            ),
          ),
          const SizedBox(height: Spacing.xs),
          SizedBox(
            height: 16,
            child: Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.smMedium.copyWith(color: c.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// Big rank number that tucks behind the cover's lower-left corner, with the
/// title and author below.
class RankedItem extends StatelessWidget {
  const RankedItem({super.key, required this.book, required this.rank});
  final Book book;
  final int rank;

  static const _overlap = 18.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = TextStyle(fontSize: 120, fontWeight: FontWeight.w800, color: Colors.white, height: 1.19);
    final painter = TextPainter(
      text: TextSpan(text: '$rank', style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final numberWidth = painter.width;
    painter.dispose();
    final rowWidth = numberWidth - _overlap + 120;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: rowWidth,
          height: 150,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                bottom: -22,
                child: ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (rect) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [c.fg(0.4), c.fg(0.06)],
                  ).createShader(rect),
                  child: Text('$rank', style: style),
                ),
              ),
              Positioned(
                left: numberWidth - _overlap,
                bottom: 0,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.sm)),
                    shadows: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: BookCover.book(book, width: 120),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Padding(
          padding: const EdgeInsets.only(left: 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(book.title, maxLines: 1, style: AppType.smMedium.copyWith(color: c.foreground)),
              const SizedBox(height: 2),
              Text(
                AppServices.repo.author(book.authorId)?.name ?? '',
                maxLines: 1,
                style: AppType.xs.copyWith(color: c.fg(0.6)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Large card with cover, synopsis, rating and a Listen button.
class FeaturedBookCard extends StatelessWidget {
  const FeaturedBookCard({super.key, required this.book});
  final Book book;

  /// Violet laurel used for the weekly pick.
  static Color laurelColor(BuildContext context) => context.colors.isDark ? p3(0.68, 0.55, 1.0) : p3(0.55, 0.38, 0.95);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final laurel = laurelColor(context);
    final shape = RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.xl));
    return GestureDetector(
      onTap: () => Routes.book(context, book),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(color: c.elevated, shape: shape),
        foregroundDecoration: ShapeDecoration(
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(Radii.xl),
            side: BorderSide(color: c.border, width: 0.5),
          ),
        ),
        child: Stack(
          children: [
            // The cover art as a faint texture behind the whole card.
            Positioned.fill(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 1, sigmaY: 1, tileMode: TileMode.decal),
                child: Opacity(opacity: 0.18, child: KitImage(book.coverImage, fit: BoxFit.cover)),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [c.elevated.withValues(alpha: 0), c.elevated.withValues(alpha: 0.85)],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cover flanked by laurel branches at its lower corners.
                  Padding(
                    padding: const EdgeInsets.only(top: Spacing.xs, bottom: Spacing.xxs),
                    child: Center(
                      child: SizedBox(
                        width: 128,
                        height: 128,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            DecoratedBox(
                              decoration: ShapeDecoration(
                                shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.md)),
                                shadows: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.4),
                                    blurRadius: 32,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: BookCover.book(book, width: 128, radius: Radii.md),
                            ),
                            Positioned(
                              left: -26,
                              bottom: -6,
                              child: AnimatedLaurel(
                                leading: true,
                                color: laurel,
                                height: 52,
                                delay: const Duration(milliseconds: 200),
                              ),
                            ),
                            Positioned(
                              right: -26,
                              bottom: -6,
                              child: AnimatedLaurel(
                                leading: false,
                                color: laurel,
                                height: 52,
                                delay: const Duration(milliseconds: 200),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Spacing.sm),
                  Text(book.title, style: AppType.lgMedium.copyWith(color: c.foreground)),
                  const SizedBox(height: Spacing.sm),
                  Text(
                    book.synopsis,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.sm.copyWith(color: c.fg(0.7)),
                  ),
                  const SizedBox(height: Spacing.sm),
                  Row(
                    children: [
                      RatingLabel(rating: book.rating, count: book.ratingCount),
                      const SizedBox(width: Spacing.sm),
                      Text('·', style: AppType.xs.copyWith(color: c.fg(0.4))),
                      const SizedBox(width: Spacing.sm),
                      KitIcon('clock', size: 12, color: c.fg(0.6)),
                      const SizedBox(width: 6),
                      Text(Format.short(book.durationSeconds), style: AppType.xs.copyWith(color: c.fg(0.6))),
                    ],
                  ),
                  const SizedBox(height: Spacing.sm + Spacing.xxs),
                  PrimaryButton(
                    'Listen',
                    icon: 'play.fill',
                    onPressed: () {
                      Routes.book(context, book);
                      AppServices.player.play(book);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
