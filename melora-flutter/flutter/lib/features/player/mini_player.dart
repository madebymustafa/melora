import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/glass.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// Floating glass mini player above the tab bar. Tapping it opens the
/// full-screen player.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key, required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final player = AppServices.player;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final book = player.book;
        if (book == null) return const SizedBox.shrink();
        final c = context.colors;
        return Semantics(
          button: true,
          label: 'Now playing: ${book.title}. Open player',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onOpen,
            onVerticalDragEnd: (d) {
              if ((d.primaryVelocity ?? 0) < -200) onOpen();
            },
            child: Glass(
              radius: 24,
              strong: true,
              child: SizedBox(
                height: 60,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
                      child: Row(
                        children: [
                          BookCover.book(book, width: 36, radius: 6),
                          const SizedBox(width: Spacing.sm),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppType.smMedium.copyWith(color: c.foreground),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${Format.clock(player.duration - player.currentTime)} left',
                                  style: AppType.xs.copyWith(
                                    color: c.fg(0.6),
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Pressable(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              player.togglePlayPause();
                            },
                            semanticLabel: player.isPlaying ? 'Pause' : 'Play',
                            child: SizedBox.square(
                              dimension: 40,
                              child: Center(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 180),
                                  transitionBuilder: (child, a) => ScaleTransition(
                                    scale: a,
                                    child: FadeTransition(opacity: a, child: child),
                                  ),
                                  child: KitIcon(
                                    player.isPlaying ? 'pause.fill' : 'play.fill',
                                    key: ValueKey(player.isPlaying),
                                    size: 20,
                                    color: c.foreground,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Pressable(
                            onTap: () => player.skip(15),
                            semanticLabel: 'Skip forward 15 seconds',
                            child: SizedBox.square(
                              dimension: 40,
                              child: Center(child: KitIcon('goforward.15', size: 20, color: c.foreground)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: Spacing.md,
                      right: Spacing.md,
                      bottom: 4,
                      child: AppProgressBar(value: player.progress, height: 2, color: c.fg(0.8)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
