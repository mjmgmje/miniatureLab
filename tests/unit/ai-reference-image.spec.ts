import assert from 'node:assert/strict';
import { describe, it } from 'vitest';

import { resolveMiniatureImage } from '../../supabase/functions/miniature-ai/reference-image';

const catalogMiniature = { custom_image_path: null, catalog_miniature_id: 'mini' };
const webp = new Blob([new Uint8Array([1, 2, 3])], { type: 'image/webp' });

function mockReader(
  assets: { storage_path: string | null; external_url: string | null }[],
  files: Record<string, Blob> = {},
) {
  const downloads: string[] = [];
  const catalogQueries: string[] = [];
  return {
    downloads,
    catalogQueries,
    async download(bucket: string, path: string) {
      const key = `${bucket}/${path}`;
      downloads.push(key);
      return files[key] ?? null;
    },
    async listCatalogReferences(id: string) {
      catalogQueries.push(id);
      return assets;
    },
  };
}

describe('reference photos for AI scheme generation', () => {
  for (const path of ['warhammer/gloomspite-gitz-squig-herd-2019.webp', 'miniset/gw-123.webp']) {
    it(`reads ${path} from catalog-reference and supplies its bytes`, async () => {
      const reader = mockReader(
        [{ storage_path: path, external_url: null }],
        { [`catalog-reference/${path}`]: webp },
      );
      assert.deepEqual(await resolveMiniatureImage(catalogMiniature, reader), {
        image: 'data:image/webp;base64,AQID',
        hasReference: true,
      });
      assert.deepEqual(reader.downloads, [`catalog-reference/${path}`]);
    });
  }

  it('prefers the original custom upload over the catalog photo', async () => {
    const path = 'user/custom/mini/image.jpg';
    const png = new Blob([new Uint8Array([4, 5, 6])], { type: 'image/png' });
    const reader = mockReader(
      [{ storage_path: 'warhammer/example.webp', external_url: null }],
      { [`user-private/${path}`]: png },
    );
    assert.deepEqual(await resolveMiniatureImage({
      ...catalogMiniature,
      custom_image_path: path,
    }, reader), { image: 'data:image/png;base64,BAUG', hasReference: true });
    assert.deepEqual(reader.downloads, [`user-private/${path}`]);
    assert.deepEqual(reader.catalogQueries, []);
  });

  it('preserves legacy private catalog assets', async () => {
    const path = 'user/old.webp';
    const reader = mockReader([{ storage_path: path, external_url: null }], {
      [`user-private/${path}`]: webp,
    });
    assert.deepEqual(await resolveMiniatureImage(catalogMiniature, reader), {
      image: 'data:image/webp;base64,AQID',
      hasReference: true,
    });
    assert.deepEqual(reader.downloads, [`user-private/${path}`]);
  });

  it('uses the existing external URL if the stored photo is unavailable', async () => {
    const external = 'https://example.test/mini.webp';
    const reader = mockReader([{ storage_path: 'warhammer/missing.webp', external_url: external }]);
    assert.deepEqual(await resolveMiniatureImage(catalogMiniature, reader), {
      image: external,
      hasReference: true,
    });
    assert.deepEqual(reader.downloads, ['catalog-reference/warhammer/missing.webp']);
  });

  it('distinguishes an unreadable catalog photo from a genuinely missing photo', async () => {
    const reader = mockReader([{ storage_path: 'warhammer/missing.webp', external_url: null }]);
    assert.deepEqual(await resolveMiniatureImage(catalogMiniature, reader), {
      image: null,
      hasReference: true,
    });
    assert.deepEqual(await resolveMiniatureImage(catalogMiniature, mockReader([])), {
      image: null,
      hasReference: false,
    });
  });

  it('also marks an unreadable custom upload as an existing reference', async () => {
    assert.deepEqual(await resolveMiniatureImage({
      custom_image_path: 'user/custom/mini/image.jpg',
      catalog_miniature_id: null,
    }, mockReader([])), { image: null, hasReference: true });
  });
});
