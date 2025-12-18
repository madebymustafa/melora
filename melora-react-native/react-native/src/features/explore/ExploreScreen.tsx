import * as Haptics from 'expo-haptics';
import { Stack } from 'expo-router';
import { useState } from 'react';
import { Platform, ScrollView, TextInput, View, type LayoutChangeEvent } from 'react-native';
import Animated, { FadeIn } from 'react-native-reanimated';

import { repo } from '@/core/repository';
import type { Category } from '@/core/models';
import { nav } from '@/navigation/nav';
import { fonts, p3Hex, Radius, Spacing, useColors } from '@/theme';
import {
  Appear,
  AppText,
  BookCover,
  Glass,
  KitIcon,
  KitImage,
  PressableScale,
  ScreenHeader,
  ScreenScroll,
  SectionHeader,
  SegmentedControl,
} from '@/ui';

import { InboxActions } from './components';
import { ExploreResults } from './ExploreResults';
import { defaultFilter, ExploreScopes, type ExploreScope, type ExploreSort } from './models';

export type ExploreScreenProps = Record<string, never>;

/**
 * Explore tab: category landing page plus full-screen search with scopes,
 * filter and sort. iOS uses the system search bar of the navigation bar.
 */
export function ExploreScreen(_props: ExploreScreenProps) {
  const colors = useColors();
  const [query, setQuery] = useState('');
  const [isSearching, setSearching] = useState(false);
  const [scope, setScope] = useState<ExploreScope>('Books');
  const [filter, setFilter] = useState(defaultFilter);
  const [sort, setSort] = useState<ExploreSort>('Most Popular');
  const showsResults = isSearching || query !== '';

  const reset = () => {
    setQuery('');
    setSearching(false);
  };

  return (
    <>
      <ScreenHeader title="" left={<AppText variant="xlSemibold">Explore</AppText>} right={<InboxActions />} />
      {Platform.OS === 'ios' ? (
        <Stack.Screen
          options={{
            headerSearchBarOptions: {
              placeholder: 'Search',
              tintColor: colors.foreground,
              hideWhenScrolling: false,
              autoCapitalize: 'none',
              onChangeText: (e) => setQuery(e.nativeEvent.text),
              onFocus: () => setSearching(true),
              onBlur: () => setSearching((current) => current && query !== ''),
              onCancelButtonPress: reset,
            },
          }}
        />
      ) : null}
      <ScreenScroll keyboardShouldPersistTaps="handled">
        {Platform.OS === 'android' ? (
          <SearchField query={query} onChange={setQuery} isSearching={isSearching} onFocus={() => setSearching(true)} onCancel={reset} />
        ) : null}
        {showsResults ? (
          <Animated.View entering={FadeIn.duration(300)}>
            <View style={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.xs }}>
              <SegmentedControl
                options={[...ExploreScopes]}
                selectedIndex={ExploreScopes.indexOf(scope)}
                onChange={(i) => {
                  void Haptics.selectionAsync();
                  setScope(ExploreScopes[i]);
                }}
              />
            </View>
            <ExploreResults
              key={scope}
              query={query}
              scope={scope}
              filter={filter}
              onFilterChange={setFilter}
              sort={sort}
              onSortChange={setSort}
              onBrowse={() => {
                reset();
                setScope('Books');
                setFilter(defaultFilter());
              }}
            />
          </Animated.View>
        ) : (
          <Landing />
        )}
      </ScreenScroll>
    </>
  );
}

/** Search field drawn as the platform search bar on Android. */
function SearchField({
  query,
  onChange,
  isSearching,
  onFocus,
  onCancel,
}: {
  query: string;
  onChange: (text: string) => void;
  isSearching: boolean;
  onFocus: () => void;
  onCancel: () => void;
}) {
  const colors = useColors();
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', paddingHorizontal: Spacing.md, paddingBottom: Spacing.xs, gap: Spacing.xs }}>
      <View
        style={{
          flex: 1,
          height: 44,
          borderRadius: 22,
          backgroundColor: colors.muted,
          flexDirection: 'row',
          alignItems: 'center',
          paddingHorizontal: Spacing.sm,
          gap: Spacing.xs,
        }}>
        <KitIcon name="icon-search" size={18} color={colors.foregroundMuted} />
        <TextInput
          value={query}
          onChangeText={onChange}
          onFocus={onFocus}
          placeholder="Search"
          placeholderTextColor={colors.foregroundMuted}
          returnKeyType="search"
          autoCapitalize="none"
          autoCorrect={false}
          selectionColor={colors.foreground}
          style={[fonts.lg, { flex: 1, color: colors.foreground, padding: 0 }]}
        />
        {query !== '' ? (
          <PressableScale onPress={() => onChange('')} hitSlop={10} accessibilityLabel="Clear">
            <KitIcon name="icon-close" size={16} color={colors.foregroundMuted} />
          </PressableScale>
        ) : null}
      </View>
      {isSearching ? (
        <PressableScale onPress={onCancel} hitSlop={8}>
          <AppText variant="baseMedium">Cancel</AppText>
        </PressableScale>
      ) : null}
    </View>
  );
}

// MARK: Landing

function Landing() {
  const colors = useColors();
  const shelf = repo.shelves[0];
  const books = shelf ? repo.booksIn(shelf) : [];
  return (
    <Animated.View entering={FadeIn.duration(300)} style={{ paddingVertical: Spacing.sm, gap: Spacing.lg }}>
      <View style={{ paddingHorizontal: Spacing.md, gap: Spacing.sm }}>
        <AppText variant="smMedium" color={colors.fg(0.6)}>
          CATEGORIES
        </AppText>
        <View style={{ gap: Spacing.sm }}>
          {Array.from({ length: Math.ceil(repo.categories.length / 2) }, (_, row) => (
            <View key={row} style={{ flexDirection: 'row', gap: 10 }}>
              {[row * 2, row * 2 + 1].map((index) => {
                const category = repo.categories[index];
                return (
                  <View key={index} style={{ flex: 1 }}>
                    {category ? (
                      <Appear delay={Math.min(index * 40, 400)}>
                        <CategoryChip category={category} index={index} />
                      </Appear>
                    ) : null}
                  </View>
                );
              })}
            </View>
          ))}
        </View>
      </View>

      {shelf ? (
        <Appear delay={400} style={{ gap: Spacing.sm }}>
          <SectionHeader
            title="Just for You"
            onAction={() => nav.bookList('Just for You', books.map((b) => b.id))}
            style={{ paddingHorizontal: Spacing.md }}
          />
          <ScrollView
            horizontal
            showsHorizontalScrollIndicator={false}
            snapToInterval={158 + Spacing.md}
            decelerationRate="fast"
            contentContainerStyle={{ paddingHorizontal: Spacing.md, gap: Spacing.md }}>
            {books.map((book) => (
              <PressableScale key={book.id} onPress={() => nav.book(book.id)} style={{ width: 158, gap: Spacing.xs }}>
                <BookCover book={book} width={158} cornerRadius={Radius.sm} />
                <View style={{ gap: Spacing.xxs }}>
                  <AppText variant="smMedium" numberOfLines={1}>
                    {book.title}
                  </AppText>
                  <AppText variant="xs" color={colors.fg(0.6)} numberOfLines={1}>
                    {repo.author(book.authorId)?.name ?? ''}
                  </AppText>
                </View>
              </PressableScale>
            ))}
          </ScrollView>
        </Appear>
      ) : null}
    </Animated.View>
  );
}

/** Placement of the pattern image inside a chip, in fractions of the chip size. Negative sizes mirror the image. */
type Pattern = { image: string; opacity: number; w: number; h: number; left: number; top: number };

const patterns: Pattern[] = [
  { image: 'category-pattern-a', opacity: 0.2, w: 1.6396, h: 5.2723, left: -0.5333, top: -0.8108 },
  { image: 'category-pattern-a', opacity: 0.4, w: 1.4833, h: 5.1346, left: 0, top: -0.1731 },
  { image: 'category-pattern-a', opacity: 0.2, w: 1.7722, h: 5.0979, left: -0.1889, top: -1.5402 },
  { image: 'category-pattern-b', opacity: 0.2, w: 1.6396, h: 4.5416, left: -0.5333, top: -2.7339 },
  { image: 'category-pattern-b', opacity: 0.2, w: 1.6146, h: 4.3639, left: 0, top: -1.3255 },
  { image: 'category-pattern-b', opacity: 0.2, w: -1.2137, h: -3.9429, left: 1.0692, top: 3.2692 },
  { image: 'category-pattern-b', opacity: 0.2, w: 1.6146, h: 4.3639, left: -0.2849, top: -2.4019 },
  { image: 'category-pattern-b', opacity: 0.2, w: -1.2137, h: -3.9429, left: 1.1512, top: 2.47 },
  { image: 'category-pattern-b', opacity: 0.2, w: 1.6146, h: 4.3639, left: -0.607, top: -1.087 },
  { image: 'category-pattern-b', opacity: 0.2, w: -1.2137, h: -3.9429, left: 1.2013, top: 1.4674 },
];

/** Category tile: glass card with a decorative pattern showing through at low opacity. */
function CategoryChip({ category, index }: { category: Category; index: number }) {
  const colors = useColors();
  const [size, setSize] = useState({ width: 0, height: 0 });
  const p = patterns[index % patterns.length];
  const onLayout = (e: LayoutChangeEvent) => setSize(e.nativeEvent.layout);

  const width = Math.abs(p.w) * size.width;
  const height = Math.abs(p.h) * size.height;
  const x = (p.w < 0 ? p.left + p.w : p.left) * size.width;
  const y = (p.h < 0 ? p.top + p.h : p.top) * size.height;

  return (
    <PressableScale onPress={() => nav.category(category.id)} accessibilityRole="button" accessibilityLabel={category.name}>
      <Glass interactive tint={p3Hex(category.color, 0.22)} style={{ borderRadius: Radius.lg, overflow: 'hidden' }} onLayout={onLayout}>
        {size.width > 0 ? (
          <View pointerEvents="none" style={{ position: 'absolute', left: 0, top: 0, width: size.width, height: size.height, overflow: 'hidden' }}>
            <View
              style={{
                position: 'absolute',
                left: x,
                top: y,
                width,
                height,
                opacity: p.opacity,
                transform: [{ scaleX: p.w < 0 ? -1 : 1 }, { scaleY: p.h < 0 ? -1 : 1 }],
              }}>
              <KitImage name={p.image} contentFit="fill" style={{ width, height }} />
            </View>
          </View>
        ) : null}
        <View style={{ padding: Spacing.md }}>
          <AppText variant="baseMedium" color={colors.fg(0.9)} numberOfLines={1} adjustsFontSizeToFit minimumFontScale={0.85}>
            {category.name}
          </AppText>
        </View>
      </Glass>
    </PressableScale>
  );
}
