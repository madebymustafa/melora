import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/motion.dart';
import '../../design/theme.dart';
import 'profile_shared.dart';

/// Editor for a new (or existing) note with a color picker.
///
/// Present it in a sheet; Done calls [onSave] with the text and
/// [onSaveNote] with the full note, then closes.
class AddNoteScreen extends StatefulWidget {
  const AddNoteScreen({super.key, this.onSave, this.editing, this.onSaveNote});
  final ValueChanged<String>? onSave;

  /// The note being edited, or `null` to create a new one.
  final ProfileNote? editing;
  final ValueChanged<ProfileNote>? onSaveNote;

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  late final _text = TextEditingController(text: widget.editing?.text ?? '');
  late NoteSwatch _swatch = widget.editing?.swatch ?? NoteSwatch.yellow;

  String get _trimmed => _text.text.trim();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() {
    final editing = widget.editing;
    final note = editing == null
        ? ProfileNote(text: _trimmed, swatch: _swatch)
        : editing.copyWith(text: _trimmed, swatch: _swatch);
    widget.onSave?.call(_trimmed);
    widget.onSaveNote?.call(note);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = _swatch.ink;
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        backgroundColor: c.background,
        automaticallyImplyLeading: false,
        leadingWidth: 96,
        leading: TextButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: Text('Cancel', style: AppType.lg.copyWith(color: c.foreground)),
        ),
        actions: [
          TextButton(
            onPressed: _trimmed.isEmpty ? null : _done,
            child: Text(
              'Done',
              style: AppType.lg.copyWith(
                fontWeight: FontWeight.w600,
                color: _trimmed.isEmpty ? c.fg(0.3) : c.foreground,
              ),
            ),
          ),
          const SizedBox(width: Spacing.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.xs),
          child: AnimatedContainer(
            duration: Motion.springDuration,
            curve: Motion.spring,
            padding: const EdgeInsets.all(Spacing.md),
            decoration: ShapeDecoration(
              color: _swatch.fill,
              shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(Radii.xl)),
            ),
            child: Column(
              spacing: Spacing.sm,
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    autofocus: true,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    cursorColor: ink,
                    style: AppType.lg.copyWith(color: ink),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration.collapsed(
                      hintText: "What's on your mind?",
                      hintStyle: AppType.lg.copyWith(color: ink.withValues(alpha: 0.55)),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final option in NoteSwatch.values)
                      Expanded(
                        child: Center(
                          child: Semantics(
                            label: option.title,
                            selected: option == _swatch,
                            child: Pressable(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _swatch = option);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: option.dot,
                                  border: Border.all(
                                    color: option.ink.withValues(alpha: option == _swatch ? 0.6 : 0),
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
