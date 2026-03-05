import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../feed/feed_models.dart';
import '../feed/public_profile_screen.dart';
import 'listen_together_components.dart';
import 'listeners_options_sheet.dart';
import 'session_setup_sheet.dart';

/// Entry screen for shared listening: an intro state and a live session state.
///
/// The session drives the app's real player, so play/pause here controls the
/// same audio as the full player.
class ListenTogetherScreen extends StatefulWidget {
  const ListenTogetherScreen({super.key, this.friendName = 'Anna', this.closesWhenCancelled = false});

  /// Name of the person being invited.
  final String friendName;

  /// Dismisses the whole screen when the book sheet is closed without a choice.
  final bool closesWhenCancelled;

  @override
  State<ListenTogetherScreen> createState() => _ListenTogetherScreenState();
}

class _ListenTogetherScreenState extends State<ListenTogetherScreen> {
  Book? _book;
  List<ListenFriend> _listeners = [];
  SessionOptions _options = const SessionOptions();
  bool _bookmarked = false;

  final _player = AppServices.player;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _book == null) _choose();
    });
  }

  Future<void> _choose() async {
    final start = await showSessionSetupSheet(context, friendName: widget.friendName);
    if (!mounted) return;
    if (start != null) {
      _startSession(start.book, start.friends);
    } else if (_book == null && widget.closesWhenCancelled) {
      Navigator.of(context).maybePop();
    }
  }

  void _startSession(Book book, List<ListenFriend> friends) {
    setState(() {
      _book = book;
      _listeners = friends;
    });
    if (_player.book?.id != book.id) _player.play(book);
  }

  void _leave() {
    _player.pause();
    setState(() {
      _book = null;
      _listeners = [];
    });
    if (widget.closesWhenCancelled) {
      Navigator.of(context).maybePop();
    } else {
      _choose();
    }
  }

  bool _isCurrent(Book book) => _player.book?.id == book.id;

  void _togglePlayback(Book book) => _isCurrent(book) ? _player.togglePlayPause() : _player.play(book);

  void _openListeners() => showListenersOptionsSheet(
    context,
    listeners: _listeners,
    options: _options,
    onOptionsChanged: (o) => setState(() => _options = o),
    onRemove: (friend) => setState(() => _listeners = _listeners.where((f) => f.id != friend.id).toList()),
    onLeave: _leave,
  );

  Future<void> _sleepTimer() async {
    final minutes = await showAppActionSheet<int>(
      context,
      title: 'Sleep timer',
      actions: [
        for (final m in const [15, 30, 45, 60]) AppAlertAction('$m minutes', value: m),
        if (_player.sleepDeadline != null) const AppAlertAction('Turn off', value: 0, destructive: true),
      ],
    );
    if (minutes == null || !mounted) return;
    _player.setSleepTimer(minutes == 0 ? null : minutes);
    showToast(context, minutes == 0 ? 'Sleep timer off' : 'Sleep timer set for $minutes minutes');
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;
    if (book == null) return const PublicProfileScreen(user: FeedMock.enzo);
    return _session(context, book);
  }

  // MARK: Session

  Widget _session(BuildContext context, Book book) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: BarIconButton(icon: 'chevron.down', tooltip: 'Leave session', onPressed: _leave),
        title: Text(book.title, style: AppType.lgMedium.copyWith(color: c.foreground)),
        actions: [
          BarIconButton(icon: 'gift', tooltip: 'Gift', onPressed: () => Routes.gift(context, book)),
          BarIconButton(
            icon: 'square.and.arrow.up',
            tooltip: 'Share',
            onPressed: () =>
                SharePlus.instance.share(ShareParams(text: 'Listen to “${book.title}” with me on Audiobook')),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: _player,
          builder: (context, _) => LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.md),
                    child: _sessionBody(context, book),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sessionBody(BuildContext context, Book book) {
    final c = context.colors;
    final playing = _isCurrent(book) && _player.isPlaying;
    return Column(
      children: [
        const Spacer(),
        const SizedBox(height: Spacing.md),
        Appear(
          delay: const Duration(milliseconds: 50),
          scale: 0.9,
          offset: 16,
          child: BookCover.book(book, width: 256, radius: Radii.sm),
        ),
        const SizedBox(height: Spacing.md),
        Text(
          book.title,
          textAlign: TextAlign.center,
          style: AppType.smMedium.copyWith(color: c.foreground),
        ),
        const SizedBox(height: Spacing.xs),
        Text(AppServices.repo.author(book.authorId)?.name ?? '', style: AppType.sm.copyWith(color: c.fg(0.7))),
        const SizedBox(height: Spacing.md),
        _listenersButton(context),
        const SizedBox(height: Spacing.md),
        const Spacer(),
        Appear(
          delay: const Duration(milliseconds: 150),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Chapter 4', style: AppType.lgMedium.copyWith(color: c.foreground)),
                  ),
                  Pressable(
                    onTap: () => Routes.player(context),
                    semanticLabel: 'Chapters',
                    child: KitIcon('list.bullet', size: 20, color: c.foreground),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.md),
              _progress(context, book),
              const SizedBox(height: Spacing.md),
              _controls(context, book, playing),
            ],
          ),
        ),
        const SizedBox(height: Spacing.md + Spacing.xs),
        Row(
          children: [
            Pressable(
              onTap: () => showToast(context, 'No nearby devices found'),
              semanticLabel: 'Audio output',
              child: KitIcon('airplayaudio', size: 18, color: c.fg(0.6)),
            ),
            const Spacer(),
            Pressable(
              onTap: _sleepTimer,
              semanticLabel: 'Sleep timer',
              child: KitIcon('moon', size: 18, color: _player.sleepDeadline != null ? c.foreground : c.fg(0.6)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _listenersButton(BuildContext context) {
    final c = context.colors;
    final shown = _listeners.take(4).toList();
    final count = shown.length + 1;
    return Pressable(
      onTap: _openListeners,
      semanticLabel: 'Listeners',
      child: Column(
        children: [
          SizedBox(
            width: 32 + (count - 1) * 24,
            height: 32,
            child: Stack(
              children: [
                for (var i = 0; i < shown.length; i++)
                  Positioned(
                    left: i * 24.0,
                    child: ListenerAvatar(friend: shown[i], size: 32),
                  ),
                Positioned(
                  left: shown.length * 24.0,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.card,
                      border: Border.all(color: c.background, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        '+99',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.foreground),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.xs),
          Text('124 people are listening now', style: AppType.xs.copyWith(color: c.fg(0.7))),
        ],
      ),
    );
  }

  Widget _progress(BuildContext context, Book book) {
    final c = context.colors;
    final current = _isCurrent(book);
    final fraction = current ? _player.progress : 0.4;
    final style = AppType.xs.copyWith(color: c.fg(0.7), fontFeatures: const [FontFeature.tabularFigures()]);
    return Column(
      children: [
        AppProgressBar(value: fraction.clamp(0, 1), color: c.foreground),
        const SizedBox(height: Spacing.xs),
        Row(
          children: [
            Text(Format.clock(current ? _player.currentTime : 0), style: style),
            const Spacer(),
            Text(Format.clock(current ? _player.duration : book.durationSeconds.toDouble()), style: style),
          ],
        ),
      ],
    );
  }

  Widget _controls(BuildContext context, Book book, bool playing) {
    final c = context.colors;
    return Row(
      children: [
        Pressable(
          onTap: () => showToast(context, 'Download started'),
          semanticLabel: 'Download',
          child: KitIcon('arrow.down.circle', size: 24, color: c.foreground),
        ),
        const Spacer(),
        Pressable(
          onTap: () => _player.skip(-15),
          semanticLabel: 'Back 15 seconds',
          child: KitIcon('gobackward.15', size: 28, color: c.foreground),
        ),
        const Spacer(),
        Pressable(
          onTap: () => _togglePlayback(book),
          semanticLabel: playing ? 'Pause' : 'Play',
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c.primary),
            child: Center(child: KitIcon(playing ? 'pause.fill' : 'play.fill', size: 24, color: c.primaryForeground)),
          ),
        ),
        const Spacer(),
        Pressable(
          onTap: () => _player.skip(15),
          semanticLabel: 'Forward 15 seconds',
          child: KitIcon('goforward.15', size: 28, color: c.foreground),
        ),
        const Spacer(),
        Pressable(
          onTap: () {
            setState(() => _bookmarked = !_bookmarked);
            showToast(context, _bookmarked ? 'Bookmark added' : 'Bookmark removed');
          },
          semanticLabel: 'Bookmark',
          child: KitIcon(_bookmarked ? 'bookmark.fill' : 'bookmark', size: 24, color: c.foreground),
        ),
      ],
    );
  }
}
