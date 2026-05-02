import 'package:flutter/material.dart';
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
import 'character_chat_screen.dart';
import 'persona_chat_screen.dart';

/// "Meet the Characters": a two-column directory of the book's characters with a message composer.
class MeetCharactersScreen extends StatefulWidget {
  const MeetCharactersScreen({super.key, required this.book});
  final Book book;

  @override
  State<MeetCharactersScreen> createState() => _MeetCharactersScreenState();
}

class _MeetCharactersScreenState extends State<MeetCharactersScreen> {
  final _draft = TextEditingController();
  final _focus = FocusNode();

  late final List<AIPersona> _characters = AIPersonaCatalog.characters(widget.book);

  @override
  void dispose() {
    _draft.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _open(AIPersona character, {String? message}) {
    _focus.unfocus();
    AppNav.push(
      context,
      CharacterChatScreen(book: widget.book, character: character, initialMessage: message),
      hideBars: true,
    );
  }

  void _submit() {
    final text = _draft.text.trim();
    if (text.isEmpty || _characters.isEmpty) return;
    _draft.clear();
    _open(_characters.first, message: text);
  }

  void _talk() {
    if (_characters.isEmpty) return;
    _focus.unfocus();
    AppNav.push(
      context,
      AITalkScreen(book: widget.book, session: AIChatSession(_characters.first), ownsSession: true),
      hideBars: true,
    );
  }

  Future<void> _more() async {
    final action = await showAppActionSheet<String>(
      context,
      title: widget.book.title,
      actions: const [
        AppAlertAction('Talk by Voice', value: 'talk'),
        AppAlertAction('Share Characters', value: 'share'),
      ],
    );
    if (!mounted) return;
    switch (action) {
      case 'talk':
        _talk();
      case 'share':
        final names = _characters.map((c) => c.name).join(', ');
        SharePlus.instance.share(ShareParams(text: 'Meet the characters of ${widget.book.title}: $names.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rows = <List<AIPersona>>[
      for (var i = 0; i < _characters.length; i += 2) _characters.sublist(i, (i + 2).clamp(0, _characters.length)),
    ];
    return HidesMiniPlayer(
      child: Scaffold(
        backgroundColor: c.background,
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: 0,
          title: Text('Meet the Characters', style: AppType.lgMedium.copyWith(color: c.foreground)),
          actions: [AIMoreButton(onPressed: _more)],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, Spacing.md),
                children: [
                  for (var r = 0; r < rows.length; r++)
                    Padding(
                      padding: EdgeInsets.only(top: r == 0 ? 0 : Spacing.sm),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < 2; i++) ...[
                            if (i > 0) const SizedBox(width: Spacing.md),
                            Expanded(
                              child: i < rows[r].length
                                  ? Appear(
                                      delay: Motion.stagger * (r * 2 + i).clamp(0, 5),
                                      child: Pressable(
                                        onTap: () => _open(rows[r][i]),
                                        child: _CharacterCard(character: rows[r][i]),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
                child: AIComposer(
                  controller: _draft,
                  focusNode: _focus,
                  onSubmit: _submit,
                  onVoice: _talk,
                  onPhoto: (photo) {
                    if (_characters.isEmpty) return;
                    _focus.unfocus();
                    AppNav.push(
                      context,
                      AIPersonaChatScreen(book: widget.book, persona: _characters.first, initialPhoto: photo),
                      hideBars: true,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({required this.character});
  final AIPersona character;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.xs, 0, Spacing.xs, Spacing.lg),
      child: Column(
        children: [
          AIPortrait(persona: character, size: 64),
          const SizedBox(height: Spacing.xs),
          AIPersonaName(name: character.name),
          const SizedBox(height: Spacing.xxs),
          AIDetailItem(icon: 'icon-map-pin', text: character.location),
          const SizedBox(height: Spacing.xs),
          AIDetailItem(icon: 'icon-book-open', text: character.booksLabel),
          const SizedBox(height: Spacing.xxs + Spacing.xs),
          AIStatTag(value: character.fans, label: 'Fans'),
        ],
      ),
    );
  }
}
