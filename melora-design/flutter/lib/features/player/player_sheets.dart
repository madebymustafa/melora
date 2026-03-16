import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// Chapter list; the current chapter shows a pause/play badge.
class ChaptersSheet extends StatelessWidget {
  const ChaptersSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final player = AppServices.player;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final c = context.colors;
        final chapters = player.book?.chapters ?? const [];
        return SheetScaffold(
          title: player.book?.title ?? '',
          padding: EdgeInsets.zero,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
            itemCount: chapters.length,
            separatorBuilder: (_, _) => Container(height: 0.5, color: c.border),
            itemBuilder: (context, index) {
              final chapter = chapters[index];
              final current = index == player.chapterIndex;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  player.selectChapter(index);
                  Navigator.of(context).pop();
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 76),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              chapter.title,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.foreground),
                            ),
                            const SizedBox(height: Spacing.xs),
                            Text(
                              Format.short(chapter.durationSeconds),
                              style: TextStyle(fontSize: 12, color: c.fg(0.6)),
                            ),
                          ],
                        ),
                      ),
                      if (current)
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: KitIcon(
                            player.isPlaying ? 'icon-pause-solid' : 'icon-play-solid',
                            size: 16,
                            color: c.primaryForeground,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Sleep timer: a ruler to pick the minutes, then "Start".
class SleepTimerSheet extends StatefulWidget {
  const SleepTimerSheet({super.key});

  @override
  State<SleepTimerSheet> createState() => _SleepTimerSheetState();
}

class _SleepTimerSheetState extends State<SleepTimerSheet> {
  static const _tick = 24.0;
  static final _steps = [for (var i = 1; i <= 24; i++) i * 5];
  late final ScrollController _scroll = ScrollController(initialScrollOffset: _steps.indexOf(20) * _tick);
  int _minutes = 20;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final index = (_scroll.offset / _tick).round().clamp(0, _steps.length - 1);
    final value = _steps[index];
    if (value != _minutes) {
      HapticFeedback.selectionClick();
      setState(() => _minutes = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final player = AppServices.player;
    return SheetScaffold(
      title: 'Sleep timer',
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: Spacing.xs),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, a) => FadeTransition(opacity: a, child: child),
            child: Text(
              '$_minutes min',
              key: ValueKey(_minutes),
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: c.foreground),
            ),
          ),
          const SizedBox(height: Spacing.md),
          _ruler(c),
          Padding(
            padding: const EdgeInsets.all(Spacing.md),
            child: Pressable(
              onTap: () {
                if (player.sleepDeadline != null) {
                  player.setSleepTimer(null);
                } else {
                  player.setSleepTimer(_minutes);
                }
                Navigator.of(context).pop();
              },
              child: Container(
                height: 48,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                child: Text(
                  player.sleepDeadline != null ? 'Turn off' : 'Start',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.primaryForeground),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ruler(AppColors c) => SizedBox(
    height: 96,
    child: LayoutBuilder(
      builder: (context, box) {
        final inset = (box.maxWidth - _tick) / 2;
        return Semantics(
          label: 'Minutes',
          value: '$_minutes',
          child: ListView.builder(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            physics: const _SnapPhysics(_tick),
            padding: EdgeInsets.symmetric(horizontal: inset),
            itemExtent: _tick,
            itemCount: _steps.length,
            itemBuilder: (context, i) {
              final selected = _steps[i] == _minutes;
              return Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 1,
                  height: selected ? 90 : 48,
                  decoration: BoxDecoration(color: c.fg(selected ? 0.9 : 0.25), borderRadius: BorderRadius.circular(1)),
                ),
              );
            },
          ),
        );
      },
    ),
  );
}

/// Snaps a scroll view to multiples of [extent].
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics(this.extent, {super.parent});
  final double extent;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) => _SnapPhysics(extent, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    final tolerance = toleranceFor(position);
    final projected = position.pixels + velocity * 0.3;
    final target = ((projected / extent).round() * extent).clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() < tolerance.distance && velocity.abs() < tolerance.velocity) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: tolerance);
  }

  @override
  bool get allowImplicitScrolling => false;
}
