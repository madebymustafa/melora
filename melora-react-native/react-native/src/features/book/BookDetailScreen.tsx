import * as Haptics from 'expo-haptics';
import { Image } from 'expo-image';
import { LinearGradient } from 'expo-linear-gradient';
import { useEffect, useRef, useState } from 'react';
import { StyleSheet, View } from 'react-native';
import Animated, {
  Extrapolation,
  interpolate,
  type SharedValue,
  useAnimatedScrollHandler,
  useAnimatedStyle,
  useSharedValue,
} from 'react-native-reanimated';

import { useAppState } from '@/core/appState';
import type { Book } from '@/core/models';
import { player, usePlayer } from '@/core/player';
import { repo } from '@/core/repository';
import { BookDetailMenuSheet } from '@/features/player/BookDetailMenuSheet';
import { ShareBookSheet } from '@/features/player/ShareBookSheet';
import { kitImages } from '@/generated/images';
import { nav } from '@/navigation/nav';
import { Radius, Spacing, useColors, withAlpha } from '@/theme';
import { Appear, AppText, BookCover, HeaderIconButton, KitIcon, PressableScale, ScreenHeader, Sheet, useContentBottomInset, useBottomBarInset } from '@/ui';

import { BookInfo, CharactersSection, Description, Divider, Facts, ReviewsSection, SimilarSection, Tags } from './BookDetailSections';
import { TiltCover } from './TiltCover';

export type BookDetailScreenProps = { bookId: string };

const COVER = 256;
const LISTEN_BAR_HEIGHT = 48 + Spacing.xs + Spacing.md;

/**
 * Book detail: cover on a softly blurred backdrop, key facts, description,
 * tags, character chat teaser, reviews and recommendations. A floating action
 * bar at the bottom starts playback and opens the write-review flow.
 */
export function BookDetailScreen({ bookId }: BookDetailScreenProps) {
  const colors = useColors();
  const book = repo.book(bookId);
  const [showMenu, setShowMenu] = useState(false);
  const [showShare, setShowShare] = useState(false);
  const bottomInset = useContentBottomInset();

  /** Scroll distance from the resting top position (0 at rest, negative on overscroll). */
  const scrollY = useSharedValue(0);
  const restOffset = useSharedValue<number | null>(null);
  const onScroll = useAnimatedScrollHandler({
    onBeginDrag: (e) => {
      if (restOffset.value === null) restOffset.value = e.contentOffset.y;
    },
    onScroll: (e) => {
      scrollY.value = e.contentOffset.y - (restOffset.value ?? e.contentOffset.y);
    },
  });

  const coverStyle = useAnimatedStyle(() => {
    const p = interpolate(scrollY.value, [0, 320], [0, 1], Extrapolation.CLAMP);
    return { opacity: 1 - 0.5 * p, transform: [{ scale: 1 - 0.45 * p }] };
  });

  if (!book) return <ScreenHeader title="" />;

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <ScreenHeader
        title=""
        right={
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
            <HeaderIconButton icon="square.and.arrow.up" onPress={() => setShowShare(true)} accessibilityLabel="Share" />
            <HeaderIconButton icon="icon-ellipsis-vertical" onPress={() => setShowMenu(true)} accessibilityLabel="More" />
          </View>
        }
      />
      <Backdrop book={book} scrollY={scrollY} />
      <Animated.ScrollView
        onScroll={onScroll}
        scrollEventThrottle={16}
        contentInsetAdjustmentBehavior="automatic"
        showsVerticalScrollIndicator={false}
        contentContainerStyle={{ paddingTop: Spacing.md, paddingBottom: Spacing.xl + LISTEN_BAR_HEIGHT + bottomInset, gap: Spacing.lg }}>
        <View style={{ alignItems: 'center' }}>
          <Animated.View
            style={[
              {
                width: COVER,
                height: COVER,
                transformOrigin: 'bottom',
                shadowColor: '#000',
                shadowOpacity: 0.33,
                shadowRadius: 27,
                shadowOffset: { width: 0, height: 34 },
                elevation: 16,
                borderRadius: Radius.sm,
              },
              coverStyle,
            ]}>
            <TiltCover size={COVER} cornerRadius={Radius.sm}>
              <BookCover book={book} width={COVER} cornerRadius={0} />
            </TiltCover>
          </Animated.View>
        </View>
        <Appear delay={100}>
          <BookInfo book={book} />
        </Appear>
        <Appear delay={150}>
          <Facts book={book} />
        </Appear>
        <Appear delay={200}>
          <Description book={book} />
        </Appear>
        <Appear delay={250}>
          <Tags book={book} />
        </Appear>
        <Divider />
        <Appear delay={300}>
          <CharactersSection book={book} />
        </Appear>
        <Divider />
        <Appear delay={350}>
          <ReviewsSection book={book} />
        </Appear>
        <Appear delay={400}>
          <SimilarSection book={book} />
        </Appear>
      </Animated.ScrollView>
      <ListenBar book={book} />

      <Sheet visible={showMenu} onClose={() => setShowMenu(false)}>
        <BookDetailMenuSheet bookId={book.id} onClose={() => setShowMenu(false)} />
      </Sheet>
      <Sheet visible={showShare} onClose={() => setShowShare(false)}>
        <ShareBookSheet bookId={book.id} onClose={() => setShowShare(false)} />
      </Sheet>
    </View>
  );
}

/**
 * Blurred cover art behind the top of the page. It extends under the status
 * bar, grows with overscroll and fades into the background long before the
 * facts card, so no edge is ever visible.
 */
function Backdrop({ book, scrollY }: { book: Book; scrollY: SharedValue<number> }) {
  const colors = useColors();
  const source = kitImages[book.coverImage as keyof typeof kitImages];
  const style = useAnimatedStyle(() => {
    const stretch = Math.max(0, -scrollY.value);
    return {
      height: 760 + stretch,
      transform: [{ translateY: -83 - Math.max(0, scrollY.value) }],
    };
  });
  const fadeStyle = useAnimatedStyle(() => {
    const stretch = Math.max(0, -scrollY.value);
    return { top: 300 + stretch, height: 320 };
  });
  const solidStyle = useAnimatedStyle(() => ({ top: 620 + Math.max(0, -scrollY.value) }));
  return (
    <Animated.View pointerEvents="none" style={[{ position: 'absolute', top: 0, left: 0, right: 0, alignItems: 'center', overflow: 'hidden' }, style]}>
      <Image source={source} contentFit="cover" blurRadius={7} style={{ position: 'absolute', top: 0, bottom: 0, width: 704, opacity: 0.3 }} />
      <Animated.View style={[{ position: 'absolute', left: 0, right: 0 }, fadeStyle]}>
        <LinearGradient colors={[withAlpha(colors.background, 0), colors.background]} style={StyleSheet.absoluteFill} />
      </Animated.View>
      <Animated.View style={[{ position: 'absolute', left: 0, right: 0, bottom: 0, backgroundColor: colors.background }, solidStyle]} />
    </Animated.View>
  );
}

/** Floating Listen capsule with the write-review button at the trailing edge. */
function ListenBar({ book }: { book: Book }) {
  const colors = useColors();
  const bottomBar = useBottomBarInset(0);
  const isCurrent = usePlayer((s) => s.book?.id === book.id);
  const isPlaying = usePlayer((s) => s.isPlaying);
  const reviewed = useAppState((s) => s.reviewedBookIds.includes(book.id));
  const playing = isCurrent && isPlaying;

  const wasReviewed = useRef(reviewed);
  useEffect(() => {
    if (reviewed && !wasReviewed.current) void Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success);
    wasReviewed.current = reviewed;
  }, [reviewed]);

  return (
    <Appear
      delay={300}
      style={{
        position: 'absolute',
        left: 0,
        right: 0,
        bottom: bottomBar,
        paddingHorizontal: Spacing.md,
        paddingTop: Spacing.xs,
        paddingBottom: Spacing.md,
        alignItems: 'center',
        justifyContent: 'center',
      }}>
      <PressableScale
        accessibilityRole="button"
        onPress={() => {
          if (isCurrent) player.resume();
          else player.play(book);
          nav.player();
        }}
        style={{
          flexDirection: 'row',
          alignItems: 'center',
          gap: Spacing.xs,
          height: 48,
          paddingHorizontal: 28,
          borderRadius: 24,
          backgroundColor: colors.primary,
        }}>
        <KitIcon name={playing ? 'icon-pause-solid' : 'icon-play-solid'} size={16} color={colors.primaryForeground} />
        <AppText style={{ fontSize: 14, fontWeight: '500' }} color={colors.primaryForeground}>
          {playing ? 'Now Playing' : 'Listen'}
        </AppText>
      </PressableScale>
      <PressableScale
        accessibilityRole="button"
        accessibilityLabel={reviewed ? 'Review submitted' : 'Write a review'}
        onPress={() => nav.writeReview(book.id)}
        style={{
          position: 'absolute',
          right: Spacing.md,
          top: Spacing.xs,
          width: 48,
          height: 48,
          borderRadius: 24,
          backgroundColor: colors.primary,
          alignItems: 'center',
          justifyContent: 'center',
        }}>
        <KitIcon name={reviewed ? 'checkmark' : 'icon-feather-plus'} size={16} color={colors.primaryForeground} />
      </PressableScale>
    </Appear>
  );
}
