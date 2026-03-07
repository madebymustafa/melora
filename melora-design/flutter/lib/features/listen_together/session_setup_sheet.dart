import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../feed/feed_components.dart';
import 'listen_together_components.dart';

/// The book and friends a session starts with.
class SessionStart {
  const SessionStart(this.book, this.friends);
  final Book book;
  final List<ListenFriend> friends;
}

/// Opens the two-step session setup (choose a book, then invite).
Future<SessionStart?> showSessionSetupSheet(BuildContext context, {required String friendName}) =>
    showAppSheet<SessionStart>(context, builder: (_) => SessionSetupSheet(friendName: friendName));

/// Sheet that hosts [ChooseBookForSessionView] and [InviteListenersView]. It
/// opens compact and grows to full height while searching or inviting.
class SessionSetupSheet extends StatefulWidget {
  const SessionSetupSheet({super.key, this.friendName = 'Anna'});
  final String friendName;

  @override
  State<SessionSetupSheet> createState() => _SessionSetupSheetState();
}

class _SessionSetupSheetState extends State<SessionSetupSheet> {
  bool _large = false;
  Book? _inviting;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final large = _large || _inviting != null;
    final height = large ? media.size.height * 0.86 - media.viewInsets.bottom : 340.0;
    return AnimatedContainer(
      duration: Motion.smoothDuration,
      curve: Motion.smooth,
      height: height.clamp(240.0, double.infinity),
      margin: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        child: _inviting == null
            ? ChooseBookForSessionView(
                key: const ValueKey('choose'),
                friendName: widget.friendName,
                onSearchFocus: (focused) {
                  if (focused) setState(() => _large = true);
                },
                onNext: (book) => setState(() => _inviting = book),
              )
            : InviteListenersView(
                key: const ValueKey('invite'),
                book: _inviting!,
                friendName: widget.friendName,
                onClose: () => setState(() => _inviting = null),
                onStart: (book, friends) => Navigator.of(context).pop(SessionStart(book, friends)),
              ),
      ),
    );
  }
}

/// Step one of a session: pick the book to listen to together.
class ChooseBookForSessionView extends StatefulWidget {
  const ChooseBookForSessionView({super.key, this.friendName = 'Anna', this.onSearchFocus, required this.onNext});
  final String friendName;
  final ValueChanged<bool>? onSearchFocus;
  final ValueChanged<Book> onNext;

  @override
  State<ChooseBookForSessionView> createState() => _ChooseBookForSessionViewState();
}

class _ChooseBookForSessionViewState extends State<ChooseBookForSessionView> {
  final _query = TextEditingController();
  final _focus = FocusNode();
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      setState(() {});
      widget.onSearchFocus?.call(_focus.hasFocus);
    });
  }

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<Book> get _results {
    final repo = AppServices.repo;
    final q = _query.text.trim().toLowerCase();
    if (q.isEmpty) return repo.books;
    return repo.books
        .where(
          (b) =>
              b.title.toLowerCase().contains(q) || (repo.author(b.authorId)?.name.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  Book? get _selected => _selectedId == null ? null : AppServices.repo.book(_selectedId!);
  bool get _showsList => _focus.hasFocus || _selected != null || _query.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final results = _results;
    final selected = _selected;
    return ColoredBox(
      color: c.elevated,
      child: Column(
        children: [
          ListenSheetHeader(
            title: 'Choose a book to listen with ${widget.friendName}',
            onClose: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(height: Spacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
            child: Row(
              children: [
                Expanded(
                  child: FeedSearchField(
                    controller: _query,
                    focusNode: _focus,
                    color: c.cardInner,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                AnimatedSize(
                  duration: Motion.smoothDuration,
                  curve: Motion.spring,
                  child: _focus.hasFocus
                      ? Padding(
                          padding: const EdgeInsets.only(left: Spacing.sm),
                          child: Pressable(
                            onTap: () {
                              _query.clear();
                              _focus.unfocus();
                            },
                            child: Text('Cancel', style: AppType.sm.copyWith(color: c.foreground)),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.sm),
          Expanded(
            child: !_showsList
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KitIcon('icon-book-open', size: 32, color: c.fg(0.6)),
                        const SizedBox(height: Spacing.sm),
                        Text(
                          'Choose a book to begin listening together.',
                          textAlign: TextAlign.center,
                          style: AppType.base.copyWith(color: c.foreground),
                        ),
                      ],
                    ),
                  )
                : results.isEmpty
                ? FeedNoResults(query: _query.text)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, Spacing.sm),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const Padding(
                      padding: EdgeInsets.symmetric(vertical: Spacing.sm),
                      child: FeedHairline(inset: 82),
                    ),
                    itemBuilder: (context, i) {
                      final book = results[i];
                      final isSelected = book.id == _selectedId;
                      return FeedBookPickerRow(
                        book: book,
                        selected: isSelected,
                        showsMore: isSelected || i != 0,
                        onTap: () => setState(() => _selectedId = isSelected ? null : book.id),
                      );
                    },
                  ),
          ),
          const SizedBox(height: Spacing.sm),
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.xs),
            child: SafeArea(
              top: false,
              child: _CapsuleButton(
                enabled: selected != null,
                onPressed: selected == null
                    ? null
                    : () {
                        _focus.unfocus();
                        widget.onNext(selected);
                      },
                child: Text(
                  'Next',
                  style: AppType.baseMedium.copyWith(color: selected == null ? c.fg(0.6) : c.primaryForeground),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Step two of a session: confirm the invite and start listening.
class InviteListenersView extends StatelessWidget {
  const InviteListenersView({
    super.key,
    required this.book,
    this.friendName = 'Anna',
    required this.onClose,
    required this.onStart,
  });
  final Book book;
  final String friendName;
  final VoidCallback onClose;
  final void Function(Book book, List<ListenFriend> friends) onStart;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final repo = AppServices.repo;
    return ColoredBox(
      color: c.elevated,
      child: Column(
        children: [
          ListenSheetHeader(title: 'Choose a book to listen with $friendName', onClose: onClose),
          const SizedBox(height: Spacing.md),
          Expanded(
            child: Appear(
              delay: const Duration(milliseconds: 50),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BookCover.book(book, width: 160, radius: Radii.sm),
                      const SizedBox(height: Spacing.xs * 2),
                      Text(book.title, style: AppType.smMedium.copyWith(color: c.foreground)),
                      const SizedBox(height: Spacing.xs),
                      Text(repo.author(book.authorId)?.name ?? '', style: AppType.sm.copyWith(color: c.fg(0.7))),
                      const SizedBox(height: Spacing.lg),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Avatar(image: repo.user?.avatarImage ?? 'avatar-person-06', size: 64),
                          const SizedBox(width: Spacing.md),
                          KitIcon('link', size: 20, color: c.fg(0.6)),
                          const SizedBox(width: Spacing.md),
                          const Avatar(image: 'avatar-person-09', size: 64),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: Spacing.md),
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.xs),
            child: SafeArea(
              top: false,
              child: _CapsuleButton(
                enabled: true,
                onPressed: () => onStart(book, ListenFriend.samples.take(3).toList()),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Invite to Listen', style: AppType.baseMedium.copyWith(color: c.primaryForeground)),
                    const SizedBox(width: Spacing.xs),
                    KitIcon('paperplane', size: 14, color: c.primaryForeground),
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

class _CapsuleButton extends StatelessWidget {
  const _CapsuleButton({required this.enabled, required this.onPressed, required this.child});
  final bool enabled;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 48,
        width: double.infinity,
        decoration: ShapeDecoration(shape: const StadiumBorder(), color: enabled ? c.primary : c.card),
        child: Center(child: child),
      ),
    );
  }
}
