import { router, useLocalSearchParams, type Href } from 'expo-router';
import { useEffect } from 'react';

import { devEntries } from '@/dev/entries';
import { Placeholder } from '@/ui/Placeholder';

/** Opens one gallery screen by id (`audiobook://dev/<id>`). */
export default function DevScreen() {
  const { id } = useLocalSearchParams<{ id: string }>();
  const entry = devEntries.find((e) => e.id === id);

  useEffect(() => {
    if (entry?.href) {
      entry.prepare?.();
      router.replace(entry.href as Href);
    } else {
      entry?.prepare?.();
    }
  }, [entry]);

  if (!entry) return <Placeholder title={`Unknown screen "${id}"`} />;
  if (entry.href) return null;
  return <>{entry.render?.()}</>;
}
