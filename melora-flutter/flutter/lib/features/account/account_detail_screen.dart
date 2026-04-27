import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/nav.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'account_components.dart';

/// Edit name and email, change password, delete account.
class AccountDetailScreen extends StatefulWidget {
  const AccountDetailScreen({super.key});

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  late final _name = TextEditingController(text: AppServices.repo.user?.name ?? '');
  final _email = TextEditingController(text: 'hello@example.com');
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete() async {
    HapticFeedback.heavyImpact();
    final confirmed = await showAppAlert<bool>(
      context,
      title: 'Delete your account?',
      message: 'All your data will be permanently removed.',
      actions: const [
        AppAlertAction('Cancel', value: false, isDefault: true),
        AppAlertAction('Delete Account', value: true, destructive: true),
      ],
    );
    if (confirmed == true && mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.sm + AppNav.bottomInset(context)),
        child: Column(
          spacing: 48,
          children: [
            Appear(
              child: AccountCard(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                child: Column(
                  children: [
                    _field('Name', _name, _nameFocus, email: false),
                    const AccountHairline(),
                    _field('Email', _email, _emailFocus, email: true),
                    const AccountHairline(),
                    Pressable(
                      onTap: () => AppNav.push(context, const _ChangePasswordScreen()),
                      scale: 0.98,
                      child: ColoredBox(
                        color: Colors.transparent,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text('Change Password', style: AppType.base.copyWith(color: c.fg(0.7))),
                              ),
                              KitIcon('lucide-chevron-right', size: 20, color: c.fg(0.7)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Appear(
              delay: Motion.stagger,
              child: AccountCard(
                padding: const EdgeInsets.all(Spacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Spacing.sm,
                  children: [
                    Text(
                      'Permanently remove your account and all data. This action cannot be undone.',
                      style: AppType.xs.copyWith(color: c.foregroundMuted),
                    ),
                    Pressable(
                      onTap: _confirmDelete,
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                        alignment: Alignment.center,
                        decoration: ShapeDecoration(
                          shape: const StadiumBorder(),
                          color: c.destructive.withValues(alpha: 0.14),
                        ),
                        child: Text('Delete Account', style: AppType.smMedium.copyWith(color: c.destructive)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String title, TextEditingController controller, FocusNode focus, {required bool email}) {
    final c = context.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: focus.requestFocus,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Text(title, style: AppType.base.copyWith(color: c.fg(0.7))),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focus,
                textAlign: TextAlign.right,
                style: AppType.base.copyWith(color: c.foregroundMuted),
                cursorColor: c.foreground,
                keyboardType: email ? TextInputType.emailAddress : TextInputType.name,
                textCapitalization: email ? TextCapitalization.none : TextCapitalization.words,
                autocorrect: !email,
                autofillHints: [email ? AutofillHints.email : AutofillHints.name],
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration.collapsed(hintText: ''),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mock change-password form.
class _ChangePasswordScreen extends StatefulWidget {
  const _ChangePasswordScreen();

  @override
  State<_ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<_ChangePasswordScreen> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  bool get _isValid => _current.text.isNotEmpty && _new.text.length >= 8 && _new.text == _confirm.text;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change Password')),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, Spacing.md + AppNav.bottomInset(context)),
        child: Column(
          spacing: Spacing.md,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AccountCard(
              child: Column(
                children: [
                  _secure('Current', _current),
                  const AccountDivider(),
                  _secure('New', _new),
                  const AccountDivider(),
                  _secure('Confirm', _confirm),
                ],
              ),
            ),
            const AccountFootnote('Use at least 8 characters.'),
            PrimaryButton(
              'Update Password',
              onPressed: _isValid
                  ? () {
                      HapticFeedback.mediumImpact();
                      Navigator.of(context).maybePop();
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _secure(String title, TextEditingController controller) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Row(
          children: [
            Text(title, style: AppType.base.copyWith(color: c.foreground)),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: TextField(
                controller: controller,
                obscureText: true,
                textAlign: TextAlign.right,
                style: AppType.base.copyWith(color: c.foreground),
                cursorColor: c.foreground,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration.collapsed(hintText: ''),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
