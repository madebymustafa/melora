import 'package:flutter/material.dart';

import '../../app/nav.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// "No connection" state with a banner and a shortcut to downloaded books.
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key});

  static final _bannerRed = p3(0.86, 0.15, 0.15);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final repo = AppServices.repo;
    final downloads = repo.books.take(3).toList();
    final downloadColor = c.isDark ? p3(0.95, 0.25, 0.3) : p3(0.86, 0.15, 0.15);

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(backgroundColor: c.background),
      body: ListView(
        padding: EdgeInsets.only(bottom: Spacing.xl + AppNav.bottomInset(context)),
        children: [
          Appear(delay: const Duration(milliseconds: 50), child: _banner()),
          if (downloads.isNotEmpty)
            Appear(
              delay: const Duration(milliseconds: 150),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.lg, Spacing.md, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Downloads', style: AppType.lgMedium.copyWith(color: c.foreground)),
                    for (var i = 0; i < downloads.length; i++) ...[
                      const SizedBox(height: Spacing.md),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BookCover.book(downloads[i], width: 64),
                          const SizedBox(width: Spacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  downloads[i].title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppType.smMedium.copyWith(color: c.foreground),
                                ),
                                const SizedBox(height: Spacing.xxs),
                                Text(
                                  repo.author(downloads[i].authorId)?.name ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppType.xs.copyWith(color: c.foregroundMuted),
                                ),
                                const SizedBox(height: Spacing.xxs * 2),
                                ExploreProgressBar(fraction: 0.2 + 0.3 * i),
                                const SizedBox(height: Spacing.xxs),
                                Text(
                                  '${Format.short(downloads[i].durationSeconds)} left',
                                  style: AppType.xs.copyWith(color: c.fg(0.7)),
                                ),
                              ],
                            ),
                          ),
                          KitIcon('lucide-download', size: 16, color: downloadColor),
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

  /// Red connectivity banner.
  Widget _banner() => Container(
    width: double.infinity,
    color: _bannerRed,
    padding: const EdgeInsets.all(Spacing.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: KitIcon('lucide-wifi-off', size: 16, color: Colors.white),
        ),
        const SizedBox(width: Spacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("You're Offline", style: AppType.lgMedium.copyWith(color: Colors.white)),
              const SizedBox(height: Spacing.xxs),
              Text(
                "No internet connection right now. Don't worry, you can still enjoy your downloads.",
                style: AppType.sm.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
