import { StyleSheet, View } from 'react-native';

import type { Book } from '@/core/models';
import { p3, Spacing, useColors } from '@/theme';
import { AppText, KitIcon, KitImage, RingProgress } from '@/ui';

import { monthLabel } from './models';

const MONTH_COUNT = 4;
const WEEKDAYS = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

/** Vertically stacked months, each with a weekday header and a day grid. */
export function GoalCalendar({ dailyGoal, todayMinutes, books }: { dailyGoal: number; todayMinutes: number; books: Book[] }) {
  const today = new Date();
  return (
    <View style={{ gap: Spacing.lg }}>
      {Array.from({ length: MONTH_COUNT }, (_, offset) => (
        <Month key={offset} offset={offset} today={today} dailyGoal={dailyGoal} todayMinutes={todayMinutes} books={books} />
      ))}
    </View>
  );
}

function Month({
  offset,
  today,
  dailyGoal,
  todayMinutes,
  books,
}: {
  offset: number;
  today: Date;
  dailyGoal: number;
  todayMinutes: number;
  books: Book[];
}) {
  const colors = useColors();
  const first = new Date(today.getFullYear(), today.getMonth() + offset, 1);
  const days = new Date(first.getFullYear(), first.getMonth() + 1, 0).getDate();
  const lead = first.getDay();
  const todayNumber = offset === 0 ? today.getDate() : null;

  /** Fraction of the daily goal listened: sample data for past days, real minutes for today. */
  const progress = (day: number): number => {
    if (todayNumber == null) return 0;
    if (day === todayNumber) return todayMinutes / Math.max(dailyGoal, 1);
    if (day > todayNumber) return 0;
    const bucket = (day * 7 + 3) % 10;
    if (bucket <= 2) return 0;
    if (bucket <= 5) return 0.35 + (bucket - 3) * 0.2;
    return 1;
  };
  const cover = (day: number): string | null => (books.length === 0 ? null : books[(day * 5 + offset) % books.length].coverImage);

  return (
    <View style={{ gap: Spacing.sm }}>
      <AppText variant="xsMedium" color={colors.fg(0.9)}>
        {monthLabel(first)}
      </AppText>
      <View style={{ flexDirection: 'row', flexWrap: 'wrap', rowGap: Spacing.xs }}>
        {WEEKDAYS.map((symbol, i) => (
          <View key={`w${i}`} style={styles.cell}>
            <AppText variant="xs" color={colors.foregroundMuted}>
              {symbol}
            </AppText>
          </View>
        ))}
        {Array.from({ length: lead }, (_, i) => (
          <View key={`b${i}`} style={[styles.cell, { height: 40 }]} />
        ))}
        {Array.from({ length: days }, (_, i) => (
          <View key={`d${i + 1}`} style={styles.cell}>
            <DayCell day={i + 1} progress={progress(i + 1)} cover={cover(i + 1)} isToday={i + 1 === todayNumber} />
          </View>
        ))}
      </View>
    </View>
  );
}

/** One calendar day: plain number, or a cover thumbnail with a progress ring. */
function DayCell({ day, progress, cover, isToday }: { day: number; progress: number; cover: string | null; isToday: boolean }) {
  const colors = useColors();
  const gold = colors.isDark ? p3(0.98, 0.75, 0.14) : p3(0.92, 0.65, 0.02);
  const done = progress >= 1;
  const covered = !isToday && progress > 0 && cover != null;
  return (
    <View style={{ width: 36, height: 40, alignItems: 'center', justifyContent: 'center' }}>
      {isToday ? (
        <>
          <View style={[StyleSheet.absoluteFill, { top: 2, bottom: 2, borderRadius: 18, backgroundColor: gold, opacity: 0.18 }]} />
          <View style={{ position: 'absolute', width: 36, height: 36, borderRadius: 18, borderWidth: 2, borderColor: gold }} />
        </>
      ) : null}
      {covered ? (
        <>
          <View style={{ width: 34, height: 34, borderRadius: 17, overflow: 'hidden' }}>
            <KitImage name={cover} style={{ width: 34, height: 34 }} />
            <View style={[StyleSheet.absoluteFill, { backgroundColor: `rgba(0,0,0,${done ? 0.55 : 0.35})` }]} />
          </View>
          {done ? (
            <View style={{ position: 'absolute', width: 36, height: 36, borderRadius: 18, borderWidth: 2, borderColor: colors.fg(0.25) }} />
          ) : (
            <View style={{ position: 'absolute' }}>
              <RingProgress progress={progress} size={36} stroke={2} color={colors.foreground} track={colors.fg(0.25)} />
            </View>
          )}
        </>
      ) : null}
      {done && !isToday ? (
        <View style={{ position: 'absolute' }}>
          <KitIcon name="checkmark" size={12} color="#FFFFFF" />
        </View>
      ) : (
        <AppText variant="xs" color={covered ? '#FFFFFF' : colors.fg(0.7)} style={{ position: 'absolute' }}>
          {day}
        </AppText>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  cell: { width: `${100 / 7}%`, alignItems: 'center', justifyContent: 'center', minHeight: 20 },
});
