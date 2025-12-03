import { nav } from '@/navigation/nav';
import { AppRatingScreen } from '@/features/reviews/AppRatingScreen';

export default function Route() {
  return <AppRatingScreen onClose={nav.back} />;
}
