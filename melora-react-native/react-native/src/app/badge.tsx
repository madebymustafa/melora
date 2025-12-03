import { nav } from '@/navigation/nav';
import { BadgeUnlockedScreen } from '@/features/profile/BadgeUnlockedScreen';

export default function Route() {
  return <BadgeUnlockedScreen onClose={nav.back} />;
}
