import { nav } from '@/navigation/nav';
import { PurchaseSuccessScreen } from '@/features/premium/PurchaseSuccessScreen';

export default function Route() {
  return <PurchaseSuccessScreen onClose={nav.back} />;
}
