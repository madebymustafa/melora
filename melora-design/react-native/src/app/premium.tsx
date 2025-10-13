import { router } from 'expo-router';

import { nav } from '@/navigation/nav';
import { GetPremiumScreen } from '@/features/premium/GetPremiumScreen';

export default function Route() {
  return <GetPremiumScreen onPurchase={() => router.replace('/purchase-success')} onClose={nav.back} />;
}
