import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/nav.dart';
import '../../core/models.dart';
import '../../design/controls.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'ai_chat_components.dart';
import 'ai_chat_models.dart';
import 'ai_chat_session.dart';
import 'ai_talk_screen.dart';

/// Shared chat screen used for characters ("Ask a Character") and the author persona.
class AIPersonaChatScreen extends StatefulWidget {
  const AIPersonaChatScreen({
    super.key,
    required this.book,
    required this.persona,
    this.initialMessage,
    this.initialPhoto,
    this.responder = const MockAIResponder(),
  });

  final Book book;
  final AIPersona persona;
  final String? initialMessage;

  /// Photo sent as soon as the chat opens.
  final AIPickedPhoto? initialPhoto;
  final AIChatResponding responder;

  @override
  State<AIPersonaChatScreen> createState() => _AIPersonaChatScreenState();
}

class _AIPersonaChatScreenState extends State<AIPersonaChatScreen> {
  late final AIChatSession _session = AIChatSession(widget.persona, responder: widget.responder);
  final _draft = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();

  /// Messages present when the screen opened appear without an entrance animation.
  late final int _initialCount = _session.messages.length;
  late int _lastCount = _session.messages.length;

  AIPersona get _persona => widget.persona;

  @override
  void initState() {
    super.initState();
    _session.addListener(_onSession);
    _focus.addListener(() {
      if (_focus.hasFocus) _scrollToEnd();
    });
    final initial = widget.initialMessage;
    final photo = widget.initialPhoto;
    if ((initial != null || photo != null) && _session.messages.length <= _persona.history.length + 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (photo != null) {
          _session.sendImage(photo.path, aspect: photo.aspect);
        } else if (initial != null) {
          _send(initial);
        }
      });
    }
  }

  void _onSession() {
    final count = _session.messages.length;
    if (count != _lastCount) {
      _lastCount = count;
      HapticFeedback.lightImpact();
      _scrollToEnd();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _session.removeListener(_onSession);
    _session.dispose();
    _draft.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    _session.send(text);
    _draft.clear();
  }

  void _scrollToEnd() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(0, duration: Motion.springDuration, curve: Motion.spring);
  }

  void _openTalk() {
    _focus.unfocus();
    AppNav.push(context, AITalkScreen(book: widget.book, session: _session), hideBars: true);
  }

  Future<void> _more() async {
    final action = await showAppActionSheet<String>(
      context,
      title: _persona.name,
      actions: const [
        AppAlertAction('Talk by Voice', value: 'talk'),
        AppAlertAction('Share Conversation', value: 'share'),
      ],
    );
    if (!mounted) return;
    switch (action) {
      case 'talk':
        _openTalk();
      case 'share':
        final lines = [
          for (final m in _session.messages)
            if (m.text.isNotEmpty) '${m.role == AIChatRole.user ? 'Me' : _persona.name}: ${m.text}',
        ];
        SharePlus.instance.share(ShareParams(text: lines.join('\n\n'), subject: 'Chat with ${_persona.name}'));
    }
  }

  /// An assistant bubble carries the portrait when it is the last of a run of assistant replies.
  bool _endsGroup(int index) {
    final messages = _session.messages;
    final message = messages[index];
    if (message.role != AIChatRole.assistant || (message.text.startsWith('Hey ') && message.text.length < 20)) {
      return false;
    }
    return index + 1 >= messages.length || messages[index + 1].role != AIChatRole.assistant;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final messages = _session.messages;
    final items = <Widget>[
      _Header(persona: _persona, key: const ValueKey('header')),
      for (var i = 0; i < messages.length; i++) ...[
        if (messages[i].dayLabel != null)
          Padding(
            key: ValueKey('day-${messages[i].id}'),
            padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
            child: Center(child: AIDaySeparator(text: messages[i].dayLabel!)),
          ),
        _BubbleEntrance(
          key: ValueKey('msg-${messages[i].id}'),
          animate: i >= _initialCount,
          fromUser: messages[i].role == AIChatRole.user,
          child: AIChatBubble(message: messages[i], persona: _persona, showsAvatar: _endsGroup(i)),
        ),
      ],
    ];

    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(actions: [AIMoreButton(onPressed: _more)]),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: _focus.unfocus,
              behavior: HitTestBehavior.translucent,
              child: ListView(
                controller: _scroll,
                reverse: true,
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, 0),
                children: [
                  for (final item in items.reversed)
                    Padding(
                      key: item.key,
                      padding: const EdgeInsets.only(top: Spacing.xs),
                      child: item,
                    ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
              child: AIComposer(
                controller: _draft,
                focusNode: _focus,
                onSubmit: () => _send(_draft.text),
                onVoice: _openTalk,
                onPhoto: (photo) => _session.sendImage(photo.path, aspect: photo.aspect),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Portrait, name, tagline, details and stats above the conversation.
class _Header extends StatelessWidget {
  const _Header({super.key, required this.persona});
  final AIPersona persona;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final followers = persona.kind == AIPersonaKind.author ? 'Followers' : 'Fans';
    return Appear(
      child: Padding(
        padding: const EdgeInsets.only(top: Spacing.xs, bottom: Spacing.sm),
        child: Column(
          children: [
            AIPortrait(persona: persona, size: 64),
            const SizedBox(height: Spacing.xs),
            AIPersonaName(name: persona.name),
            const SizedBox(height: Spacing.xxs),
            Text(
              persona.tagline,
              textAlign: TextAlign.center,
              style: AppType.sm.copyWith(color: c.fg(0.8)),
            ),
            const SizedBox(height: Spacing.xxs),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: AIDetailItem(icon: 'icon-map-pin', text: persona.location),
                ),
                const SizedBox(width: Spacing.sm),
                Flexible(
                  child: AIDetailItem(icon: 'icon-book-open', text: persona.booksLabel),
                ),
              ],
            ),
            const SizedBox(height: Spacing.xs + Spacing.xxs),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AIStatTag(value: persona.headerFans ?? persona.fans, label: followers),
                const SizedBox(width: Spacing.xs),
                AIStatTag(value: persona.questions, label: 'Questions'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// New bubbles scale up from their corner and fade in.
class _BubbleEntrance extends StatefulWidget {
  const _BubbleEntrance({super.key, required this.child, required this.animate, required this.fromUser});
  final Widget child;
  final bool animate;
  final bool fromUser;

  @override
  State<_BubbleEntrance> createState() => _BubbleEntranceState();
}

class _BubbleEntranceState extends State<_BubbleEntrance> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Motion.springDuration,
    value: widget.animate ? 0 : 1,
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return FadeTransition(opacity: _c, child: widget.child);
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: Curves.easeOut.transform(_c.value),
        child: Transform.scale(
          scale: 0.9 + 0.1 * Motion.spring.transform(_c.value),
          alignment: widget.fromUser ? Alignment.bottomRight : Alignment.bottomLeft,
          child: child,
        ),
      ),
    );
  }
}
