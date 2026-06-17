import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// Detail screen of a book series: full-bleed artwork, title, book names,
/// rating, tags and a "Listen" call to action. Always dark.
class SeriesDetailScreen extends StatefulWidget {
  const SeriesDetailScreen({super.key, required this.series});
  final Series series;

  @override
  State<SeriesDetailScreen> createState() => _SeriesDetailScreenState();
}

/// Dedicated key art and hero image of a series.
class _SeriesArt {
  const _SeriesArt(this.background, [this.hero]);
  final String background;
  final String? hero;
}

class _SeriesDetailScreenState extends State<SeriesDetailScreen> {
  bool _isSaved = false;

  /// Series without an entry fall back to their lead cover as key art.
  static const _artwork = <String, _SeriesArt>{
    'series-lotr': _SeriesArt('lotr-hero-bg', 'lotr-hero-ring'),
    'series-dune': _SeriesArt('series-dune-keyart'),
  };

  List<Book> get _books => AppServices.repo.booksByIds(widget.series.bookIds);

  _SeriesArt? get _art => _artwork[widget.series.id];

  @override
  Widget build(BuildContext context) {
    final books = _books;
    final repo = AppServices.repo;
    final average = books.isEmpty ? 0.0 : books.fold<double>(0, (s, b) => s + b.rating) / books.length;
    final ratingCount = books.fold<int>(0, (s, b) => s + b.ratingCount);
    final seen = <String>{};
    final topTags = [
      for (final id in books.expand((b) => b.categoryIds))
        if (repo.category(id)?.name case final name? when seen.add(name)) name,
    ].take(3).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          BarIconButton(
            icon: _isSaved ? 'heart.fill' : 'heart',
            size: 17,
            color: Colors.white,
            tooltip: _isSaved ? 'Saved' : 'Save',
            onPressed: () {
              HapticFeedback.lightImpact();
              setState(() => _isSaved = !_isSaved);
            },
          ),
          BarIconButton(
            icon: 'square.and.arrow.up',
            color: Colors.white,
            tooltip: 'Share',
            onPressed: () => SharePlus.instance.share(ShareParams(text: widget.series.title)),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _Backdrop(art: _art, fallback: books.isEmpty ? null : books.first.coverImage),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.only(top: Spacing.md, bottom: AppNav.bottomInset(context)),
              child: Column(
                children: [
                  Appear(
                    scale: 0.9,
                    offset: 0,
                    curve: Motion.pop,
                    child: SizedBox(
                      height: 209,
                      width: double.infinity,
                      child: _art?.hero == null ? null : KitImage(_art!.hero!, fit: BoxFit.contain),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs + Spacing.xxs, Spacing.md, 0),
                    child: Column(
                      children: [
                        Appear(
                          delay: const Duration(milliseconds: 100),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 72),
                            child: Text(
                              widget.series.title,
                              textAlign: TextAlign.center,
                              style: AppType.cinzel(
                                30,
                                weight: FontWeight.w500,
                              ).copyWith(color: Colors.white, height: 36 / 30),
                            ),
                          ),
                        ),
                        const SizedBox(height: Spacing.sm),
                        Appear(
                          delay: const Duration(milliseconds: 150),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: Spacing.xl + Spacing.xxs),
                            child: Text(
                              _listFormat([for (final b in books) b.title]),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.sm.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                            ),
                          ),
                        ),
                        const SizedBox(height: Spacing.sm),
                        Appear(
                          delay: const Duration(milliseconds: 200),
                          child: Pressable(
                            onTap: books.isEmpty ? null : () => Routes.reviews(context, books.first),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const KitIcon('icon-star-filled', size: 12, color: Colors.white),
                                const SizedBox(width: Spacing.xxs),
                                Text(
                                  '${average.toStringAsFixed(1)} (${Format.count(ratingCount)})',
                                  style: AppType.xs.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                                ),
                                const SizedBox(width: Spacing.xxs),
                                KitIcon('icon-chevron-right', size: 12, color: Colors.white.withValues(alpha: 0.9)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: Spacing.sm),
                        Appear(
                          delay: const Duration(milliseconds: 250),
                          child: Text(
                            topTags.join(' • '),
                            style: AppType.xs.copyWith(color: Colors.white.withValues(alpha: 0.7)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Appear(
                    delay: const Duration(milliseconds: 350),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: Spacing.lg + Spacing.md),
                      child: Pressable(
                        onTap: books.isEmpty
                            ? null
                            : () {
                                Routes.bookDetail(context, books.first);
                                AppServices.player.play(books.first);
                              },
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                          decoration: const ShapeDecoration(shape: StadiumBorder(), color: Color(0xFFF3F3F3)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const KitIcon('icon-play', size: 16, color: Colors.black),
                              const SizedBox(width: Spacing.xs),
                              Text('Listen', style: AppType.lgMedium.copyWith(color: Colors.black)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// "A, B, and C" / "A and B".
  static String _listFormat(List<String> items) {
    if (items.length <= 1) return items.join();
    if (items.length == 2) return '${items[0]} and ${items[1]}';
    return '${items.sublist(0, items.length - 1).join(', ')}, and ${items.last}';
  }
}

/// Full-bleed key art under a darkening gradient.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.art, required this.fallback});
  final _SeriesArt? art;
  final String? fallback;

  @override
  Widget build(BuildContext context) {
    final name = art?.background ?? fallback;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          return Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Colors.black),
              if (name != null)
                if (art?.hero != null)
                  // Tall portrait art: pinned to the top at its natural proportions.
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: box.maxWidth * 793 / 401,
                    child: KitImage(name, width: box.maxWidth, height: box.maxWidth * 793 / 401, fit: BoxFit.cover),
                  )
                else
                  // Covers and square art: fill the whole screen, centered on the subject.
                  KitImage(name, width: box.maxWidth, height: box.maxHeight, fit: BoxFit.cover),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, 0.5, 0.95],
                    colors: [Colors.black.withValues(alpha: 0.35), Colors.black.withValues(alpha: 0.25), Colors.black],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
