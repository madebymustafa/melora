import { nav } from '@/navigation/nav';
import { FeedbackScreen } from '@/features/account/FeedbackScreen';

export default function Route() {
  return <FeedbackScreen onClose={nav.back} />;
}
