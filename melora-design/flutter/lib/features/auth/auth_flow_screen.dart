import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../onboarding/splash_screen.dart';
import 'apple_sign_in_button.dart';
import 'auth_components.dart';
import 'auth_validation.dart';

/// Steps of the sign-in flow, in navigation order.
enum AuthStep { welcome, signIn, forgotPassword, enterCode, newPassword }

/// Entry point of the authentication flow.
///
/// A persistent hero sits above a card whose content morphs between steps:
/// welcome, email sign-in, forgot password, code verification and new password.
/// All validation is local; [onFinish] is called after a successful sign-in.
class AuthFlowScreen extends StatefulWidget {
  const AuthFlowScreen({super.key, required this.onFinish});
  final VoidCallback onFinish;

  @override
  State<AuthFlowScreen> createState() => _AuthFlowScreenState();
}

class _AuthFlowScreenState extends State<AuthFlowScreen> {
  AuthStep _step = AuthStep.welcome;
  final _email = TextEditingController();
  String? _notice;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _go(AuthStep next) {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    setState(() => _step = next);
  }

  void _openTerms() => showTermsSheet(context);

  AuthStep? get _previous => switch (_step) {
    AuthStep.welcome => null,
    AuthStep.signIn => AuthStep.welcome,
    AuthStep.forgotPassword || AuthStep.enterCode => AuthStep.signIn,
    AuthStep.newPassword => AuthStep.enterCode,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final Widget content = switch (_step) {
      AuthStep.welcome => _WelcomeStep(
        onEmail: () => _go(AuthStep.signIn),
        onFinish: widget.onFinish,
        onTerms: _openTerms,
      ),
      AuthStep.signIn => _SignInStep(
        email: _email,
        notice: _notice,
        onForgot: () => _go(AuthStep.forgotPassword),
        onBack: () => _go(AuthStep.welcome),
        onFinish: widget.onFinish,
        onTerms: _openTerms,
      ),
      AuthStep.forgotPassword => _ForgotPasswordStep(
        email: _email,
        onSend: () => _go(AuthStep.enterCode),
        onCancel: () => _go(AuthStep.signIn),
      ),
      AuthStep.enterCode => _EnterCodeStep(
        onVerify: () => _go(AuthStep.newPassword),
        onCancel: () => _go(AuthStep.signIn),
      ),
      AuthStep.newPassword => _NewPasswordStep(
        onDone: () {
          _notice = 'Password updated. Sign in with your new password.';
          _go(AuthStep.signIn);
        },
        onBack: () => _go(AuthStep.enterCode),
      ),
    };

    return PopScope(
      canPop: _previous == null,
      onPopInvokedWithResult: (didPop, _) {
        final prev = _previous;
        if (!didPop && prev != null) _go(prev);
      },
      child: Scaffold(
        backgroundColor: c.background,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            // The splash artwork, dimmed behind the card.
            Positioned.fill(
              child: IgnorePointer(
                child: Transform.translate(
                  offset: const Offset(0, -20),
                  child: const SplashScreen(duration: Duration(hours: 1)),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(color: p3(0.04, 0.04, 0.04).withValues(alpha: c.isDark ? 0.8 : 0.5)),
              ),
            ),
            Positioned.fill(
              child: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  reverse: true,
                  padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, Spacing.md + keyboard),
                  child: Appear(
                    delay: const Duration(milliseconds: 100),
                    scale: 0.96,
                    offset: 40,
                    child: AuthCard(
                      child: AnimatedSize(
                        duration: Motion.springDuration,
                        curve: Motion.spring,
                        alignment: Alignment.bottomCenter,
                        child: AnimatedSwitcher(
                          duration: Motion.springDuration,
                          switchInCurve: Curves.linear,
                          switchOutCurve: Curves.linear,
                          transitionBuilder: (child, a) => FadeTransition(
                            opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
                            child: ScaleTransition(
                              scale: Tween(
                                begin: 0.96,
                                end: 1.0,
                              ).animate(CurvedAnimation(parent: a, curve: Motion.spring)),
                              child: child,
                            ),
                          ),
                          child: KeyedSubtree(key: ValueKey(_step), child: content),
                        ),
                      ),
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
}

Duration _ms(int v) => Duration(milliseconds: v);

// MARK: - Welcome

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.onEmail, required this.onFinish, required this.onTerms});
  final VoidCallback onEmail;
  final VoidCallback onFinish;
  final VoidCallback onTerms;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Appear(
          delay: _ms(50),
          child: const AuthHeader(
            title: 'Sign in',
            message: 'Listen, read, and share, all in one place, with your books, badges, and friends.',
          ),
        ),
        const SizedBox(height: 36),
        Appear(
          delay: _ms(130),
          child: Column(
            children: [
              AppleSignInButton(onSuccess: onFinish),
              const SizedBox(height: Spacing.lg),
              TermsNotice(onOpen: onTerms),
            ],
          ),
        ),
        const SizedBox(height: 36),
        Appear(
          delay: _ms(210),
          child: Column(
            children: [
              SizedBox(
                width: 200,
                child: Row(
                  children: [
                    Expanded(child: Container(height: 0.5, color: c.border)),
                    const SizedBox(width: Spacing.sm),
                    Text(
                      'or',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.fg(0.7)),
                    ),
                    const SizedBox(width: Spacing.sm),
                    Expanded(child: Container(height: 0.5, color: c.border)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Pressable(
                onTap: onEmail,
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    'SIGN IN WITH EMAIL',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.fg(0.7)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// MARK: - Sign in with email

class _SignInStep extends StatefulWidget {
  const _SignInStep({
    required this.email,
    required this.notice,
    required this.onForgot,
    required this.onBack,
    required this.onFinish,
    required this.onTerms,
  });

  final TextEditingController email;
  final String? notice;
  final VoidCallback onForgot;
  final VoidCallback onBack;
  final VoidCallback onFinish;
  final VoidCallback onTerms;

  @override
  State<_SignInStep> createState() => _SignInStepState();
}

class _SignInStepState extends State<_SignInStep> {
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _emailError = AuthValidation.isValidEmail(widget.email.text) ? null : 'Enter a valid email address.';
      _passwordError = _password.text.isEmpty ? 'Enter your password.' : null;
    });
    if (_emailError == null && _passwordError == null) {
      FocusManager.instance.primaryFocus?.unfocus();
      widget.onFinish();
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Appear(
          delay: _ms(50),
          child: const AuthHeader(
            title: 'Sign in',
            message: 'Listen, read, and share, all in one place, with your books, badges, and friends.',
          ),
        ),
        if (widget.notice != null) ...[
          const SizedBox(height: 36),
          Appear(
            delay: _ms(80),
            curve: Motion.pop,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                KitIcon('checkmark.circle.fill', size: 15, color: c.successBright),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    widget.notice!,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: c.successBright),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 36),
        Appear(
          delay: _ms(130),
          child: Column(
            children: [
              AuthField(
                placeholder: 'Email',
                controller: widget.email,
                focusNode: _emailFocus,
                autofillHints: const [AutofillHints.username, AutofillHints.email],
                keyboardType: TextInputType.emailAddress,
                error: _emailError,
                onSubmitted: _passwordFocus.requestFocus,
              ),
              const SizedBox(height: Spacing.lg),
              AuthField(
                placeholder: 'Password',
                controller: _password,
                focusNode: _passwordFocus,
                isSecure: true,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.go,
                error: _passwordError,
                onSubmitted: _submit,
              ),
              const SizedBox(height: Spacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: Pressable(
                  onTap: widget.onForgot,
                  child: Text('Forgot password?', style: TextStyle(fontSize: 12, color: c.fg(0.8))),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 36),
        Appear(
          delay: _ms(210),
          child: Column(
            children: [
              AuthPrimaryButton('Sign in', onPressed: _submit),
              const SizedBox(height: Spacing.lg),
              TermsNotice(onOpen: widget.onTerms),
            ],
          ),
        ),
        const SizedBox(height: 36),
        Appear(
          delay: _ms(290),
          child: AuthTextButton('Back', onPressed: widget.onBack),
        ),
      ],
    );
  }
}

// MARK: - Forgot password

class _ForgotPasswordStep extends StatefulWidget {
  const _ForgotPasswordStep({required this.email, required this.onSend, required this.onCancel});
  final TextEditingController email;
  final VoidCallback onSend;
  final VoidCallback onCancel;

  @override
  State<_ForgotPasswordStep> createState() => _ForgotPasswordStepState();
}

class _ForgotPasswordStepState extends State<_ForgotPasswordStep> {
  final _focus = FocusNode();
  String? _emailError;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!AuthValidation.isValidEmail(widget.email.text)) {
      setState(() => _emailError = 'Enter a valid email address.');
      HapticFeedback.heavyImpact();
      return;
    }
    setState(() => _emailError = null);
    FocusManager.instance.primaryFocus?.unfocus();
    widget.onSend();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Appear(
          delay: _ms(50),
          child: const AuthHeader(
            title: 'Forgot password',
            message: "Please enter your email and we'll send you a 4-digit code.",
          ),
        ),
        const SizedBox(height: 36),
        Appear(
          delay: _ms(130),
          child: AuthField(
            placeholder: 'Email',
            controller: widget.email,
            focusNode: _focus,
            autofillHints: const [AutofillHints.email],
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.send,
            error: _emailError,
            onSubmitted: _submit,
          ),
        ),
        const SizedBox(height: 36),
        Appear(
          delay: _ms(210),
          child: Column(
            children: [
              AuthPrimaryButton('Get 4-digit code', onPressed: _submit),
              const SizedBox(height: Spacing.lg),
              AuthTextButton('Cancel', onPressed: widget.onCancel),
            ],
          ),
        ),
      ],
    );
  }
}

// MARK: - Enter code

class _EnterCodeStep extends StatefulWidget {
  const _EnterCodeStep({required this.onVerify, required this.onCancel});
  final VoidCallback onVerify;
  final VoidCallback onCancel;

  @override
  State<_EnterCodeStep> createState() => _EnterCodeStepState();
}

class _EnterCodeStepState extends State<_EnterCodeStep> {
  /// Any complete code is accepted in this mock flow.
  final _code = TextEditingController();
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _code.addListener(() {
      if (_hasError) setState(() => _hasError = false);
    });
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _verify() {
    if (_code.text.length == AuthValidation.codeLength) {
      FocusManager.instance.primaryFocus?.unfocus();
      widget.onVerify();
    } else {
      HapticFeedback.heavyImpact();
      setState(() => _hasError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Appear(
          delay: _ms(50),
          child: const AuthHeader(title: 'Enter code', message: 'Check your email for the 4-digit code.'),
        ),
        const SizedBox(height: 36),
        Appear(
          delay: _ms(130),
          child: CodeInput(controller: _code, hasError: _hasError),
        ),
        const SizedBox(height: 36),
        Appear(
          delay: _ms(210),
          child: Column(
            children: [
              AuthPrimaryButton('Verify', onPressed: _verify),
              const SizedBox(height: Spacing.lg),
              AuthTextButton('Cancel', onPressed: widget.onCancel),
            ],
          ),
        ),
      ],
    );
  }
}

// MARK: - New password

class _NewPasswordStep extends StatefulWidget {
  const _NewPasswordStep({required this.onDone, required this.onBack});
  final VoidCallback onDone;
  final VoidCallback onBack;

  @override
  State<_NewPasswordStep> createState() => _NewPasswordStepState();
}

class _NewPasswordStepState extends State<_NewPasswordStep> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _passwordError = AuthValidation.passwordIssue(_password.text);
      _confirmError = _confirmation.text == _password.text ? null : "Passwords don't match.";
    });
    if (_passwordError == null && _confirmError == null) {
      FocusManager.instance.primaryFocus?.unfocus();
      widget.onDone();
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Appear(
          delay: _ms(50),
          child: const AuthHeader(title: 'Create password', message: 'Enter and confirm your new password.'),
        ),
        const SizedBox(height: 36),
        Appear(
          delay: _ms(130),
          child: AuthField(
            placeholder: 'New password',
            controller: _password,
            focusNode: _passwordFocus,
            isSecure: true,
            autofillHints: const [AutofillHints.newPassword],
            error: _passwordError,
            onSubmitted: _confirmFocus.requestFocus,
          ),
        ),
        const SizedBox(height: Spacing.lg),
        Appear(
          delay: _ms(210),
          child: AuthField(
            placeholder: 'Confirm new password',
            controller: _confirmation,
            focusNode: _confirmFocus,
            isSecure: true,
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.done,
            error: _confirmError,
            onSubmitted: _submit,
          ),
        ),
        const SizedBox(height: 36),
        Appear(
          delay: _ms(290),
          child: Column(
            children: [
              AuthPrimaryButton('Change Password', onPressed: _submit),
              const SizedBox(height: Spacing.lg),
              AuthTextButton('Back', onPressed: widget.onBack),
            ],
          ),
        ),
      ],
    );
  }
}
