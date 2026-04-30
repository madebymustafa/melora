import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/models.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/glass.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'ai_chat_components.dart';
import 'ai_chat_models.dart';
import 'ai_chat_session.dart';

/// "Talk to a Character": the portrait inside two glass rings, a karaoke-style
/// transcript and the voice controls.
class AITalkScreen extends StatefulWidget {
  const AITalkScreen({super.key, required this.book, required this.session, this.ownsSession = false});

  final Book book;
  final AIChatSession session;

  /// Disposes [session] when the screen closes (when it was created just for this screen).
  final bool ownsSession;

  @override
  State<AITalkScreen> createState() => _AITalkScreenState();
}

class _AITalkScreenState extends State<AITalkScreen> {
  /// Words per visual line, used to keep the active line in view.
  static const _wordsPerLine = 6;
  static const _lineHeight = 28.0;
  static const _window = 6;

  final _random = math.Random();
  int _cursor = 0;
  int _nextSuggestion = 0;
  double _voiceLevel = 0;
  String _passage = '';
  bool _wasReplying = false;
  bool _speaking = false;
  Timer? _cursorTimer;
  Timer? _voiceTimer;

  AIChatSession get _session => widget.session;
  List<String> get _words => _passage.split(' ').where((w) => w.isNotEmpty).toList();

  @override
  void initState() {
    super.initState();
    _wasReplying = _session.isReplying;
    _session.addListener(_onSession);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_passage.isEmpty) {
      _passage = _currentPassage();
      _restartCursor();
    }
  }

  @override
  void dispose() {
    _cursorTimer?.cancel();
    _voiceTimer?.cancel();
    _session.removeListener(_onSession);
    if (widget.ownsSession) _session.dispose();
    super.dispose();
  }

  String _currentPassage() {
    final messages = _session.messages;
    final persona = _session.persona;
    AIChatMessage? lastReply;
    AIChatMessage? lastAssistant;
    for (final m in messages.reversed) {
      if (m.role != AIChatRole.assistant) continue;
      lastAssistant ??= m;
      if (m.text.isNotEmpty) {
        lastReply = m;
        break;
      }
    }
    if (lastReply != null && (messages.length > persona.history.length + 1 || persona.spokenSample == null)) {
      return lastReply.text;
    }
    return persona.spokenSample ?? lastAssistant?.text ?? '';
  }

  void _onSession() {
    if (_session.isReplying != _wasReplying) {
      _wasReplying = _session.isReplying;
      HapticFeedback.mediumImpact();
    }
    final passage = _currentPassage();
    if (passage != _passage) {
      _passage = passage;
      _restartCursor();
    }
    _updateSpeaking();
    setState(() {});
  }

  void _restartCursor() {
    _cursorTimer?.cancel();
    final reduce = Motion.reduced(context);
    _cursor = reduce ? 14 : 0;
    if (!reduce) {
      _cursorTimer = Timer.periodic(const Duration(milliseconds: 380), (timer) {
        if (_cursor >= math.max(_words.length - _window, 0)) {
          timer.cancel();
        } else {
          setState(() => _cursor += 1);
        }
        _updateSpeaking();
      });
    }
    _updateSpeaking();
  }

  bool get _isSpeaking =>
      !Motion.reduced(context) && (_session.isReplying || _cursor < math.max(_words.length - _window, 0));

  /// Random syllable-like peaks while speaking, back to rest when done.
  void _updateSpeaking() {
    final speaking = _isSpeaking;
    if (speaking == _speaking) return;
    _speaking = speaking;
    _voiceTimer?.cancel();
    if (!speaking) {
      if (mounted) setState(() => _voiceLevel = 0);
      return;
    }
    void peak() {
      if (!mounted || !_speaking) return;
      setState(() => _voiceLevel = 0.25 + _random.nextDouble() * 0.75);
      _voiceTimer = Timer(Duration(milliseconds: 140 + _random.nextInt(121)), () {
        if (!mounted || !_speaking) return;
        setState(() => _voiceLevel = _random.nextDouble() * 0.3);
        _voiceTimer = Timer(Duration(milliseconds: 90 + _random.nextInt(91)), peak);
      });
    }

    peak();
  }

  void _askNext() {
    final list = _session.persona.suggestions;
    if (list.isEmpty || _session.isReplying) return;
    _session.send(list[_nextSuggestion % list.length]);
    _nextSuggestion += 1;
  }

  Future<void> _addPhoto() async {
    final photo = await pickChatPhoto(context, ImageSource.gallery);
    if (photo != null) _session.sendImage(photo.path, aspect: photo.aspect);
  }

  void _share() => SharePlus.instance.share(ShareParams(text: '${_session.persona.name}: “$_passage”'));

  Future<void> _more() async {
    final action = await showAppActionSheet<String>(
      context,
      title: _session.persona.name,
      actions: const [
        AppAlertAction('Share Transcript', value: 'share'),
        AppAlertAction('End Voice Chat', value: 'end'),
      ],
    );
    if (!mounted) return;
    switch (action) {
      case 'share':
        _share();
      case 'end':
        Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(actions: [AIMoreButton(onPressed: _more)]),
      body: Column(
        children: [
          const SizedBox(height: 80 - 56 + Spacing.md),
          _hero(context),
          const SizedBox(height: Spacing.lg),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Align(
                alignment: Alignment.topCenter,
                child: SizedBox(height: math.min(300, constraints.maxHeight), child: _transcript(context)),
              ),
            ),
          ),
          SafeArea(top: false, child: _footer(context)),
        ],
      ),
    );
  }

  // MARK: Hero

  /// The orange sculptural artwork: the wave behind, the blurred backdrop on top.
  Widget _artwork() => SizedBox(
    width: 470,
    height: 470,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Transform.translate(
          offset: const Offset(4, -4),
          child: Transform.rotate(
            angle: -25.54 * math.pi / 180,
            child: const KitImage('talk-wave', width: 352.575, height: 352.575, fit: BoxFit.contain),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -1),
          child: const KitImage('talk-bg', width: 386.313, height: 386.313, fit: BoxFit.contain),
        ),
      ],
    ),
  );

  Widget _ring(double size, double scale, Duration duration, double blur, double y) => AnimatedScale(
    scale: scale,
    duration: duration,
    curve: Motion.pop,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: blur, offset: Offset(0, y))],
      ),
      child: Glass.circle(tint: Colors.white.withValues(alpha: 0.04), blur: 8, child: const SizedBox.expand()),
    ),
  );

  /// Two glass rings over the artwork. While the character speaks they pulse
  /// to a simulated voice level; when silent they settle.
  Widget _hero(BuildContext context) {
    return Appear(
      scale: 0.9,
      child: SizedBox(
        width: 260,
        height: 260,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            OverflowBox(maxWidth: 470, maxHeight: 470, child: _artwork()),
            _ring(260, 1 + _voiceLevel * 0.05, const Duration(milliseconds: 320), 24, 18),
            _ring(200, 1 + _voiceLevel * 0.08, const Duration(milliseconds: 260), 20, 14),
            Container(
              foregroundDecoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.background, width: 2),
              ),
              child: AIPortrait(persona: _session.persona, size: 128),
            ),
          ],
        ),
      ),
    );
  }

  // MARK: Transcript

  Widget _transcript(BuildContext context) {
    final c = context.colors;
    final words = _words;
    final lineOffset = math.max(0, _cursor ~/ _wordsPerLine - 3) * _lineHeight;
    final base = TextStyle(fontSize: 20, fontWeight: FontWeight.w500, height: _lineHeight / 20);
    final dim = c.fg(0.6);
    final spans = <TextSpan>[
      for (var i = 0; i < words.length; i++)
        TextSpan(
          text: words[i] + (i == words.length - 1 ? '' : ' '),
          style: TextStyle(
            color: i >= _cursor && i < _cursor + _window ? c.foreground : dim,
            decoration: _isDuke(words[i]) ? TextDecoration.underline : null,
            decorationColor: const Color(0xFF10B981),
          ),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.lg + Spacing.md),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black.withValues(alpha: 0.1), Colors.black, Colors.black, Colors.transparent],
          stops: const [0, 0.2, 0.78, 1],
        ).createShader(rect),
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            maxHeight: double.infinity,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: lineOffset),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              builder: (context, offset, child) => Transform.translate(offset: Offset(0, -offset), child: child),
              child: SizedBox(
                width: double.infinity,
                child: Text.rich(TextSpan(style: base, children: spans)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static bool _isDuke(String word) => word.replaceAll(RegExp(r'[^\w]'), '').toLowerCase() == 'duke';

  // MARK: Footer

  Widget _footer(BuildContext context) {
    final replying = _session.isReplying;
    return Padding(
      padding: const EdgeInsets.all(Spacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AICircleButton(icon: 'icon-plus', label: 'Add', onPressed: _addPhoto),
          const SizedBox(width: Spacing.lg),
          AICircleButton(
            icon: 'icon-feather',
            label: 'Notes',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _passage));
              showToast(context, 'Transcript copied to your notes');
            },
          ),
          const SizedBox(width: Spacing.lg),
          AICircleButton(icon: 'icon-more', label: 'More options', onPressed: _more),
          const SizedBox(width: Spacing.lg),
          Opacity(
            opacity: replying ? 0.5 : 1,
            child: Pressable(
              onTap: replying ? null : _askNext,
              semanticLabel: 'Ask a question',
              child: SizedBox(
                width: 48,
                height: 48,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: -4,
                      top: -4,
                      right: -4,
                      bottom: -4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AIColors.micRing(context), width: 4),
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(color: AIColors.mic(context), shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: const KitIcon('icon-mic', size: 16, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
