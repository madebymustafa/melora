import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'notification_models.dart';
import 'notification_row.dart';

/// Notification center: a filter control on top of one card listing the
/// notifications, with inline friend-request actions and a release banner.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.onSelectBook, this.onClose});

  /// Called when a notification opens a book. Defaults to opening the book.
  final ValueChanged<Book>? onSelectBook;

  /// When set (e.g. presented as a sheet), a close button is shown.
  final VoidCallback? onClose;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<AppNotification> _items = AppNotification.samples();
  NotificationFilter _filter = NotificationFilter.all;

  List<AppNotification> get _visible =>
      _filter == NotificationFilter.all ? _items : _items.where((n) => n.group == _filter).toList();

  void _remove(AppNotification item) => setState(() => _items.removeWhere((n) => n.id == item.id));

  void _markRead(AppNotification item) {
    if (!item.isUnread) return;
    setState(() => item.isUnread = false);
  }

  void _markAllRead() => setState(() {
    for (final n in _items) {
      n.isUnread = false;
    }
  });

  void _openBook(Book book) {
    final handler = widget.onSelectBook;
    if (handler != null) {
      handler(book);
    } else {
      Routes.book(context, book);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final visible = _visible;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        automaticallyImplyLeading: widget.onClose == null,
        leading: widget.onClose == null
            ? null
            : BarIconButton(icon: 'xmark', size: 18, tooltip: 'Close', onPressed: widget.onClose!),
        actions: [BarIconButton(icon: 'icon-settings-2', tooltip: 'Mark all as read', onPressed: _markAllRead)],
      ),
      body: Stack(
        children: [
          RefreshIndicator.adaptive(
            onRefresh: () => Future.delayed(const Duration(seconds: 1)),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                Spacing.md,
                Spacing.xs,
                Spacing.md,
                Spacing.md +
                    (widget.onClose == null ? AppNav.bottomInset(context) : MediaQuery.paddingOf(context).bottom),
              ),
              child: Container(
                padding: const EdgeInsets.all(Spacing.md),
                decoration: ShapeDecoration(
                  color: c.elevated,
                  shape: RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(Radii.lg),
                    side: BorderSide(color: c.border, width: 0.5),
                  ),
                ),
                child: AnimatedSize(
                  duration: Motion.springDuration,
                  curve: Motion.spring,
                  alignment: Alignment.topCenter,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: Spacing.xs),
                        child: AppSegmented<NotificationFilter>(
                          segments: {for (final f in NotificationFilter.values) f: f.title},
                          value: _filter,
                          onChanged: (f) {
                            HapticFeedback.selectionClick();
                            setState(() => _filter = f);
                          },
                        ),
                      ),
                      for (var i = 0; i < visible.length; i++) ...[
                        Appear(
                          key: ValueKey('${_filter.name}-${visible[i].id}'),
                          delay: Duration(milliseconds: (i * 50).clamp(0, 400)),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _markRead(visible[i]),
                            child: NotificationRow(
                              item: visible[i],
                              book: visible[i].bookId == null ? null : AppServices.repo.book(visible[i].bookId!),
                              onOpenBook: _openBook,
                              onRespond: () => _remove(visible[i]),
                            ),
                          ),
                        ),
                        if (i < visible.length - 1)
                          Padding(
                            padding: const EdgeInsets.only(left: 48),
                            child: Container(height: 0.5, color: c.border),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (visible.isEmpty) const IgnorePointer(child: _EmptyState()),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KitIcon('bell.slash', size: 44, color: c.foregroundMuted),
            const SizedBox(height: Spacing.md),
            Text('No notifications', style: AppType.title2.copyWith(color: c.foregroundMuted)),
            const SizedBox(height: Spacing.xs),
            Text(
              "You're all caught up.",
              textAlign: TextAlign.center,
              style: AppType.base.copyWith(color: c.foregroundMuted),
            ),
          ],
        ),
      ),
    );
  }
}
