import { PublicProfileScreen } from './PublicProfileScreen';
import { ListenTogetherFlow } from './ListenTogetherFlow';

export type ListenTogetherScreenProps = Record<string, never>;

/**
 * Entry screen for shared listening: a profile behind the book sheet, then a
 * live session driving the app's player.
 */
export function ListenTogetherScreen(_props: ListenTogetherScreenProps) {
  return (
    <ListenTogetherFlow
      chrome="native"
      backdrop={(openSheet) => <PublicProfileScreen userId="enzo" onListenTogether={openSheet} />}
    />
  );
}
