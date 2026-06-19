import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'wrapped_components.dart';
import 'wrapped_stats.dart';

/// Shown when the story ends: a shareable summary card, shared as an image.
class WrappedShareSheet extends StatefulWidget {
  const WrappedShareSheet({super.key, required this.stats, required this.onReplay, required this.onClose});
  final WrappedStats stats;
  final VoidCallback onReplay;
  final VoidCallback onClose;

  @override
  State<WrappedShareSheet> createState() => _WrappedShareSheetState();
}

class _WrappedShareSheetState extends State<WrappedShareSheet> {
  final _cardKey = GlobalKey();

  Future<void> _share() async {
    final stats = widget.stats;
    final subject = 'My ${stats.year} Wrapped';
    try {
      final boundary = _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      final image = await boundary?.toImage(pixelRatio: math.max(3, MediaQuery.devicePixelRatioOf(context)));
      final bytes = await image?.toByteData(format: ui.ImageByteFormat.png);
      if (bytes != null) {
        await SharePlus.instance.share(
          ShareParams(
            text: stats.shareText,
            subject: subject,
            files: [
              XFile.fromData(bytes.buffer.asUint8List(), mimeType: 'image/png', name: 'wrapped-${stats.year}.png'),
            ],
            fileNameOverrides: ['wrapped-${stats.year}.png'],
          ),
        );
        return;
      }
    } catch (_) {}
    await SharePlus.instance.share(ShareParams(text: stats.shareText, subject: subject));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final stats = widget.stats;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: Spacing.xs),
              child: IconButton(
                tooltip: 'Close',
                onPressed: widget.onClose,
                icon: KitIcon('xmark', size: 17, color: c.foreground),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Appear(
                  delay: const Duration(milliseconds: 50),
                  scale: 0.85,
                  child: Transform.rotate(
                    angle: -2 * math.pi / 180,
                    child: Container(
                      width: 220,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 48,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: RepaintBoundary(
                        key: _cardKey,
                        child: WrappedShareCard(stats: stats),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.lg),
                Appear(
                  delay: const Duration(milliseconds: 150),
                  child: Column(
                    children: [
                      Text('That’s a wrap!', style: AppType.title2.copyWith(color: c.foreground)),
                      const SizedBox(height: Spacing.xxs),
                      Text(
                        'Share your ${stats.year} listening story with friends.',
                        textAlign: TextAlign.center,
                        style: AppType.base.copyWith(color: c.foregroundMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Spacing.lg),
                Appear(
                  delay: const Duration(milliseconds: 250),
                  child: Column(
                    children: [
                      Pressable(
                        onTap: _share,
                        semanticLabel: 'Share',
                        child: Container(
                          height: 48,
                          decoration: ShapeDecoration(color: c.primary, shape: const StadiumBorder()),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              KitIcon('square.and.arrow.up', size: 16, color: c.primaryForeground),
                              const SizedBox(width: Spacing.xs),
                              Text('Share', style: AppType.smMedium.copyWith(color: c.primaryForeground)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: Spacing.sm),
                      GlassButton('Watch again', onPressed: widget.onReplay, height: 48, expand: true),
                    ],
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

/// The story-sized summary card (intro slide palette).
class WrappedShareCard extends StatelessWidget {
  const WrappedShareCard({super.key, required this.stats});
  final WrappedStats stats;

  @override
  Widget build(BuildContext context) {
    final palette = WrappedSlide.intro.palette;
    Widget stat(String value, String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: palette.ink),
          ),
          const SizedBox(width: Spacing.xs),
          Flexible(
            child: Text(label, style: TextStyle(fontSize: 14, color: palette.ink.withValues(alpha: 0.75))),
          ),
        ],
      ),
    );

    return ClipRSuperellipse(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 9 / 16,
        child: ColoredBox(
          color: palette.background,
          child: Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 220 - Spacing.lg * 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${stats.year}',
                      style: TextStyle(fontSize: 56, fontWeight: FontWeight.w800, color: palette.accent, height: 1.15),
                    ),
                    Text(
                      'wrapped',
                      style: TextStyle(fontSize: 34, fontWeight: FontWeight.w300, color: palette.accent, height: 1.2),
                    ),
                    const SizedBox(height: Spacing.md),
                    _CoverFan(),
                    const SizedBox(height: Spacing.md),
                    stat('${stats.hours}', 'hours listened'),
                    stat('${stats.completedCount}', 'books completed'),
                    stat(stats.topCategoryName, 'top genre'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Four overlapping, slightly rotated covers.
class _CoverFan extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const overlap = 18.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth + overlap * 3) / 4;
        final height = width / 0.73;
        return SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < 4; i++)
                Positioned(
                  left: i * (width - overlap),
                  top: 0,
                  width: width,
                  height: height,
                  child: Transform.rotate(
                    angle: ((i - 2) * 5 + 2) * math.pi / 180,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: KitImage(WrappedContent.covers[i], width: width, height: height),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
