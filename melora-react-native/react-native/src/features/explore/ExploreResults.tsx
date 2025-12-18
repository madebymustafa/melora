import { useMemo, useState } from 'react';
import { View } from 'react-native';
import Animated, { FadeIn } from 'react-native-reanimated';

import type { Author, Book, Narrator, Series } from '@/core/models';
import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Spacing, useColors } from '@/theme';
import { Appear, AppText, Avatar, BookCover, Format, KitIcon, Sheet } from '@/ui';

import { bookMenuItems, useActionMenu, type MenuItem } from './ActionMenu';
import {
  CaptionText,
  EmptyIllustration,
  ListProgressBar,
  ListToolbar,
  PersonVerifiedBadge,
  PillButton,
  ResultRow,
  SeriesTag,
  TitleLine,
} from './components';
import { compactCount, searchEngine, type ExploreFilter, type ExploreScope, type ExploreSort } from './models';
import { ExploreFilterSheet, ExploreSortSheet } from './sheets';

const delayFor = (index: number) => Math.min(index * 40, 400);

/** Search results for the active scope, with a filter/sort bar and an empty state. */
export function ExploreResults({
  query,
  scope,
  filter,
  onFilterChange,
  sort,
  onSortChange,
  onBrowse,
}: {
  query: string;
  scope: ExploreScope;
  filter: ExploreFilter;
  onFilterChange: (filter: ExploreFilter) => void;
  sort: ExploreSort;
  onSortChange: (sort: ExploreSort) => void;
  onBrowse: () => void;
}) {
  const [showFilter, setShowFilter] = useState(false);
  const [showSort, setShowSort] = useState(false);
  const menu = useActionMenu();

  const books = useMemo(() => searchEngine.books(query, filter, sort), [query, filter, sort]);
  const authors = useMemo(() => searchEngine.authors(query), [query]);
  const narrators = useMemo(() => searchEngine.narrators(query), [query]);
  const series = useMemo(() => searchEngine.series(query), [query]);

  const count = { Books: books.length, Authors: authors.length, Narrators: narrators.length, Series: series.length }[scope];

  return (
    <Animated.View entering={FadeIn.duration(300)} style={{ paddingHorizontal: Spacing.md }}>
      {count === 0 ? (
        <EmptyState query={query} onBrowse={onBrowse} />
      ) : (
        <>
          <Appear style={{ paddingTop: Spacing.md, paddingBottom: Spacing.lg - Spacing.sm }}>
            <ListToolbar onFilter={() => setShowFilter(true)} onSort={() => setShowSort(true)} />
          </Appear>
          {scope === 'Books' && books.map((book, i) => <BookResult key={book.id} book={book} index={i} last={i === books.length - 1} menu={menu.open} />)}
          {scope === 'Authors' && authors.map((author, i) => <AuthorResult key={author.id} author={author} index={i} last={i === authors.length - 1} menu={menu.open} />)}
          {scope === 'Narrators' && narrators.map((n, i) => <NarratorResult key={n.id} narrator={n} index={i} last={i === narrators.length - 1} menu={menu.open} />)}
          {scope === 'Series' && series.map((s, i) => <SeriesResult key={s.id} series={s} index={i} last={i === series.length - 1} menu={menu.open} />)}
        </>
      )}
      <Sheet visible={showFilter} onClose={() => setShowFilter(false)} detents={['large']} showDragIndicator={false}>
        <ExploreFilterSheet filter={filter} onApply={onFilterChange} onClose={() => setShowFilter(false)} />
      </Sheet>
      <Sheet visible={showSort} onClose={() => setShowSort(false)} detents={['medium', 'large']} showDragIndicator={false}>
        <ExploreSortSheet sort={sort} onSelect={onSortChange} onClose={() => setShowSort(false)} />
      </Sheet>
      {menu.element}
    </Animated.View>
  );
}

function EmptyState({ query, onBrowse }: { query: string; onBrowse: () => void }) {
  const colors = useColors();
  return (
    <Appear style={{ alignItems: 'center', paddingTop: 80 }}>
      <View style={{ marginBottom: 28 }}>
        <EmptyIllustration />
      </View>
      <View style={{ alignItems: 'center', gap: Spacing.xxs }}>
        <AppText variant="baseMedium" style={{ textAlign: 'center' }}>{`No results for ‘${query}’`}</AppText>
        <AppText variant="xs" color={colors.foregroundMuted} style={{ textAlign: 'center' }}>
          Try a different keyword or check the library
        </AppText>
      </View>
      <View style={{ marginTop: Spacing.lg + Spacing.xs }}>
        <PillButton title="Browse Popular Titles" onPress={onBrowse} />
      </View>
    </Appear>
  );
}

type OpenMenu = (title: string | undefined, items: MenuItem[]) => void;

/** Book result row with cover, author and progress or finished state. */
function BookResult({ book, index, last, menu }: { book: Book; index: number; last: boolean; menu: OpenMenu }) {
  const colors = useColors();
  const progress = repo.user.progress[book.id] ?? 0;
  const finished = progress >= book.durationSeconds;
  const openMenu = () => menu(book.title, bookMenuItems(book));
  return (
    <Appear delay={delayFor(index)} scale={0.98} offset={8}>
      <ResultRow
        showsDivider={!last}
        onPress={() => nav.book(book.id)}
        onLongPress={openMenu}
        leading={<BookCover book={book} width={64} />}>
        <TitleLine onMore={openMenu}>
          <AppText variant="xsMedium" numberOfLines={1}>
            {book.title}
          </AppText>
        </TitleLine>
        <AppText variant="xs" color={colors.fg(0.7)} numberOfLines={1}>
          {repo.author(book.authorId)?.name ?? ''}
        </AppText>
        {finished ? (
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
            <KitIcon name="icon-check" size={12} color={colors.successBright} />
            <AppText variant="xsMedium" color={colors.successBright}>
              Finished
            </AppText>
          </View>
        ) : progress > 0 ? (
          <View style={{ gap: Spacing.xxs }}>
            <ListProgressBar fraction={progress / book.durationSeconds} />
            <CaptionText>{`${Format.duration(book.durationSeconds - progress)} left`}</CaptionText>
          </View>
        ) : (
          <CaptionText>{Format.duration(book.durationSeconds)}</CaptionText>
        )}
      </ResultRow>
    </Appear>
  );
}

function PersonRow({
  name,
  image,
  symbol,
  seed,
  followers,
  titleCount,
  newRelease,
  last,
  index,
  onPress,
  onMore,
}: {
  name: string;
  image?: string | null;
  symbol: string;
  seed: string;
  followers: number;
  titleCount: number;
  newRelease?: string;
  last: boolean;
  index: number;
  onPress: () => void;
  onMore: () => void;
}) {
  const colors = useColors();
  return (
    <Appear delay={delayFor(index)} scale={0.98} offset={8}>
      <ResultRow
        spacing={Spacing.xs}
        showsDivider={!last}
        onPress={onPress}
        onLongPress={onMore}
        leading={<Avatar image={image} symbol={symbol} size={64} seed={seed} />}>
        <TitleLine onMore={onMore}>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
            <AppText variant="smMedium" color={colors.fg(0.9)} numberOfLines={1} style={{ flexShrink: 1 }}>
              {name}
            </AppText>
            <PersonVerifiedBadge />
          </View>
        </TitleLine>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
          <AppText variant="xs" color={colors.fg(0.6)}>{`${compactCount(followers)} Followers`}</AppText>
          <AppText variant="xs" color={colors.fg(0.5)}>
            •
          </AppText>
          <AppText variant="xs" color={colors.fg(0.6)}>
            {titleCount === 1 ? '1 Title' : `${titleCount} Titles`}
          </AppText>
        </View>
        {newRelease ? (
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
            <KitIcon name="icon-feather-plus" size={12} color={colors.fg(0.6)} />
            <AppText variant="xs" color={colors.fg(0.6)} numberOfLines={1} style={{ flexShrink: 1 }}>
              {`New Release Coming: “${newRelease}”`}
            </AppText>
          </View>
        ) : null}
      </ResultRow>
    </Appear>
  );
}

function AuthorResult({ author, index, last, menu }: { author: Author; index: number; last: boolean; menu: OpenMenu }) {
  const titles = repo.booksByAuthor(author.id);
  return (
      <PersonRow
        name={author.name}
        image={author.avatarImage}
        symbol={author.avatarSymbol}
        seed={author.id}
        followers={author.followers}
        titleCount={titles.length}
        newRelease={index === 0 ? titles[titles.length - 1]?.title : undefined}
        last={last}
        index={index}
        onPress={() => nav.author(author.id)}
        onMore={() =>
          menu(author.name, [
            { label: 'View Profile', icon: 'person', onPress: () => nav.author(author.id) },
            ...(titles[0] ? [{ label: 'Ask the Author', icon: 'icon-sparkles', onPress: () => nav.askAuthor(titles[0].id) }] : []),
          ])
        }
    />
  );
}

function NarratorResult({ narrator, index, last, menu }: { narrator: Narrator; index: number; last: boolean; menu: OpenMenu }) {
  return (
      <PersonRow
        name={narrator.name}
        image={narrator.avatarImage}
        symbol={narrator.avatarSymbol}
        seed={narrator.id}
        followers={narrator.followers}
        titleCount={repo.booksByNarrator(narrator.id).length}
        last={last}
        index={index}
        onPress={() => nav.narrator(narrator.id)}
        onMore={() => menu(narrator.name, [{ label: 'View Profile', icon: 'person', onPress: () => nav.narrator(narrator.id) }])}
      />
  );
}

/** Series result row: cover with a "Series" pill, author and total length. */
function SeriesResult({ series, index, last, menu }: { series: Series; index: number; last: boolean; menu: OpenMenu }) {
  const colors = useColors();
  const books = repo.booksByIds(series.bookIds);
  const first = books[0];
  const authorName = first ? (repo.author(first.authorId)?.name ?? '') : '';
  const openMenu = () =>
    menu(series.title, [
      { label: 'Open Series', icon: 'books.vertical', onPress: () => nav.series(series.id) },
      ...(first ? [{ label: 'Play First Book', icon: 'play.fill', onPress: () => bookMenuItems(first)[0].onPress() }] : []),
    ]);
  return (
    <Appear delay={delayFor(index)} scale={0.98} offset={8}>
      <ResultRow
        showsDivider={!last}
        onPress={() => nav.series(series.id)}
        onLongPress={openMenu}
        leading={
          <View style={{ width: 64, height: 64 }}>
            {first ? <BookCover book={first} width={64} /> : <View style={{ width: 64, height: 64, backgroundColor: colors.muted }} />}
            <View style={{ position: 'absolute', left: 0, right: 0, bottom: Spacing.xxs, alignItems: 'center' }}>
              <SeriesTag />
            </View>
          </View>
        }>
        <TitleLine onMore={openMenu}>
          <AppText variant="xsMedium" numberOfLines={1}>
            {series.title}
          </AppText>
        </TitleLine>
        <AppText variant="xs" color={colors.fg(0.7)} numberOfLines={1}>
          {authorName}
        </AppText>
        <AppText variant="xs" color={colors.fg(0.6)}>
          {Format.duration(books.reduce((sum, b) => sum + b.durationSeconds, 0))}
        </AppText>
      </ResultRow>
    </Appear>
  );
}
