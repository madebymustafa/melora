import { Platform, ScrollView, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { Spacing, useColors } from '@/theme';
import { Appear, Avatar, Glass, KitIcon, PressableScale, ScreenHeader, ScreenScroll } from '@/ui';

import { HomeSectionHeader } from './components';
import { CategoryGrid, EditorsPickCard, WeekGoals, WrappedBanner } from './HomeCards';
import { editorsPickBookIds, homeSections, keepListeningProgress, wrappedBannerBookIds, type HomeSection } from './homeData';
import { CoverItem, FeaturedBookCard, KeepListeningItem, RankedItem } from './HomeShelves';

export type HomeScreenProps = Record<string, never>;

/**
 * Home tab: navigation row, week goals, Wrapped banner, Editor's Pick card,
 * then the shelves in design order. Book order and progress are mock data
 * (`homeData.ts`).
 */
export function HomeScreen(_props: HomeScreenProps) {
  const insets = useSafeAreaInsets();
  return (
    <>
      <ScreenHeader hidden />
      <ScreenScroll contentContainerStyle={{ paddingTop: Platform.OS === 'android' ? insets.top : 0 }}>
        <View style={{ gap: Spacing.md, paddingBottom: Spacing.md }}>
          <Appear delay={0}>
            <NavigationRow />
          </Appear>
          <Appear delay={50}>
            <WeekGoals books={repo.books} />
          </Appear>
          <Appear delay={80} style={{ paddingHorizontal: Spacing.md }}>
            <WrappedBanner books={repo.booksByIds(wrappedBannerBookIds)} />
          </Appear>
          <Appear delay={100} style={{ paddingHorizontal: Spacing.md }}>
            <EditorsPickCard books={repo.booksByIds(editorsPickBookIds)} />
          </Appear>
          <View style={{ gap: 44 }}>
            {homeSections.map((section, index) => (
              <Appear key={section.id} delay={Math.min(150 + index * 40, 400)}>
                <SectionView section={section} />
              </Appear>
            ))}
          </View>
        </View>
      </ScreenScroll>
    </>
  );
}

/** Avatar on the left; mail and bell share one glass capsule on the right (56 pt row). */
function NavigationRow() {
  const colors = useColors();
  const user = repo.user;
  return (
    <View style={{ height: 56, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: Spacing.md }}>
      <PressableScale onPress={nav.profile} accessibilityRole="button" accessibilityLabel="Profile">
        <Avatar image={user.avatarImage} symbol={user.avatarSymbol} size={32} />
        <View
          pointerEvents="none"
          style={{ position: 'absolute', width: 32, height: 32, borderRadius: 16, borderWidth: 2, borderColor: colors.background }}
        />
      </PressableScale>
      <Glass
        interactive
        style={{ height: 44, borderRadius: 22, paddingHorizontal: Spacing.md, flexDirection: 'row', alignItems: 'center', gap: Spacing.md }}>
        <PressableScale onPress={nav.messages} hitSlop={8} accessibilityRole="button" accessibilityLabel="Messages">
          <KitIcon name="envelope" size={20} color={colors.foreground} />
        </PressableScale>
        <PressableScale onPress={nav.notifications} hitSlop={8} accessibilityRole="button" accessibilityLabel="Notifications">
          <KitIcon name="bell" size={20} color={colors.foreground} />
          <View
            style={{
              position: 'absolute',
              right: -1,
              top: -1,
              width: 6,
              height: 6,
              borderRadius: 3,
              backgroundColor: colors.destructive,
            }}
          />
        </PressableScale>
      </Glass>
    </View>
  );
}

function SectionView({ section }: { section: HomeSection }) {
  const openList = () => nav.bookList(section.title, section.bookIds);
  switch (section.kind) {
    case 'categories':
      return <CategoryGrid names={section.names} />;
    case 'featured': {
      const book = repo.book(section.bookIds[0]);
      if (!book) return null;
      return (
        <View style={{ gap: Spacing.sm, paddingHorizontal: Spacing.md }}>
          <HomeSectionHeader title={section.title} subtitle={section.subtitle} onPress={openList} />
          <FeaturedBookCard book={book} />
        </View>
      );
    }
    default:
      return (
        <View style={{ gap: Spacing.sm }}>
          <HomeSectionHeader
            title={section.title}
            subtitle={section.subtitle}
            onPress={openList}
            style={{ paddingHorizontal: Spacing.md }}
          />
          <ScrollView
            horizontal
            showsHorizontalScrollIndicator={false}
            contentContainerStyle={{ paddingHorizontal: Spacing.md, gap: Spacing.md, alignItems: 'flex-start' }}>
            {repo.booksByIds(section.bookIds).map((book, index) => (
              <PressableScale key={`${book.id}-${index}`} onPress={() => nav.book(book.id)} accessibilityRole="button">
                {section.kind === 'progress' ? (
                  <KeepListeningItem book={book} fraction={keepListeningProgress[index % keepListeningProgress.length]} />
                ) : section.kind === 'ranked' ? (
                  <RankedItem book={book} rank={index + 1} />
                ) : (
                  <CoverItem book={book} />
                )}
              </PressableScale>
            ))}
          </ScrollView>
        </View>
      );
  }
}
