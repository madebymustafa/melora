import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/models.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// Gift sheet: a short pitch, what the recipient gets and a share-link button.
class GiftScreen extends StatelessWidget {
  const GiftScreen({super.key, this.book});
  final Book? book;

  String get _shareText {
    final b = book;
    if (b != null) {
      return 'I\'m gifting you "${b.title}". Join through my link and get a free trial with exclusive perks.';
    }
    return 'Join through my link and get a free trial with exclusive perks.';
  }

  void _share(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    SharePlus.instance.share(
      ShareParams(
        text: _shareText,
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.background,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, 0),
              child: Row(
                children: [
                  const Spacer(),
                  GlassIconButton(icon: 'xmark', tooltip: 'Close', onPressed: () => Navigator.of(context).maybePop()),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.lg),
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: Spacing.lg),
                      child: Appear(child: BrandBadge(size: 100)),
                    ),
                    const SizedBox(height: Spacing.lg + Spacing.xs),
                    Appear(
                      delay: Motion.stagger,
                      child: Column(
                        children: [
                          Text(
                            'Gift a Story, Share the Experience',
                            textAlign: TextAlign.center,
                            style: AppType.xlSemibold.copyWith(color: c.foreground),
                          ),
                          const SizedBox(height: Spacing.xs),
                          Text(
                            'Send this book to a friend, they’ll get a free trial and exclusive perks just for joining through your link.',
                            textAlign: TextAlign.center,
                            style: AppType.base.copyWith(color: c.fg(0.7)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Spacing.lg),
                    Appear(delay: Motion.stagger * 2, child: _perks(context)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.xs),
              child: Builder(
                builder: (buttonContext) => Pressable(
                  onTap: () => _share(buttonContext),
                  child: Container(
                    height: 48,
                    width: double.infinity,
                    decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Send Link', style: AppType.smMedium.copyWith(color: c.primaryForeground)),
                        const SizedBox(width: Spacing.xs),
                        KitIcon('lucide-send', size: 16, color: c.primaryForeground),
                      ],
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

  Widget _perks(BuildContext context) {
    final c = context.colors;
    final cupertino = context.isCupertino;
    final dark = c.isDark;
    final perks = <(IconData, Color, String)>[
      (
        cupertino ? CupertinoIcons.book_solid : Icons.library_books_rounded,
        dark ? p3(0.45, 0.55, 1.0) : p3(0.3, 0.42, 0.95),
        '7 days of unlimited listening for free',
      ),
      (
        cupertino ? CupertinoIcons.percent : Icons.percent_rounded,
        dark ? p3(0.2, 0.8, 0.5) : p3(0.05, 0.65, 0.4),
        'Continue with 10% off their first month',
      ),
      (
        cupertino ? CupertinoIcons.headphones : Icons.headphones_rounded,
        dark ? p3(1.0, 0.45, 0.4) : p3(0.92, 0.32, 0.3),
        'Instant access to thousands of audiobooks',
      ),
      (
        cupertino ? CupertinoIcons.chat_bubble_2_fill : Icons.forum_rounded,
        dark ? p3(0.75, 0.45, 1.0) : p3(0.6, 0.32, 0.92),
        'Join you in discussing this book together',
      ),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: ShapeDecoration(
        color: c.card,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
          side: BorderSide(color: c.border, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What They’ll Get?', style: AppType.lgMedium.copyWith(color: c.foreground)),
          const SizedBox(height: Spacing.md),
          for (var i = 0; i < perks.length; i++) ...[
            if (i > 0) const SizedBox(height: Spacing.sm),
            Row(
              children: [
                SizedBox(
                  width: 22,
                  child: Center(child: Icon(perks[i].$1, size: 15, color: perks[i].$2)),
                ),
                const SizedBox(width: Spacing.xs),
                Expanded(
                  child: Text(perks[i].$3, style: AppType.sm.copyWith(color: c.fg(0.9))),
                ),
              ],
            ),
          ],
          const SizedBox(height: Spacing.md),
          Container(height: 0.5, color: c.border),
          const SizedBox(height: Spacing.md),
          Text(
            'No credit card required to start. After the free trial, subscription continues at \$4.49/month (10% discount applied).',
            style: AppType.xs.copyWith(color: c.fg(0.7)),
          ),
        ],
      ),
    );
  }
}
