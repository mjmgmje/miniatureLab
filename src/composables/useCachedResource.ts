import { ref, shallowRef, watch, type Ref, type ShallowRef } from 'vue';

import { cacheScope, readSnapshot, writeSnapshot } from '@/services/dataCache';

interface CachedResource<T> {
  data: ShallowRef<T>;
  loading: Ref<boolean>;
  error: Ref<string | null>;
  refresh: (force?: boolean) => Promise<void>;
  update: (transform: (value: T) => T) => void;
  fresh: () => boolean;
  initialized: Ref<boolean>;
}

/** A resource renders its last authorized snapshot while it revalidates in the background. */
export function useCachedResource<T>(key: string, initial: () => T, ttl: number, fetcher: () => Promise<T>): CachedResource<T> {
  const data = shallowRef<T>(initial());
  const loading = ref(false);
  const error = ref<string | null>(null);
  const initialized = ref(false);
  let at = 0;
  let revision = 0;
  let flight: Promise<void> | null = null;

  watch(cacheScope, () => {
    revision++;
    flight = null;
    const saved = readSnapshot<T>(key);
    data.value = saved?.value ?? initial();
    at = saved?.at ?? 0;
    initialized.value = Boolean(at);
    loading.value = false;
    error.value = null;
  }, { immediate: true, flush: 'sync' });

  function refresh(force = false): Promise<void> {
    if (!cacheScope.value) return Promise.resolve();
    if (flight) return flight;
    if (!force && at && Date.now() - at < ttl) return Promise.resolve();
    const epoch = revision;
    const start = performance.now();
    loading.value = true;
    error.value = null;
    const request = Promise.resolve().then(fetcher).then((value) => {
      if (revision !== epoch) return;
      data.value = value;
      at = Date.now();
      initialized.value = true;
      writeSnapshot(key, value, at);
    }).catch((failure: unknown) => {
      if (revision === epoch) error.value = failure instanceof Error ? failure.message : String(failure);
    }).finally(() => {
      if (flight === request) {
        flight = null;
        loading.value = false;
      }
      // eslint-disable-next-line no-console -- development timing instrumentation
      if (import.meta.env.DEV) console.debug('[MiniatureLab] refresh', key, Math.round(performance.now() - start), 'ms');
    });
    flight = request;
    return request;
  }

  function update(transform: (value: T) => T): void {
    if (!cacheScope.value) return;
    const incomplete = !at;
    const wasRefreshing = !!flight;
    revision++;
    flight = null;
    loading.value = false;
    data.value = transform(data.value);
    // Keep the original freshness timestamp: a confirmed write doesn't refresh other rows.
    writeSnapshot(key, data.value, at);
    if (incomplete || wasRefreshing) void refresh(true);
  }

  function fresh(): boolean { return at > 0 && Date.now() - at < ttl; }
  return { data, loading, error, refresh, update, fresh, initialized };
}
