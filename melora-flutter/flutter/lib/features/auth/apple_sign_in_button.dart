import 'package:flutter/material.dart';

import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

/// "Sign in with Apple" styled like the kit's primary button.
///
/// this project ships a mock: tapping it completes sign-in immediately.
/// Connect it to your own identity provider in a real app.
class AppleSignInButton extends StatelessWidget {
  const AppleSignInButton({super.key, required this.onSuccess});
  final VoidCallback onSuccess;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onSuccess,
      semanticLabel: 'Sign in with Apple',
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            KitIcon('apple.logo', size: 16, color: c.primaryForeground),
            const SizedBox(width: Spacing.xs),
            Text(
              'Sign in with Apple',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.primaryForeground),
            ),
          ],
        ),
      ),
    );
  }
}
