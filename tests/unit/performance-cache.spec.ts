import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import { useCachedResource } from '@/composables/useCachedResource';
import { fetchCached, readSnapshot, replaceSnapshot, setCacheScope, writeSnapshot } from '@/services/dataCache';

function deferred<T>() {
  let resolve!: (value: T) => void;
  const promise = new Promise<T>((done) => { resolve = done; });
  return { promise, resolve };
}

describe('account-scoped performance cache', () => {
  beforeEach(() => {
    localStorage.clear();
    setCacheScope('user-a');
  });
  afterEach(() => setCacheScope(null));

  it('hydrates cached rows, revalidates stale data and deduplicates overlapping requests', async () => {
    writeSnapshot('collection', ['old'], Date.now() - 10_000);
    const next = deferred<string[]>();
    const fetcher = vi.fn(() => next.promise);
    const resource = useCachedResource('collection', () => [] as string[], 1000, fetcher);
    expect(resource.data.value).toEqual(['old']);
    const first = resource.refresh();
    const second = resource.refresh();
    expect(resource.data.value).toEqual(['old']);
    await Promise.resolve();
    expect(fetcher).toHaveBeenCalledTimes(1);
    next.resolve(['new']);
    await Promise.all([first, second]);
    expect(resource.data.value).toEqual(['new']);
    await resource.refresh();
    expect(fetcher).toHaveBeenCalledTimes(1);
  });

  it('preserves confirmed mutations against a stale in-flight response', async () => {
    writeSnapshot('collection', ['old']);
    const old = deferred<string[]>();
    const fresh = deferred<string[]>();
    const load = vi.fn().mockImplementationOnce(() => old.promise).mockImplementationOnce(() => fresh.promise);
    const resource = useCachedResource('collection', () => [] as string[], 1000, load);
    const first = resource.refresh(true);
    await Promise.resolve();
    resource.update(() => ['changed']);
    old.resolve(['old']);
    await first;
    expect(resource.data.value).toEqual(['changed']);
    fresh.resolve(['changed', 'other']);
    await resource.refresh();
    expect(resource.data.value).toEqual(['changed', 'other']);
  });

  it('does not expose cached data or late results to a different account', async () => {
    writeSnapshot('collection', ['private-a']);
    const late = deferred<string[]>();
    const resource = useCachedResource('collection', () => [] as string[], 1000, () => late.promise);
    const request = resource.refresh(true);
    setCacheScope('user-b');
    expect(resource.data.value).toEqual([]);
    late.resolve(['private-a']);
    await request;
    expect(readSnapshot('collection')).toBeNull();
    expect(resource.data.value).toEqual([]);
    expect(localStorage.getItem('ml-data-v1:collection')).toBeNull();
  });

  it('caches catalog pages independently and deduplicates requests', async () => {
    const fetcher = vi.fn(async () => ['page 1']);
    await Promise.all([fetchCached('miniatures:first', 1000, fetcher), fetchCached('miniatures:first', 1000, fetcher)]);
    await fetchCached('miniatures:first', 1000, fetcher);
    expect(fetcher).toHaveBeenCalledTimes(1);
    expect(readSnapshot('miniatures:second')).toBeNull();
  });

  it('does not let an old detail request overwrite a confirmed mutation', async () => {
    const late = deferred<string>();
    const request = fetchCached('collection-detail:m1', 1000, () => late.promise);
    const rejected = expect(request).rejects.toThrow('superseded');
    replaceSnapshot('collection-detail:m1', 'changed');
    late.resolve('old');
    await rejected;
    expect(readSnapshot('collection-detail:m1')?.value).toBe('changed');
  });

  it('retains cached data on a failed background refresh', async () => {
    writeSnapshot('paints', ['cached'], 1);
    const resource = useCachedResource('paints', () => [] as string[], 10, async () => { throw new Error('offline'); });
    await resource.refresh();
    expect(resource.data.value).toEqual(['cached']);
    expect(resource.error.value).toBe('offline');
  });
});
