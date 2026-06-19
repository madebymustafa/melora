import 'package:flutter/material.dart';

import '../../design/components.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'wrapped_components.dart';
import 'wrapped_stats.dart';

/// Renders one Wrapped slide on its flat color. The color runs edge to edge;
/// the content stays inside the safe area.
class WrappedSlideView extends StatelessWidget {
  const WrappedSlideView({super.key, required this.slide, required this.stats});
  final WrappedSlide slide;
  final WrappedStats stats;

  @override
  Widget build(BuildContext context) {
    final palette = slide.palette;
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: switch (slide) {
          WrappedSlide.intro => _IntroSlide(stats, palette),
          WrappedSlide.topShelf => _TopShelfSlide(stats, palette),
          WrappedSlide.authors => _AuthorsSlide(stats, palette),
          WrappedSlide.genres => _RankedSlide(stats, palette, 'Top Genres', WrappedContent.genres),
          WrappedSlide.narrators => _RankedSlide(stats, palette, 'Top Narrators', WrappedContent.narrators),
          WrappedSlide.badges => _BadgesSlide(stats, palette),
        },
      ),
    );
  }
}

Duration _ms(int value) => Duration(milliseconds: value);

/// Shared layout: content area below the header with a footer pinned to the bottom.
class _SlideFrame extends StatelessWidget {
  const _SlideFrame({required this.content, this.footer, this.centered = false});
  final Widget content;
  final Widget? footer;

  /// Centers the content vertically in the space above the footer.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 70),
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight, minWidth: constraints.maxWidth),
                  child: Align(alignment: centered ? Alignment.center : Alignment.topCenter, child: content),
                ),
              ),
            ),
          ),
          if (footer != null)
            Padding(padding: const EdgeInsets.fromLTRB(Spacing.lg, 0, Spacing.lg, Spacing.md), child: footer),
        ],
      ),
    );
  }
}

// MARK: - 1 · Intro

class _IntroSlide extends StatelessWidget {
  const _IntroSlide(this.stats, this.palette);
  final WrappedStats stats;
  final WrappedPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 70 + 130, bottom: Spacing.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
        child: Align(
          alignment: Alignment.centerLeft,
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Appear(
                  delay: _ms(50),
                  child: Text(
                    '${stats.year}',
                    style: TextStyle(fontSize: 88, fontWeight: FontWeight.w800, color: palette.accent, height: 1.1),
                  ),
                ),
                const SizedBox(height: Spacing.xs),
                Appear(
                  delay: _ms(120),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Text(
                        'wrapped',
                        style: TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w300,
                          color: palette.accent,
                          height: 1.15,
                        ),
                      ),
                      const Positioned(
                        left: 0,
                        right: 0,
                        bottom: -4,
                        height: 6,
                        child: WrappedWave(color: Color(0xFFF9A8D4)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Spacing.sm + Spacing.xs),
                Appear(
                  delay: _ms(200),
                  child: Text('A Year of Listening', style: AppType.title2.copyWith(color: palette.ink)),
                ),
                const SizedBox(height: Spacing.xs),
                Appear(
                  delay: _ms(280),
                  child: Text(
                    'From epic adventures to timeless classics, here’s your ${stats.year} listening journey.',
                    style: TextStyle(fontSize: 18, color: palette.ink.withValues(alpha: 0.95)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// MARK: - 2 · Top shelf

class _TopShelfSlide extends StatelessWidget {
  const _TopShelfSlide(this.stats, this.palette);
  final WrappedStats stats;
  final WrappedPalette palette;

  @override
  Widget build(BuildContext context) {
    const covers = WrappedContent.covers;
    return _SlideFrame(
      centered: true,
      footer: WrappedShareButton(text: stats.shareText),
      content: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.lg + Spacing.xs, 0, Spacing.lg + Spacing.xs, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var row = 0; row < covers.length; row += 3) ...[
              if (row > 0) const SizedBox(height: 8),
              Row(
                children: [
                  for (var i = row; i < row + 3; i++) ...[
                    if (i > row) const SizedBox(width: 8),
                    Expanded(
                      child: i < covers.length
                          ? Appear(
                              delay: _ms(50) + Motion.stagger * i,
                              scale: 0.92,
                              child: AspectRatio(
                                aspectRatio: 0.73,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.12),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipRSuperellipse(
                                    borderRadius: BorderRadius.circular(6),
                                    child: KitImage(covers[i]),
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
            const SizedBox(height: Spacing.md),
            Appear(
              delay: _ms(400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Russian Classics Addict',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: palette.ink),
                  ),
                  const SizedBox(height: Spacing.xs),
                  Text(
                    'You completed ${stats.completedCount} Russian novels this year. Heavy, deep, unforgettable.',
                    style: TextStyle(fontSize: 18, color: palette.ink.withValues(alpha: 0.85)),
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

// MARK: - 3 · Authors

class _AuthorsSlide extends StatelessWidget {
  const _AuthorsSlide(this.stats, this.palette);
  final WrappedStats stats;
  final WrappedPalette palette;

  Widget _portrait(String image, double size, double stroke) => Container(
    width: size,
    height: size,
    clipBehavior: Clip.antiAlias,
    decoration: const BoxDecoration(shape: BoxShape.circle),
    foregroundDecoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: palette.ink, width: stroke),
    ),
    child: KitImage(image, width: size, height: size),
  );

  @override
  Widget build(BuildContext context) {
    final sealInk = Colors.black.withValues(alpha: 0.8);
    const authors = WrappedContent.authors;
    return _SlideFrame(
      footer: WrappedShareButton(text: stats.shareText),
      content: Column(
        children: [
          const SizedBox(height: 40),
          WrappedLaurelTitle(title: 'Top Authors', ink: palette.ink),
          const SizedBox(height: Spacing.md + Spacing.xxs + Spacing.xs),
          Appear(
            delay: _ms(100),
            scale: 0.92,
            child: Column(
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _portrait(WrappedContent.topAuthor.image, 112, 2),
                      Positioned(
                        top: -8,
                        right: -10,
                        child: WrappedRankSeal(rank: 1, fill: palette.accent, ink: sealInk, size: 44),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Spacing.xs),
                SizedBox(
                  width: 130,
                  child: Text(
                    WrappedContent.topAuthor.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: palette.ink),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.md + Spacing.xxs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.lg),
              decoration: ShapeDecoration(
                color: palette.surface,
                shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: Column(
                children: [
                  for (var row = 0; row < authors.length; row += 3) ...[
                    if (row > 0) const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = row; i < row + 3; i++) ...[
                          if (i > row) const SizedBox(width: 12),
                          Expanded(
                            child: Appear(
                              delay: _ms(250) + Motion.stagger * i,
                              child: Column(
                                children: [
                                  SizedBox(
                                    width: 64,
                                    height: 64,
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      alignment: Alignment.bottomCenter,
                                      children: [
                                        _portrait(authors[i].image, 64, 1.5),
                                        Positioned(
                                          bottom: -8,
                                          child: WrappedRankSeal(
                                            rank: i + 2,
                                            fill: palette.accent,
                                            ink: sealInk,
                                            size: 24,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: Spacing.xs + Spacing.xxs),
                                  Text(
                                    authors[i].name,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF7C2D12)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// MARK: - 4 · Genres / 5 · Narrators

class _RankedSlide extends StatelessWidget {
  const _RankedSlide(this.stats, this.palette, this.title, this.rows);
  final WrappedStats stats;
  final WrappedPalette palette;
  final String title;
  final List<WrappedRanked> rows;

  @override
  Widget build(BuildContext context) {
    return _SlideFrame(
      footer: WrappedShareButton(text: stats.shareText),
      content: Column(
        children: [
          const SizedBox(height: 40),
          WrappedLaurelTitle(title: title, ink: palette.ink),
          const SizedBox(height: Spacing.xl + Spacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: WrappedRankedList(rows: rows, palette: palette),
          ),
        ],
      ),
    );
  }
}

// MARK: - 6 · Badges

class _BadgesSlide extends StatelessWidget {
  const _BadgesSlide(this.stats, this.palette);
  final WrappedStats stats;
  final WrappedPalette palette;

  @override
  Widget build(BuildContext context) {
    const all = WrappedContent.badges;
    final rows = [all.sublist(0, 2), all.sublist(2, 4), all.sublist(4)];
    return _SlideFrame(
      footer: WrappedShareButton(text: stats.shareText),
      content: Column(
        children: [
          const SizedBox(height: 40),
          WrappedLaurelTitle(title: 'Badges Unlocked', ink: palette.ink),
          const SizedBox(height: Spacing.lg + Spacing.lg),
          for (var r = 0; r < rows.length; r++) ...[
            if (r > 0) const SizedBox(height: Spacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < rows[r].length; i++) ...[
                  if (i > 0) const SizedBox(width: Spacing.xl + Spacing.md),
                  Appear(
                    delay: _ms(100) + Motion.stagger * (r * 2 + i),
                    scale: 0.85,
                    child: Column(
                      children: [
                        KitImage(rows[r][i].image, width: 88, height: 88, fit: BoxFit.contain),
                        const SizedBox(height: Spacing.xxs),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: Spacing.xs, vertical: 2),
                          decoration: const ShapeDecoration(color: Color(0xFFE9B79F), shape: StadiumBorder()),
                          child: Text(
                            rows[r][i].name,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
