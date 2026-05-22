import 'package:flutter/material.dart';

import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/theme.dart';
import 'listen_together_components.dart';

/// Opens the listeners sheet.
Future<void> showListenersOptionsSheet(
  BuildContext context, {
  required List<ListenFriend> listeners,
  required SessionOptions options,
  required ValueChanged<SessionOptions> onOptionsChanged,
  required ValueChanged<ListenFriend> onRemove,
  required VoidCallback onLeave,
}) => showAppSheet<void>(
  context,
  expand: true,
  builder: (_) => ListenersOptionsSheet(
    listeners: listeners,
    options: options,
    onOptionsChanged: onOptionsChanged,
    onRemove: onRemove,
    onLeave: onLeave,
  ),
);

/// Bottom sheet listing session listeners with moderation and session options.
class ListenersOptionsSheet extends StatefulWidget {
  const ListenersOptionsSheet({
    super.key,
    required this.listeners,
    required this.options,
    required this.onOptionsChanged,
    required this.onRemove,
    required this.onLeave,
  });
  final List<ListenFriend> listeners;
  final SessionOptions options;
  final ValueChanged<SessionOptions> onOptionsChanged;
  final ValueChanged<ListenFriend> onRemove;
  final VoidCallback onLeave;

  @override
  State<ListenersOptionsSheet> createState() => _ListenersOptionsSheetState();
}

class _ListenersOptionsSheetState extends State<ListenersOptionsSheet> {
  late final List<ListenFriend> _listeners = [...widget.listeners];
  late SessionOptions _options = widget.options;
  final Set<String> _muted = {};

  void _setOptions(SessionOptions o) {
    setState(() => _options = o);
    widget.onOptionsChanged(o);
  }

  Future<void> _menu(ListenFriend friend) async {
    final muted = _muted.contains(friend.id);
    final choice = await showAppActionSheet<String>(
      context,
      title: friend.name,
      actions: [
        AppAlertAction(muted ? 'Unmute' : 'Mute', value: 'mute'),
        const AppAlertAction('Remove', value: 'remove', destructive: true),
      ],
    );
    if (!mounted) return;
    switch (choice) {
      case 'mute':
        setState(() => muted ? _muted.remove(friend.id) : _muted.add(friend.id));
      case 'remove':
        setState(() => _listeners.removeWhere((f) => f.id == friend.id));
        widget.onRemove(friend);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final user = AppServices.repo.user;
    return SheetScaffold(
      title: 'Listeners',
      padding: EdgeInsets.zero,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, Spacing.lg),
        children: [
          _SectionTitle('Listening now'),
          _Group(
            children: [
              _row(context, name: 'You', symbol: 'person.crop.circle.fill', image: user?.avatarImage),
              for (final friend in _listeners)
                _row(context, name: friend.name, symbol: friend.symbol, image: friend.image, friend: friend),
            ],
          ),
          const SizedBox(height: Spacing.lg),
          _SectionTitle('Session'),
          _Group(
            children: [
              _toggle(
                context,
                'Allow reactions',
                _options.allowReactions,
                (v) => _setOptions(_options.copyWith(allowReactions: v)),
              ),
              _toggle(
                context,
                'Allow messages',
                _options.allowMessages,
                (v) => _setOptions(_options.copyWith(allowMessages: v)),
              ),
            ],
          ),
          const SizedBox(height: Spacing.lg),
          _Group(
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                  widget.onLeave();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
                  child: Row(
                    children: [
                      KitIcon('rectangle.portrait.and.arrow.right', size: 18, color: c.destructive),
                      const SizedBox(width: Spacing.sm),
                      Text('Leave session', style: AppType.lg.copyWith(color: c.destructive)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required String name,
    required String symbol,
    String? image,
    ListenFriend? friend,
  }) {
    final c = context.colors;
    final muted = friend != null && _muted.contains(friend.id);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.xs, Spacing.xs),
      child: Row(
        children: [
          Avatar(image: image, symbol: symbol, size: 40),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppType.baseMedium.copyWith(color: c.foreground)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    SizedBox.square(
                      dimension: 12,
                      child: OverflowBox(
                        maxWidth: 20,
                        maxHeight: 20,
                        child: Transform.scale(scale: 0.6, child: const LiveDot()),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Text(muted ? 'Muted' : 'Listening', style: AppType.xs.copyWith(color: c.foregroundMuted)),
                  ],
                ),
              ],
            ),
          ),
          if (friend != null)
            IconButton(
              tooltip: 'Options',
              onPressed: () => _menu(friend),
              icon: KitIcon('ellipsis', size: 16, color: c.foregroundMuted),
            ),
        ],
      ),
    );
  }

  Widget _toggle(BuildContext context, String title, bool value, ValueChanged<bool> onChanged) => Padding(
    padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.sm, Spacing.xs),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: AppType.lg.copyWith(color: context.colors.foreground)),
        ),
        AppSwitch(value: value, onChanged: onChanged),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.xs),
    child: Text(title, style: AppType.sm.copyWith(color: context.colors.foregroundMuted)),
  );
}

/// Inset grouped list section.
class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.md)),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 0.5, thickness: 0.5, indent: Spacing.md, color: c.border),
            children[i],
          ],
        ],
      ),
    );
  }
}
