import { Platform, ScrollView, Share, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { repo } from '@/core/repository';
import { Appear, AppText, BrandBadge, GlassIconButton, KitIcon, Motion, PressableScale, ScreenHeader } from '@/ui';
import { Radius, Spacing, p3, useColors } from '@/theme';

import { Hairline } from './components';

export type GiftScreenProps = { bookId?: string; onClose: () => void };

/** Gift sheet: a short pitch, what the recipient gets and a share-link button. */
export function GiftScreen({ bookId, onClose }: GiftScreenProps) {
  const colors = useColors();
  const insets = useSafeAreaInsets();
  const book = bookId ? repo.book(bookId) : undefined;
  const dark = colors.isDark;

  const perks = [
    { icon: 'books.vertical.fill', tint: dark ? p3(0.45, 0.55, 1) : p3(0.3, 0.42, 0.95), text: '7 days of unlimited listening for free' },
    { icon: 'percent', tint: dark ? p3(0.2, 0.8, 0.5) : p3(0.05, 0.65, 0.4), text: 'Continue with 10% off their first month' },
    { icon: 'headphones', tint: dark ? p3(1, 0.45, 0.4) : p3(0.92, 0.32, 0.3), text: 'Instant access to thousands of audiobooks' },
    { icon: 'bubble.left.and.bubble.right.fill', tint: dark ? p3(0.75, 0.45, 1) : p3(0.6, 0.32, 0.92), text: 'Join you in discussing this book together' },
  ];

  const shareText = book
    ? `I'm gifting you "${book.title}". Join through my link and get a free trial with exclusive perks.`
    : 'Join through my link and get a free trial with exclusive perks.';

  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: Platform.OS === 'ios' ? 0 : insets.top }}>
      <ScreenHeader hidden />
      <View style={{ flexDirection: 'row', justifyContent: 'flex-end', paddingHorizontal: Spacing.md, paddingTop: Spacing.xs }}>
        <GlassIconButton icon="xmark" accessibilityLabel="Close" onPress={onClose} />
      </View>

      <ScrollView
        alwaysBounceVertical={false}
        showsVerticalScrollIndicator={false}
        contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingBottom: Spacing.lg, gap: Spacing.lg }}>
        <Appear delay={0}>
          <View style={{ alignItems: 'center', paddingTop: Spacing.lg }}>
            <BrandBadge size={100} />
          </View>
        </Appear>

        <Appear delay={Motion.stagger}>
          <View style={{ gap: Spacing.xs, alignItems: 'center', paddingTop: Spacing.xs }}>
            <AppText variant="xlSemibold" style={{ textAlign: 'center' }}>
              Gift a Story, Share the Experience
            </AppText>
            <AppText variant="base" color={colors.fg(0.7)} style={{ textAlign: 'center' }}>
              {'Send this book to a friend, they’ll get a free trial and exclusive perks just for joining through your link.'}
            </AppText>
          </View>
        </Appear>

        <Appear delay={Motion.stagger * 2}>
          <View
            style={{
              padding: Spacing.md,
              gap: Spacing.md,
              backgroundColor: colors.card,
              borderRadius: Radius.lg,
              borderCurve: 'continuous',
              borderWidth: 0.5,
              borderColor: colors.border,
            }}>
            <AppText variant="lgMedium">{'What They’ll Get?'}</AppText>
            <View style={{ gap: Spacing.sm }}>
              {perks.map((perk) => (
                <View key={perk.icon} style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs }}>
                  <View style={{ width: 22, alignItems: 'center' }}>
                    <KitIcon name={perk.icon} size={15} color={perk.tint} />
                  </View>
                  <AppText variant="sm" color={colors.fg(0.9)} style={{ flex: 1 }}>
                    {perk.text}
                  </AppText>
                </View>
              ))}
            </View>
            <Hairline />
            <AppText variant="xs" color={colors.fg(0.7)}>
              No credit card required to start. After the free trial, subscription continues at $4.49/month (10% discount applied).
            </AppText>
          </View>
        </Appear>
      </ScrollView>

      <View style={{ paddingHorizontal: Spacing.md, paddingBottom: Math.max(insets.bottom, Spacing.xs) }}>
        <PressableScale
          onPress={() => Share.share({ message: shareText })}
          accessibilityRole="button"
          style={{ height: 48, borderRadius: 24, backgroundColor: colors.primary, flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: Spacing.xs }}>
          <AppText variant="smMedium" color={colors.primaryForeground}>
            Send Link
          </AppText>
          <KitIcon name="lucide-send" size={16} color={colors.primaryForeground} />
        </PressableScale>
      </View>
    </View>
  );
}
