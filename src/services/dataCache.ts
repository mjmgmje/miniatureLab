import { shallowRef } from 'vue';

const PREFIX = 'ml-data-v1:';
const SCOPE_KEY = PREFIX + 'account';
const MAX_BYTES = 1_000_000;
const MAX_ENTRIES = 24;
const isPageKey = (key: string) => key.startsWith('miniatures:') || key.startsWith('paint-page:');
export const USER_TTL = 5 * 60_000;
export const CATALOG_TTL = 24 * 60 * 60_000;
export const cacheScope = shallowRef<string | null>(null);
let generation = 0;
const memory = new Map<string, Snapshot<unknown>>();
const pending = new Map<string, Promise<unknown>>();

export interface Snapshot<T> { value: T; at: number }

function clearDisk(): void {
  try {
    for (let i = localStorage.length - 1; i >= 0; i--) {
      const key = localStorage.key(i);
      if (key?.startsWith(PREFIX)) localStorage.removeItem(key);
    }
  } catch { /* Storage is optional. */ }
}

/** Only called with the authorized session's user ID. Never persist URLs or auth tokens. */
export function setCacheScope(userId: string | null): void {
  if (cacheScope.value === userId && userId !== null) return;
  generation++;
  memory.clear();
  pending.clear();
  try {
    if (!userId || localStorage.getItem(SCOPE_KEY) !== userId) clearDisk();
    if (userId) localStorage.setItem(SCOPE_KEY, userId);
  } catch { /* Storage is optional. */ }
  cacheScope.value = userId;
}

export function cacheGeneration(): number { return generation; }

export function readSnapshot<T>(key: string): Snapshot<T> | null {
  if (!cacheScope.value) return null;
  const hit = memory.get(key);
  if (hit) return hit as Snapshot<T>;
  try {
    const raw = localStorage.getItem(PREFIX + key);
    if (!raw) return null;
    const entry = JSON.parse(raw) as Snapshot<T>;
    if (typeof entry.at !== 'number' || !('value' in entry)) return null;
    memory.set(key, entry);
    return entry;
  } catch { return null; }
}

export function writeSnapshot<T>(key: string, value: T, at = Date.now()): void {
  if (!cacheScope.value) return;
  const entry = { value, at };
  memory.delete(key);
  memory.set(key, entry);
  while (memory.size > MAX_ENTRIES) {
    const oldest = [...memory.keys()].find((k) => isPageKey(k)) ?? memory.keys().next().value!;
    memory.delete(oldest);
  }
  try {
    const raw = JSON.stringify(entry);
    if (raw.length > MAX_BYTES) {
      localStorage.removeItem(PREFIX + key);
      return;
    }
    const keys = Object.keys(localStorage).filter((k) => k.startsWith(PREFIX) && k !== SCOPE_KEY && k !== PREFIX + key);
    if (keys.length >= MAX_ENTRIES) {
      keys.sort((a, b) => {
        const timestamp = (k: string) => {
          try { return Number(JSON.parse(localStorage.getItem(k) ?? '{}').at) || 0; } catch { return 0; }
        };
        return timestamp(a) - timestamp(b);
      });
      localStorage.removeItem(keys.find((k) => isPageKey(k.slice(PREFIX.length))) ?? keys[0]!);
    }
    localStorage.setItem(PREFIX + key, raw);
  } catch { /* Full/unavailable storage must not break navigation. */ }
}

export function invalidateSnapshot(key: string): void {
  memory.delete(key);
  pending.delete(key);
  try { localStorage.removeItem(PREFIX + key); } catch { /* Optional storage. */ }
}

export function replaceSnapshot<T>(key: string, value: T): void {
  invalidateSnapshot(key);
  writeSnapshot(key, value);
}

export async function fetchCached<T>(key: string, ttl: number, fetcher: () => Promise<T>): Promise<T> {
  const snapshot = readSnapshot<T>(key);
  if (snapshot && Date.now() - snapshot.at < ttl) return snapshot.value;
  const existing = pending.get(key);
  if (existing) return existing as Promise<T>;
  const epoch = generation;
  const start = performance.now();
  const request = Promise.resolve().then(fetcher).then((value) => {
    if (generation !== epoch || pending.get(key) !== request) throw new Error('Cache request superseded');
    writeSnapshot(key, value);
    return value;
  }).finally(() => {
    if (pending.get(key) === request) pending.delete(key);
    // eslint-disable-next-line no-console -- development timing instrumentation
    if (import.meta.env.DEV) console.debug('[MiniatureLab] fetch', key.split(':')[0], Math.round(performance.now() - start), 'ms');
  });
  pending.set(key, request);
  return request;
}
