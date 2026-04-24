import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/asset_names.g.dart';
import '../core/models.dart';
import 'glass.dart';
import 'kit_icon.dart';
import 'motion.dart';
import 'theme.dart';

// Shared building blocks used across features.

/// Draws a kit image by asset name ("cover-dune", "avatar-person-03",
/// "logo-icon"), raster or SVG.
class KitImage extends StatelessWidget {
  const KitImage(this.name, {super.key, this.width, this.height, this.fit = BoxFit.cover, this.color});
  final String name;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color? color;

  static bool exists(String name) => kitImages.containsKey(name);

  @override
  Widget build(BuildContext context) {
    final path = kitImages[name];
    if (path == null) {
      return SizedBox(
        width: width,
        height: height,
        child: ColoredBox(color: context.colors.muted),
      );
    }
    if (path.endsWith('.svg')) {
      return SvgPicture.asset(
        path,
        width: width,
        height: height,
        fit: fit == BoxFit.cover ? BoxFit.contain : fit,
        colorFilter: color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
      );
    }
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      color: color,
      cacheWidth: width == null || width!.isInfinite ? null : (width! * dpr).round(),
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
    );
  }
}

/// Book cover with the kit's rounded corners and a hairline border.
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.image, required this.width, this.aspectRatio = 1, this.radius = Radii.sm});

  BookCover.book(Book book, {super.key, required this.width, this.aspectRatio = 1, this.radius = Radii.sm})
    : image = book.coverImage;

  final String image;
  final double width;

  /// width / height; covers in the kit are square.
  final double aspectRatio;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: context.colors.fg(0.08), width: 0.5),
    );
    return Container(
      width: width,
      height: width / aspectRatio,
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(shape: shape),
      foregroundDecoration: ShapeDecoration(shape: shape),
      child: KitImage(image, width: width, height: width / aspectRatio),
    );
  }
}

/// Round avatar: a photo, or a soft tinted circle with a symbol.
class Avatar extends StatelessWidget {
  const Avatar({super.key, this.image, this.symbol = 'person.fill', this.size = 40, this.seed});
  final String? image;
  final String symbol;
  final double size;
  final String? seed;

  static final palettes = <List<Color>>[
    [p3(1.0, 0.45, 0.35), p3(0.95, 0.2, 0.55)],
    [p3(0.35, 0.55, 1.0), p3(0.55, 0.3, 1.0)],
    [p3(0.1, 0.8, 0.65), p3(0.1, 0.55, 0.9)],
    [p3(1.0, 0.75, 0.15), p3(1.0, 0.45, 0.1)],
    [p3(0.75, 0.4, 1.0), p3(1.0, 0.35, 0.75)],
  ];

  static List<Color> palette(String seed) {
    var hash = 0;
    for (final r in seed.runes) {
      hash = (hash * 31 + r) & 0x7FFFFFFF;
    }
    return palettes[hash % palettes.length];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (image != null && KitImage.exists(image!)) {
      return Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        foregroundDecoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.border, width: 0.5),
        ),
        child: KitImage(image!, width: size, height: size),
      );
    }
    final tint = palette(seed ?? symbol)[0];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tint.withValues(alpha: 0.16),
        border: Border.all(color: tint.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Center(
        child: KitIcon(symbol, size: size * 0.46, color: tint),
      ),
    );
  }
}

/// ★ 4.5 (3.1k)
class RatingLabel extends StatelessWidget {
  const RatingLabel({super.key, required this.rating, required this.count});
  final double rating;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        KitIcon('star.fill', size: 12, color: c.star),
        const SizedBox(width: 4),
        Text(rating.toStringAsFixed(1), style: AppType.xs.copyWith(color: c.fg(0.9))),
        const SizedBox(width: 4),
        Text('(${Format.compact(count)})', style: AppType.xs.copyWith(color: c.fg(0.5))),
      ],
    );
  }
}

/// A round glass icon button (floating controls over art or content).
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 40,
    this.iconSize,
    this.tint,
    this.color,
    this.tooltip,
  });

  /// Kit icon name or symbol (see [KitIcon]).
  final String icon;
  final VoidCallback onPressed;
  final double size;
  final double? iconSize;
  final Color? tint;
  final Color? color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onPressed,
    scale: 0.9,
    semanticLabel: tooltip,
    child: Glass.circle(
      tint: tint,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: KitIcon(icon, size: iconSize ?? size * 0.45, color: color ?? context.colors.foreground),
        ),
      ),
    ),
  );
}

/// Plain icon button for app bars (no glass on bars).
class BarIconButton extends StatelessWidget {
  const BarIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 20,
    this.tooltip,
    this.color,
  });
  final String icon;
  final VoidCallback onPressed;
  final double size;
  final String? tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: tooltip,
    icon: KitIcon(icon, size: size, color: color ?? context.colors.foreground),
  );
}

/// Section title with an optional chevron action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.onTap, this.trailing});
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final row = Row(
      children: [
        Expanded(
          child: Text(title, style: AppType.xlSemibold.copyWith(color: c.foreground)),
        ),
        ?trailing,
        if (onTap != null) KitIcon('chevron.right', size: 18, color: c.fg(0.6)),
      ],
    );
    return onTap == null ? row : Pressable(onTap: onTap, scale: 0.98, child: row);
  }
}

/// Solid capsule call-to-action (white on dark, black on light).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
    this.title, {
    super.key,
    required this.onPressed,
    this.icon,
    this.height = 56,
    this.expand = true,
  });
  final String title;
  final VoidCallback? onPressed;
  final String? icon;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onPressed != null;
    return Pressable(
      onTap: onPressed,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.4,
        duration: const Duration(milliseconds: 200),
        child: Container(
          height: height,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
          decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                KitIcon(icon!, size: 18, color: c.primaryForeground),
                const SizedBox(width: Spacing.xs),
              ],
              Text(title, style: AppType.lgMedium.copyWith(color: c.primaryForeground)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Glass capsule secondary action.
class GlassButton extends StatelessWidget {
  const GlassButton(this.title, {super.key, required this.onPressed, this.icon, this.height = 52, this.expand = false});
  final String title;
  final VoidCallback onPressed;
  final String? icon;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onPressed,
      child: Glass(
        child: SizedBox(
          height: height,
          width: expand ? double.infinity : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[KitIcon(icon!, size: 18, color: c.foreground), const SizedBox(width: Spacing.xs)],
                Text(title, style: AppType.lgMedium.copyWith(color: c.foreground)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Verified seal (filled foreground with a background check).
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.size = 16});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Verified',
    child: SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          KitIcon('icon-badge-check', size: size, color: context.colors.foreground),
          KitIcon('icon-badge-check-mark', size: size, color: context.colors.background),
        ],
      ),
    ),
  );
}

/// The app's round brand mark (logo on a dark disc with a gradient ring).
class BrandBadge extends StatelessWidget {
  const BrandBadge({super.key, this.size = 100});
  final double size;

  @override
  Widget build(BuildContext context) {
    final a = p3(0.35, 0.18, 0.45), b = p3(0.62, 0.18, 0.55), d = p3(0.45, 0.16, 0.25);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(colors: [a, b, d, a]),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 0.75),
        boxShadow: [BoxShadow(color: b.withValues(alpha: 0.35), blurRadius: 36, offset: const Offset(0, 6))],
      ),
      child: Padding(
        padding: EdgeInsets.all(size * 0.2),
        child: DecoratedBox(
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF121316)),
          child: Transform.translate(
            offset: Offset(size * 0.02, -size * 0.04),
            child: Center(
              child: KitImage('logo-icon', height: size * 0.56, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }
}

/// Slowly moving color mesh behind hero content.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key, required this.colors, this.speed = 0.35});
  final List<Color> colors;
  final double speed;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 60));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.colors.background;
    final p = widget.colors.isEmpty ? [Colors.purple, Colors.pink, Colors.orange] : widget.colors;
    Color col(int i) => p[i % p.length];
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value * 60 * widget.speed;
        final cx = 0.18 * math.cos(t) * 2, cy = 0.14 * math.sin(t * 1.3) * 2;
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: base),
            _blob(Alignment(0, -1), col(0).withValues(alpha: 0.55), 1.0),
            _blob(Alignment(-1, 0), col(1).withValues(alpha: 0.6), 0.9),
            _blob(Alignment(1, 0), col(0).withValues(alpha: 0.6), 0.9),
            _blob(Alignment(cx, cy), col(2).withValues(alpha: 0.85), 1.1),
            _blob(Alignment(0, 1), col(1).withValues(alpha: 0.5), 1.0),
          ],
        );
      },
    );
  }

  Widget _blob(Alignment center, Color color, double radius) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(center: center, radius: radius, colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}

/// Formatting helpers.
class Format {
  /// 3h 54m / 42m
  static String short(int seconds) {
    final h = seconds ~/ 3600, m = (seconds % 3600) ~/ 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  /// 01:02:03
  static String clock(double seconds) {
    final s = math.max(0, seconds.floor());
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(s ~/ 3600)}:${two((s % 3600) ~/ 60)}:${two(s % 60)}';
  }

  /// 02:03 (or 1:02:03 when over an hour)
  static String minutes(double seconds) {
    final s = math.max(0, seconds.floor());
    String two(int v) => v.toString().padLeft(2, '0');
    if (s >= 3600) return '${s ~/ 3600}:${two((s % 3600) ~/ 60)}:${two(s % 60)}';
    return '${two(s ~/ 60)}:${two(s % 60)}';
  }

  /// 1.2k / 3.1M (compact number)
  static String compact(int value) {
    if (value >= 1000000) return '${_trim(value / 1000000)}M';
    if (value >= 1000) return '${_trim(value / 1000)}k';
    return '$value';
  }

  /// Same rounding as the iOS `ExploreCount.compact` (12.4k, 8k).
  static String count(int value) {
    if (value < 1000) return '$value';
    final thousands = (value / 100).round() / 10;
    return '${thousands == thousands.roundToDouble() ? thousands.toInt() : thousands.toStringAsFixed(1)}k';
  }

  static String _trim(double v) => v >= 10 || v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
}
