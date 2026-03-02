import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../categories/category_art_tile.dart';
import 'animated_laurel.dart';
import 'home_shelf_items.dart';

// MARK: - Week goals

/// Seven day items: weekday letter above a 36 pt day circle with a progress ring.
class WeekGoals extends StatelessWidget {
  const WeekGoals({super.key, required this.books});
  final List<Book> books;

  /// The window shows four past days, today and two upcoming days.
  static const _today = 4;

  /// Mock daily goal progress (1 = reached).
  static const _progress = [0.87, 1.0, 1.0, 0.25, 0.97, 0.0, 0.0];
  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  DateTime _date(int index) => DateTime.now().add(Duration(days: index - _today));

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md + 4, vertical: Spacing.xs),
      // Justified: first and last day touch the margins on every screen width.
      child: Row(
        children: [
          for (var i = 0; i < 7; i++) ...[
            if (i > 0) const Expanded(child: SizedBox(width: Spacing.xs)),
            Column(
              children: [
                SizedBox(
                  height: 16,
                  child: Text(_letters[_date(i).weekday - 1], style: AppType.xsMedium.copyWith(color: c.fg(0.5))),
                ),
                const SizedBox(height: Spacing.sm),
                _day(context, i),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _day(BuildContext context, int index) {
    final c = context.colors;
    final value = _progress[index];
    return SizedBox(
      width: 36,
      height: 36,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (value > 0 && books.isNotEmpty)
            ClipOval(
              child: Opacity(
                opacity: 0.4,
                child: KitImage(books[index % books.length].coverImage, width: 36, height: 36),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(shape: BoxShape.circle, color: c.card),
            ),
          if (value >= 1)
            KitIcon('checkmark', size: 16, color: c.foreground)
          else
            Text('${_date(index).day}', style: AppType.smMedium.copyWith(color: c.fg(0.6))),
          Positioned(
            left: -4,
            top: -4,
            width: 44,
            height: 44,
            child: CustomPaint(painter: _RingPainter(value, c.fg(0.15), c.foreground)),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.track, this.color);
  final double value;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(0.75);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawOval(rect, paint..color = track);
    if (value > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * value.clamp(0, 1),
        false,
        paint
          ..color = color
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.track != track || old.color != color;
}

// MARK: - Wrapped entry

/// Entry card for the yearly "Wrapped" story, styled like its first slide.
class WrappedBanner extends StatefulWidget {
  const WrappedBanner({super.key, required this.books, required this.onTap});
  final List<Book> books;
  final VoidCallback onTap;

  @override
  State<WrappedBanner> createState() => _WrappedBannerState();
}

class _WrappedBannerState extends State<WrappedBanner> with SingleTickerProviderStateMixin {
  static const _totalMs = 1300;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _totalMs),
  );

  static final _teal = p3(0.05, 0.47, 0.42);
  static final _yellow = p3(1.0, 0.86, 0.25);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.status != AnimationStatus.dismissed) return;
    if (Motion.reduced(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Spring progress of one cover (each rises in after the previous one).
  double _shown(int index) {
    final start = 150 + index * 120;
    final t = ((_c.value * _totalMs - start) / 650).clamp(0.0, 1.0);
    return Motion.spring.transform(t);
  }

  @override
  Widget build(BuildContext context) {
    final books = widget.books;
    return Pressable(
      onTap: widget.onTap,
      semanticLabel: 'Open your listening Wrapped',
      child: Container(
        height: 112,
        // Text lines are allowed into the vertical padding (they are centered), like the design.
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
        decoration: ShapeDecoration(
          shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.lg)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_teal, _teal.withValues(alpha: 0.82)],
          ),
        ),
        child: Row(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${DateTime.now().year}',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: _yellow, height: 1.15),
                ),
                const SizedBox(height: 2),
                Text(
                  'wrapped',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w300, color: _yellow, height: 1.15),
                ),
                const SizedBox(height: 2 + Spacing.xxs),
                Text('A Year of Listening', style: AppType.smMedium.copyWith(color: Colors.white)),
              ],
            ),
            const Spacer(),
            // Fanned covers that rise into place one after another.
            Padding(
              padding: const EdgeInsets.only(right: Spacing.xs),
              child: SizedBox(
                width: 130,
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) => Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      for (var i = 0; i < books.length; i++)
                        Transform.translate(
                          offset: Offset((i - 1) * 26.0, (i == 1 ? -6 : 4) + (1 - _shown(i)) * 36),
                          child: Transform.rotate(
                            angle: (i - 1) * 10 * math.pi / 180,
                            child: Opacity(
                              opacity: _shown(i).clamp(0.0, 1.0),
                              child: DecoratedBox(
                                decoration: ShapeDecoration(
                                  shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(6)),
                                  shadows: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: BookCover.book(books[i], width: 58, radius: 6),
                              ),
                            ),
                          ),
                        ),
                    ],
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

// MARK: - Editor's pick card

class EditorsPickCard extends StatelessWidget {
  const EditorsPickCard({super.key, required this.books});
  final List<Book> books;

  /// The full Editor's Pick shelf from the mock data, shown by "Show All".
  static const _allPicks = [
    'book-sapiens',
    'book-the-antidote-for-everything',
    'book-the-burning-island',
    'book-1984',
    'book-the-art-of-war',
    'book-the-queen-of-hearts',
    'book-ikigai',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final repo = AppServices.repo;
    return Container(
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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AnimatedLaurel(leading: true, height: 68.4, delay: Duration(milliseconds: 250)),
              const SizedBox(width: Spacing.md),
              Column(
                children: [
                  Text("Editor's Pick", style: AppType.lgMedium.copyWith(color: c.fg(0.9))),
                  const SizedBox(height: 4),
                  Text(
                    'Peaceful, immersive stories for\nyour quiet time.',
                    textAlign: TextAlign.center,
                    style: AppType.xs.copyWith(color: c.fg(0.7)),
                  ),
                ],
              ),
              const SizedBox(width: Spacing.md),
              const AnimatedLaurel(leading: false, height: 68.4, delay: Duration(milliseconds: 250)),
            ],
          ),
          const SizedBox(height: Spacing.lg),
          for (final book in books) ...[
            Pressable(
              onTap: () => Routes.book(context, book),
              child: Row(
                children: [
                  BookCover.book(book, width: 44),
                  const SizedBox(width: Spacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.smMedium.copyWith(color: c.foreground),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          repo.author(book.authorId)?.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.sm.copyWith(color: c.fg(0.7)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 60),
              child: Container(height: 0.5, color: c.border),
            ),
            const SizedBox(height: 10),
          ],
          Pressable(
            onTap: () => Routes.bookList(context, "Editor's Pick", _allPicks),
            child: Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: SizedBox(
                width: double.infinity,
                height: 16,
                child: Text(
                  'Show All',
                  textAlign: TextAlign.center,
                  style: AppType.sm.copyWith(color: c.fg(0.7)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// MARK: - Categories

/// Two-column grid of category chips with a faint art texture behind each name.
class HomeCategoryGrid extends StatelessWidget {
  const HomeCategoryGrid({super.key, required this.names});
  final List<String> names;

  static const _crops = <PatternCrop>[
    PatternCrop('home-category-art-1', 0.2, 1.6396, 5.2723, -0.5333, -0.8108),
    PatternCrop('home-category-art-1', 0.4, 1.4833, 5.1346, 0, -0.1731),
    PatternCrop('home-category-art-1', 0.2, 1.7722, 5.0979, -0.1889, -1.5402),
    PatternCrop('home-category-art-2', 0.2, 1.6396, 4.5416, -0.5333, -2.7339),
    PatternCrop('home-category-art-2', 0.2, 1.6146, 4.3639, 0, -1.3255),
    PatternCrop('home-category-art-2', 0.2, -1.2137, -3.9429, 1.0692, 3.2692),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Pressable(
            onTap: () => Routes.categories(context),
            scale: 0.98,
            child: const HomeSectionHeader(title: 'Categories'),
          ),
          const SizedBox(height: Spacing.sm),
          for (var row = 0; row < names.length; row += 2) ...[
            if (row > 0) const SizedBox(height: 10),
            Row(
              children: [
                for (var i = row; i < math.min(row + 2, names.length); i++) ...[
                  if (i > row) const SizedBox(width: 10),
                  Expanded(child: _chip(context, i)),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, int index) {
    final name = names[index];
    final tile = CategoryArtTile(name: name, crop: _crops[index % _crops.length]);
    Category? category;
    for (final c in AppServices.repo.categories) {
      if (c.name == name) category = c;
    }
    if (category == null) return tile;
    final target = category;
    return Pressable(onTap: () => Routes.category(context, target), child: tile);
  }
}
