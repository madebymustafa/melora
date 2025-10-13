import { nav } from '@/navigation/nav';
import { PlayerScreen } from '@/features/player/PlayerScreen';

export default function Route() {
  return <PlayerScreen onClose={nav.back} />;
}
