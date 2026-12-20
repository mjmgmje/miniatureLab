import {
  parseCatalogSheetMetadata,
  type CatalogSheet,
} from '@/domain/catalogSheet';
import { isImagePath, isPdfPath } from '@/domain/lab';
import {
  listCatalogAssets,
  type CatalogAsset,
} from '@/services/collectionService';
import { requireClient } from '@/services/requireClient';
import { createCatalogSignedUrl, createPrivateSignedUrl } from '@/services/storageService';

interface CatalogMiniatureSheetRow {
  id: string;
  name_en: string;
  name_es: string | null;
  kind: string | null;
  notes: string | null;
}

interface CatalogExternalIdRow {
  source_metadata: unknown;
  catalog_sources: { slug: string; name: string } | { slug: string; name: string }[] | null;
}

function firstRelation<T>(value: T | T[] | null | undefined): T | null {
  if (!value) {
    return null;
  }
  return Array.isArray(value) ? (value[0] ?? null) : value;
}

async function resolveRulesheetAsset(asset: CatalogAsset): Promise<string | null> {
  if (asset.storagePath?.startsWith('miniset/')) {
    const signed = await createCatalogSignedUrl(asset.storagePath);
    if (signed) {
      return signed;
    }
  } else if (asset.storagePath) {
    const signed = await createPrivateSignedUrl(asset.storagePath);
    if (signed) {
      return signed;
    }
  }
  return asset.externalUrl?.trim() || null;
}

export async function getCatalogSheet(catalogMiniatureId: string): Promise<CatalogSheet | null> {
  const supabase = requireClient();
  const [{ data: miniature, error: miniatureError }, { data: externalRows, error: externalError }, assets] =
    await Promise.all([
      supabase
        .from('catalog_miniatures')
        .select('id, name_en, name_es, kind, notes')
        .eq('id', catalogMiniatureId)
        .maybeSingle(),
      supabase
        .from('catalog_external_ids')
        .select('source_metadata, catalog_sources ( slug, name )')
        .eq('catalog_miniature_id', catalogMiniatureId),
      listCatalogAssets(catalogMiniatureId),
    ]);

  if (miniatureError) {
    throw new Error(miniatureError.message);
  }
  if (externalError) {
    throw new Error(externalError.message);
  }
  if (!miniature) {
    return null;
  }

  const row = miniature as CatalogMiniatureSheetRow;
  const metadataRows = (externalRows ?? []) as CatalogExternalIdRow[];
  const parsedRows = metadataRows.map((entry) => ({
    source: firstRelation(entry.catalog_sources),
    parsed: parseCatalogSheetMetadata(entry.source_metadata),
  }));
  const preferred =
    parsedRows.find((entry) => entry.parsed.role || Object.values(entry.parsed.stats).some(Boolean))
    ?? parsedRows[0]
    ?? null;

  const rulesheet = assets.find((asset) => asset.kind === 'rulesheet') ?? null;
  const rulesheetUrl = rulesheet ? await resolveRulesheetAsset(rulesheet) : null;
  const rulesheetPath = rulesheet?.storagePath || rulesheet?.externalUrl || '';

  return {
    catalogMiniatureId: row.id,
    nameEn: row.name_en,
    nameEs: row.name_es,
    kind: row.kind,
    notes: row.notes?.trim() || null,
    role: preferred?.parsed.role ?? null,
    sourceName: preferred?.source?.name ?? null,
    sourceSlug: preferred?.source?.slug ?? null,
    stats: preferred?.parsed.stats ?? parseCatalogSheetMetadata(null).stats,
    sheetUrl: assets.find((asset) => asset.kind === 'external_link')?.externalUrl ?? null,
    rulesheetUrl,
    rulesheetIsImage: Boolean(rulesheetUrl && isImagePath(rulesheetPath) && !isPdfPath(rulesheetPath)),
  };
}
