import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/controls.dart';
import '../../design/glass.dart';
import '../../design/kit_icon.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import 'explore_models.dart';
import 'explore_results.dart';

/// Explore tab: category landing page plus search with scopes, filter and sort.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  bool _isSearching = false;
  ExploreScope _scope = ExploreScope.books;
  ExploreFilter _filter = const ExploreFilter();
  ExploreSort _sort = ExploreSort.popular;

  String get _query => _controller.text;
  bool get _showsResults => _isSearching || _query.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
    _focus.addListener(() {
      if (_focus.hasFocus && !_isSearching) setState(() => _isSearching = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Leaves search: clears the query, scope and filters and returns to the landing page.
  void _endSearch() {
    _focus.unfocus();
    _controller.clear();
    setState(() {
      _isSearching = false;
      _scope = ExploreScope.books;
      _filter = const ExploreFilter();
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final duration = Motion.reduced(context) ? Duration.zero : const Duration(milliseconds: 300);
    return Scaffold(
      backgroundColor: c.background,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: Spacing.md,
        title: Text('Explore', style: AppType.xlSemibold.copyWith(color: c.foreground)),
        actions: [
          BarIconButton(icon: 'envelope', size: 17, tooltip: 'Messages', onPressed: () => Routes.messages(context)),
          _BellButton(onPressed: () => Routes.notifications(context)),
          const SizedBox(width: Spacing.xs),
        ],
      ),
      body: Column(
        children: [
          _SearchBar(controller: _controller, focusNode: _focus, isSearching: _isSearching, onCancel: _endSearch),
          AnimatedSize(
            duration: duration,
            curve: Curves.easeInOutCubic,
            alignment: Alignment.topCenter,
            child: _showsResults
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, 0),
                    child: AppSegmented<ExploreScope>(
                      segments: {for (final s in ExploreScope.values) s: s.title},
                      value: _scope,
                      onChanged: (s) {
                        HapticFeedback.selectionClick();
                        setState(() => _scope = s);
                      },
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: duration,
              switchInCurve: Curves.easeInOutCubic,
              switchOutCurve: Curves.easeInOutCubic,
              child: _showsResults
                  ? ExploreResults(
                      key: ValueKey(_scope),
                      query: _query,
                      scope: _scope,
                      filter: _filter,
                      sort: _sort,
                      onFilterChanged: (f) => setState(() => _filter = f),
                      onSortChanged: (s) => setState(() => _sort = s),
                      onBrowse: _endSearch,
                    )
                  : const _Landing(key: ValueKey('landing')),
            ),
          ),
        ],
      ),
    );
  }
}

/// Search field below the title bar, always visible. Shows a clear button
/// while there is text and a Cancel action while searching.
class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.isSearching,
    required this.onCancel,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isSearching;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(Radii.md), borderSide: BorderSide.none);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xxs, Spacing.md, Spacing.xxs),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                textInputAction: TextInputAction.search,
                textAlignVertical: TextAlignVertical.center,
                style: AppType.base.copyWith(color: c.foreground),
                cursorColor: c.foreground,
                onTapOutside: (_) => focusNode.unfocus(),
                decoration: InputDecoration(
                  hintText: 'Search',
                  hintStyle: AppType.base.copyWith(color: c.foregroundMuted),
                  filled: true,
                  fillColor: c.muted,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: Spacing.sm, right: Spacing.xs),
                    child: KitIcon('icon-search', size: 16, color: c.foregroundMuted),
                  ),
                  prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                  suffixIcon: controller.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear',
                          visualDensity: VisualDensity.compact,
                          onPressed: controller.clear,
                          icon: Icon(
                            context.isCupertino ? CupertinoIcons.xmark_circle_fill : Icons.cancel,
                            size: 18,
                            color: c.foregroundMuted,
                          ),
                        ),
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: Motion.reduced(context) ? Duration.zero : const Duration(milliseconds: 250),
            curve: Curves.easeInOutCubic,
            child: isSearching
                ? TextButton(
                    onPressed: onCancel,
                    style: TextButton.styleFrom(
                      foregroundColor: c.foreground,
                      padding: const EdgeInsets.only(left: Spacing.sm),
                    ),
                    child: Text('Cancel', style: AppType.base),
                  )
                : const SizedBox(height: 40),
          ),
        ],
      ),
    );
  }
}

/// Category grid and the "Just for You" shelf.
class _Landing extends StatelessWidget {
  const _Landing({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final repo = AppServices.repo;
    final categories = repo.categories;
    final shelf = repo.shelves.isEmpty ? null : repo.shelves.first;

    Widget chip(int i) => Appear(
      delay: Duration(milliseconds: (i * 40).clamp(0, 400)),
      child: Pressable(
        onTap: () => Routes.category(context, categories[i]),
        child: _CategoryChip(category: categories[i], index: i),
      ),
    );

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(0, Spacing.sm, 0, Spacing.sm + AppNav.bottomInset(context)),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CATEGORIES', style: AppType.smMedium.copyWith(color: c.fg(0.6))),
              const SizedBox(height: Spacing.sm),
              for (var row = 0; row < categories.length; row += 2) ...[
                if (row > 0) const SizedBox(height: Spacing.sm),
                Row(
                  children: [
                    Expanded(child: chip(row)),
                    const SizedBox(width: 10),
                    Expanded(child: row + 1 < categories.length ? chip(row + 1) : const SizedBox.shrink()),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (shelf != null) ...[
          const SizedBox(height: Spacing.lg),
          Appear(
            delay: const Duration(milliseconds: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                  child: SectionHeader(
                    title: 'Just for You',
                    onTap: () => Routes.bookList(context, shelf.title, shelf.bookIds),
                  ),
                ),
                const SizedBox(height: Spacing.sm),
                _JustForYou(books: repo.booksIn(shelf)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Horizontal shelf of 158 pt covers.
class _JustForYou extends StatelessWidget {
  const _JustForYou({required this.books});
  final List<Book> books;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final repo = AppServices.repo;
    return SizedBox(
      height: 158 + Spacing.xs + 17 + Spacing.xxs + 16 + 4,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
        itemCount: books.length,
        separatorBuilder: (_, _) => const SizedBox(width: Spacing.md),
        itemBuilder: (context, i) {
          final book = books[i];
          return Pressable(
            onTap: () => Routes.book(context, book),
            child: SizedBox(
              width: 158,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BookCover.book(book, width: 158),
                  const SizedBox(height: Spacing.xs),
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.smMedium.copyWith(color: c.foreground),
                  ),
                  const SizedBox(height: Spacing.xxs),
                  Text(
                    repo.author(book.authorId)?.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.xs.copyWith(color: c.fg(0.6)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Placement of the pattern image inside a chip, in fractions of the chip size.
/// Negative width/height values mirror the image.
class _Pattern {
  const _Pattern(this.image, this.opacity, this.w, this.h, this.left, this.top);
  final String image;
  final double opacity, w, h, left, top;
}

const _patterns = [
  _Pattern('category-pattern-a', 0.2, 1.6396, 5.2723, -0.5333, -0.8108),
  _Pattern('category-pattern-a', 0.4, 1.4833, 5.1346, 0, -0.1731),
  _Pattern('category-pattern-a', 0.2, 1.7722, 5.0979, -0.1889, -1.5402),
  _Pattern('category-pattern-b', 0.2, 1.6396, 4.5416, -0.5333, -2.7339),
  _Pattern('category-pattern-b', 0.2, 1.6146, 4.3639, 0, -1.3255),
  _Pattern('category-pattern-b', 0.2, -1.2137, -3.9429, 1.0692, 3.2692),
  _Pattern('category-pattern-b', 0.2, 1.6146, 4.3639, -0.2849, -2.4019),
  _Pattern('category-pattern-b', 0.2, -1.2137, -3.9429, 1.1512, 2.47),
  _Pattern('category-pattern-b', 0.2, 1.6146, 4.3639, -0.607, -1.087),
  _Pattern('category-pattern-b', 0.2, -1.2137, -3.9429, 1.2013, 1.4674),
];

/// Category tile: tinted glass card with a decorative pattern showing through at low opacity.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category, required this.index});
  final Category category;
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = _patterns[index % _patterns.length];
    return Glass(
      radius: Radii.lg,
      tint: p3Hex(category.color).withValues(alpha: 0.22),
      child: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, size) {
                final w = size.maxWidth, h = size.maxHeight;
                final x = (p.w < 0 ? p.left + p.w : p.left) * w;
                final y = (p.h < 0 ? p.top + p.h : p.top) * h;
                return ClipRect(
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned(
                        left: x,
                        top: y,
                        width: p.w.abs() * w,
                        height: p.h.abs() * h,
                        child: Opacity(
                          opacity: p.opacity,
                          child: Transform.flip(
                            flipX: p.w < 0,
                            flipY: p.h < 0,
                            child: KitImage(p.image, fit: BoxFit.fill),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Spacing.md),
            child: SizedBox(
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(category.name, maxLines: 1, style: AppType.baseMedium.copyWith(color: c.fg(0.9))),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bell toolbar button with the unread dot.
class _BellButton extends StatelessWidget {
  const _BellButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      BarIconButton(icon: 'bell', size: 17, tooltip: 'Notifications', onPressed: onPressed),
      Positioned(
        top: 12,
        right: 14,
        child: IgnorePointer(
          child: Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(shape: BoxShape.circle, color: context.colors.destructive),
          ),
        ),
      ),
    ],
  );
}
