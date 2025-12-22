import { View } from 'react-native';

import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Spacing } from '@/theme';
import { Appear, ScreenHeader, ScreenScroll } from '@/ui';

import { ArtTile } from './components';
import { categoryPatternCrops } from './homeData';

export type CategoriesScreenProps = Record<string, never>;

/** Two-column grid of all book categories. Tapping a tile opens the category. */
export function CategoriesScreen(_props: CategoriesScreenProps) {
  const categories = repo.categories;
  const rows = [];
  for (let i = 0; i < categories.length; i += 2) rows.push(categories.slice(i, i + 2));
  return (
    <>
      <ScreenHeader title="Categories" />
      <ScreenScroll>
        <View style={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.sm, gap: Spacing.sm }}>
          {rows.map((row, r) => (
            <View key={r} style={{ flexDirection: 'row', gap: 10 }}>
              {row.map((category, c) => {
                const index = r * 2 + c;
                return (
                  <Appear key={category.id} delay={Math.min(index * 40, 400)} style={{ flex: 1 }}>
                    <ArtTile
                      name={category.name}
                      crop={categoryPatternCrops[index % categoryPatternCrops.length]}
                      onPress={() => nav.category(category.id)}
                    />
                  </Appear>
                );
              })}
              {row.length === 1 ? <View style={{ flex: 1 }} /> : null}
            </View>
          ))}
        </View>
      </ScreenScroll>
    </>
  );
}
