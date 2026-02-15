import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../design/components.dart';
import '../../design/glass.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../profile/profile_shared.dart';
import 'account_components.dart';

enum _FeedbackCategory {
  idea('Idea'),
  bug('Bug'),
  content('Content'),
  audio('Audio'),
  other('Other');

  const _FeedbackCategory(this.title);
  final String title;
}

/// Feedback sheet: mood, category, message and optional screenshot, with a
/// success state. Present it with `showAppSheet(..., expand: true)`.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  static const _moods = [
    ('\u{1F621}', 'Terrible'),
    ('\u{1F615}', 'Bad'),
    ('\u{1F610}', 'Okay'),
    ('\u{1F642}', 'Good'),
    ('\u{1F60D}', 'Love it'),
  ];

  _FeedbackCategory? _category;
  int? _mood;
  final _message = TextEditingController();
  final _editing = FocusNode();
  XFile? _screenshot;
  bool _isSent = false;

  bool get _canSend => _mood != null || _message.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _editing.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _message.dispose();
    _editing.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshot() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file != null && mounted) setState(() => _screenshot = file);
    } on PlatformException {
      // Photo access denied: keep the form as is.
    }
  }

  void _send() {
    _editing.unfocus();
    HapticFeedback.mediumImpact();
    setState(() => _isSent = true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        backgroundColor: c.background,
        automaticallyImplyLeading: false,
        title: const Text('Help us improve'),
        actions: [BarIconButton(icon: 'xmark', tooltip: 'Close', onPressed: () => Navigator.of(context).maybePop())],
      ),
      body: AnimatedSwitcher(
        duration: Motion.springDuration,
        switchInCurve: Motion.spring,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: ScaleTransition(scale: Tween(begin: 0.9, end: 1.0).animate(anim), child: child),
        ),
        child: _isSent ? _successState(context) : _form(context),
      ),
    );
  }

  // MARK: Form

  Widget _form(BuildContext context) {
    final c = context.colors;
    return SingleChildScrollView(
      key: const ValueKey('form'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
      child: Column(
        spacing: Spacing.lg,
        children: [
          Appear(
            child: Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: Column(
                spacing: Spacing.md,
                children: [
                  Glass.circle(
                    tint: c.success.withValues(alpha: 0.25),
                    child: SizedBox.square(
                      dimension: 96,
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: ScaleTransition(scale: Tween(begin: 0.6, end: 1.0).animate(anim), child: child),
                          ),
                          child: Text(
                            _mood == null ? '\u{1F4AC}' : _moods[_mood!].$1,
                            key: ValueKey(_mood),
                            style: const TextStyle(fontSize: 56),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text('How was your experience?', style: AppType.lgMedium.copyWith(color: c.foreground)),
                  Text(
                    "Share your thoughts, ideas, or issues, we'd love to hear from you.",
                    textAlign: TextAlign.center,
                    style: AppType.base.copyWith(color: c.fg(0.7)),
                  ),
                  _moodPicker(context),
                ],
              ),
            ),
          ),
          Appear(
            delay: Motion.stagger,
            child: Column(
              spacing: Spacing.sm,
              children: [_categoryField(context), _editor(context), _attachment(context)],
            ),
          ),
          Appear(
            delay: Motion.stagger * 2,
            child: Pressable(
              onTap: _canSend ? _send : null,
              child: AnimatedOpacity(
                opacity: _canSend ? 1 : 0.5,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  height: 44,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                  child: Text('Send', style: AppType.smMedium.copyWith(color: c.primaryForeground)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moodPicker(BuildContext context) {
    final c = context.colors;
    return Row(
      spacing: Spacing.xs,
      children: [
        for (var i = 0; i < _moods.length; i++)
          Expanded(
            child: Semantics(
              selected: _mood == i,
              label: _moods[i].$2,
              child: Pressable(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _mood = i);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                  decoration: ShapeDecoration(
                    color: _mood == i ? c.cardInner : Colors.transparent,
                    shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.md)),
                  ),
                  child: Column(
                    spacing: 4,
                    children: [
                      AnimatedScale(
                        scale: _mood == i ? 1.18 : 1,
                        duration: Motion.springDuration,
                        curve: Motion.spring,
                        child: Opacity(
                          opacity: _mood == null || _mood == i ? 1 : 0.55,
                          child: ColorFiltered(
                            colorFilter: saturationFilter(_mood == null || _mood == i ? 1 : 0.2),
                            child: Text(_moods[i].$1, style: const TextStyle(fontSize: 30)),
                          ),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _moods[i].$2,
                          maxLines: 1,
                          style: AppType.xs.copyWith(color: _mood == i ? c.foreground : c.fg(0.6)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _categoryField(BuildContext context) {
    final c = context.colors;
    final category = _category;
    return AccountMenuValue<_FeedbackCategory>(
      value: category,
      options: _FeedbackCategory.values,
      label: (v) => v.title,
      onChanged: (v) => setState(() => _category = v),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
        decoration: ShapeDecoration(
          color: c.cardInner,
          shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.md)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                category?.title ?? 'Category',
                style: AppType.sm.copyWith(color: category == null ? c.fg(0.7) : c.foreground),
              ),
            ),
            KitIcon('lucide-chevron-down', size: 16, color: c.fg(0.7)),
          ],
        ),
      ),
    );
  }

  Widget _editor(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: Spacing.sm),
      decoration: ShapeDecoration(
        color: c.cardInner,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: _editing.hasFocus ? c.fg(0.4) : Colors.transparent, width: 0.5),
        ),
      ),
      child: TextField(
        controller: _message,
        focusNode: _editing,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        cursorColor: c.foreground,
        style: AppType.sm.copyWith(color: c.foreground),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration.collapsed(
          hintText: 'Type your feedback here...',
          hintStyle: AppType.sm.copyWith(color: c.fg(0.7)),
        ),
      ),
    );
  }

  Widget _attachment(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: _pickScreenshot,
      child: CustomPaint(
        painter: _DashedBorder(color: c.border, radius: Radii.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: Spacing.xs,
            children: [
              if (_screenshot != null)
                ClipRSuperellipse(
                  borderRadius: BorderRadius.circular(Radii.sm),
                  child: Image.file(File(_screenshot!.path), width: 28, height: 28, fit: BoxFit.cover),
                )
              else
                KitIcon('lucide-upload', size: 16, color: c.fg(0.9)),
              Text('Screenshot upload', style: AppType.sm.copyWith(color: c.fg(0.9))),
            ],
          ),
        ),
      ),
    );
  }

  // MARK: Success

  Widget _successState(BuildContext context) {
    final c = context.colors;
    final fill = c.isDark ? p3(0.05, 0.45, 0.31) : p3(0.0, 0.62, 0.42);
    return Padding(
      key: const ValueKey('success'),
      padding: EdgeInsets.fromLTRB(
        Spacing.md,
        Spacing.md,
        Spacing.md,
        Spacing.md + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        children: [
          const Spacer(),
          Appear(
            curve: Motion.pop,
            child: Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: fill,
                border: Border.all(color: c.success.withValues(alpha: 0.9), width: 2),
              ),
              child: const KitIcon('lucide-check', size: 40, color: Colors.white),
            ),
          ),
          const SizedBox(height: Spacing.md),
          Appear(
            delay: Motion.stagger,
            child: Text('Thank you!', style: AppType.title.copyWith(color: c.foreground)),
          ),
          const SizedBox(height: Spacing.md),
          Appear(
            delay: Motion.stagger * 2,
            child: Text(
              'Your feedback helps us make the app better.',
              textAlign: TextAlign.center,
              style: AppType.base.copyWith(color: c.foregroundMuted),
            ),
          ),
          const Spacer(),
          Appear(
            delay: Motion.stagger * 3,
            child: PrimaryButton('Done', onPressed: () => Navigator.of(context).maybePop()),
          ),
        ],
      ),
    );
  }
}

/// Dashed rounded outline (the screenshot drop zone).
class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color, required this.radius});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(0.5), Radius.circular(radius)));
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color || old.radius != radius;
}
