import { nav } from '@/navigation/nav';
import { WrappedScreen } from '@/features/wrapped/WrappedScreen';

export default function Route() {
  return <WrappedScreen onClose={nav.back} />;
}
