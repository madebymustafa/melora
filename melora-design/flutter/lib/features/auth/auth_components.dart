import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'auth_validation.dart';

const _fieldShadow = BoxShadow(color: Color.fromRGBO(11, 12, 14, 0.02), blurRadius: 2, offset: Offset(0, 1));

// MARK: - Card

/// Rounded surface that hosts the content of every auth step
/// (56 pt top inset, 16 pt sides and bottom, 28 pt corners, hairline border).
class AuthCard extends StatelessWidget {
  const AuthCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(Spacing.md, 56, Spacing.md, Spacing.md),
      decoration: ShapeDecoration(
        color: c.elevated,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: c.border, width: 0.5),
        ),
      ),
      child: child,
    );
  }
}

/// Centered title and subtitle pair at the top of a card.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, height: 1.25, color: c.foreground),
          ),
          const SizedBox(height: Spacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, height: 17 / 13, color: c.fg(0.7)),
          ),
        ],
      ),
    );
  }
}

/// 48 pt capsule action (14 pt medium) used for the main action of every step.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton(this.title, {super.key, required this.onPressed});
  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onPressed,
      child: Container(
        height: 48,
        width: double.infinity,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
        child: Text(
          title,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.primaryForeground),
        ),
      ),
    );
  }
}

/// 40 pt borderless text button ("Back", "Cancel").
class AuthTextButton extends StatelessWidget {
  const AuthTextButton(this.title, {super.key, required this.onPressed});
  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onPressed,
    child: SizedBox(
      height: 40,
      width: double.infinity,
      child: Center(
        child: Text(
          title,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: context.colors.foreground),
        ),
      ),
    ),
  );
}

// MARK: - Text field

/// Inset text field with focus ring, optional password reveal and inline error.
class AuthField extends StatefulWidget {
  const AuthField({
    super.key,
    required this.placeholder,
    required this.controller,
    required this.focusNode,
    this.isSecure = false,
    this.autofillHints,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.error,
    this.onSubmitted,
  });

  final String placeholder;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isSecure;
  final Iterable<String>? autofillHints;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final String? error;
  final VoidCallback? onSubmitted;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(AuthField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      old.focusNode.removeListener(_onFocus);
      widget.focusNode.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final focused = widget.focusNode.hasFocus;
    final border = widget.error != null
        ? c.destructive.withValues(alpha: 0.8)
        : (focused ? c.fg(0.45) : c.fg(0.45).withValues(alpha: 0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.focusNode.requestFocus,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
            decoration: ShapeDecoration(
              color: c.layout,
              shadows: const [_fieldShadow],
              shape: RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(Radii.md),
                side: BorderSide(color: border, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: widget.focusNode,
                    obscureText: widget.isSecure && !_revealed,
                    autofillHints: widget.autofillHints,
                    keyboardType: widget.keyboardType,
                    textInputAction: widget.textInputAction,
                    autocorrect: false,
                    enableSuggestions: false,
                    textCapitalization: TextCapitalization.none,
                    onSubmitted: (_) => widget.onSubmitted?.call(),
                    cursorColor: c.foreground,
                    style: TextStyle(fontSize: 14, color: c.foreground),
                    decoration: InputDecoration.collapsed(
                      hintText: widget.placeholder,
                      hintStyle: TextStyle(fontSize: 14, color: c.foregroundMuted),
                    ),
                  ),
                ),
                if (widget.isSecure) ...[
                  const SizedBox(width: Spacing.xs),
                  Pressable(
                    onTap: () => setState(() => _revealed = !_revealed),
                    semanticLabel: _revealed ? 'Hide password' : 'Show password',
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: Center(
                        child: KitIcon(_revealed ? 'eye' : 'icon-eye-off', size: 16, color: c.foregroundMuted),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: Motion.springDuration,
          curve: Motion.spring,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, -0.5), end: Offset.zero).animate(a),
                child: child,
              ),
            ),
            child: widget.error == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    key: ValueKey(widget.error),
                    padding: const EdgeInsets.fromLTRB(Spacing.xs, Spacing.xs, Spacing.xs, 0),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(widget.error!, style: AppType.xs.copyWith(color: c.destructive)),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

// MARK: - Code input

/// Row of single-digit boxes backed by one hidden text field.
///
/// Typing fills boxes left to right (auto-advance), backspace walks back and
/// pasted codes are filtered to digits and trimmed to [length].
class CodeInput extends StatefulWidget {
  const CodeInput({
    super.key,
    required this.controller,
    this.length = AuthValidation.codeLength,
    this.hasError = false,
  });

  final TextEditingController controller;
  final int length;
  final bool hasError;

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> with SingleTickerProviderStateMixin {
  final _focus = FocusNode();
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  int _lastCount = 0;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    widget.controller.addListener(_onText);
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void didUpdateWidget(CodeInput old) {
    super.didUpdateWidget(old);
    if (widget.hasError && !old.hasError) _shake.forward(from: 0);
  }

  void _onText() {
    final count = widget.controller.text.length;
    if (count != _lastCount) {
      HapticFeedback.selectionClick();
      _lastCount = count;
    }
    setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    _focus.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _focus.unfocus();
        _focus.requestFocus();
      },
      child: AnimatedBuilder(
        animation: _shake,
        builder: (context, child) {
          final t = _shake.value;
          final dx = t == 0 || t == 1 ? 0.0 : math.sin(t * math.pi * 5) * 8 * (1 - t);
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 1,
              height: 1,
              child: Opacity(
                opacity: 0.01,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  showCursor: false,
                  enableInteractiveSelection: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  decoration: const InputDecoration.collapsed(hintText: ''),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.length; i++) ...[
                  if (i > 0) const SizedBox(width: Spacing.md),
                  _box(context, i, code),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(BuildContext context, int index, String code) {
    final c = context.colors;
    final isActive = _focus.hasFocus && index == math.min(code.length, widget.length - 1);
    final borderColor = widget.hasError ? c.destructive : (isActive ? c.fg(0.6) : c.fg(0.6).withValues(alpha: 0));
    return AnimatedScale(
      scale: isActive ? 1.06 : 1,
      duration: Motion.springDuration,
      curve: Motion.spring,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 48,
        decoration: ShapeDecoration(
          color: c.layout,
          shadows: const [_fieldShadow],
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(Radii.md),
            side: BorderSide(color: borderColor, width: 1.5),
          ),
        ),
        child: AnimatedSwitcher(
          duration: Motion.springDuration,
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(
              scale: Tween(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: a, curve: Motion.pop)),
              child: child,
            ),
          ),
          child: index < code.length
              ? Text(
                  code[index],
                  key: ValueKey('$index${code[index]}'),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: c.foreground),
                )
              : const SizedBox.shrink(key: ValueKey('empty')),
        ),
      ),
    );
  }
}

// MARK: - Terms

/// "By signing up you'll be accepted our terms and policies." with a tappable link.
class TermsNotice extends StatefulWidget {
  const TermsNotice({super.key, required this.onOpen});
  final VoidCallback onOpen;

  @override
  State<TermsNotice> createState() => _TermsNoticeState();
}

class _TermsNoticeState extends State<TermsNotice> {
  late final _tap = TapGestureRecognizer()..onTap = () => widget.onOpen();

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.colors.fg(0.5);
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: "By signing up you'll be accepted\nour "),
          TextSpan(
            text: 'terms and policies.',
            recognizer: _tap,
            style: TextStyle(decoration: TextDecoration.underline, decorationColor: color),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 12, height: 17 / 12, color: color),
    );
  }
}

/// Sheet with placeholder legal copy. Replace the text with your own policies.
Future<void> showTermsSheet(BuildContext context) => showAppSheet<void>(
  context,
  builder: (ctx) => SheetScaffold(
    title: 'Terms and policies',
    scrollable: true,
    trailing: TextButton(
      onPressed: () => Navigator.of(ctx).maybePop(),
      child: Text('Done', style: AppType.baseSemibold.copyWith(color: ctx.colors.foreground)),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TermsSection(
          'Terms of use',
          'Replace this text with your terms of use. It is shown from the sign-in screens.',
        ),
        SizedBox(height: Spacing.md),
        _TermsSection(
          'Privacy policy',
          'Replace this text with your privacy policy. Describe what data the app collects and why.',
        ),
        SizedBox(height: Spacing.md),
        _TermsSection('Content', 'Describe how audiobooks, subscriptions and user-generated content are handled.'),
      ],
    ),
  ),
);

class _TermsSection extends StatelessWidget {
  const _TermsSection(this.title, this.body);
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppType.xlSemibold.copyWith(color: c.foreground)),
          const SizedBox(height: Spacing.xs),
          Text(body, style: AppType.base.copyWith(color: c.foregroundMuted)),
        ],
      ),
    );
  }
}
