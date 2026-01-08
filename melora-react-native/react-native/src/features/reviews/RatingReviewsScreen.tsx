import * as Haptics from 'expo-haptics';
import { useEffect, useMemo, useState } from 'react';
import { Modal, Platform, Share, StyleSheet, View } from 'react-native';
import Animated, { FadeIn, FadeOut, LinearTransition } from 'react-native-reanimated';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import Svg, { Defs, Ellipse, RadialGradient, Stop } from 'react-native-svg';
import { LinearGradient } from 'expo-linear-gradient';

import type { Book, Review } from '@/core/models';
import { repo } from '@/core/repository';
import { Appear, AppText, KitIcon, Motion, PressableScale, ProgressBar, ScreenHeader, ScreenScroll, useBottomBarInset } from '@/ui';
import { Radius, Spacing, useColors } from '@/theme';

import { compactCount, PersonVerifiedBadge, PillButton, ReviewAvatar, StarRatingDisplay } from './components';
import { SortMenu } from './SortMenu';
import { WriteReviewFlow } from './WriteReviewFlow';

export type RatingReviewsScreenProps = { bookId: string };

const sorts = ['Most Recent', 'Most Liked'];

/** "Rating & Reviews": average score, tag bars and the review list. Submitted reviews stay in local state. */
export function RatingReviewsScreen({ bookId }: RatingReviewsScreenProps) {
  const colors = useColors();
  const bottomBar = useBottomBarInset(0);
  const book = repo.book(bookId) ?? repo.books[0];
  const [submitted, setSubmitted] = useState<Review[]>([]);
  const [likedIds, setLikedIds] = useState<Set<string>>(new Set());
  const [savedIds, setSavedIds] = useState<Set<string>>(new Set());
  const [sort, setSort] = useState(0);
  const [showWrite, setShowWrite] = useState(false);

  const allReviews = useMemo(() => (book ? [...submitted, ...repo.reviewsFor(book.id)] : []), [book, submitted]);
  const visible = useMemo(() => (sort === 1 ? [...allReviews].sort((a, b) => b.likes - a.likes) : allReviews), [allReviews, sort]);

  if (!book) return null;

  const toggle = (set: Set<string>, id: string) => {
    const next = new Set(set);
    if (next.has(id)) next.delete(id);
    else next.add(id);
    return next;
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.background }}>
      <ScreenHeader title={book.title} right={<SortMenu options={sorts} selectedIndex={sort} onChange={setSort} />} />
      <ScreenScroll contentContainerStyle={{ paddingHorizontal: Spacing.md, paddingTop: Spacing.xs, paddingBottom: 110, gap: Spacing.lg }}>
        <Appear>
          <RatingSummaryCard book={book} reviews={allReviews} />
        </Appear>

        <Animated.View key={sort} entering={FadeIn.duration(200)} style={{ paddingTop: Spacing.xs }}>
          <AppText variant="lgMedium">{sorts[sort]}</AppText>
        </Animated.View>

        <View style={{ gap: Spacing.md }}>
          {visible.map((review) => (
            <Animated.View key={review.id} layout={LinearTransition.springify().duration(Motion.spring.duration)} entering={FadeIn} exiting={FadeOut}>
              <ReviewCard
                review={review}
                isLiked={likedIds.has(review.id)}
                isSaved={savedIds.has(review.id)}
                onLike={() => setLikedIds((s) => toggle(s, review.id))}
                onSave={() => setSavedIds((s) => toggle(s, review.id))}
                onComment={() => setShowWrite(true)}
              />
            </Animated.View>
          ))}
        </View>
      </ScreenScroll>

      <Appear
        delay={400}
        style={{ position: 'absolute', left: 0, right: 0, alignItems: 'center', bottom: Spacing.sm + bottomBar }}>
        <PillButton title="Write Review" icon="icon-feather-plus" height={48} onPress={() => setShowWrite(true)} />
      </Appear>

      <Modal
        visible={showWrite}
        animationType="slide"
        presentationStyle={Platform.OS === 'ios' ? 'pageSheet' : 'fullScreen'}
        onRequestClose={() => setShowWrite(false)}>
        <SafeAreaProvider>
          <WriteReviewFlow
            bookId={book.id}
            onSubmit={(review) => setSubmitted((list) => [review, ...list])}
            onFinish={() => setShowWrite(false)}
          />
        </SafeAreaProvider>
      </Modal>
    </View>
  );
}

// MARK: Summary card

/** Bar lengths from the design, applied in rank order. */
const barFractions = [0.73, 0.55, 0.35];

function humanize(tag: string) {
  return tag.replace(/(?!^)([A-Z])/g, ' $1');
}

function RatingSummaryCard({ book, reviews }: { book: Book; reviews: Review[] }) {
  const colors = useColors();
  const [progress, setProgress] = useState([0, 0, 0]);

  const topTags = useMemo(() => {
    const counts = new Map<string, number>();
    for (const tag of reviews.flatMap((r) => r.tags)) counts.set(tag, (counts.get(tag) ?? 0) + 1);
    return [...counts.entries()]
      .sort((a, b) => (a[1] === b[1] ? a[0].localeCompare(b[0]) : b[1] - a[1]))
      .slice(0, 3)
      .map(([tag]) => humanize(tag));
  }, [reviews]);

  useEffect(() => {
    const timers = barFractions.map((f, i) =>
      setTimeout(() => setProgress((p) => p.map((v, j) => (j === i ? f : v))), 200 + i * Motion.stagger),
    );
    return () => timers.forEach(clearTimeout);
  }, []);

  return (
    <View style={[styles.card, { backgroundColor: colors.elevated, borderColor: colors.border, gap: Spacing.md }]}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm }}>
        <RatingBadge rating={book.rating} />
        <View style={{ gap: 2 }}>
          <StarRatingDisplay rating={book.rating} size={16} spacing={2} />
          <AppText variant="xs" color={colors.fg(0.8)}>
            Based on {compactCount(book.ratingCount)} ratings
          </AppText>
        </View>
      </View>
      <View style={{ gap: Spacing.md }}>
        {topTags.map((tag, i) => (
          <View key={tag} style={{ gap: 10 }}>
            <AppText variant="xs" color={colors.fg(0.8)}>
              {tag}
            </AppText>
            <ProgressBar progress={progress[i] ?? 0} tint={colors.primary} />
          </View>
        ))}
      </View>
    </View>
  );
}

/** 68 pt disc with soft colored glows and the average score in an inner circle. */
function RatingBadge({ rating }: { rating: number }) {
  const colors = useColors();
  const glows = [
    { color: '#FF1B58', opacity: 0.4, x: 2, y: 1.5 },
    { color: '#AF3EFF', opacity: 0.3, x: -18, y: 31.5 },
    { color: '#D52062', opacity: 0.3, x: -58, y: -32.5 },
  ];
  return (
    <View
      accessibilityLabel={`Average rating ${rating.toFixed(1)}`}
      style={{ width: 68, height: 68, borderRadius: 34, overflow: 'hidden', backgroundColor: 'rgba(255,255,255,0.1)', alignItems: 'center', justifyContent: 'center' }}>
      <Svg width={68} height={68} style={StyleSheet.absoluteFill}>
        <Defs>
          {glows.map((g, i) => (
            <RadialGradient key={i} id={`glow${i}`} cx="50%" cy="50%" rx="50%" ry="50%">
              <Stop offset="0" stopColor={g.color} stopOpacity={g.opacity} />
              <Stop offset="0.55" stopColor={g.color} stopOpacity={g.opacity * 0.8} />
              <Stop offset="1" stopColor={g.color} stopOpacity={0} />
            </RadialGradient>
          ))}
        </Defs>
        {glows.map((g, i) => (
          <Ellipse key={i} cx={g.x + 57.8} cy={g.y + 47.5} rx={57.8 + 17} ry={47.5 + 17} fill={`url(#glow${i})`} />
        ))}
      </Svg>
      <LinearGradient
        colors={[colors.elevated, colors.layout]}
        style={{ width: 50, height: 50, borderRadius: 25, alignItems: 'center', justifyContent: 'center' }}>
        <AppText variant="xl">{rating.toFixed(1)}</AppText>
      </LinearGradient>
    </View>
  );
}

// MARK: Review card

function ReviewCard({
  review,
  isLiked,
  isSaved,
  onLike,
  onSave,
  onComment,
}: {
  review: Review;
  isLiked: boolean;
  isSaved: boolean;
  onLike: () => void;
  onSave: () => void;
  onComment: () => void;
}) {
  const colors = useColors();
  let seed = 0;
  for (const ch of review.id) seed += ch.codePointAt(0) ?? 0;
  const baseSaves = seed % 3;
  const muted = colors.fg(0.7);

  return (
    <View style={[styles.card, { backgroundColor: colors.elevated, borderColor: colors.border, gap: Spacing.md + Spacing.xxs }]}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm }}>
        <ReviewAvatar name={review.userName} size={32} />
        <View style={{ gap: 2 }}>
          <StarRatingDisplay rating={review.rating} size={12} />
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
            <AppText variant="baseMedium">{review.userName}</AppText>
            <PersonVerifiedBadge />
          </View>
        </View>
      </View>

      <View style={{ paddingLeft: 44, gap: Spacing.md }}>
        <View style={{ gap: Spacing.sm }}>
          <AppText variant="sm" color={colors.fg(0.9)}>
            {review.text}
          </AppText>
          {review.tags.length > 0 ? (
            <AppText variant="sm" color={colors.fg(0.9)}>
              {review.tags.map((t) => `#${t}`).join(' ')}
            </AppText>
          ) : null}
        </View>
        <View style={{ flexDirection: 'row', alignItems: 'center', paddingLeft: Spacing.xs }}>
          <ActionItem icon="icon-chat" count={review.comments} tint={muted} label="Comment" onPress={onComment} />
          <ActionItem
            icon={isLiked ? 'icon-heart-filled' : 'icon-heart'}
            count={review.likes + (isLiked ? 1 : 0)}
            tint={isLiked ? colors.destructive : muted}
            label={isLiked ? 'Unlike' : 'Like'}
            onPress={() => {
              Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light).catch(() => {});
              onLike();
            }}
          />
          <ActionItem
            icon={isSaved ? 'icon-bookmark-filled' : 'icon-bookmark'}
            count={baseSaves + (isSaved ? 1 : 0)}
            tint={muted}
            label={isSaved ? 'Remove bookmark' : 'Bookmark'}
            onPress={onSave}
          />
          <PressableScale
            onPress={() => Share.share({ message: review.text }).catch(() => {})}
            hitSlop={8}
            accessibilityLabel="Share review">
            <KitIcon name="icon-share" size={16} color={muted} />
          </PressableScale>
        </View>
      </View>
    </View>
  );
}

function ActionItem({ icon, count, tint, label, onPress }: { icon: string; count: number; tint: string; label: string; onPress: () => void }) {
  return (
    <View style={{ flex: 1, alignItems: 'flex-start' }}>
      <PressableScale onPress={onPress} hitSlop={8} accessibilityRole="button" accessibilityLabel={label} style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
        <KitIcon name={icon} size={16} color={tint} />
        <Animated.View key={count} entering={FadeIn.duration(150)}>
          <AppText variant="xs" color={tint} style={{ fontVariant: ['tabular-nums'] }}>
            {count}
          </AppText>
        </Animated.View>
      </PressableScale>
    </View>
  );
}

const styles = StyleSheet.create({
  card: {
    padding: Spacing.md,
    borderRadius: Radius.lg,
    borderCurve: 'continuous',
    borderWidth: 0.5,
    width: '100%',
  },
});
