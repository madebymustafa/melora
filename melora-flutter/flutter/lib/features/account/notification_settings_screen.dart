import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/nav.dart';
import '../../core/services.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'account_components.dart';

/// Notification toggles in one card with a reset action.
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  /// Comma-separated keys of the notifications the user turned off.
  static const _key = 'notifications.disabled';

  static const _kinds = [
    ('releases', 'New Releases'),
    ('likes', 'Likes & Comments'),
    ('friends', 'Friend Activity'),
    ('recommendations', 'Book Recommendations'),
    ('daily', 'Daily Reminders'),
    ('progress', 'Progress & Milestones'),
    ('goal', 'Reading Goal'),
  ];

  Set<String> get _disabled => AppServices.settings.getString(_key).split(',').where((s) => s.isNotEmpty).toSet();

  void _set(String id, bool isOn) {
    final set = _disabled;
    isOn ? set.remove(id) : set.add(id);
    AppServices.settings.setString(_key, (set.toList()..sort()).join(','));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListenableBuilder(
        listenable: AppServices.settings,
        builder: (context, _) {
          final disabled = _disabled;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.sm + AppNav.bottomInset(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Spacing.md,
              children: [
                Appear(
                  child: AccountCard(
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.xxs),
                    child: Column(
                      children: [
                        for (final (id, title) in _kinds)
                          AccountToggleRow(title: title, value: !disabled.contains(id), onChanged: (v) => _set(id, v)),
                      ],
                    ),
                  ),
                ),
                Appear(
                  delay: Motion.stagger,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Spacing.xs,
                    children: [
                      Pressable(
                        scale: 0.98,
                        onTap: () {
                          AppServices.settings.setString(_key, '');
                          HapticFeedback.mediumImpact();
                        },
                        child: Container(
                          height: 48,
                          width: double.infinity,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                          decoration: ShapeDecoration(
                            color: c.card,
                            shape: RoundedSuperellipseBorder(
                              borderRadius: BorderRadius.circular(Radii.lg),
                              side: BorderSide(color: c.border, width: 0.5),
                            ),
                          ),
                          child: Text(
                            'Reset notification settings',
                            style: AppType.base.copyWith(color: c.destructive),
                          ),
                        ),
                      ),
                      const AccountFootnote('Reset all notifications to default.'),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
