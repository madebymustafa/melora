import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'add_book_to_post_sheet.dart';
import 'feed_components.dart';
import 'feed_models.dart';

/// Opens the post composer; completes with the new post, or null when cancelled.
Future<FeedPost?> showNewPostSheet(BuildContext context) =>
    showAppSheet<FeedPost>(context, expand: true, builder: (_) => const NewPostSheet());

/// Post composer: growing text field, optional book or photo, Cancel / Post bar.
class NewPostSheet extends StatefulWidget {
  const NewPostSheet({super.key});

  @override
  State<NewPostSheet> createState() => _NewPostSheetState();
}

class _NewPostSheetState extends State<NewPostSheet> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  String? _bookId;
  String? _photoPath;
  bool _bold = false, _italic = false, _underline = false;
  String? _location;

  bool get _canPost => _text.text.trim().isNotEmpty || _bookId != null || _photoPath != null;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null || !mounted) return;
      setState(() {
        _photoPath = file.path;
        _bookId = null;
      });
    } catch (_) {
      if (mounted) showToast(context, 'Photos are unavailable');
    }
  }

  Future<void> _pickBook() async {
    final id = await showAddBookToPostSheet(context, selectedId: _bookId);
    if (id == null || !mounted) return;
    setState(() {
      _bookId = id;
      _photoPath = null;
    });
  }

  void _toggleLocation() => setState(() => _location = _location == null ? FeedMock.me.location : null);

  void _post() {
    final attachment = _bookId != null
        ? FeedBookAttachment(_bookId!)
        : _photoPath != null
        ? FeedFileAttachment(_photoPath!)
        : null;
    Navigator.of(context).pop(
      FeedPost(
        author: FeedMock.me,
        text: _text.text.trim(),
        dateText: 'Now',
        attachment: attachment,
        isBold: _bold,
        isItalic: _italic,
        isUnderlined: _underline,
        location: _location,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return ColoredBox(
      color: c.background,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: Column(
          children: [
            _topBar(context),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.md),
                child: Appear(child: _card(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.xs),
      child: Row(
        children: [
          Pressable(
            onTap: () => Navigator.of(context).maybePop(),
            child: SizedBox(
              height: 40,
              child: Center(
                child: Text('Cancel', style: AppType.sm.copyWith(color: c.foreground)),
              ),
            ),
          ),
          const Spacer(),
          Pressable(
            onTap: _canPost ? _post : null,
            child: AnimatedOpacity(
              opacity: _canPost ? 1 : 0.4,
              duration: const Duration(milliseconds: 200),
              child: Container(
                width: 68,
                height: 40,
                decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                child: Center(
                  child: Text('Post', style: AppType.smMedium.copyWith(color: c.primaryForeground)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context) {
    final c = context.colors;
    final textStyle = AppType.lg.copyWith(
      color: c.foreground,
      fontWeight: _bold ? FontWeight.w600 : null,
      fontStyle: _italic ? FontStyle.italic : null,
      decoration: _underline ? TextDecoration.underline : null,
      decorationColor: c.foreground,
    );
    const inset = 32.0 + Spacing.sm + Spacing.xs;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Spacing.md),
      decoration: ShapeDecoration(
        color: c.elevated,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.xl),
          side: BorderSide(color: c.border, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProfileAvatar(symbol: FeedMock.me.avatarSymbol, image: FeedMock.me.avatarImage, size: 32),
                      const SizedBox(width: Spacing.sm + Spacing.xs),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: TextField(
                            controller: _text,
                            focusNode: _focus,
                            minLines: 1,
                            maxLines: 12,
                            keyboardType: TextInputType.multiline,
                            style: textStyle,
                            cursorColor: c.foreground,
                            decoration: InputDecoration(
                              isCollapsed: true,
                              border: InputBorder.none,
                              hintText: 'What’s on your mind?',
                              hintStyle: AppType.lg.copyWith(color: c.foregroundMuted),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: Motion.smoothDuration,
                    curve: Motion.spring,
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(left: inset),
                      child: _attachment(context),
                    ),
                  ),
                  if (_location != null)
                    Padding(
                      padding: const EdgeInsets.only(left: inset, top: Spacing.sm),
                      child: Row(
                        children: [
                          KitIcon('icon-map-pin', size: 12, color: c.fg(0.7)),
                          const SizedBox(width: Spacing.xxs),
                          Text(_location!, style: AppType.xs.copyWith(color: c.fg(0.7))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Spacing.sm),
          _toolbar(context),
        ],
      ),
    );
  }

  Widget _attachment(BuildContext context) {
    if (_bookId != null) {
      return Padding(
        key: ValueKey(_bookId),
        padding: const EdgeInsets.only(top: Spacing.sm),
        child: Appear(
          child: FeedBookCard(bookId: _bookId!, onRemove: () => setState(() => _bookId = null)),
        ),
      );
    }
    if (_photoPath != null) {
      return Padding(
        key: ValueKey(_photoPath),
        padding: const EdgeInsets.only(top: Spacing.sm),
        child: Appear(
          child: Stack(
            children: [
              ClipRSuperellipse(
                borderRadius: BorderRadius.circular(Radii.md),
                child: SizedBox(
                  width: double.infinity,
                  height: 180,
                  child: Image.file(File(_photoPath!), fit: BoxFit.cover),
                ),
              ),
              Positioned(
                top: Spacing.xs,
                right: Spacing.xs,
                child: GlassIconButton(
                  icon: 'xmark',
                  size: 30,
                  tooltip: 'Remove photo',
                  onPressed: () => setState(() => _photoPath = null),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return const SizedBox(width: double.infinity);
  }

  Widget _toolbar(BuildContext context) => Row(
    children: [
      _FormatButton('icon-bold', label: 'Bold', active: _bold, onTap: () => setState(() => _bold = !_bold)),
      const SizedBox(width: Spacing.xs),
      _FormatButton('icon-italic', label: 'Italic', active: _italic, onTap: () => setState(() => _italic = !_italic)),
      const SizedBox(width: Spacing.xs),
      _FormatButton(
        'icon-underline',
        label: 'Underline',
        active: _underline,
        onTap: () => setState(() => _underline = !_underline),
      ),
      const Spacer(),
      _FormatButton('icon-image', label: 'Add photo', active: _photoPath != null, onTap: _pickPhoto),
      const SizedBox(width: Spacing.xs),
      _FormatButton('icon-book-open', label: 'Add book', active: _bookId != null, onTap: _pickBook),
      const SizedBox(width: Spacing.xs),
      _FormatButton('icon-map-pin', label: 'Add location', active: _location != null, onTap: _toggleLocation),
    ],
  );
}

/// 14pt format / attachment glyph inside a 40pt tap target.
class _FormatButton extends StatelessWidget {
  const _FormatButton(this.icon, {required this.label, required this.onTap, this.active = false});
  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    semanticLabel: label,
    child: SizedBox.square(
      dimension: 40,
      child: Center(child: KitIcon(icon, size: 14, color: active ? context.colors.foreground : context.colors.fg(0.6))),
    ),
  );
}
