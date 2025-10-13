import { nav } from '@/navigation/nav';
import { NotificationsScreen } from '@/features/home/NotificationsScreen';

export default function Route() {
  return <NotificationsScreen onClose={nav.back} />;
}
