import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/theme.dart';
import 'share_book_sheet.dart';

enum _DownloadState { idle, downloading, done }

/// The "..." menu of the book detail screen: a native list of actions.
class BookDetailMenuSheet extends StatefulWidget {
  const BookDetailMenuSheet({super.key, required this.book});
  final Book book;

  @override
  State<BookDetailMenuSheet> createState() => _BookDetailMenuSheetState();
}

class _BookDetailMenuSheetState extends State<BookDetailMenuSheet> {
  bool _onShelf = true;
  bool _finished = true;
  _DownloadState _download = _DownloadState.idle;
  Timer? _downloadTimer;

  @override
  void dispose() {
    _downloadTimer?.cancel();
    super.dispose();
  }

  void _toggleDownload() {
    switch (_download) {
      case _DownloadState.idle:
        setState(() => _download = _DownloadState.downloading);
        _downloadTimer = Timer(const Duration(milliseconds: 1800), () {
          if (!mounted) return;
          HapticFeedback.mediumImpact();
          setState(() => _download = _DownloadState.done);
        });
      case _DownloadState.downloading:
        break;
      case _DownloadState.done:
        setState(() => _download = _DownloadState.idle);
    }
  }

  /// Closes the sheet, then opens a profile on the navigator that hosts it.
  void _openAfterClose(void Function(BuildContext navigatorContext) open) {
    final navigator = Navigator.of(context);
    navigator.pop();
    open(navigator.context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final book = widget.book;
    final rows = <_MenuRow>[
      _MenuRow(
        title: _onShelf ? 'Remove from Shelf' : 'Add to Bookshelf',
        icon: 'icon-heart-filled',
        tint: _onShelf ? c.destructive : null,
        onTap: () => setState(() => _onShelf = !_onShelf),
      ),
      _MenuRow(
        title: _finished ? 'Mark as Unread' : 'Mark as Finished',
        icon: 'icon-check',
        tint: _finished ? c.successBright : null,
        onTap: () => setState(() => _finished = !_finished),
      ),
      _MenuRow(
        title: switch (_download) {
          _DownloadState.done => 'Downloaded',
          _DownloadState.downloading => 'Downloading...',
          _DownloadState.idle => 'Download for Offline',
        },
        icon: _download == _DownloadState.done ? 'icon-check' : 'icon-download',
        tint: _download == _DownloadState.done ? c.successBright : null,
        trailing: _download == _DownloadState.downloading ? const AppSpinner(size: 18) : null,
        onTap: _toggleDownload,
      ),
      _MenuRow(
        title: 'View author',
        icon: 'icon-feather',
        onTap: () {
          final author = AppServices.repo.author(book.authorId);
          if (author != null) _openAfterClose((ctx) => Routes.author(ctx, author));
        },
      ),
      _MenuRow(
        title: 'View narrator',
        icon: 'icon-microphone',
        onTap: () {
          final narrator = AppServices.repo.narrator(book.narratorId);
          if (narrator != null) _openAfterClose((ctx) => Routes.narrator(ctx, narrator));
        },
      ),
      _MenuRow(title: 'Share with Friends', icon: 'icon-share', onTap: () => showShareBookSheet(context, book)),
    ];

    return SheetScaffold(title: book.title, scrollable: true, child: _group(context, rows));
  }

  Widget _group(BuildContext context, List<_MenuRow> rows) {
    final c = context.colors;
    Widget leading(_MenuRow r) => KitIcon(r.icon, size: 20, color: r.tint ?? c.fg(0.8));
    Widget title(_MenuRow r) => Text(r.title, style: AppType.base.copyWith(color: c.foreground));
    void tap(_MenuRow r) {
      HapticFeedback.lightImpact();
      r.onTap();
    }

    if (context.isCupertino) {
      return CupertinoListSection.insetGrouped(
        margin: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        decoration: BoxDecoration(color: c.muted, borderRadius: BorderRadius.circular(Radii.md)),
        separatorColor: c.border,
        children: [
          for (final r in rows)
            CupertinoListTile(
              leading: leading(r),
              title: title(r),
              trailing: r.trailing,
              backgroundColorActivated: c.fg(0.08),
              onTap: () => tap(r),
            ),
        ],
      );
    }
    return Material(
      color: c.muted,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            ListTile(
              leading: leading(rows[i]),
              title: title(rows[i]),
              trailing: rows[i].trailing,
              onTap: () => tap(rows[i]),
            ),
            if (i < rows.length - 1) Divider(height: 0.5, indent: 56, color: c.border),
          ],
        ],
      ),
    );
  }
}

class _MenuRow {
  const _MenuRow({required this.title, required this.icon, required this.onTap, this.tint, this.trailing});
  final String title;
  final String icon;
  final VoidCallback onTap;
  final Color? tint;
  final Widget? trailing;
}
