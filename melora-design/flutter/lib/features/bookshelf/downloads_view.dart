import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'bookshelf_components.dart';

/// Download lifecycle of a single book.
sealed class _DownloadState {
  const _DownloadState();
}

class _Idle extends _DownloadState {
  const _Idle();
}

class _Downloading extends _DownloadState {
  const _Downloading(this.value);
  final double value;
}

class _Done extends _DownloadState {
  const _Done();
}

/// The Downloads section of the Bookshelf, with animated (simulated) download progress.
class DownloadsView extends StatefulWidget {
  const DownloadsView({super.key, required this.onExplore});
  final VoidCallback onExplore;

  @override
  State<DownloadsView> createState() => _DownloadsViewState();
}

class _DownloadsViewState extends State<DownloadsView> {
  final _repo = AppServices.repo;
  final _states = <String, _DownloadState>{};
  final _timers = <String, Timer>{};
  final Set<String> _removedIds = {};
  final _random = math.Random();

  /// Demo books listed in Downloads.
  List<Book> get _books => _repo.books.take(3).where((b) => !_removedIds.contains(b.id)).toList();

  @override
  void initState() {
    super.initState();
    _seed();
  }

  @override
  void dispose() {
    for (final t in _timers.values) {
      t.cancel();
    }
    super.dispose();
  }

  /// Starts the demo: the first book is ready, the second is downloading.
  void _seed() {
    final ids = _repo.books.take(3).map((b) => b.id).toList();
    if (ids.isNotEmpty) _states[ids[0]] = const _Done();
    if (ids.length > 1) _start(ids[1]);
  }

  void _toggle(Book book) {
    switch (_states[book.id] ?? const _Idle()) {
      case _Idle():
        setState(() => _start(book.id));
      case _Downloading():
        _timers.remove(book.id)?.cancel();
        setState(() => _states[book.id] = const _Idle());
      case _Done():
        Routes.book(context, book);
    }
  }

  void _start(String id) {
    _states[id] = const _Downloading(0);
    _timers[id]?.cancel();
    _timers[id] = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      final state = _states[id];
      if (!mounted || state is! _Downloading) {
        timer.cancel();
        return;
      }
      final next = state.value + 0.015 + _random.nextDouble() * 0.025;
      setState(() {
        if (next >= 1) {
          _states[id] = const _Done();
          timer.cancel();
          _timers.remove(id);
          HapticFeedback.mediumImpact();
        } else {
          _states[id] = _Downloading(next);
        }
      });
    });
  }

  void _remove(Book book) {
    _timers.remove(book.id)?.cancel();
    setState(() {
      _states.remove(book.id);
      _removedIds.add(book.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final books = _books;
    if (books.isEmpty) {
      return BookshelfEmptyState(message: BookshelfFilter.downloads.emptyMessage, onExplore: widget.onExplore);
    }
    return ListView.builder(
      padding: EdgeInsets.only(bottom: AppNav.bottomInset(context)),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        final author = _repo.author(book.authorId)?.name ?? '';
        void openMenu() => showShelfMenu(
          context,
          preview: BookshelfPreviewCard(book: book, author: author),
          actions: [
            ShelfAction('Play', 'play.fill', () => AppServices.player.play(book)),
            ShelfAction('Remove Download', 'trash', () => _remove(book), destructive: true),
          ],
        );
        return Appear(
          key: ValueKey(book.id),
          delay: Duration(milliseconds: (index * 40).clamp(0, 400)),
          child: Dismissible(
            key: ValueKey('dismiss-${book.id}'),
            direction: DismissDirection.endToStart,
            background: ShelfSwipeBackground(
              label: 'Remove',
              icon: 'trash',
              color: context.colors.destructive,
              leading: false,
            ),
            onDismissed: (_) => _remove(book),
            child: GestureDetector(
              onLongPress: openMenu,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                child: BookshelfRow(
                  book: book,
                  author: author,
                  status: ShelfStatus.of(book, listened: _repo.user?.progress[book.id] ?? 0, isFinished: false),
                  showsDivider: index < books.length - 1,
                  onTap: () => Routes.book(context, book),
                  trailing: _DownloadIcon(state: _states[book.id] ?? const _Idle(), onTap: () => _toggle(book)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Download state glyph: arrow when idle, progress ring while downloading, check when done.
class _DownloadIcon extends StatelessWidget {
  const _DownloadIcon({required this.state, required this.onTap});
  final _DownloadState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final Widget glyph = switch (state) {
      _Idle() => KitIcon('icon-download', size: 18, color: c.destructive),
      _Downloading(:final value) => Padding(
        padding: const EdgeInsets.all(2),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: value),
          duration: const Duration(milliseconds: 80),
          builder: (_, v, _) => CircularProgressIndicator(
            value: v,
            strokeWidth: 2,
            strokeCap: StrokeCap.round,
            color: c.destructive,
            backgroundColor: Colors.transparent,
          ),
        ),
      ),
      _Done() => KitIcon('icon-check', size: 18, color: c.successBright),
    };
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Download',
      child: SizedBox.square(dimension: 18, child: glyph),
    );
  }
}
