import 'package:flutter/material.dart';

import '../../design/glass.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../onboarding/spring_in.dart';
import 'personalization_draft.dart';

/// Floating glass bubbles for the genres picked on the first step. A bubble
/// pops in when a chip is selected and out when it is deselected. Up to seven
/// slots are shown; the last one turns into a "+N" bubble when more genres
/// are picked.
class GenreBubbles extends StatefulWidget {
  const GenreBubbles({super.key, required this.genres});
  final List<String> genres;

  static const slots = <(double, double, double)>[
    (0, 8, 104),
    (-104, -40, 72),
    (100, -52, 76),
    (-118, 70, 60),
    (112, 62, 64),
    (-30, -96, 58),
    (46, 104, 56),
  ];

  static const tints = <Color>[
    Color(0xFF8B5CF6),
    Color(0xFF0EA5E9),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
    Color(0xFF10B981),
    Color(0xFFEF4444),
    Color(0xFF6366F1),
  ];

  @override
  State<GenreBubbles> createState() => _GenreBubblesState();
}

class _Entry {
  _Entry(this.genre, this.index);
  final String genre;
  int index;
  bool leaving = false;
}

class _GenreBubblesState extends State<GenreBubbles> {
  final _entries = <_Entry>[];

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(GenreBubbles old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final shown = widget.genres.take(GenreBubbles.slots.length).toList();
    for (final e in _entries) {
      final i = shown.indexOf(e.genre);
      if (i < 0) {
        e.leaving = true;
      } else {
        e
          ..index = i
          ..leaving = false;
      }
    }
    for (final (i, g) in shown.indexed) {
      if (!_entries.any((e) => e.genre == g)) _entries.add(_Entry(g, i));
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.genres.length;
    final slots = GenreBubbles.slots;
    return ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          for (final e in _entries)
            _Bubble(
              key: ValueKey(e.genre),
              index: e.index,
              visible: !e.leaving,
              label: e.index == slots.length - 1 && total > slots.length ? '+${total - e.index}' : null,
              emoji: PersonalizationDraft.emojiFor(e.genre),
              onHidden: () => setState(() => _entries.remove(e)),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    super.key,
    required this.index,
    required this.visible,
    required this.emoji,
    required this.label,
    required this.onHidden,
  });

  final int index;
  final bool visible;
  final String emoji;

  /// Overflow text ("+3"); shown instead of the emoji when set.
  final String? label;
  final VoidCallback onHidden;

  @override
  Widget build(BuildContext context) {
    final (x, y, size) = GenreBubbles.slots[index];
    final tint = GenreBubbles.tints[index % GenreBubbles.tints.length];
    return SpringIn(
      visible: visible,
      curve: Motion.pop,
      duration: Motion.springDuration,
      onHidden: onHidden,
      builder: (context, t, fade, child) => Opacity(
        opacity: fade,
        child: Transform.scale(scale: 0.3 + 0.7 * t, child: child),
      ),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: Offset(x, y)),
        duration: Motion.springDuration,
        curve: Motion.pop,
        builder: (context, offset, child) => Transform.translate(offset: offset, child: child),
        child: Floating(
          amplitude: 6,
          rotation: 3,
          period: Duration(milliseconds: (4000 + index * 600)),
          phase: index * 0.37,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: size),
            duration: Motion.springDuration,
            curve: Motion.pop,
            builder: (context, s, _) => Glass.circle(
              tint: tint.withValues(alpha: 0.18),
              child: SizedBox(
                width: s,
                height: s,
                child: Center(
                  child: label != null
                      ? Text(
                          label!,
                          style: TextStyle(
                            fontSize: s * 0.3,
                            fontWeight: FontWeight.w600,
                            height: 1,
                            color: context.colors.foreground,
                          ),
                        )
                      : Text(emoji, style: TextStyle(fontSize: s * 0.44, height: 1)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
