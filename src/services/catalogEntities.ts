import { watch } from 'vue';

import { getCatalogMiniature, type CatalogMiniatureOption } from '@/services/catalogLookupService';
import { listCatalogAssets, type CatalogAsset } from '@/services/collectionService';
import { cacheScope, CATALOG_TTL, fetchCached, readSnapshot } from '@/services/dataCache';

const entries = new Map<string, { entry: CatalogMiniatureOption; at: number }>();
const images = new Map<string, { url: string; at: number }>();
watch(cacheScope, () => { entries.clear(); images.clear(); }, { flush: 'sync' });

export function rememberCatalogEntries(rows: CatalogMiniatureOption[], at = Date.now()): void {
  if (!cacheScope.value) return;
  for (const entry of rows) {
    if ((entries.get(entry.id)?.at ?? 0) > at) continue;
    entries.delete(entry.id);
    entries.set(entry.id, { entry, at });
  }
  while (entries.size > 2000) entries.delete(entries.keys().next().value!);
}
export function rememberCatalogImages(urls: Record<string, string>): void {
  if (!cacheScope.value) return;
  for (const [id, url] of Object.entries(urls)) images.set(id, { url, at: Date.now() });
  while (images.size > 1000) images.delete(images.keys().next().value!);
}
export function peekCatalogImage(id: string): string | null {
  const match = images.get(id);
  return match && Date.now() - match.at < 5 * 60_000 ? match.url : null;
}
export function peekCatalogEntry(id: string): CatalogMiniatureOption | null {
  return entries.get(id)?.entry ?? readSnapshot<CatalogMiniatureOption | null>('catalog-detail:' + id)?.value ?? null;
}
export async function loadCatalogEntry(id: string): Promise<CatalogMiniatureOption | null> {
  const match = entries.get(id);
  if (match && Date.now() - match.at < CATALOG_TTL) return match.entry;
  const entry = await fetchCached('catalog-detail:' + id, CATALOG_TTL, () => getCatalogMiniature(id));
  if (entry) rememberCatalogEntries([entry]);
  else entries.delete(id);
  return entry;
}

export function cachedCatalogAssets(id: string): Promise<CatalogAsset[]> {
  return fetchCached('catalog-assets:' + id, CATALOG_TTL, () => listCatalogAssets(id));
}
export function preloadImage(url: string): Promise<boolean> {
  return new Promise((resolve) => {
    const image = new Image();
    image.onload = () => resolve(true);
    image.onerror = () => resolve(false);
    image.src = url;
  });
}
