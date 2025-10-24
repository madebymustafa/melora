import { LinearGradient } from 'expo-linear-gradient';
import { useEffect } from 'react';
import { View } from 'react-native';
import Animated, { useAnimatedStyle, useReducedMotion, useSharedValue, withDelay, withSpring } from 'react-native-reanimated';
import Svg, { Circle } from 'react-native-svg';

import type { Book } from '@/core/models';
import { repo } from '@/core/repository';
import { nav } from '@/navigation/nav';
import { p3, Radius, Spacing, useColors } from '@/theme';
import { AnimatedLaurel, AppText, BookCover, KitIcon, KitImage, PressableScale } from '@/ui';

import { ArtTile, authorName, HomeSectionHeader } from './components';
import { editorsPickAllIds, homeCategoryCrops, weekGoalProgress, weekGoalTodayIndex } from './homeData';

// MARK: Week goals

const weekdayLetters = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

function dateFor(index: number): Date {
  const d = new Date();
  d.setDate(d.getDate() + index - weekGoalTodayIndex);
  return d;
}

/** Seven day items: weekday letter above a 36 pt day circle with a progress ring. */
export function WeekGoals({ books }: { books: Book[] }) {
  const colors = useColors();
  return (
    <View
      style={{
        flexDirection: 'row',
        justifyContent: 'space-between',
        paddingHorizontal: Spacing.md + 4,
        paddingVertical: Spacing.xs,
      }}>
      {weekGoalProgress.map((value, index) => {
        const date = dateFor(index);
        return (
          <View key={index} style={{ alignItems: 'center', gap: Spacing.sm }}>
            <AppText style={{ fontSize: 12, fontWeight: '500', lineHeight: 16 }} color={colors.fg(0.5)}>
              {weekdayLetters[date.getDay()]}
            </AppText>
            <View style={{ width: 36, height: 36, alignItems: 'center', justifyContent: 'center' }}>
              {value > 0 && books.length > 0 ? (
                <KitImage
                  name={books[index % books.length].coverImage}
                  style={{ position: 'absolute', width: 36, height: 36, borderRadius: 18, opacity: 0.4 }}
                />
              ) : (
                <View style={{ position: 'absolute', width: 36, height: 36, borderRadius: 18, backgroundColor: colors.card }} />
              )}
              {value >= 1 ? (
                <KitIcon name="checkmark" size={16} color={colors.foreground} />
              ) : (
                <AppText style={{ fontSize: 13, fontWeight: '500' }} color={colors.fg(0.6)}>
                  {date.getDate()}
                </AppText>
              )}
              <DayRing value={value} />
            </View>
          </View>
        );
      })}
    </View>
  );
}

function DayRing({ value }: { value: number }) {
  const colors = useColors();
  const size = 44;
  const stroke = 1.5;
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  return (
    <Svg width={size} height={size} style={{ position: 'absolute', left: -4, top: -4, transform: [{ rotate: '-90deg' }] }} pointerEvents="none">
      <Circle cx={size / 2} cy={size / 2} r={r} stroke={colors.fg(0.15)} strokeWidth={stroke} fill="none" />
      {value > 0 ? (
        <Circle
          cx={size / 2}
          cy={size / 2}
          r={r - 0.75}
          stroke={colors.foreground}
          strokeWidth={stroke}
          strokeLinecap="round"
          fill="none"
          strokeDasharray={`${c} ${c}`}
          strokeDashoffset={c * (1 - Math.min(1, value))}
        />
      ) : null}
    </Svg>
  );
}

// MARK: Editor's pick

/** Laurel-framed card with three picks and a "Show All" link. */
export function EditorsPickCard({ books }: { books: Book[] }) {
  const colors = useColors();
  return (
    <View
      style={{
        padding: Spacing.md,
        gap: Spacing.lg,
        backgroundColor: colors.elevated,
        borderRadius: Radius.lg,
        borderCurve: 'continuous',
        borderWidth: 0.5,
        borderColor: colors.border,
      }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: Spacing.md }}>
        <AnimatedLaurel side="leading" height={68.4} delay={250} />
        <View style={{ alignItems: 'center', gap: 4 }}>
          <AppText style={{ fontSize: 16, fontWeight: '500' }} color={colors.fg(0.9)}>
            Editor&apos;s Pick
          </AppText>
          <AppText style={{ fontSize: 12, textAlign: 'center' }} color={colors.fg(0.7)}>
            {'Peaceful, immersive stories for\nyour quiet time.'}
          </AppText>
        </View>
        <AnimatedLaurel side="trailing" height={68.4} delay={250} />
      </View>

      <View style={{ gap: 10 }}>
        {books.map((book) => (
          <View key={book.id} style={{ gap: 10 }}>
            <PressableScale onPress={() => nav.book(book.id)} pressedScale={0.98} accessibilityRole="button">
              <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.md }}>
                <BookCover book={book} width={44} cornerRadius={Radius.sm} />
                <View style={{ flex: 1, gap: 4 }}>
                  <AppText style={{ fontSize: 13, fontWeight: '500' }} numberOfLines={1}>
                    {book.title}
                  </AppText>
                  <AppText style={{ fontSize: 13 }} color={colors.fg(0.7)} numberOfLines={1}>
                    {authorName(book)}
                  </AppText>
                </View>
              </View>
            </PressableScale>
            <View style={{ height: 0.5, backgroundColor: colors.border, marginLeft: 60 }} />
          </View>
        ))}
        <PressableScale onPress={() => nav.bookList("Editor's Pick", editorsPickAllIds)} accessibilityRole="button">
          <AppText style={{ fontSize: 13, lineHeight: 16, textAlign: 'center', paddingTop: Spacing.xs }} color={colors.fg(0.7)}>
            Show All
          </AppText>
        </PressableScale>
      </View>
    </View>
  );
}

// MARK: Wrapped banner

/** Entry card for the yearly Wrapped story, styled like its first slide. */
export function WrappedBanner({ books }: { books: Book[] }) {
  const teal = p3(0.05, 0.47, 0.42);
  const tealSoft = p3(0.05, 0.47, 0.42, 0.82);
  const yellow = p3(1.0, 0.86, 0.25);
  return (
    <PressableScale onPress={nav.wrapped} accessibilityRole="button" accessibilityLabel="Open your listening Wrapped">
      <LinearGradient
        colors={[teal, tealSoft]}
        start={{ x: 0, y: 0 }}
        end={{ x: 1, y: 1 }}
        style={{
          height: 112,
          padding: Spacing.md,
          borderRadius: Radius.lg,
          borderCurve: 'continuous',
          flexDirection: 'row',
          alignItems: 'center',
          gap: Spacing.md,
        }}>
        <View style={{ flex: 1, gap: 2 }}>
          <AppText style={{ fontSize: 34, fontWeight: '800' }} color={yellow}>
            {String(new Date().getFullYear())}
          </AppText>
          <AppText style={{ fontSize: 22, fontWeight: '300' }} color={yellow}>
            wrapped
          </AppText>
          <AppText variant="smMedium" color="#FFFFFF" style={{ paddingTop: Spacing.xxs }}>
            A Year of Listening
          </AppText>
        </View>
        {/* Fanned covers that rise into place one after another. */}
        <View style={{ width: 130, height: 80, marginRight: Spacing.xs, alignItems: 'center', justifyContent: 'center' }}>
          {books.map((book, index) => (
            <RisingCover key={book.id} book={book} index={index} />
          ))}
        </View>
      </LinearGradient>
    </PressableScale>
  );
}

function RisingCover({ book, index }: { book: Book; index: number }) {
  const reduce = useReducedMotion();
  const shown = useSharedValue(reduce ? 1 : 0);
  useEffect(() => {
    if (reduce) return;
    shown.value = withDelay(150 + index * 120, withSpring(1, { duration: 600, dampingRatio: 0.75 }));
  }, [index, reduce, shown]);
  const baseY = index === 1 ? -6 : 4;
  const style = useAnimatedStyle(() => ({
    opacity: Math.min(1, shown.value),
    transform: [
      { translateX: (index - 1) * 26 },
      { translateY: baseY + (1 - shown.value) * 36 },
      { rotate: `${(index - 1) * 10}deg` },
    ],
  }));
  return (
    <Animated.View
      style={[
        {
          position: 'absolute',
          shadowColor: '#000',
          shadowOpacity: 0.3,
          shadowRadius: 6,
          shadowOffset: { width: 0, height: 4 },
          elevation: 4,
          borderRadius: 6,
        },
        style,
      ]}>
      <BookCover book={book} width={58} cornerRadius={6} />
    </Animated.View>
  );
}

// MARK: Categories

/** Two-column grid of category chips with a faint art texture behind each name. */
export function CategoryGrid({ names }: { names: string[] }) {
  const rows: string[][] = [];
  for (let i = 0; i < names.length; i += 2) rows.push(names.slice(i, i + 2));
  return (
    <View style={{ gap: Spacing.sm, paddingHorizontal: Spacing.md }}>
      <HomeSectionHeader title="Categories" onPress={nav.categories} />
      <View style={{ gap: 10 }}>
        {rows.map((row, r) => (
          <View key={r} style={{ flexDirection: 'row', gap: 10 }}>
            {row.map((name, c) => {
              const index = r * 2 + c;
              const category = repo.categories.find((cat) => cat.name === name);
              return (
                <ArtTile
                  key={name}
                  name={name}
                  crop={homeCategoryCrops[index % homeCategoryCrops.length]}
                  onPress={() => (category ? nav.category(category.id) : nav.categories())}
                />
              );
            })}
          </View>
        ))}
      </View>
    </View>
  );
}

