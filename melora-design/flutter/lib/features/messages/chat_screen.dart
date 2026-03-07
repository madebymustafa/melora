import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../feed/feed_components.dart';
import 'messages_models.dart';

/// Outgoing bubble color.
const _mineBubble = Color(0xFFF43F5E);

/// A single chat thread with a composer and a mocked auto-reply.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.conversation});

  /// The conversation; sent messages are written back to it.
  final DirectConversation conversation;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

sealed class _Item {
  const _Item();
}

class _DayItem extends _Item {
  const _DayItem(this.label);
  final String label;
}

class _MessageItem extends _Item {
  const _MessageItem(this.message, this.tail);
  final DirectMessage message;
  final bool tail;
}

class _ChatScreenState extends State<ChatScreen> {
  final _draft = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final _picker = ImagePicker();

  /// Messages present when the screen opened (not animated in).
  late final Set<String> _initialIds = {for (final m in widget.conversation.messages) m.id};
  bool _isTyping = false;
  int _replyCount = 0;
  Timer? _typingTimer;
  Timer? _replyTimer;

  DirectContact get _contact => widget.conversation.contact;
  List<DirectMessage> get _messages => widget.conversation.messages;

  @override
  void initState() {
    super.initState();
    _draft.addListener(() => setState(() {}));
    _focus.addListener(_scrollToEnd);
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _replyTimer?.cancel();
    _draft.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // MARK: Items

  List<_Item> get _items {
    final result = <_Item>[];
    DateTime? lastDay;
    for (var i = 0; i < _messages.length; i++) {
      final m = _messages[i];
      final day = DateUtils.dateOnly(m.date);
      if (day != lastDay) {
        result.add(_DayItem(_dayLabel(day)));
        lastDay = day;
      }
      final next = i + 1 < _messages.length ? _messages[i + 1] : null;
      final tail = next == null || next.isMine != m.isMine || DateUtils.dateOnly(next.date) != day;
      result.add(_MessageItem(m, tail));
    }
    return result;
  }

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  String _dayLabel(DateTime day) {
    final today = DateUtils.dateOnly(DateTime.now());
    if (day == today) return 'Today';
    if (day == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return '${_months[day.month - 1]} ${day.day}, ${day.year}';
  }

  // MARK: Actions

  void _scrollToEnd() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(0, duration: Motion.smoothDuration, curve: Motion.smooth);
  }

  void _append(DirectMessageKind kind) {
    setState(() => _messages.add(DirectMessage(kind: kind, isMine: true, date: DateTime.now())));
    _scrollToEnd();
    _scheduleReply();
  }

  void _send() {
    final text = _draft.text.trim();
    if (text.isEmpty) return;
    _draft.clear();
    _append(DirectText(text));
  }

  void _shareCurrentBook() {
    final book = AppServices.player.book;
    if (book != null) _append(DirectBook(book.coverImage));
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file != null && mounted) _append(DirectPhoto(file.path));
    } catch (_) {
      if (mounted) showToast(context, 'Photos are unavailable');
    }
  }

  /// Takes a photo, or falls back to the photo library when there is no camera.
  Future<void> _camera() async {
    if (!_picker.supportsImageSource(ImageSource.camera)) return _pickPhoto();
    XFile? file;
    try {
      file = await _picker.pickImage(source: ImageSource.camera);
    } catch (_) {
      return _pickPhoto();
    }
    if (file != null && mounted) _append(DirectPhoto(file.path));
  }

  Future<void> _addMenu() async {
    final hasBook = AppServices.player.book != null;
    final choice = await showAppActionSheet<String>(
      context,
      actions: [
        const AppAlertAction('Photo Library', value: 'photo'),
        if (hasBook) const AppAlertAction('Share current book', value: 'book'),
      ],
    );
    switch (choice) {
      case 'photo':
        await _pickPhoto();
      case 'book':
        _shareCurrentBook();
    }
  }

  Future<void> _moreMenu() async {
    final choice = await showAppActionSheet<String>(
      context,
      actions: [const AppAlertAction('Clear chat', value: 'clear', destructive: true)],
    );
    if (choice == 'clear' && mounted) {
      _typingTimer?.cancel();
      _replyTimer?.cancel();
      setState(() {
        _isTyping = false;
        widget.conversation.messages = [];
      });
    }
  }

  /// Shows the typing indicator, then delivers a canned reply.
  void _scheduleReply() {
    _typingTimer?.cancel();
    _replyTimer?.cancel();
    _typingTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() => _isTyping = true);
      _scrollToEnd();
      _replyTimer = Timer(const Duration(milliseconds: 1800), () {
        if (!mounted) return;
        final replies = _contact.replies.isEmpty ? const ['Sounds good!'] : _contact.replies;
        final text = replies[_replyCount % replies.length];
        _replyCount += 1;
        setState(() {
          _isTyping = false;
          _messages.add(DirectMessage(kind: DirectText(text), isMine: false, date: DateTime.now()));
        });
        _scrollToEnd();
      });
    });
  }

  // MARK: Layout

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final items = _items.reversed.toList();
    final extra = _isTyping ? 1 : 0;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DirectAvatar(contact: _contact, size: 28),
            const SizedBox(width: Spacing.xs),
            Flexible(
              child: Text(
                _contact.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.lgMedium.copyWith(color: c.foreground),
              ),
            ),
            if (_contact.isVerified) ...[const SizedBox(width: Spacing.xs), const VerifiedBadge(size: 18)],
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'More',
            onPressed: _moreMenu,
            icon: FeedEllipsis(vertical: true, color: c.foreground),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _focus.unfocus(),
              child: ListView.builder(
                controller: _scroll,
                reverse: true,
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, Spacing.xs),
                itemCount: items.length + extra,
                itemBuilder: (context, i) {
                  if (_isTyping && i == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _BubbleIn(
                        key: const ValueKey('typing'),
                        mine: false,
                        child: _TypingIndicator(contact: _contact),
                      ),
                    );
                  }
                  final item = items[i - extra];
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: switch (item) {
                      _DayItem(:final label) => Center(
                        key: ValueKey('day-$label'),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: Spacing.xs, vertical: 4),
                            decoration: ShapeDecoration(
                              color: c.elevated,
                              shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.sm)),
                            ),
                            child: Text(label, style: AppType.xs.copyWith(color: c.foregroundMuted)),
                          ),
                        ),
                      ),
                      _MessageItem(:final message, :final tail) =>
                        _initialIds.contains(message.id)
                            ? _MessageRow(key: ValueKey(message.id), message: message, contact: _contact, tail: tail)
                            : _BubbleIn(
                                key: ValueKey(message.id),
                                mine: message.isMine,
                                child: _MessageRow(message: message, contact: _contact, tail: tail),
                              ),
                    },
                  );
                },
              ),
            ),
          ),
          SafeArea(top: false, child: _composer(context)),
        ],
      ),
    );
  }

  Widget _composer(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.xs),
      child: Row(
        children: [
          _RoundButton(icon: 'icon-plus', label: 'Add', onTap: _addMenu),
          const SizedBox(width: Spacing.xs),
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: Spacing.md + Spacing.xxs),
              decoration: ShapeDecoration(
                color: c.elevated,
                shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(24)),
              ),
              alignment: Alignment.centerLeft,
              child: TextField(
                controller: _draft,
                focusNode: _focus,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) {
                  _send();
                  _focus.requestFocus();
                },
                style: AppType.base.copyWith(color: c.foreground),
                cursorColor: c.foreground,
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: 'Message...',
                  hintStyle: AppType.base.copyWith(color: c.foregroundMuted),
                ),
              ),
            ),
          ),
          const SizedBox(width: Spacing.xs),
          _RoundButton(icon: 'icon-camera', label: 'Camera', onTap: _camera),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.label, required this.onTap});
  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c.elevated),
        child: Center(child: KitIcon(icon, size: 16, color: c.fg(0.7))),
      ),
    );
  }
}

/// Scales a new bubble in from its tail corner.
class _BubbleIn extends StatelessWidget {
  const _BubbleIn({super.key, required this.mine, required this.child});
  final bool mine;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.springDuration,
      curve: Motion.spring,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.scale(
          scale: 0.8 + 0.2 * t,
          alignment: mine ? Alignment.bottomRight : Alignment.bottomLeft,
          child: child,
        ),
      ),
    );
  }
}

// MARK: Message row

ShapeBorder _bubbleShape({required bool mine, required bool tail}) {
  final small = Radius.circular(tail ? 6 : 20);
  const big = Radius.circular(20);
  return RoundedSuperellipseBorder(
    borderRadius: BorderRadius.only(
      topLeft: big,
      topRight: big,
      bottomLeft: mine ? big : small,
      bottomRight: mine ? small : big,
    ),
  );
}

class _MessageRow extends StatelessWidget {
  const _MessageRow({super.key, required this.message, required this.contact, required this.tail});
  final DirectMessage message;
  final DirectContact contact;
  final bool tail;

  @override
  Widget build(BuildContext context) {
    final mine = message.isMine;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        if (mine)
          const SizedBox(width: 56 + Spacing.xs)
        else ...[
          tail ? DirectAvatar(contact: contact, size: 28) : const SizedBox.square(dimension: 28),
          const SizedBox(width: Spacing.xs),
        ],
        Flexible(child: _content(context)),
        if (!mine) const SizedBox(width: 56 + Spacing.xs),
      ],
    );
  }

  Widget _content(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(Radii.md);
    return switch (message.kind) {
      DirectText(:final text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
        decoration: ShapeDecoration(
          color: message.isMine ? _mineBubble : c.elevated,
          shape: _bubbleShape(mine: message.isMine, tail: tail),
        ),
        child: Text(text, style: AppType.base.copyWith(color: message.isMine ? Colors.white : c.foreground)),
      ),
      DirectBook(:final coverImage) => ClipRSuperellipse(
        borderRadius: radius,
        child: KitImage(coverImage, width: 96, height: 128),
      ),
      DirectPhoto(:final path) => ClipRSuperellipse(
        borderRadius: radius,
        child: Image.file(File(path), width: 200, height: 240, fit: BoxFit.cover),
      ),
    };
  }
}

// MARK: Typing indicator

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator({required this.contact});
  final DirectContact contact;

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator> with SingleTickerProviderStateMixin {
  /// One full wave cycle: sin(t * 5) repeats every 2π / 5 seconds.
  static const _period = 2 * math.pi / 5;
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: Duration(microseconds: (_period * 1e6).round()),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _wave.stop();
    } else if (!_wave.isAnimating) {
      _wave.repeat();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduce = Motion.reduced(context);
    return Semantics(
      label: '${widget.contact.name} is typing',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          DirectAvatar(contact: widget.contact, size: 28),
          const SizedBox(width: Spacing.xs),
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: ShapeDecoration(color: c.elevated, shape: _bubbleShape(mine: false, tail: true)),
            child: AnimatedBuilder(
              animation: _wave,
              builder: (context, _) {
                final t = _wave.value * _period;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: 5),
                      Builder(
                        builder: (context) {
                          final wave = reduce ? 0.5 : (math.sin(t * 5 - i * 0.9) + 1) / 2;
                          return Transform.translate(
                            offset: Offset(0, -wave * 4),
                            child: Opacity(
                              opacity: 0.5 + wave * 0.5,
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(shape: BoxShape.circle, color: c.foregroundMuted),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
