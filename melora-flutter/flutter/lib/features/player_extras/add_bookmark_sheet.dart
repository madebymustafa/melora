import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/controls.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'bookmarks_sheet.dart';

/// Captures a note for the current playback position.
class AddBookmarkSheet extends StatefulWidget {
  const AddBookmarkSheet({super.key, required this.onSave});

  /// Called with the trimmed note and its tag when the bookmark is saved.
  final void Function(String note, BookmarkTag tag) onSave;

  @override
  State<AddBookmarkSheet> createState() => _AddBookmarkSheetState();
}

class _AddBookmarkSheetState extends State<AddBookmarkSheet> {
  final _note = TextEditingController();
  bool _saved = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saved) return;
    _saved = true;
    HapticFeedback.mediumImpact();
    widget.onSave(_note.text.trim(), BookmarkTag.favorite);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: 250,
        child: SheetScaffold(
          title: '',
          child: Column(
            children: [
              Expanded(
                child: TextField(
                  controller: _note,
                  autofocus: true,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _save(),
                  cursorColor: c.foreground,
                  style: TextStyle(fontSize: 14, color: c.foreground),
                  decoration: InputDecoration(
                    hintText: 'Note this moment...',
                    hintStyle: TextStyle(fontSize: 14, color: c.foregroundMuted),
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),
              const SizedBox(height: Spacing.md),
              Pressable(
                onTap: _save,
                child: Container(
                  height: 48,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    shape: StadiumBorder(side: BorderSide(color: c.border)),
                  ),
                  child: Text(
                    'Add Bookmark',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.foreground),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
