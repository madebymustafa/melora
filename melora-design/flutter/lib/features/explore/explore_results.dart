import 'package:flutter/material.dart';

import '../../app/nav.dart';
import '../../app/routes.dart';
import '../../core/models.dart';
import '../../core/services.dart';
import '../../design/components.dart';
import '../../design/kit_icon.dart';
import '../../design/kit_widgets.dart';
import '../../design/motion.dart';
import '../../design/theme.dart';
import '../bookshelf/bookshelf_components.dart' show SeriesTag;
import 'explore_models.dart';
import 'explore_sheets.dart';

/// Search results for the active scope, with a filter/sort bar and an empty state.
class ExploreResults extends StatelessWidget {
  const ExploreResults({
    super.key,
    required this.query,
    required this.scope,
    required this.filter,
    required this.sort,
    required this.onFilterChanged,
    required this.onSortChanged,
    required this.onBrowse,
  });

  final String query;
  final ExploreScope scope;
  final ExploreFilter filter;
  final ExploreSort sort;
  final ValueChanged<ExploreFilter> onFilterChanged;
  final ValueChanged<ExploreSort> onSortChanged;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final repo = AppServices.repo;
    final engine = ExploreSearchEngine(repo);
    final rows = switch (scope) {
      ExploreScope.books => _bookRows(context, engine.books(query: query, filter: filter, sort: sort)),
      ExploreScope.authors => _authorRows(context, engine.authors(query)),
      ExploreScope.narrators => _narratorRows(context, engine.narrators(query)),
      ExploreScope.series => _seriesRows(context, engine.series(query)),
    };

    final Widget content = rows.isEmpty
        ? KeyedSubtree(key: const ValueKey('empty'), child: _emptyState(context))
        : ListView(
            key: ValueKey('list-$scope-$sort-${filter.hashCode}'),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, AppNav.bottomInset(context)),
            children: [
              Appear(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.lg - Spacing.sm),
                  child: ExploreToolbar(
                    onFilter: () => showExploreFilterSheet(context, filter: filter, onApply: onFilterChanged),
                    onSort: () => showExploreSortSheet(context, sort: sort, onChanged: onSortChanged),
                  ),
                ),
              ),
              for (var i = 0; i < rows.length; i++)
                Appear(
                  delay: Duration(milliseconds: (i * 40).clamp(0, 400)),
                  scale: 0.98,
                  offset: 8,
                  child: rows[i],
                ),
            ],
          );

    return AnimatedSwitcher(
      duration: Motion.reduced(context) ? Duration.zero : const Duration(milliseconds: 300),
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(a), child: child),
      ),
      child: content,
    );
  }

  List<Widget> _bookRows(BuildContext context, List<Book> books) {
    final repo = AppServices.repo;
    return [
      for (var i = 0; i < books.length; i++)
        _BookResultRow(
          book: books[i],
          author: repo.author(books[i].authorId)?.name ?? '',
          progress: repo.user?.progress[books[i].id] ?? 0,
          showsDivider: i < books.length - 1,
          onTap: () => Routes.book(context, books[i]),
        ),
    ];
  }

  List<Widget> _authorRows(BuildContext context, List<Author> authors) {
    final repo = AppServices.repo;
    return [
      for (var i = 0; i < authors.length; i++)
        Builder(
          builder: (context) {
            final titles = repo.booksBy(authors[i].id);
            return _PersonResultRow(
              name: authors[i].name,
              image: authors[i].avatarImage,
              symbol: authors[i].avatarSymbol,
              followers: authors[i].followers,
              titleCount: titles.length,
              newRelease: i == 0 && titles.isNotEmpty ? titles.last.title : null,
              showsDivider: i < authors.length - 1,
              onTap: () => Routes.author(context, authors[i]),
            );
          },
        ),
    ];
  }

  List<Widget> _narratorRows(BuildContext context, List<Narrator> narrators) {
    final repo = AppServices.repo;
    return [
      for (var i = 0; i < narrators.length; i++)
        _PersonResultRow(
          name: narrators[i].name,
          image: narrators[i].avatarImage,
          symbol: narrators[i].avatarSymbol,
          followers: narrators[i].followers,
          titleCount: repo.booksNarratedBy(narrators[i].id).length,
          showsDivider: i < narrators.length - 1,
          onTap: () => Routes.narrator(context, narrators[i]),
        ),
    ];
  }

  List<Widget> _seriesRows(BuildContext context, List<Series> series) {
    final repo = AppServices.repo;
    return [
      for (var i = 0; i < series.length; i++)
        Builder(
          builder: (context) {
            final books = repo.booksByIds(series[i].bookIds);
            return _SeriesResultRow(
              series: series[i],
              books: books,
              authorName: books.isEmpty ? '' : repo.author(books.first.authorId)?.name ?? '',
              showsDivider: i < series.length - 1,
              onTap: () => Routes.series(context, series[i]),
            );
          },
        ),
    ];
  }

  Widget _emptyState(BuildContext context) {
    final c = context.colors;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(Spacing.md, 80, Spacing.md, AppNav.bottomInset(context)),
      child: Appear(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              const Padding(padding: EdgeInsets.only(bottom: 28), child: ExploreEmptyIllustration()),
              Text(
                'No results for ‘$query’',
                textAlign: TextAlign.center,
                style: AppType.baseMedium.copyWith(color: c.foreground),
              ),
              const SizedBox(height: Spacing.xxs),
              Text(
                'Try a different keyword or check the library',
                textAlign: TextAlign.center,
                style: AppType.xs.copyWith(color: c.foregroundMuted),
              ),
              const SizedBox(height: Spacing.lg + Spacing.xs),
              ExplorePillButton('Browse Popular Titles', onPressed: onBrowse),
            ],
          ),
        ),
      ),
    );
  }
}

const _caption = TextStyle(fontSize: 11, fontWeight: FontWeight.w500);

/// Book result row with cover, author and progress or finished state.
class _BookResultRow extends StatelessWidget {
  const _BookResultRow({
    required this.book,
    required this.author,
    required this.progress,
    required this.showsDivider,
    required this.onTap,
  });

  final Book book;
  final String author;
  final int progress;
  final bool showsDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final remaining = (book.durationSeconds - progress).clamp(0, book.durationSeconds);
    final isFinished = progress >= book.durationSeconds;
    final Widget status;
    if (isFinished) {
      status = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KitIcon('icon-check', size: 12, color: c.successBright),
          const SizedBox(width: Spacing.xxs),
          Text('Finished', style: AppType.xsMedium.copyWith(color: c.successBright)),
        ],
      );
    } else if (progress > 0) {
      status = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExploreProgressBar(fraction: progress / book.durationSeconds),
          const SizedBox(height: Spacing.xxs),
          Text('${Format.short(remaining)} left', style: _caption.copyWith(color: c.fg(0.6))),
        ],
      );
    } else {
      status = Text(Format.short(book.durationSeconds), style: _caption.copyWith(color: c.fg(0.6)));
    }
    return ExploreRow(
      showsDivider: showsDivider,
      onTap: onTap,
      leading: BookCover.book(book, width: 64),
      children: [
        ExploreTitleLine(
          title: Text(
            book.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.xsMedium.copyWith(color: c.foreground),
          ),
        ),
        Text(
          author,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppType.xs.copyWith(color: c.fg(0.7)),
        ),
        status,
      ],
    );
  }
}

/// Author or narrator result row.
class _PersonResultRow extends StatelessWidget {
  const _PersonResultRow({
    required this.name,
    required this.image,
    required this.symbol,
    required this.followers,
    required this.titleCount,
    this.newRelease,
    required this.showsDivider,
    required this.onTap,
  });

  final String name;
  final String? image;
  final String symbol;
  final int followers;
  final int titleCount;
  final String? newRelease;
  final bool showsDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final meta = AppType.xs.copyWith(color: c.fg(0.6));
    return ExploreRow(
      spacing: Spacing.xs,
      showsDivider: showsDivider,
      onTap: onTap,
      leading: Avatar(image: image, symbol: symbol, size: 64, seed: name),
      children: [
        ExploreTitleLine(
          title: Row(
            children: [
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.smMedium.copyWith(color: c.fg(0.9)),
                ),
              ),
              const SizedBox(width: Spacing.xxs),
              const PersonVerifiedBadge(),
            ],
          ),
        ),
        Row(
          children: [
            Text('${Format.count(followers)} Followers', style: meta),
            const SizedBox(width: Spacing.xxs),
            Text('•', style: meta.copyWith(color: c.fg(0.5))),
            const SizedBox(width: Spacing.xxs),
            Text(titleCount == 1 ? '1 Title' : '$titleCount Titles', style: meta),
          ],
        ),
        if (newRelease != null)
          Row(
            children: [
              KitIcon('icon-feather-plus', size: 12, color: c.fg(0.6)),
              const SizedBox(width: Spacing.xs),
              Expanded(
                child: Text(
                  'New Release Coming: “$newRelease”',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: meta,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Series result row: cover with a "Series" pill, author and total length.
class _SeriesResultRow extends StatelessWidget {
  const _SeriesResultRow({
    required this.series,
    required this.books,
    required this.authorName,
    required this.showsDivider,
    required this.onTap,
  });

  final Series series;
  final List<Book> books;
  final String authorName;
  final bool showsDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final total = books.fold<int>(0, (sum, b) => sum + b.durationSeconds);
    return ExploreRow(
      showsDivider: showsDivider,
      onTap: onTap,
      leading: SizedBox.square(
        dimension: 64,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            if (books.isNotEmpty)
              BookCover.book(books.first, width: 64)
            else
              ColoredBox(color: c.muted, child: const SizedBox.square(dimension: 64)),
            const Padding(
              padding: EdgeInsets.only(bottom: Spacing.xxs),
              child: SeriesTag(),
            ),
          ],
        ),
      ),
      children: [
        ExploreTitleLine(
          title: Text(
            series.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.xsMedium.copyWith(color: c.foreground),
          ),
        ),
        Text(
          authorName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppType.xs.copyWith(color: c.fg(0.7)),
        ),
        Text(Format.short(total), style: AppType.xs.copyWith(color: c.fg(0.6))),
      ],
    );
  }
}
