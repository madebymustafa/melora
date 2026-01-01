import * as Haptics from 'expo-haptics';
import { StatusBar } from 'expo-status-bar';
import { useEffect, useState } from 'react';
import { Platform, ScrollView, StyleSheet, Text, View } from 'react-native';
import Animated, { useAnimatedStyle, useSharedValue, withSpring } from 'react-native-reanimated';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { useAppState } from '@/core/appState';
import { Spacing } from '@/theme';
import { Appear, KitIcon, KitImage, Motion, PressableScale } from '@/ui';

import { PremiumPalette as P } from './premiumPalette';

export type GetPremiumScreenProps = { onPurchase: () => void; onClose: () => void };

type PlanId = 'yearly' | 'monthly' | 'lifetime';

type Plan = { id: PlanId; title: string; details: string[]; price: string; originalPrice?: string };

/** Subscription options. Mock data only. */
const plans: Plan[] = [
  { id: 'yearly', title: 'Yearly', details: ['Share with friends & family'], price: '$29.99 / year', originalPrice: '$59.99 / year' },
  { id: 'monthly', title: 'Monthly', details: ['Individual plan only'], price: '$4.99 / month' },
  {
    id: 'lifetime',
    title: 'Lifetime',
    details: ['One-time payment', 'Share with friends & family', 'Pay once, use forever'],
    price: '$199',
  },
];

/**
 * Plan picker. The pay button marks the account as premium (mock purchase) and
 * calls `onPurchase`; connect it to StoreKit / Google Play Billing in your own app.
 */
export function GetPremiumScreen({ onPurchase, onClose }: GetPremiumScreenProps) {
  const insets = useSafeAreaInsets();
  const setPremium = useAppState((s) => s.setPremium);
  const [selected, setSelected] = useState<PlanId>('yearly');
  const bottom = Platform.OS === 'android' ? insets.bottom + Spacing.md : Spacing.md;

  const select = (id: PlanId) => {
    if (id !== selected) Haptics.selectionAsync().catch(() => {});
    setSelected(id);
  };

  const pay = () => {
    Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => {});
    setPremium(true);
    onPurchase();
  };

  return (
    <View style={[styles.screen, { backgroundColor: P.screen }]}>
      <StatusBar style="light" />
      <ScrollView
        alwaysBounceVertical={false}
        showsVerticalScrollIndicator={false}
        contentContainerStyle={[styles.content, { paddingTop: insets.top + 56, paddingBottom: bottom + 48 + Spacing.md }]}>
        <Appear style={styles.header}>
          <PressableScale onPress={onClose} accessibilityRole="button" accessibilityLabel="Close" style={[styles.close, { backgroundColor: P.muted }]}>
            <KitIcon name="xmark" size={14} color={P.foreground} />
          </PressableScale>
        </Appear>

        {/* 100 pt glass logo disc; the bitmap includes its soft drop shadow (24 pt on each side). */}
        <Appear delay={50} scale={0.8} style={styles.logo}>
          <KitImage name="premium-logo" style={styles.logoImage} contentFit="fill" />
        </Appear>

        <Appear delay={120} style={{ gap: Spacing.xs, alignItems: 'center' }}>
          <Text style={[styles.title, { color: P.fg(0.9) }]}>Choose the plan that fits you best</Text>
          <Text style={[styles.subtitle, { color: P.fg(0.7) }]}>Switch or cancel anytime, no commitment</Text>
        </Appear>

        <View>
          <View style={{ gap: Spacing.md }}>
            {plans.map((plan, index) => (
              <Appear key={plan.id} delay={200 + index * Motion.stagger}>
                <PlanCard plan={plan} selected={selected === plan.id} onPress={() => select(plan.id)} />
              </Appear>
            ))}
          </View>
          <Appear delay={400} spring={Motion.pop} style={styles.discountWrap}>
            <View style={[styles.discount, { backgroundColor: P.discountFill }]}>
              <KitIcon name="gift" size={14} color={P.discountText} />
              <Text style={{ fontSize: 12, color: P.discountText }}>For you 50% OFF</Text>
            </View>
          </Appear>
        </View>
      </ScrollView>

      <Appear delay={500} scale={0.96} offset={30} style={[styles.payWrap, { bottom }]}>
        <PressableScale onPress={pay} accessibilityRole="button" accessibilityLabel="Pay" style={[styles.pay, { backgroundColor: P.primary }]}>
          {Platform.OS === 'ios' ? <KitIcon name="apple.logo" size={16} color={P.primaryForeground} /> : null}
          <Text style={[styles.payLabel, { color: P.primaryForeground }]}>Pay</Text>
        </PressableScale>
      </Appear>
    </View>
  );
}

function PlanCard({ plan, selected, onPress }: { plan: Plan; selected: boolean; onPress: () => void }) {
  return (
    <PressableScale
      onPress={onPress}
      accessibilityRole="button"
      accessibilityState={{ selected }}
      style={[styles.card, { backgroundColor: P.elevated, borderColor: P.border }]}>
      <View style={{ flex: 1, gap: Spacing.xs }}>
        <Text style={[styles.planTitle, { color: P.foreground }]}>{plan.title}</Text>
        {plan.details.map((line) => (
          <Text key={line} style={[styles.planDetail, { color: P.fg(0.8) }]}>
            {line}
          </Text>
        ))}
        <View style={styles.priceRow}>
          <Text style={[styles.price, { color: P.fg(0.9) }]}>{plan.price}</Text>
          {plan.originalPrice ? <Text style={[styles.original, { color: P.fg(0.5) }]}>{plan.originalPrice}</Text> : null}
        </View>
      </View>
      <Check selected={selected} />
    </PressableScale>
  );
}

/** Selection indicator: filled circle with a check when selected. */
function Check({ selected }: { selected: boolean }) {
  const p = useSharedValue(selected ? 1 : 0);
  useEffect(() => {
    p.value = withSpring(selected ? 1 : 0, Motion.spring);
  }, [selected, p]);
  const fill = useAnimatedStyle(() => ({ opacity: Math.min(1, Math.max(0, p.value)) }));
  const mark = useAnimatedStyle(() => ({
    opacity: Math.min(1, Math.max(0, p.value)),
    transform: [{ scale: 0.2 + 0.8 * p.value }],
  }));
  return (
    <View style={[styles.check, { backgroundColor: P.background, borderColor: P.border }]}>
      <Animated.View style={[styles.checkFill, { backgroundColor: P.primary }, fill]} />
      <Animated.View style={mark}>
        <KitIcon name="checkmark" size={14} color={P.primaryForeground} />
      </Animated.View>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1 },
  content: { paddingHorizontal: Spacing.md, gap: 28, alignItems: 'stretch' },
  header: { height: 40, flexDirection: 'row', justifyContent: 'flex-end' },
  close: { width: 40, height: 40, borderRadius: 20, alignItems: 'center', justifyContent: 'center' },
  logo: { width: 100, height: 120, alignSelf: 'center', alignItems: 'center', overflow: 'visible' },
  logoImage: { width: 148, height: 148, position: 'absolute', top: 0, left: -24 },
  title: { fontSize: 18, fontWeight: '600', textAlign: 'center' },
  subtitle: { fontSize: 14, textAlign: 'center' },
  discountWrap: { position: 'absolute', top: -12, left: 0, right: 0, alignItems: 'center' },
  discount: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 4,
    paddingHorizontal: 10,
    paddingVertical: 4,
    borderRadius: 999,
  },
  card: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: Spacing.md,
    paddingLeft: 20,
    paddingRight: Spacing.md,
    paddingVertical: Spacing.md,
    borderRadius: 28,
    borderCurve: 'continuous',
    borderWidth: 0.5,
  },
  planTitle: { fontSize: 16, fontWeight: '500', lineHeight: 24 },
  planDetail: { fontSize: 13, lineHeight: 16 },
  priceRow: { flexDirection: 'row', alignItems: 'center', gap: Spacing.xs, height: 20 },
  price: { fontSize: 14, fontWeight: '600' },
  original: { fontSize: 13, fontWeight: '600' },
  check: {
    width: 24,
    height: 24,
    borderRadius: 12,
    borderWidth: 1,
    alignItems: 'center',
    justifyContent: 'center',
    overflow: 'hidden',
  },
  checkFill: { position: 'absolute', top: -1, left: -1, right: -1, bottom: -1, borderRadius: 12 },
  payWrap: { position: 'absolute', left: Spacing.md, right: Spacing.md },
  pay: { height: 48, borderRadius: 24, flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: Spacing.xs },
  payLabel: { fontSize: 14, fontWeight: '500' },
});
