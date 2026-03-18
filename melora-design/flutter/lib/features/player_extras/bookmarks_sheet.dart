import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'add_bookmark_sheet.dart';

/// Color tag attached to a bookmark.
enum BookmarkTag {
  favorite('Favorite'),
  funny('Funny'),
  insight('Insight'),
  quote('Quote');

  const BookmarkTag(this.title);
  final String title;

  Color color(AppColors c) => switch (this) {
    BookmarkTag.favorite => c.destructive,
    BookmarkTag.funny => c.warning,
    BookmarkTag.insight => c.successBright,
    BookmarkTag.quote => c.foregroundMuted,
  };
}

/// A saved moment inside a book.
class PlayerBookmark {
  PlayerBookmark({required this.chapterIndex, required this.time, required this.note, required this.tag})
    : id = UniqueKey();

  final Key id;
  final int chapterIndex;

  /// Seconds from the start of the chapter.
  final double time;
  final String note;
  final BookmarkTag tag;
}

/// Lists the bookmarks of the current book. Tapping one jumps to that moment.
class BookmarksSheet extends StatefulWidget {
  const BookmarksSheet({super.key, this.startEmpty = false});

  /// Starts without the sample bookmarks (shows the empty state).
  final bool startEmpty;

  @override
  State<BookmarksSheet> createState() => _BookmarksSheetState();
}

class _BookmarksSheetState extends State<BookmarksSheet> {
  late final List<PlayerBookmark> _bookmarks;

  Book? get _book => AppServices.player.book ?? (AppServices.repo.books.isEmpty ? null : AppServices.repo.books.first);

  @override
  void initState() {
    super.initState();
    final book = _book;
    _bookmarks = (!widget.startEmpty && book != null) ? _mock(book) : [];
  }

  @override
  Widget build(BuildContext context) {
    final height = _bookmarks.isEmpty ? 420.0 : MediaQuery.sizeOf(context).height * 0.5;
    return SizedBox(
      height: height,
      child: SheetScaffold(
        title: 'Bookmarks',
        child: Column(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: Motion.smoothDuration,
                child: _bookmarks.isEmpty ? const _EmptyState(key: ValueKey('empty')) : _list(context),
              ),
            ),
            const SizedBox(height: Spacing.md),
            _PrimaryCapsule(title: 'Add Bookmark', onTap: _showAdd),
          ],
        ),
      ),
    );
  }

  // MARK: Content

  Widget _list(BuildContext context) {
    final c = context.colors;
    return ListView.builder(
      key: const ValueKey('list'),
      itemCount: _bookmarks.length,
      itemBuilder: (context, i) {
        final bookmark = _bookmarks[i];
        return Dismissible(
          key: bookmark.id,
          direction: DismissDirection.endToStart,
          background: Container(
            color: c.destructive,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
          ),
          onDismissed: (_) => setState(() => _bookmarks.remove(bookmark)),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _jump(bookmark),
            child: Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: c.border, width: 0.5)),
              ),
              padding: const EdgeInsets.symmetric(vertical: Spacing.md),
              child: Appear(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: KitIcon('bookmark', size: 20, color: c.fg(0.8)),
                    ),
                    const SizedBox(width: Spacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bookmark.note.isEmpty ? _chapterTitle(bookmark) : bookmark.note,
                            style: TextStyle(fontSize: 14, color: c.foreground),
                          ),
                          const SizedBox(height: Spacing.xs),
                          Text(
                            Format.clock(bookmark.time),
                            style: TextStyle(
                              fontSize: 12,
                              color: c.fg(0.6),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // MARK: Actions

  Future<void> _showAdd() async {
    final player = AppServices.player;
    final chapter = player.chapterIndex;
    final time = player.currentTime;
    await showAppSheet(
      context,
      builder: (_) => Theme(
        data: Theme.of(context),
        child: AddBookmarkSheet(
          onSave: (note, tag) {
            if (!mounted) return;
            HapticFeedback.mediumImpact();
            setState(
              () => _bookmarks.insert(0, PlayerBookmark(chapterIndex: chapter, time: time, note: note, tag: tag)),
            );
          },
        ),
      ),
    );
  }

  void _jump(PlayerBookmark bookmark) {
    HapticFeedback.selectionClick();
    final player = AppServices.player;
    if (bookmark.chapterIndex != player.chapterIndex && player.book != null) {
      player.selectChapter(bookmark.chapterIndex).then((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        await player.seek(bookmark.time);
      });
    } else {
      player.seek(bookmark.time);
    }
    Navigator.of(context).maybePop();
  }

  String _chapterTitle(PlayerBookmark bookmark) {
    final chapters = _book?.chapters ?? const <Chapter>[];
    if (bookmark.chapterIndex < 0 || bookmark.chapterIndex >= chapters.length) return '';
    return chapters[bookmark.chapterIndex].title;
  }

  static List<PlayerBookmark> _mock(Book book) {
    final last = book.chapters.isEmpty ? 0 : book.chapters.length - 1;
    const samples = <(int, double, String, BookmarkTag)>[
      (0, 765, 'His morning laziness is just too real.', BookmarkTag.favorite),
      (1, 2230, 'Zakhar cracks me up here. \u{1F605}', BookmarkTag.funny),
      (2, 4462, "He's finally talking about love.", BookmarkTag.insight),
      (3, 7508, 'That childhood dream scene is beautiful.', BookmarkTag.quote),
      (4, 12171, 'Wow... this letter hits hard.', BookmarkTag.favorite),
    ];
    return [
      for (final s in samples)
        PlayerBookmark(chapterIndex: s.$1 < last ? s.$1 : last, time: s.$2, note: s.$3, tag: s.$4),
    ];
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: Spacing.lg),
              child: KitImage('bookmarks-empty', width: 342, fit: BoxFit.contain),
            ),
            Text(
              "You don't have any bookmarks",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.foreground),
            ),
            const SizedBox(height: Spacing.xxs),
            Text(
              'Save your favorite moments to revisit anytime.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: c.fg(0.6)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 48 pt solid capsule button used by the player sheets.
class _PrimaryCapsule extends StatelessWidget {
  const _PrimaryCapsule({required this.title, required this.onTap});
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 48,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
        child: Text(
          title,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.primaryForeground),
        ),
      ),
    );
  }
}
