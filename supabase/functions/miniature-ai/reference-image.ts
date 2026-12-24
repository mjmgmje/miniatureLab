type ImageBucket = 'user-private' | 'catalog-reference';

interface CatalogReferenceAsset {
  storage_path: string | null;
  external_url: string | null;
}

interface MiniatureImageSource {
  custom_image_path: string | null;
  catalog_miniature_id: string | null;
}

interface ReferenceImageReader {
  download(bucket: ImageBucket, path: string): Promise<Blob | null>;
  listCatalogReferences(catalogMiniatureId: string): Promise<CatalogReferenceAsset[]>;
}

interface ResolvedReferenceImage {
  image: string | null;
  hasReference: boolean;
}

function imageMime(path: string, type: string): string {
  if (['image/jpeg', 'image/png', 'image/webp'].includes(type)) {
    return type;
  }
  const name = path.toLowerCase();
  if (name.endsWith('.png')) return 'image/png';
  if (name.endsWith('.webp')) return 'image/webp';
  return 'image/jpeg';
}

async function downloadImageDataUrl(
  reader: ReferenceImageReader,
  bucket: ImageBucket,
  path: string,
): Promise<string | null> {
  const blob = await reader.download(bucket, path);
  if (!blob?.size) return null;

  const bytes = new Uint8Array(await blob.arrayBuffer());
  let binary = '';
  const chunkSize = 0x8000;
  for (let offset = 0; offset < bytes.length; offset += chunkSize) {
    binary += String.fromCharCode(...bytes.subarray(offset, offset + chunkSize));
  }
  return `data:${imageMime(path, blob.type)};base64,${btoa(binary)}`;
}

function catalogImageBucket(path: string): ImageBucket {
  // Both importers write to catalog-reference, not to the user's private bucket.
  return path.startsWith('miniset/') || path.startsWith('warhammer/')
    ? 'catalog-reference'
    : 'user-private';
}

/**
 * Prefer the user's custom photo, then the catalog reference (storage before URL).
 * Distinguish an unavailable reference from a miniature with no reference at all.
 */
export async function resolveMiniatureImage(
  miniature: MiniatureImageSource,
  reader: ReferenceImageReader,
): Promise<ResolvedReferenceImage> {
  const customPath = miniature.custom_image_path?.trim();
  if (customPath) {
    const image = await downloadImageDataUrl(reader, 'user-private', customPath);
    if (image) return { image, hasReference: true };
  }

  const assets = miniature.catalog_miniature_id
    ? await reader.listCatalogReferences(miniature.catalog_miniature_id)
    : [];
  for (const asset of assets) {
    const path = asset.storage_path?.trim();
    if (path) {
      const image = await downloadImageDataUrl(reader, catalogImageBucket(path), path);
      if (image) return { image, hasReference: true };
    }
    const external = asset.external_url?.trim() ?? '';
    if (/^https:\/\/.+\.(png|jpe?g|webp)(\?.*)?$/i.test(external)) {
      return { image: external, hasReference: true };
    }
  }

  return { image: null, hasReference: Boolean(customPath) || assets.length > 0 };
}
