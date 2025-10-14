import Storage from 'expo-sqlite/kv-store';
import { useCallback, useSyncExternalStore } from 'react';

/**
 * Small persistent key-value store (SQLite backed, synchronous reads), the
 * equivalent of `@AppStorage` / `SharedPreferences`.
 *
 * ```tsx
 * const [skipForward, setSkipForward] = useStoredState('playback.skipForward', 15);
 * ```
 */
const listeners = new Map<string, Set<() => void>>();
const cache = new Map<string, unknown>();

export function readStored<T>(key: string, fallback: T): T {
  if (cache.has(key)) return cache.get(key) as T;
  let value = fallback;
  try {
    const raw = Storage.getItemSync(key);
    if (raw != null) value = JSON.parse(raw) as T;
  } catch {
    // Keep the fallback.
  }
  cache.set(key, value);
  return value;
}

export function writeStored<T>(key: string, value: T) {
  cache.set(key, value);
  try {
    Storage.setItemSync(key, JSON.stringify(value));
  } catch {
    // Storage is best effort for this mock app.
  }
  listeners.get(key)?.forEach((l) => l());
}

export function useStoredState<T>(key: string, fallback: T): [T, (value: T) => void] {
  const subscribe = useCallback(
    (cb: () => void) => {
      const set = listeners.get(key) ?? new Set();
      set.add(cb);
      listeners.set(key, set);
      return () => set.delete(cb);
    },
    [key],
  );
  const value = useSyncExternalStore(subscribe, () => readStored(key, fallback));
  const set = useCallback((v: T) => writeStored(key, v), [key]);
  return [value, set];
}
