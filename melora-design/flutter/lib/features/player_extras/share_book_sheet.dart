import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';

enum _ShareFormat {
  reels('Reels'),
  story('Story'),
  tikTok('TikTok'),
  post('Post');

  const _ShareFormat(this.title);
  final String title;
}

/// Presents [ShareBookSheet] as a large sheet that keeps the caller's theme.
Future<void> showShareBookSheet(BuildContext context, Book book) => showAppSheet(
  context,
  builder: (ctx) => SizedBox(
    height: MediaQuery.sizeOf(ctx).height * 0.9,
    child: ShareBookSheet(book: book),
  ),
);

/// Share card preview with a format picker, plus system sharing.
class ShareBookSheet extends StatefulWidget {
  const ShareBookSheet({super.key, required this.book});
  final Book book;

  @override
  State<ShareBookSheet> createState() => _ShareBookSheetState();
}

class _ShareBookSheetState extends State<ShareBookSheet> {
  _ShareFormat _format = _ShareFormat.reels;

  String get _message => 'I just finished listening to ${widget.book.title}';

  void _share(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    SharePlus.instance.share(
      ShareParams(
        text: _message,
        subject: widget.book.title,
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SheetScaffold(
      title: 'Share',
      child: Column(
        children: [
          AppSegmented<_ShareFormat>(
            segments: {for (final f in _ShareFormat.values) f: f.title},
            value: _format,
            onChanged: (f) {
              HapticFeedback.selectionClick();
              setState(() => _format = f);
            },
          ),
          const SizedBox(height: Spacing.md),
          Expanded(child: _card(context)),
          const SizedBox(height: Spacing.md),
          Builder(
            builder: (buttonContext) => Pressable(
              onTap: () => _share(buttonContext),
              child: Container(
                height: 48,
                width: double.infinity,
                decoration: ShapeDecoration(shape: const StadiumBorder(), color: c.primary),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Share as ${_format.title.toLowerCase()}',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.primaryForeground),
                    ),
                    const SizedBox(width: Spacing.xs),
                    KitIcon('square.and.arrow.up', size: 16, color: c.primaryForeground),
                  ],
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
    final book = widget.book;
    final tint = hexColor(book.coverColor);
    final author = AppServices.repo.author(book.authorId)?.name ?? '';
    return ClipRSuperellipse(
      borderRadius: BorderRadius.circular(Radii.xl),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tint.withValues(alpha: 0.6), c.cardInner],
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 32,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: BookCover.book(book, width: _format == _ShareFormat.post ? 150 : 256, radius: Radii.sm),
                    ),
                    const SizedBox(height: Spacing.md),
                    Text(
                      book.title,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.foreground),
                    ),
                    const SizedBox(height: Spacing.xs),
                    Text(author, style: TextStyle(fontSize: 13, color: c.fg(0.8))),
                    const SizedBox(height: Spacing.lg),
                    const Text('\u{1F389}', style: TextStyle(fontSize: 24)),
                    const SizedBox(height: Spacing.xs),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
                      child: Text(
                        _message,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: c.foreground),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
