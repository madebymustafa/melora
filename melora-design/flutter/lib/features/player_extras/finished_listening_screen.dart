import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../player/player_theme.dart';
import '../reviews/rating_reviews_screen.dart';
import 'share_book_sheet.dart';

/// Celebration card shown when a book ends: cover, a short summary and three
/// follow-up actions, floating over the dimmed player.
class FinishedListeningScreen extends StatelessWidget {
  const FinishedListeningScreen({super.key, required this.book, this.onClose});
  final Book book;

  /// Closes the screen; defaults to popping the current route.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => PlayerDark(
    child: _FinishedBody(book: book, onClose: onClose),
  );
}

class _FinishedBody extends StatelessWidget {
  const _FinishedBody({required this.book, this.onClose});
  final Book book;
  final VoidCallback? onClose;

  void _close(BuildContext context) {
    if (onClose != null) {
      onClose!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _rateAndReview(BuildContext context) {
    final navigator = Navigator.of(context);
    _close(context);
    navigator.push(MaterialPageRoute(builder: (_) => RatingReviewsScreen(book: book)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: hexColor(book.coverColor).withValues(alpha: 0.55)),
          ColoredBox(color: Colors.black.withValues(alpha: 0.7)),
          SafeArea(
            child: Center(child: SingleChildScrollView(child: _card(context))),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context) {
    final c = context.colors;
    final label = TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.foreground);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(Radii.xxl),
        child: ColoredBox(
          color: c.elevated,
          child: Stack(
            children: [
              const Positioned(
                top: -5,
                left: 0,
                right: 0,
                child: IgnorePointer(child: KitImage('finished-confetti', fit: BoxFit.fitWidth)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Spacing.md,
                  Spacing.md + Spacing.xl + Spacing.xs,
                  Spacing.md,
                  Spacing.md + Spacing.xs,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Appear(
                      delay: const Duration(milliseconds: 100),
                      scale: 0.8,
                      curve: Motion.pop,
                      child: BookCover.book(book, width: 128, radius: Radii.sm),
                    ),
                    const SizedBox(height: Spacing.lg),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                      child: Column(
                        children: [
                          Text(
                            'You’ve finished ${book.title}!',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: c.foreground),
                          ),
                          const SizedBox(height: Spacing.xs),
                          Text(
                            '${Format.short(book.durationSeconds)} well spent. Ready to share your thoughts?',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: c.fg(0.7)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Spacing.lg),
                    Pressable(
                      onTap: () => _rateAndReview(context),
                      child: Container(
                        height: 48,
                        width: double.infinity,
                        decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            KitIcon('icon-star', size: 16, color: c.primaryForeground),
                            const SizedBox(width: Spacing.xs),
                            Text('Rate & Review', style: label.copyWith(color: c.primaryForeground)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: Spacing.sm),
                    Pressable(
                      onTap: () => showShareBookSheet(context, book),
                      child: SizedBox(
                        height: 48,
                        width: double.infinity,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            KitIcon('square.and.arrow.up', size: 16, color: c.foreground),
                            const SizedBox(width: Spacing.xs),
                            Text('Share Progress', style: label),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: Spacing.sm),
                    Pressable(
                      onTap: () => _close(context),
                      child: SizedBox(
                        height: 48,
                        width: double.infinity,
                        child: Center(child: Text('Discover What’s Next', style: label)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
