import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import { setCacheScope } from '@/services/dataCache';
import { signPaths } from '@/services/storageService';

const { batch } = vi.hoisted(() => ({ batch: vi.fn() }));
vi.mock('@/services/requireClient', () => ({ requireClient: () => ({ storage: { from: () => ({ createSignedUrls: batch }) } }) }));

describe('batched image signing', () => {
  beforeEach(() => {
    setCacheScope('test-user');
    batch.mockReset();
    batch.mockImplementation(async (paths: string[]) => ({ error: null, data: paths.map((path) => ({ path, signedUrl: 'signed:' + path })) }));
  });
  afterEach(() => setCacheScope(null));

  it('deduplicates duplicate paths, concurrent calls, and warm cache hits', async () => {
    const [first, second] = await Promise.all([signPaths('catalog-reference', ['a', 'a', 'b']), signPaths('catalog-reference', ['a'])]);
    expect(first).toEqual({ a: 'signed:a', b: 'signed:b' });
    expect(second).toEqual({ a: 'signed:a' });
    expect(batch).toHaveBeenCalledTimes(1);
    await signPaths('catalog-reference', ['b']);
    expect(batch).toHaveBeenCalledTimes(1);
  });

  it('does not reuse signed URLs across accounts', async () => {
    await signPaths('user-private', ['a']);
    setCacheScope('another-user');
    await signPaths('user-private', ['a']);
    expect(batch).toHaveBeenCalledTimes(2);
  });
});
