import 'package:flutter/material.dart';

import 'components.dart';
import 'controls.dart';
import 'kit_icon.dart';
import 'motion.dart';
import 'theme.dart';

// Small widgets shared by several features (list rows, pills, badges,
// empty-state art). Mirrors the iOS `Explore*`, `PersonVerifiedBadge`,
// `ProfileAvatar`, `GoalSheetHeader` and `ReviewAvatar` helpers.

/// Filter / Sort bar above result lists.
class ExploreToolbar extends StatelessWidget {
  const ExploreToolbar({super.key, required this.onFilter, required this.onSort});
  final VoidCallback onFilter;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 24,
      child: Row(
        children: [
          Pressable(
            onTap: onFilter,
            child: Row(
              children: [
                KitIcon('icon-filter', size: 16, color: c.fg(0.9)),
                const SizedBox(width: Spacing.xs),
                Text('Filter', style: AppType.smMedium.copyWith(color: c.fg(0.9))),
              ],
            ),
          ),
          const Spacer(),
          Pressable(
            onTap: onSort,
            semanticLabel: 'Sort',
            child: KitIcon('icon-sort', size: 16, color: c.fg(0.9)),
          ),
        ],
      ),
    );
  }
}

/// Vertical ellipsis used as a row's "more" affordance.
class ExploreMoreIcon extends StatelessWidget {
  const ExploreMoreIcon({super.key, this.size = 12});
  final double size;
  @override
  Widget build(BuildContext context) => KitIcon('icon-ellipsis-vertical', size: size, color: context.colors.fg(0.9));
}

/// List row: leading art + content column, with an inset hairline divider.
class ExploreRow extends StatelessWidget {
  const ExploreRow({
    super.key,
    required this.leading,
    required this.children,
    this.spacing = Spacing.xxs,
    this.showsDivider = true,
    this.onTap,
    this.dividerInset = 80,
  });
  final Widget leading;
  final List<Widget> children;
  final double spacing;
  final bool showsDivider;
  final VoidCallback? onTap;
  final double dividerInset;

  @override
  Widget build(BuildContext context) {
    final row = Container(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      foregroundDecoration: showsDivider ? _InsetDivider(color: context.colors.border, inset: dividerInset) : null,
      child: Row(
        children: [
          leading,
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: spacing), children[i]],
              ],
            ),
          ),
        ],
      ),
    );
    return onTap == null ? row : Pressable(onTap: onTap, scale: 0.98, child: row);
  }
}

class _InsetDivider extends Decoration {
  const _InsetDivider({required this.color, required this.inset});
  final Color color;
  final double inset;
  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _InsetDividerPainter(color, inset);
}

class _InsetDividerPainter extends BoxPainter {
  _InsetDividerPainter(this.color, this.inset);
  final Color color;
  final double inset;
  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration cfg) {
    final size = cfg.size!;
    canvas.drawRect(
      Rect.fromLTWH(offset.dx + inset, offset.dy + size.height - 0.5, size.width - inset, 0.5),
      Paint()..color = color,
    );
  }
}

/// Title text with a trailing "more" icon.
class ExploreTitleLine extends StatelessWidget {
  const ExploreTitleLine({super.key, required this.title, this.iconSize = 12, this.onMore});
  final Widget title;
  final double iconSize;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: title),
      const SizedBox(width: Spacing.md),
      onMore == null
          ? ExploreMoreIcon(size: iconSize)
          : Pressable(
              onTap: onMore,
              semanticLabel: 'More',
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: ExploreMoreIcon(size: iconSize),
              ),
            ),
    ],
  );
}

/// Solid primary pill button (smaller than [PrimaryButton]).
class ExplorePillButton extends StatelessWidget {
  const ExplorePillButton(this.title, {super.key, required this.onPressed, this.height = 40, this.fillsWidth = false});
  final String title;
  final VoidCallback onPressed;
  final double height;
  final bool fillsWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onPressed,
      child: Container(
        height: height,
        width: fillsWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
        alignment: Alignment.center,
        decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
        child: Text(title, style: AppType.baseMedium.copyWith(color: c.primaryForeground)),
      ),
    );
  }
}

/// Stacked placeholder cards used by empty states.
class ExploreEmptyIllustration extends StatelessWidget {
  const ExploreEmptyIllustration({super.key, this.frontIcon});

  /// Kit icon name shown on the front card (otherwise a dashed square).
  final String? frontIcon;

  static const _cards = [
    _Card(100.5, -5.5, 140.9, 47.7, 19.9, 11.6, 13.1, 40.9, 14.8, 5.7, 46.6, 80.6, false, 0.45),
    _Card(85.6, 17.7, 170.7, 57.8, 20.1, 15.8, 16.4, 49.5, 17.9, 6.9, 56.4, 97.7, false, 1),
    _Card(85.6, 92, 170.7, 57.8, 20.1, 18.8, 18, 49.5, 17.9, 6.9, 56.4, 97.7, false, 1),
    _Card(66.5, 48.3, 208.9, 70.7, 21.3, 24.4, 24.7, 66, 21.9, 8.4, 69, 119.5, true, 1),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: 342,
      height: 149,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final card in _cards)
            Positioned(
              left: card.x,
              top: card.y,
              width: card.w,
              height: card.h,
              child: Opacity(
                opacity: card.opacity,
                child: Container(
                  decoration: ShapeDecoration(
                    color: card.isFront ? c.background : c.elevated,
                    shape: RoundedSuperellipseBorder(
                      borderRadius: BorderRadius.circular(card.h * 0.3),
                      side: BorderSide(color: c.border, width: 0.5),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: card.iconX,
                        top: card.iconY,
                        child: card.isFront && frontIcon != null
                            ? KitIcon(frontIcon!, size: card.icon, color: c.fg(0.5))
                            : CustomPaint(size: Size.square(card.icon * 0.85), painter: _DashedSquare(c.fg(0.35))),
                      ),
                      Positioned(
                        left: card.barX,
                        top: card.barY,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _bar(card.bar1, card.barH, c.fg(0.12)),
                            SizedBox(height: card.barH * 1.2),
                            _bar(card.bar2, card.barH, c.fg(0.08)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bar(double w, double h, Color color) => Container(
    width: w,
    height: h,
    decoration: ShapeDecoration(shape: const StadiumBorder(), color: color),
  );
}

class _Card {
  const _Card(
    this.x,
    this.y,
    this.w,
    this.h,
    this.icon,
    this.iconX,
    this.iconY,
    this.barX,
    this.barY,
    this.barH,
    this.bar1,
    this.bar2,
    this.isFront,
    this.opacity,
  );
  final double x, y, w, h, icon, iconX, iconY, barX, barY, barH, bar1, bar2;
  final bool isFront;
  final double opacity;
}

class _DashedSquare extends CustomPainter {
  _DashedSquare(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(4)));
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 6) {
        canvas.drawPath(m.extractPath(d, d + 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedSquare old) => old.color != color;
}

/// Fixed-width progress bar used in list rows.
class ExploreProgressBar extends StatelessWidget {
  const ExploreProgressBar({super.key, required this.fraction, this.width = 100});
  final double fraction;
  final double width;
  @override
  Widget build(BuildContext context) => AppProgressBar(value: fraction, width: width, color: context.colors.primary);
}

/// Verified badge for authors and narrators.
class PersonVerifiedBadge extends StatelessWidget {
  const PersonVerifiedBadge({super.key, this.size = 18});
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Verified',
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          KitIcon('icon-badge-check', size: size, color: context.colors.foreground),
          KitIcon('icon-check', size: size * 0.5, color: context.colors.background),
        ],
      ),
    ),
  );
}

/// Avatar with an optional green "online" dot.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    this.symbol = 'person.fill',
    this.image,
    this.size = 96,
    this.showsOnlineDot = false,
  });
  final String symbol;
  final String? image;
  final double size;
  final bool showsOnlineDot;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Avatar(image: image, symbol: symbol, size: size),
          if (showsOnlineDot)
            Positioned(
              right: size * 0.06,
              bottom: size * 0.06,
              child: Container(
                width: size * 0.16,
                height: size * 0.16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.successBright,
                  border: Border.all(color: c.background, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Reviewer avatar picked deterministically from the kit's people photos.
class ReviewAvatar extends StatelessWidget {
  const ReviewAvatar({super.key, required this.name, this.size = 44});
  final String name;
  final double size;

  static String imageFor(String name) {
    final seed = name.runes.fold<int>(0, (a, b) => a + b);
    return 'avatar-person-0${seed % 5 + 1}';
  }

  @override
  Widget build(BuildContext context) => Avatar(image: imageFor(name), size: size);
}

/// Title + glass close button header used by goal/badge sheets.
class GoalSheetHeader extends StatelessWidget {
  const GoalSheetHeader({super.key, required this.title, required this.onClose});
  final String title;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Text(title, style: AppType.baseMedium.copyWith(color: context.colors.foreground)),
        Align(
          alignment: Alignment.centerRight,
          child: GlassIconButton(icon: 'xmark', onPressed: onClose),
        ),
      ],
    ),
  );
}

/// Rounded card surface (card fill + hairline border).
class CardSurface extends StatelessWidget {
  const CardSurface({
    super.key,
    required this.child,
    this.radius = Radii.xl,
    this.padding = const EdgeInsets.all(Spacing.md),
    this.color,
  });
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: ShapeDecoration(
      color: color ?? context.colors.card,
      shape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: context.colors.border, width: 0.5),
      ),
    ),
    child: child,
  );
}

/// Simple wrapping flow of chips (centered or leading).
class WrapFlow extends StatelessWidget {
  const WrapFlow({super.key, required this.children, this.spacing = 10, this.runSpacing = 12, this.center = false});
  final List<Widget> children;
  final double spacing, runSpacing;
  final bool center;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: spacing,
    runSpacing: runSpacing,
    alignment: center ? WrapAlignment.center : WrapAlignment.start,
    children: children,
  );
}
