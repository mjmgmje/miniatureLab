import { beforeEach, describe, expect, it, vi } from 'vitest';

import { resolveCatalogImageUrl, type CatalogAsset } from '@/services/collectionService';
import { createCatalogSignedUrl, createPrivateSignedUrl } from '@/services/storageService';

vi.mock('@/services/requireClient', () => ({
  requireClient: vi.fn(),
  requireUserId: vi.fn(),
}));

vi.mock('@/services/storageService', () => ({
  createCatalogSignedUrl: vi.fn(),
  createPrivateSignedUrl: vi.fn(),
  uploadPrivateFile: vi.fn(),
}));

const asset = (path: string, externalUrl: string | null = null): CatalogAsset => ({
  id: 'ref', kind: 'reference_image', storagePath: path, externalUrl,
});

describe('catalogue reference image storage routing', () => {
  beforeEach(() => {
    vi.resetAllMocks();
    vi.mocked(createCatalogSignedUrl).mockResolvedValue('catalogue-signed-url');
    vi.mocked(createPrivateSignedUrl).mockResolvedValue('private-signed-url');
  });

  it.each(['warhammer/gloomspite-gitz-squig-herd-2019.webp', 'miniset/gw-123.webp'])(
    'signs %s against the catalogue bucket',
    async (path) => {
      expect(await resolveCatalogImageUrl([asset(path)])).toBe('catalogue-signed-url');
      expect(createCatalogSignedUrl).toHaveBeenCalledWith(path);
      expect(createPrivateSignedUrl).not.toHaveBeenCalled();
    },
  );

  it('keeps private storage routing for other reference paths', async () => {
    expect(await resolveCatalogImageUrl([asset('uuid/custom/image.jpg')])).toBe('private-signed-url');
    expect(createPrivateSignedUrl).toHaveBeenCalledWith('uuid/custom/image.jpg');
    expect(createCatalogSignedUrl).not.toHaveBeenCalled();
  });

  it('retains the external URL fallback', async () => {
    vi.mocked(createCatalogSignedUrl).mockResolvedValue(null);
    expect(await resolveCatalogImageUrl([asset('warhammer/missing.webp', 'https://example.test/image.webp')]))
      .toBe('https://example.test/image.webp');
    expect(createPrivateSignedUrl).not.toHaveBeenCalled();
  });
});
