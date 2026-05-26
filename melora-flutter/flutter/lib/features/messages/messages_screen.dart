import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/nav.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../feed/feed_components.dart';
import 'chat_screen.dart';
import 'messages_models.dart';

/// Conversation list with search and swipe actions. Tapping a row opens [ChatScreen].
///
/// Swipe left to delete, swipe right to toggle read; long-press for all actions.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _conversations = DirectConversation.samples();
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<DirectConversation> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _conversations;
    return _conversations
        .where(
          (c) =>
              c.contact.name.toLowerCase().contains(q) || (c.lastMessage?.preview.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  Future<void> _open(DirectConversation conversation) async {
    await AppNav.push(context, ChatScreen(conversation: conversation), hideBars: true);
    if (mounted) setState(() {});
  }

  Future<void> _newMessage() async {
    final id = await showAppActionSheet<String>(
      context,
      title: 'New message',
      actions: [for (final contact in DirectConversation.contacts) AppAlertAction(contact.name, value: contact.id)],
    );
    if (id == null || !mounted) return;
    var conversation = _conversations.where((c) => c.id == id).firstOrNull;
    if (conversation == null) {
      final contact = DirectConversation.contacts.firstWhere((c) => c.id == id);
      conversation = DirectConversation(id: id, contact: contact, messages: []);
      setState(() => _conversations.insert(0, conversation!));
    }
    await _open(conversation);
  }

  void _delete(DirectConversation c) => setState(() => _conversations.removeWhere((e) => e.id == c.id));
  void _toggleMute(DirectConversation c) => setState(() => c.isMuted = !c.isMuted);
  void _toggleUnread(DirectConversation c) => setState(() => c.isUnread = !c.isUnread);

  Future<void> _actions(DirectConversation c) async {
    HapticFeedback.mediumImpact();
    final choice = await showAppActionSheet<String>(
      context,
      title: c.contact.name,
      actions: [
        AppAlertAction(c.isUnread ? 'Mark as read' : 'Mark as unread', value: 'read'),
        AppAlertAction(c.isMuted ? 'Unmute' : 'Mute', value: 'mute'),
        const AppAlertAction('Delete', value: 'delete', destructive: true),
      ],
    );
    switch (choice) {
      case 'read':
        _toggleUnread(c);
      case 'mute':
        _toggleMute(c);
      case 'delete':
        _delete(c);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final filtered = _filtered;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: Text('Messages', style: AppType.xlSemibold.copyWith(color: c.foreground)),
        actions: [
          BarIconButton(icon: 'icon-square-pen', tooltip: 'New message', onPressed: _newMessage),
          const SizedBox(width: Spacing.xxs),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xxs, Spacing.md, Spacing.xs),
            child: _searchField(context),
          ),
          Expanded(
            child: filtered.isEmpty
                ? (_query.isEmpty ? const _NoMessages() : FeedNoResults(query: _query))
                : _list(context, filtered),
          ),
        ],
      ),
    );
  }

  Widget _searchField(BuildContext context) {
    final c = context.colors;
    void onChanged(String v) => setState(() => _query = v);
    if (context.isCupertino) {
      return CupertinoSearchTextField(
        controller: _search,
        onChanged: onChanged,
        placeholder: 'Search',
        style: AppType.lg.copyWith(color: c.foreground),
      );
    }
    return SearchBar(
      controller: _search,
      onChanged: onChanged,
      hintText: 'Search',
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(c.elevated),
      constraints: const BoxConstraints(minHeight: 48),
      leading: KitIcon('magnifyingglass', size: 18, color: c.foregroundMuted),
      trailing: [
        if (_query.isNotEmpty)
          IconButton(
            tooltip: 'Clear',
            onPressed: () {
              _search.clear();
              onChanged('');
            },
            icon: KitIcon('xmark', size: 16, color: c.foregroundMuted),
          ),
      ],
    );
  }

  Widget _list(BuildContext context, List<DirectConversation> items) {
    final c = context.colors;
    return ListView.builder(
      padding: EdgeInsets.only(bottom: AppNav.bottomInset(context)),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final conversation = items[i];
        return Appear(
          key: ValueKey(conversation.id),
          delay: Motion.stagger * (i < 8 ? i : 8),
          scale: 0.97,
          offset: 10,
          child: Column(
            children: [
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 64 + Spacing.md),
                  child: Divider(height: 0.5, thickness: 0.5, color: c.border),
                ),
              Dismissible(
                key: ValueKey('swipe-${conversation.id}'),
                background: _swipeBackground(
                  color: c.info,
                  icon: conversation.isUnread ? 'envelope.open' : 'envelope.badge',
                  fallback: conversation.isUnread ? Icons.drafts_outlined : Icons.mark_email_unread_outlined,
                  label: conversation.isUnread ? 'Read' : 'Unread',
                  alignment: Alignment.centerLeft,
                ),
                secondaryBackground: _swipeBackground(
                  color: c.destructive,
                  icon: 'trash',
                  label: 'Delete',
                  alignment: Alignment.centerRight,
                ),
                confirmDismiss: (direction) async {
                  if (direction == DismissDirection.startToEnd) {
                    HapticFeedback.selectionClick();
                    _toggleUnread(conversation);
                    return false;
                  }
                  return true;
                },
                onDismissed: (_) => _delete(conversation),
                child: Material(
                  color: c.background,
                  child: InkWell(
                    onTap: () => _open(conversation),
                    onLongPress: () => _actions(conversation),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
                      child: _ConversationRow(conversation: conversation),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _swipeBackground({
    required Color color,
    required String icon,
    IconData? fallback,
    required String label,
    required Alignment alignment,
  }) => ColoredBox(
    color: color,
    child: Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            fallback != null
                ? Icon(fallback, size: 20, color: Colors.white)
                : KitIcon(icon, size: 20, color: Colors.white),
            const SizedBox(height: 2),
            Text(label, style: AppType.xsMedium.copyWith(color: Colors.white)),
          ],
        ),
      ),
    ),
  );
}

class _NoMessages extends StatelessWidget {
  const _NoMessages();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KitIcon('bubble.left.and.bubble.right', size: 40, color: c.foregroundMuted),
            const SizedBox(height: Spacing.sm),
            Text('No messages', style: AppType.xlSemibold.copyWith(color: c.foreground)),
            const SizedBox(height: Spacing.xxs),
            Text(
              'Start a chat with a friend.',
              textAlign: TextAlign.center,
              style: AppType.base.copyWith(color: c.foregroundMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// One row of the conversation list.
class _ConversationRow extends StatelessWidget {
  const _ConversationRow({required this.conversation});
  final DirectConversation conversation;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final last = conversation.lastMessage;
    final unread = conversation.isUnread;
    final meta = AppType.xs.copyWith(color: c.fg(0.5));
    return Row(
      children: [
        DirectAvatar(contact: conversation.contact, size: 44),
        const SizedBox(width: Spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      conversation.contact.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.smMedium.copyWith(color: c.fg(0.9)),
                    ),
                  ),
                  if (conversation.contact.isVerified) ...[
                    const SizedBox(width: Spacing.xxs),
                    const VerifiedBadge(size: 18),
                  ],
                  if (conversation.isMuted) ...[
                    const SizedBox(width: Spacing.xxs),
                    KitIcon('bell', size: 12, color: c.foregroundMuted),
                  ],
                  const Spacer(),
                  KitIcon('chevron.right', size: 14, color: c.fg(0.7)),
                ],
              ),
              const SizedBox(height: Spacing.xs),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      last?.preview ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: unread ? FontWeight.w500 : FontWeight.w400,
                        color: c.fg(unread ? 0.9 : 0.6),
                      ),
                    ),
                  ),
                  if (last != null) ...[
                    const SizedBox(width: Spacing.xxs),
                    Text('•', style: meta),
                    const SizedBox(width: Spacing.xxs),
                    Text(directShortAgo(last.date), style: meta),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
