import { View } from 'react-native';

import { repo } from '@/core/repository';
import { Appear, AppText, BookCover, Format, KitIcon, PressableScale, ProgressBar, ScreenHeader, ScreenScroll } from '@/ui';
import { Spacing, p3, Radius, useColors } from '@/theme';
import { nav } from '@/navigation/nav';

export type OfflineScreenProps = Record<string, never>;

/** "No connection" state with the downloaded books. */
export function OfflineScreen(_props: OfflineScreenProps) {
  const colors = useColors();
  const downloads = repo.books.slice(0, 3);
  const red = p3(0.86, 0.15, 0.15);
  const downloadTint = colors.isDark ? p3(0.95, 0.25, 0.3) : p3(0.86, 0.15, 0.15);

  return (
    <>
      <ScreenHeader title="" />
      <ScreenScroll alwaysBounceVertical={false} contentContainerStyle={{ gap: Spacing.lg, paddingBottom: Spacing.xl }}>
        <Appear delay={50} scale={1} offset={0}>
          <View
            style={{
              flexDirection: 'row',
              alignItems: 'flex-start',
              gap: Spacing.xs,
              padding: Spacing.md,
              backgroundColor: red,
            }}>
            <View style={{ paddingTop: 2 }}>
              <KitIcon name="lucide-wifi-off" size={16} color="#FFFFFF" />
            </View>
            <View style={{ flex: 1, gap: Spacing.xxs }}>
              <AppText variant="lgMedium" color="#FFFFFF">
                {"You're Offline"}
              </AppText>
              <AppText variant="sm" color="#FFFFFF">
                {"No internet connection right now. Don't worry, you can still enjoy your downloads."}
              </AppText>
            </View>
          </View>
        </Appear>

        {downloads.length > 0 ? (
          <Appear delay={150}>
            <View style={{ paddingHorizontal: Spacing.md, gap: Spacing.md }}>
              <AppText variant="lgMedium">Downloads</AppText>
              {downloads.map((book, index) => (
                <PressableScale key={book.id} onPress={() => nav.book(book.id)} accessibilityRole="button" pressedScale={0.98} style={{ flexDirection: 'row', alignItems: 'flex-start', gap: Spacing.sm }}>
                  <BookCover book={book} width={64} cornerRadius={Radius.sm} />
                  <View style={{ flex: 1, gap: Spacing.xxs }}>
                    <AppText variant="smMedium" numberOfLines={1}>
                      {book.title}
                    </AppText>
                    <AppText variant="xs" color={colors.foregroundMuted} numberOfLines={1}>
                      {repo.author(book.authorId)?.name ?? ''}
                    </AppText>
                    <View style={{ paddingTop: Spacing.xxs }}>
                      <ProgressBar progress={0.2 + 0.3 * index} />
                    </View>
                    <AppText variant="xs" color={colors.fg(0.7)}>
                      {`${Format.duration(book.durationSeconds)} left`}
                    </AppText>
                  </View>
                  <KitIcon name="lucide-download" size={16} color={downloadTint} />
                </PressableScale>
              ))}
            </View>
          </Appear>
        ) : null}
      </ScreenScroll>
    </>
  );
}
