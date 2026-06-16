import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'review_components.dart';

/// Two-step "Write a review" flow followed by a small celebratory success state.
///
/// 1. Pick the emotions the title evoked.
/// 2. Rate with stars and write a few words.
///
/// The finished review is handed to [onSubmit]; [onFinish] fires when the
/// user leaves the flow (Back on step 1, Cancel, or Done on the success state).
class WriteReviewFlowScreen extends StatefulWidget {
  const WriteReviewFlowScreen({super.key, required this.book, this.onFinish, this.onSubmit});
  final Book book;

  /// Leaves the flow; defaults to popping the current route.
  final VoidCallback? onFinish;

  /// Receives the submitted review.
  final ValueChanged<Review>? onSubmit;

  @override
  State<WriteReviewFlowScreen> createState() => _WriteReviewFlowScreenState();
}

enum _Step { feelings, write, success }

class _WriteReviewFlowScreenState extends State<WriteReviewFlowScreen> {
  static const _characterLimit = 500;

  _Step _step = _Step.feelings;
  bool _forward = true;
  final Set<String> _selectedEmotions = {};
  int _rating = 0;
  final _text = TextEditingController();
  final _editorFocus = FocusNode();
  Timer? _focusTimer;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focusTimer?.cancel();
    _text.dispose();
    _editorFocus.dispose();
    super.dispose();
  }

  void _finish() {
    if (widget.onFinish != null) {
      widget.onFinish!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _go(_Step next, {required bool forward}) {
    setState(() {
      _forward = forward;
      _step = next;
    });
    if (next == _Step.write) {
      _focusTimer?.cancel();
      _focusTimer = Timer(const Duration(milliseconds: 450), () {
        if (mounted && _step == _Step.write) _editorFocus.requestFocus();
      });
    }
  }

  bool get _canSend => _rating > 0 && _text.text.trim().isNotEmpty;

  void _submit() {
    if (!_canSend) return;
    final tags = [
      for (final e in _ReviewEmotion.all)
        if (_selectedEmotions.contains(e.label)) e.label.toLowerCase(),
    ];
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final review = Review(
      id: 'review-${now.microsecondsSinceEpoch}',
      bookId: widget.book.id,
      userName: 'You',
      rating: _rating,
      text: _text.text.trim(),
      tags: tags,
      likes: 0,
      comments: 0,
      date: '${now.year}-${two(now.month)}-${two(now.day)}',
    );
    _editorFocus.unfocus();
    widget.onSubmit?.call(review);
    _go(_Step.success, forward: true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final Widget child = switch (_step) {
      _Step.feelings => _feelingsStep(context),
      _Step.write => _writeStep(context),
      _Step.success => _successStep(context),
    };
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: Motion.springDuration,
          switchInCurve: Motion.spring,
          switchOutCurve: Curves.easeOut,
          transitionBuilder: (child, animation) {
            final isSuccess = child.key == const ValueKey(_Step.success);
            if (isSuccess) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(animation), child: child),
              );
            }
            final incoming = child.key == ValueKey(_step);
            final dx = (incoming ? 60.0 : -60.0) * (_forward ? 1 : -1);
            return AnimatedBuilder(
              animation: animation,
              child: child,
              builder: (context, child) => Opacity(
                opacity: animation.value.clamp(0, 1),
                child: Transform.translate(offset: Offset(dx * (1 - animation.value), 0), child: child),
              ),
            );
          },
          child: KeyedSubtree(key: ValueKey(_step), child: child),
        ),
      ),
    );
  }

  // MARK: Step 1 — feelings

  Widget _feelingsStep(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.lg, Spacing.md, Spacing.xs),
      child: Column(
        children: [
          Row(
            children: [
              Pressable(
                onTap: _finish,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    KitIcon('chevron.left', size: 20, color: c.foreground),
                    const SizedBox(width: Spacing.sm),
                    Text('Back', style: AppType.lgMedium.copyWith(color: c.foreground)),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: Spacing.md),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(Spacing.lg),
                  decoration: ShapeDecoration(
                    color: c.elevated,
                    shape: RoundedSuperellipseBorder(
                      borderRadius: BorderRadius.circular(Radii.xl),
                      side: BorderSide(color: c.border, width: 0.5),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'How did this title make you feel?',
                        textAlign: TextAlign.center,
                        style: AppType.lgMedium.copyWith(color: c.foreground),
                      ),
                      const SizedBox(height: Spacing.sm),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
                        child: Text(
                          'Pick the emotions that best match your listening experience.',
                          textAlign: TextAlign.center,
                          style: AppType.xs.copyWith(color: c.foregroundMuted),
                        ),
                      ),
                      const SizedBox(height: Spacing.sm + Spacing.sm),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 12,
                        children: [
                          for (var i = 0; i < _ReviewEmotion.all.length; i++)
                            Appear(
                              delay: Duration(milliseconds: 100 + i * 40),
                              scale: 0.7,
                              offset: 8,
                              child: _EmotionChip(
                                emotion: _ReviewEmotion.all[i],
                                isSelected: _selectedEmotions.contains(_ReviewEmotion.all[i].label),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  final id = _ReviewEmotion.all[i].label;
                                  setState(
                                    () => _selectedEmotions.contains(id)
                                        ? _selectedEmotions.remove(id)
                                        : _selectedEmotions.add(id),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: Spacing.md),
          PrimaryButton('Next', onPressed: () => _go(_Step.write, forward: true)),
        ],
      ),
    );
  }

  // MARK: Step 2 — rate and write

  Widget _writeStep(BuildContext context) {
    final c = context.colors;
    final user = AppServices.repo.user;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.lg, Spacing.md, Spacing.xs),
      child: Column(
        children: [
          Row(
            children: [
              Pressable(
                onTap: _finish,
                child: Text('Cancel', style: AppType.base.copyWith(color: c.foreground)),
              ),
              const Spacer(),
              AnimatedOpacity(
                opacity: _canSend ? 1 : 0.4,
                duration: const Duration(milliseconds: 250),
                child: Pressable(
                  semanticLabel: 'Send review',
                  onTap: _canSend ? _submit : null,
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                    child: Text('Send', style: AppType.baseMedium.copyWith(color: c.primaryForeground)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          _bookRow(context),
          const SizedBox(height: Spacing.md),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(Spacing.md),
              decoration: ShapeDecoration(
                color: c.elevated,
                shape: RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(Radii.xl),
                  side: BorderSide(color: c.border, width: 0.5),
                ),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Avatar(image: user?.avatarImage, symbol: user?.avatarSymbol ?? 'person.fill', size: 32),
                        const SizedBox(width: Spacing.sm),
                        Expanded(
                          child: TextField(
                            controller: _text,
                            focusNode: _editorFocus,
                            maxLines: null,
                            expands: true,
                            maxLength: _characterLimit,
                            maxLengthEnforcement: MaxLengthEnforcement.enforced,
                            buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                            textAlignVertical: TextAlignVertical.top,
                            keyboardType: TextInputType.multiline,
                            cursorColor: c.foreground,
                            style: AppType.lg.copyWith(color: c.foreground),
                            decoration: InputDecoration(
                              hintText: 'Share your thoughts…',
                              hintStyle: AppType.lg.copyWith(color: c.foregroundMuted),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.only(top: 6, left: 5),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Spacing.sm),
                  _ratingBar(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookRow(BuildContext context) {
    final c = context.colors;
    final author = AppServices.repo.author(widget.book.authorId)?.name ?? '';
    return Container(
      padding: const EdgeInsets.all(Spacing.xs),
      decoration: ShapeDecoration(
        color: c.elevated,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: c.border, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          BookCover.book(widget.book, width: 56),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.book.title, style: AppType.xsMedium.copyWith(color: c.foreground)),
                const SizedBox(height: 2),
                Text(author, style: AppType.xs.copyWith(color: c.fg(0.7))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Rating keeps the keyboard up so the reader can keep typing.
  Widget _ratingBar(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: Spacing.md),
      decoration: ShapeDecoration(
        color: c.background,
        shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.lg)),
      ),
      child: Center(
        child: StarRatingInput(
          rating: _rating,
          onChanged: (v) => setState(() => _rating = v),
          size: 32,
          spacing: 8,
          filledColor: c.isDark ? const Color(0xFFF0ABFC) : const Color(0xFFC026D3),
        ),
      ),
    );
  }

  // MARK: Success

  Widget _successStep(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.xs),
      child: Column(
        children: [
          const Spacer(),
          const SizedBox(height: 220, child: _ReviewSuccessBadge()),
          const SizedBox(height: Spacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: Column(
              children: [
                Appear(
                  delay: const Duration(milliseconds: 700),
                  child: Text('Thanks for your review!', style: AppType.title.copyWith(color: c.foreground)),
                ),
                const SizedBox(height: Spacing.sm),
                Appear(
                  delay: const Duration(milliseconds: 800),
                  child: Text(
                    'Your thoughts help other listeners find their next story.',
                    textAlign: TextAlign.center,
                    style: AppType.base.copyWith(color: c.foregroundMuted),
                  ),
                ),
                const SizedBox(height: Spacing.sm + Spacing.xs),
                Appear(
                  delay: const Duration(milliseconds: 900),
                  child: StarRatingDisplay(rating: _rating.toDouble(), size: 22, spacing: 6),
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
            child: Appear(
              delay: const Duration(milliseconds: 1000),
              child: PrimaryButton('Done', onPressed: _finish),
            ),
          ),
        ],
      ),
    );
  }
}

// MARK: - Emotions

class _ReviewEmotion {
  const _ReviewEmotion(this.emoji, this.label);
  final String emoji;
  final String label;

  static const all = [
    _ReviewEmotion('😂', 'Funny'),
    _ReviewEmotion('🥰', 'Heartwarming'),
    _ReviewEmotion('😴', 'Boring'),
    _ReviewEmotion('😕', 'Confusing'),
    _ReviewEmotion('😊', 'Cozy'),
    _ReviewEmotion('🧑‍🏫', 'Informative'),
    _ReviewEmotion('💡', 'Inspiring'),
    _ReviewEmotion('🤯', 'Mind-blowing'),
    _ReviewEmotion('💪', 'Motivating'),
    _ReviewEmotion('📖', 'Page-turner'),
    _ReviewEmotion('🙄', 'Predictable'),
    _ReviewEmotion('😮', 'Unpredictable'),
  ];
}

class _EmotionChip extends StatelessWidget {
  const _EmotionChip({required this.emotion, required this.isSelected, required this.onTap});
  final _ReviewEmotion emotion;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = (isSelected ? AppType.smMedium : AppType.sm).copyWith(color: isSelected ? c.foreground : c.fg(0.6));
    return Semantics(
      selected: isSelected,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Motion.pop,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
          decoration: ShapeDecoration(
            shape: StadiumBorder(
              side: BorderSide(color: isSelected ? c.fg(0.9) : c.border, width: isSelected ? 1 : 0.5),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emotion.emoji, style: const TextStyle(fontSize: 12)),
              const SizedBox(width: Spacing.xs),
              Text(emotion.label, style: style),
            ],
          ),
        ),
      ),
    );
  }
}

// MARK: - Success badge

/// Pops in a badge, draws its checkmark and bursts a little confetti.
class _ReviewSuccessBadge extends StatefulWidget {
  const _ReviewSuccessBadge();

  @override
  State<_ReviewSuccessBadge> createState() => _ReviewSuccessBadgeState();
}

class _ReviewSuccessBadgeState extends State<_ReviewSuccessBadge> with TickerProviderStateMixin {
  late final AnimationController _badge = AnimationController(vsync: this, duration: Motion.springDuration);
  late final AnimationController _check = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1450),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduce = Motion.reduced(context);
    Future<void>.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      _badge.forward();
    });
    Future<void>.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      _check.animateTo(1, curve: Curves.easeOut);
    });
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (mounted && !reduce) _burst.forward();
    });
  }

  @override
  void dispose() {
    _badge.dispose();
    _check.dispose();
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduce = Motion.reduced(context);
    final palette = [c.warning, c.successBright, c.info, c.destructive, c.foreground];
    return Stack(
      alignment: Alignment.center,
      children: [
        for (var i = 0; i < 18; i++) _confetti(i, palette[i % palette.length]),
        AnimatedBuilder(
          animation: _badge,
          builder: (context, child) {
            final t = Motion.pop.transform(_badge.value);
            return Opacity(
              opacity: _badge.value.clamp(0, 1),
              child: Transform.scale(scale: reduce ? 1 : 0.2 + 0.8 * t, child: child),
            );
          },
          child: Breathing(
            amount: 0.03,
            period: const Duration(seconds: 3),
            child: Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(color: c.success, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: AnimatedBuilder(
                animation: _check,
                builder: (context, _) => CustomPaint(
                  size: const Size(44, 34),
                  painter: _CheckPainter(progress: _check.value),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _confetti(int index, Color color) {
    final angle = index / 18 * 2 * math.pi + (index % 3) * 0.12;
    final distance = 80.0 + (index * 37) % 50;
    final even = index.isEven;
    final delay = (index % 4) * 0.04 / 1.45;
    final curve = Interval(delay, (delay + 1.3 / 1.45).clamp(0, 1), curve: Curves.easeOut);
    return AnimatedBuilder(
      animation: _burst,
      builder: (context, _) {
        final t = _burst.isDismissed ? 0.0 : curve.transform(_burst.value);
        return Opacity(
          opacity: (1 - t).clamp(0, 1),
          child: Transform.translate(
            offset: Offset(math.cos(angle) * distance * t, math.sin(angle) * distance * t),
            child: Transform.rotate(
              angle: index * 70 * math.pi / 180 * t,
              child: Container(
                width: even ? 8 : 5,
                height: even ? 5 : 10,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final path = Path()
      ..moveTo(0, size.height / 2 + size.height * 0.1)
      ..lineTo(size.width * 0.36, size.height)
      ..lineTo(size.width, 0);
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.progress != progress;
}
