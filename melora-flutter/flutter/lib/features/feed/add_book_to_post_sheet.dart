import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'feed_components.dart';

/// Opens the book picker; completes with the chosen book id.
Future<String?> showAddBookToPostSheet(BuildContext context, {String? selectedId}) =>
    showAppSheet<String>(context, expand: true, builder: (_) => AddBookToPostSheet(selectedId: selectedId));

enum _Scope {
  finished('Finished'),
  books('Books'),
  author('Author'),
  narrators('Narrators'),
  series('Series');

  const _Scope(this.title);
  final String title;
}

/// Searchable book picker used to attach a book to a post.
class AddBookToPostSheet extends StatefulWidget {
  const AddBookToPostSheet({super.key, this.selectedId});
  final String? selectedId;

  @override
  State<AddBookToPostSheet> createState() => _AddBookToPostSheetState();
}

class _AddBookToPostSheetState extends State<AddBookToPostSheet> {
  final _query = TextEditingController();
  _Scope _scope = _Scope.finished;
  late String? _choice = widget.selectedId;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<Book> get _books {
    final repo = AppServices.repo;
    final q = _query.text.trim().toLowerCase();
    if (q.isEmpty) return repo.books;
    return repo.books.where((book) {
      final title = book.title.toLowerCase().contains(q);
      final author = repo.author(book.authorId)?.name.toLowerCase().contains(q) ?? false;
      return switch (_scope) {
        _Scope.books => title,
        _Scope.author => author,
        _ => title || author,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final books = _books;
    return ColoredBox(
      color: c.background,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, Spacing.md),
            child: Row(
              children: [
                Expanded(
                  child: FeedSearchField(controller: _query, bordered: true, onChanged: (_) => setState(() {})),
                ),
                const SizedBox(width: Spacing.sm),
                Pressable(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Text('Cancel', style: AppType.sm.copyWith(color: c.foreground)),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Spacing.md),
              decoration: BoxDecoration(
                color: c.elevated,
                border: Border(top: BorderSide(color: c.border, width: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSegmented<_Scope>(
                    segments: {for (final s in _Scope.values) s: s.title},
                    value: _scope,
                    onChanged: (s) => setState(() => _scope = s),
                  ),
                  const SizedBox(height: Spacing.lg),
                  Expanded(
                    child: books.isEmpty
                        ? FeedNoResults(query: _query.text)
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: Spacing.md),
                            itemCount: books.length,
                            separatorBuilder: (_, _) => const Padding(
                              padding: EdgeInsets.symmetric(vertical: Spacing.sm),
                              child: FeedHairline(inset: 82),
                            ),
                            itemBuilder: (context, i) {
                              final book = books[i];
                              return Appear(
                                key: ValueKey(book.id),
                                delay: Motion.stagger * (i < 6 ? i : 6),
                                scale: 0.96,
                                child: FeedBookPickerRow(
                                  book: book,
                                  selected: _choice == book.id,
                                  onTap: () => setState(() => _choice = _choice == book.id ? null : book.id),
                                ),
                              );
                            },
                          ),
                  ),
                  AnimatedSize(
                    duration: Motion.smoothDuration,
                    curve: Motion.spring,
                    child: _choice == null
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(top: Spacing.lg),
                            child: SafeArea(
                              top: false,
                              child: PrimaryButton('Add book', onPressed: () => Navigator.of(context).pop(_choice)),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
