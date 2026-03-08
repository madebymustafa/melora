import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

enum _Filter {
  all('All'),
  ai('Ai Voice'),
  narrators('Narrators');

  const _Filter(this.title);
  final String title;
}

/// "Choose Your Narrator" sheet content: filter, narrator list and sample playback.
///
/// Sample playback is simulated (an animated waveform and progress ring); no
/// audio is played. Tapping a row selects the narrator and reports it via [onSelect].
class ChooseNarratorScreen extends StatefulWidget {
  const ChooseNarratorScreen({super.key, required this.book, this.onSelect});
  final Book book;
  final ValueChanged<Narrator>? onSelect;

  @override
  State<ChooseNarratorScreen> createState() => _ChooseNarratorScreenState();
}

class _ChooseNarratorScreenState extends State<ChooseNarratorScreen> {
  static const _sampleDuration = Duration(seconds: 6);

  /// Mock AI voice offered next to the human narrators.
  static const _aiVoice = Narrator(
    id: 'ai-aurora',
    name: 'Aurora',
    bio: 'AI generated voice',
    avatarSymbol: 'waveform.circle.fill',
    avatarImage: 'voice-aurora',
    followers: 9000,
  );

  _Filter _filter = _Filter.all;
  String? _selectedId;
  String? _playingId;
  Timer? _sampleTimer;

  bool _isAI(Narrator n) => n.id.startsWith('ai-');

  List<Narrator> get _voices {
    final all = [...AppServices.repo.narrators, _aiVoice];
    return switch (_filter) {
      _Filter.all => all,
      _Filter.ai => all.where(_isAI).toList(),
      _Filter.narrators => all.where((n) => !_isAI(n)).toList(),
    };
  }

  int _titleCount(Narrator n) =>
      _isAI(n) ? 12 : math.max(1, AppServices.repo.books.where((b) => b.narratorId == n.id).length);

  @override
  void dispose() {
    _sampleTimer?.cancel();
    super.dispose();
  }

  void _choose(Narrator n) {
    if ((_selectedId ?? widget.book.narratorId) != n.id) HapticFeedback.selectionClick();
    setState(() => _selectedId = n.id);
    widget.onSelect?.call(n);
  }

  void _toggleSample(String id) {
    if (_playingId == id) {
      _stopSample();
      return;
    }
    _sampleTimer?.cancel();
    setState(() => _playingId = id);
    _sampleTimer = Timer(_sampleDuration, () {
      if (mounted) setState(() => _playingId = null);
    });
  }

  void _stopSample() {
    _sampleTimer?.cancel();
    setState(() => _playingId = null);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final voices = _voices;
    return Material(
      color: c.elevated,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, 0),
          child: Column(
            children: [
              _header(context),
              const SizedBox(height: Spacing.md),
              Text(
                'You can change how this book sounds anytime. Pick from professional narrators already available, or let AI generate a voice that matches your style. Once selected, the book will play in that voice.',
                textAlign: TextAlign.center,
                style: AppType.xs.copyWith(color: c.fg(0.7)),
              ),
              const SizedBox(height: Spacing.md),
              SizedBox(
                width: 227,
                child: AppSegmented<_Filter>(
                  segments: {for (final f in _Filter.values) f: f.title},
                  value: _filter,
                  onChanged: (f) {
                    HapticFeedback.selectionClick();
                    setState(() => _filter = f);
                  },
                ),
              ),
              const SizedBox(height: Spacing.md),
              Expanded(
                child: AnimatedSwitcher(
                  duration: Motion.smoothDuration,
                  child: ListView.builder(
                    key: ValueKey(_filter),
                    padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + Spacing.md),
                    itemCount: voices.length,
                    itemBuilder: (context, i) {
                      final voice = voices[i];
                      return Appear(
                        delay: Duration(milliseconds: 50 * i),
                        scale: 0.97,
                        offset: 8,
                        child: _NarratorRow(
                          narrator: voice,
                          titles: _titleCount(voice),
                          isAI: _isAI(voice),
                          isPlaying: _playingId == voice.id,
                          sampleDuration: _sampleDuration,
                          onToggleSample: () => _toggleSample(voice.id),
                          onSelect: () => _choose(voice),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text('Choose Your Narrator', style: AppType.baseMedium.copyWith(color: c.foreground)),
          Align(
            alignment: Alignment.centerRight,
            child: Pressable(
              semanticLabel: 'Close',
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: c.muted, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: KitIcon('icon-close', size: 16, color: c.foreground),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// MARK: - Row

class _NarratorRow extends StatefulWidget {
  const _NarratorRow({
    required this.narrator,
    required this.titles,
    required this.isAI,
    required this.isPlaying,
    required this.sampleDuration,
    required this.onToggleSample,
    required this.onSelect,
  });

  final Narrator narrator;
  final int titles;
  final bool isAI;
  final bool isPlaying;
  final Duration sampleDuration;
  final VoidCallback onToggleSample;
  final VoidCallback onSelect;

  @override
  State<_NarratorRow> createState() => _NarratorRowState();
}

class _NarratorRowState extends State<_NarratorRow> with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(vsync: this, duration: widget.sampleDuration);

  @override
  void initState() {
    super.initState();
    if (widget.isPlaying) _progress.forward(from: 0);
  }

  @override
  void didUpdateWidget(_NarratorRow old) {
    super.didUpdateWidget(old);
    if (widget.isPlaying != old.isPlaying) {
      if (widget.isPlaying) {
        _progress.duration = widget.sampleDuration;
        _progress.forward(from: 0);
      } else {
        _progress.animateBack(0, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final n = widget.narrator;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      foregroundDecoration: _BottomHairline(color: c.border, inset: 80),
      child: Row(
        children: [
          Pressable(
            semanticLabel: widget.isPlaying ? 'Pause sample' : 'Play sample',
            onTap: widget.onToggleSample,
            child: _avatar(c),
          ),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Pressable(
              onTap: widget.onSelect,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                widget.isAI ? '${n.name} (AI Voice)' : n.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.smMedium.copyWith(color: c.fg(0.9)),
                              ),
                            ),
                            const SizedBox(width: Spacing.xxs),
                            if (widget.isAI) const _AIBadge() else const PersonVerifiedBadge(),
                          ],
                        ),
                      ),
                      const SizedBox(width: Spacing.md),
                      const ExploreMoreIcon(),
                    ],
                  ),
                  const SizedBox(height: Spacing.xs),
                  AnimatedSwitcher(
                    duration: Motion.smoothDuration,
                    layoutBuilder: (current, previous) =>
                        Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
                    child: widget.isPlaying
                        ? const SizedBox(key: ValueKey('wave'), height: 16, child: _NarratorWaveform())
                        : Row(
                            key: const ValueKey('meta'),
                            children: [
                              Text(
                                '${Format.count(n.followers)} Followers',
                                style: AppType.xs.copyWith(color: c.fg(0.6)),
                              ),
                              const SizedBox(width: Spacing.xxs),
                              Text('•', style: AppType.xs.copyWith(color: c.fg(0.5))),
                              const SizedBox(width: Spacing.xxs),
                              Text(
                                widget.titles == 1 ? '1 Title' : '${widget.titles} Titles',
                                style: AppType.xs.copyWith(color: c.fg(0.6)),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(AppColors c) => SizedBox.square(
    dimension: 68,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Avatar(image: widget.narrator.avatarImage, symbol: widget.narrator.avatarSymbol, size: 64),
        AnimatedOpacity(
          opacity: widget.isPlaying ? 1 : 0,
          duration: Motion.smoothDuration,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const KitIcon('icon-pause', size: 18, color: Colors.white),
          ),
        ),
        AnimatedBuilder(
          animation: _progress,
          builder: (context, _) =>
              CustomPaint(size: const Size.square(68), painter: _RingPainter(_progress.value, c.destructive)),
        ),
      ],
    ),
  );
}

class _AIBadge extends StatelessWidget {
  const _AIBadge();

  @override
  Widget build(BuildContext context) => Container(
    height: 24,
    padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
    decoration: ShapeDecoration(
      color: hexColor('#4C2A9A'),
      shape: StadiumBorder(side: BorderSide(color: hexColor('#7C5CE0').withValues(alpha: 0.5))),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const KitIcon('icon-sparkles', size: 14, color: Colors.white),
        const SizedBox(width: Spacing.xxs),
        Text('AI', style: AppType.xsMedium.copyWith(color: Colors.white)),
      ],
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.progress, this.color);
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Offset.zero & size, -math.pi / 2, 2 * math.pi * progress, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.color != color;
}

/// Hairline along the bottom edge, inset from the leading side.
class _BottomHairline extends Decoration {
  const _BottomHairline({required this.color, required this.inset});
  final Color color;
  final double inset;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _BottomHairlinePainter(color, inset);
}

class _BottomHairlinePainter extends BoxPainter {
  _BottomHairlinePainter(this.color, this.inset);
  final Color color;
  final double inset;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration cfg) {
    final size = cfg.size ?? Size.zero;
    canvas.drawRect(
      Rect.fromLTWH(offset.dx + inset, offset.dy + size.height - 0.5, size.width - inset, 0.5),
      Paint()..color = color,
    );
  }
}

// MARK: - Waveform

/// Small animated bar waveform shown while a sample "plays".
class _NarratorWaveform extends StatefulWidget {
  const _NarratorWaveform();

  @override
  State<_NarratorWaveform> createState() => _NarratorWaveformState();
}

class _NarratorWaveformState extends State<_NarratorWaveform> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((elapsed) => setState(() => _t = elapsed.inMicroseconds / 1e6));
  double _t = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      if (_ticker.isActive) _ticker.stop();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = Motion.reduced(context);
    final color = context.colors.fg(0.8);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < 24; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          Container(
            width: 3,
            height: 4 + 14 * (reduce ? 0.5 : (math.sin(_t * 6 + i * 0.7) + math.sin(_t * 3.3 + i * 1.9) + 2) / 4),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(1.5)),
          ),
        ],
      ],
    );
  }
}
