import * as Haptics from 'expo-haptics';
import { useState } from 'react';
import { ScrollView, Share, StyleSheet, View } from 'react-native';
import Animated, { LinearTransition } from 'react-native-reanimated';

import type { Book, Review } from '@/core/models';
import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { p3Hex, Radius, Spacing, useColors } from '@/theme';
import { AppText, Avatar, BookCover, Format, KitIcon, KitImage, PressableScale } from '@/ui';

import { charactersFor } from './characters';

/** Section title with a trailing chevron: "Rating & reviews  ›". */
export function SectionTitle({ title, onPress }: { title: string; onPress: () => void }) {
  const colors = useColors();
  return (
    <PressableScale onPress={onPress} pressedScale={0.98} accessibilityRole="button">
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs, paddingHorizontal: Spacing.md, minHeight: 28 }}>
        <AppText style={{ fontSize: 18, fontWeight: '600', flex: 1 }}>{title}</AppText>
        <KitIcon name="chevron.right" size={20} color={colors.foreground} />
      </View>
    </PressableScale>
  );
}

export function Divider() {
  const colors = useColors();
  return <View style={{ height: 0.5, backgroundColor: colors.border }} />;
}

/** Title, author and the rating link under the cover. */
export function BookInfo({ book }: { book: Book }) {
  const colors = useColors();
  const author = repo.author(book.authorId);
  return (
    <View style={{ paddingHorizontal: Spacing.md }}>
      <AppText style={{ fontSize: 18, fontWeight: '500', minHeight: 28, lineHeight: 28 }}>{book.title}</AppText>
      <PressableScale onPress={() => author && nav.author(author.id)} style={{ alignSelf: 'flex-start' }} accessibilityRole="link">
        <AppText style={{ fontSize: 12, lineHeight: 16 }} color={colors.fg(0.6)}>
          {author?.name ?? ''}
        </AppText>
      </PressableScale>
      <PressableScale
        onPress={() => nav.reviews(book.id)}
        accessibilityRole="button"
        style={{ alignSelf: 'flex-start', flexDirection: 'row', alignItems: 'center', gap: 4, paddingTop: Spacing.xs }}>
        <KitIcon name="star.fill" size={12} color={colors.fg(0.7)} />
        <AppText style={{ fontSize: 12 }} color={colors.fg(0.7)}>
          {book.rating.toFixed(1)} ({Format.compact(book.ratingCount)})
        </AppText>
        <KitIcon name="chevron.right" size={12} color={colors.fg(0.7)} />
      </PressableScale>
    </View>
  );
}

/** 2 x 2 grid of key facts on an elevated card. */
export function Facts({ book }: { book: Book }) {
  const colors = useColors();
  const narrator = repo.narrator(book.narratorId);
  return (
    <View
      style={{
        marginHorizontal: Spacing.md,
        padding: Spacing.md,
        minHeight: 120,
        gap: Spacing.lg,
        backgroundColor: colors.elevated,
        borderRadius: Radius.lg,
        borderCurve: 'continuous',
        borderWidth: 0.5,
        borderColor: colors.border,
      }}>
      <View style={{ flexDirection: 'row', gap: Spacing.lg }}>
        <Fact symbol="clock" title="Duration" value={Format.duration(book.durationSeconds)} />
        <Fact symbol="globe" title="Language" value={book.language} />
      </View>
      <View style={{ flexDirection: 'row', gap: Spacing.lg }}>
        <Fact symbol="calendar" title="Released" value={String(book.releaseYear)} />
        <Fact symbol="mic" title="Narrator" value={narrator?.name ?? ''} onPress={narrator ? () => nav.narrator(narrator.id) : undefined} />
      </View>
    </View>
  );
}

function Fact({ symbol, title, value, onPress }: { symbol: string; title: string; value: string; onPress?: () => void }) {
  const colors = useColors();
  const content = (
    <View style={{ flexDirection: 'row', alignItems: 'flex-start', gap: Spacing.xs }}>
      <KitIcon name={symbol} size={16} color={colors.fg(0.8)} />
      <View style={{ flex: 1 }}>
        <AppText style={{ fontSize: 12 }} color={colors.fg(0.6)}>
          {title}
        </AppText>
        <AppText style={{ fontSize: 12, fontWeight: '500' }} color={colors.fg(0.8)} numberOfLines={1}>
          {value}
        </AppText>
      </View>
    </View>
  );
  if (!onPress) return <View style={{ flex: 1 }}>{content}</View>;
  return (
    <PressableScale onPress={onPress} accessibilityRole="button" style={{ flex: 1 }}>
      {content}
    </PressableScale>
  );
}

/** Synopsis that expands with "See more". */
export function Description({ book }: { book: Book }) {
  const colors = useColors();
  const [expanded, setExpanded] = useState(false);
  return (
    <Animated.View layout={LinearTransition.duration(250)} style={{ paddingHorizontal: Spacing.md, gap: Spacing.xs }}>
      <AppText style={{ fontSize: 13, fontWeight: '500' }} color={colors.fg(0.8)}>
        Book Description
      </AppText>
      <AppText style={{ fontSize: 13 }} color={colors.fg(0.7)} numberOfLines={expanded ? undefined : 5}>
        {book.synopsis}
      </AppText>
      <PressableScale onPress={() => setExpanded((v) => !v)} style={{ alignSelf: 'flex-start' }} accessibilityRole="button">
        <AppText style={{ fontSize: 12 }}>{expanded ? 'See less' : 'See more'}</AppText>
      </PressableScale>
    </Animated.View>
  );
}

/** Horizontally scrolling tag capsules. */
export function Tags({ book }: { book: Book }) {
  const colors = useColors();
  return (
    <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: Spacing.md, gap: Spacing.sm }}>
      {book.tags.map((tag) => (
        <View
          key={tag}
          style={{
            paddingHorizontal: Spacing.xs,
            paddingVertical: Spacing.xxs,
            borderRadius: 999,
            borderWidth: 1,
            borderColor: colors.border,
            backgroundColor: colors.isDark ? colors.muted : colors.fg(0.04),
          }}>
          <AppText style={{ fontSize: 12, fontWeight: '500' }}>{tag}</AppText>
        </View>
      ))}
    </ScrollView>
  );
}

/** "Chat with Characters" header, avatar row and the "Talk to a Character" button. */
export function CharactersSection({ book }: { book: Book }) {
  const colors = useColors();
  const characters = charactersFor(book).slice(0, 6);
  const chip = colors.isDark
    ? { fg: '#FFFFFF', bg: p3Hex('#5B3FD0'), border: p3Hex('#7B61E8') }
    : { fg: p3Hex('#4C1D95'), bg: p3Hex('#EDE9FE'), border: p3Hex('#DDD6FE') };
  return (
    <View style={{ gap: Spacing.md }}>
      <PressableScale onPress={() => nav.characters(book.id)} pressedScale={0.98} accessibilityRole="button">
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xs, paddingHorizontal: Spacing.md, minHeight: 28 }}>
          <AppText style={{ fontSize: 18, fontWeight: '600' }}>Chat with Characters</AppText>
          <View
            style={{
              flexDirection: 'row',
              alignItems: 'center',
              gap: Spacing.xxs,
              paddingHorizontal: Spacing.xs,
              paddingVertical: Spacing.xxs,
              borderRadius: 999,
              backgroundColor: chip.bg,
              borderWidth: 1,
              borderColor: chip.border,
            }}>
            <KitIcon name="icon-sparkles" size={14} color={chip.fg} />
            <AppText style={{ fontSize: 12, fontWeight: '500' }} color={chip.fg}>
              AI
            </AppText>
          </View>
          <View style={{ flex: 1 }} />
          <KitIcon name="chevron.right" size={20} color={colors.foreground} />
        </View>
      </PressableScale>

      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: Spacing.md, gap: Spacing.md }}>
        {characters.map((character) => (
          <PressableScale
            key={character.id}
            onPress={() => nav.characterChat(book.id, character.id)}
            accessibilityRole="button"
            accessibilityLabel={`Chat with ${character.name}`}>
            <KitImage name={character.avatarImage} style={{ width: 64, height: 64, borderRadius: 32 }} />
            <View
              pointerEvents="none"
              style={{ position: 'absolute', width: 64, height: 64, borderRadius: 32, borderWidth: 2, borderColor: colors.background }}
            />
          </PressableScale>
        ))}
      </ScrollView>

      <View style={{ alignItems: 'center', gap: Spacing.xs, paddingTop: Spacing.md }}>
        <PressableScale
          onPress={() => nav.characters(book.id)}
          accessibilityRole="button"
          style={{
            flexDirection: 'row',
            alignItems: 'center',
            gap: Spacing.xs,
            height: 40,
            paddingHorizontal: 20,
            borderRadius: 20,
            backgroundColor: colors.primary,
          }}>
          <KitIcon name="icon-messages-square" size={14} color={colors.primaryForeground} />
          <AppText style={{ fontSize: 13, fontWeight: '500' }} color={colors.primaryForeground}>
            Talk to a Character
          </AppText>
        </PressableScale>
        <AppText style={{ fontSize: 11, fontWeight: '500' }} color={colors.fg(0.7)}>
          Chat with iconic characters, brought to life by AI.
        </AppText>
      </View>
    </View>
  );
}

/** "Rating & reviews" with a horizontal row of review cards. */
export function ReviewsSection({ book }: { book: Book }) {
  const reviews = repo.reviewsFor(book.id);
  return (
    <View style={{ gap: Spacing.sm }}>
      <SectionTitle title="Rating & reviews" onPress={() => nav.reviews(book.id)} />
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        contentContainerStyle={{ paddingHorizontal: Spacing.md, gap: Spacing.md, alignItems: 'flex-start' }}>
        {reviews.map((review) => (
          <ReviewCard key={review.id} review={review} book={book} />
        ))}
      </ScrollView>
    </View>
  );
}

const reviewerImages = [1, 2, 3, 4, 5].map((n) => `avatar-person-0${n}`);

function reviewerImage(name: string) {
  let seed = 0;
  for (const ch of name) seed += ch.codePointAt(0) ?? 0;
  return reviewerImages[seed % reviewerImages.length];
}

function ReviewCard({ review, book }: { review: Review; book: Book }) {
  const colors = useColors();
  const [liked, setLiked] = useState(false);
  const [saved, setSaved] = useState(false);
  return (
    <View
      style={{
        width: 330,
        padding: Spacing.md,
        gap: Spacing.xxs,
        backgroundColor: colors.card,
        borderRadius: Radius.md,
        borderCurve: 'continuous',
      }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.sm }}>
        <Avatar image={reviewerImage(review.userName)} size={32} />
        <View style={{ gap: 2 }}>
          <View style={{ flexDirection: 'row', gap: 2 }}>
            {Array.from({ length: review.rating }, (_, i) => (
              <KitIcon key={i} name="star.fill" size={12} color={colors.foreground} />
            ))}
          </View>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
            <AppText style={{ fontSize: 14, fontWeight: '500' }}>{review.userName}</AppText>
            <View style={{ width: 18, height: 18 }}>
              <KitIcon name="icon-badge-check" size={18} color={colors.foreground} style={StyleSheet.absoluteFill} />
              <KitIcon name="icon-badge-check-mark" size={18} color={colors.primaryForeground} style={StyleSheet.absoluteFill} />
            </View>
          </View>
        </View>
      </View>
      <View style={{ paddingLeft: 36, gap: Spacing.md }}>
        <View style={{ paddingTop: Spacing.xs, paddingLeft: Spacing.xs, gap: 16 }}>
          <AppText style={{ fontSize: 13 }} color={colors.fg(0.8)}>
            {review.text}
          </AppText>
          {review.tags.length > 0 ? (
            <AppText style={{ fontSize: 13, fontWeight: '500' }} color={colors.fg(0.8)}>
              {review.tags.map((t) => `#${t}`).join(' ')}
            </AppText>
          ) : null}
        </View>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs, paddingLeft: Spacing.xs }}>
          <ReviewAction icon="icon-message-circle" count={review.comments} onPress={() => nav.reviews(book.id)} label="Comments" />
          <ReviewAction
            icon={liked ? 'icon-heart-filled' : 'icon-heart-small'}
            count={review.likes + (liked ? 1 : 0)}
            tint={liked ? colors.destructive : undefined}
            label="Like"
            onPress={() => {
              setLiked((v) => !v);
              void Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
            }}
          />
          <ReviewAction
            icon={saved ? 'icon-bookmark-filled' : 'icon-bookmark-small'}
            count={Math.floor(review.likes / 6) + (saved ? 1 : 0)}
            label="Save"
            onPress={() => setSaved((v) => !v)}
          />
          <PressableScale
            hitSlop={8}
            accessibilityRole="button"
            accessibilityLabel="Share review"
            onPress={() => {
              void Share.share({ message: `“${review.text}” — ${review.userName} on ${book.title}` });
            }}>
            <KitIcon name="icon-share-small" size={16} color={colors.fg(0.6)} />
          </PressableScale>
        </View>
      </View>
    </View>
  );
}

function ReviewAction({
  icon,
  count,
  tint,
  label,
  onPress,
}: {
  icon: string;
  count: number;
  tint?: string;
  label: string;
  onPress: () => void;
}) {
  const colors = useColors();
  const color = tint ?? colors.fg(0.6);
  return (
    <View style={{ flex: 1, alignItems: 'flex-start' }}>
      <PressableScale onPress={onPress} hitSlop={8} accessibilityRole="button" accessibilityLabel={label}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.xxs }}>
          <KitIcon name={icon} size={16} color={color} />
          <AppText style={{ fontSize: 11, fontWeight: '500', fontVariant: ['tabular-nums'] }} color={color}>
            {count}
          </AppText>
        </View>
      </PressableScale>
    </View>
  );
}

/** "You May Also Like" shelf. */
export function SimilarSection({ book }: { book: Book }) {
  const colors = useColors();
  const others = repo.books.filter((b) => b.id !== book.id);
  return (
    <View style={{ gap: Spacing.sm }}>
      <SectionTitle
        title="You May Also Like"
        onPress={() =>
          nav.bookList(
            'You May Also Like',
            others.map((b) => b.id),
          )
        }
      />
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        contentContainerStyle={{ paddingHorizontal: Spacing.md, gap: Spacing.md, alignItems: 'flex-start' }}>
        {others.map((other) => (
          <PressableScale key={other.id} onPress={() => nav.book(other.id)} accessibilityRole="button" style={{ width: 158, gap: Spacing.xs }}>
            <BookCover book={other} width={158} />
            <View style={{ gap: Spacing.xxs }}>
              <AppText style={{ fontSize: 13, fontWeight: '500' }} numberOfLines={1}>
                {other.title}
              </AppText>
              <AppText style={{ fontSize: 12 }} color={colors.fg(0.6)} numberOfLines={1}>
                {repo.author(other.authorId)?.name ?? ''}
              </AppText>
            </View>
          </PressableScale>
        ))}
      </ScrollView>
    </View>
  );
}
