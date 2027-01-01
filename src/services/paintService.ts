import { optionalText } from '@/domain/customMiniature';
import {
  isPaintStatus,
  type CatalogPaint,
  type CatalogPaintFilters,
  type PaintStatus,
  type UserPaint,
} from '@/domain/paint';
import { requireClient, requireUserId } from '@/services/requireClient';
import { throwIfError } from '@/services/supabaseError';
import { firstRelation } from '@/services/supabaseRelations';

interface NestedBrand {
  name: string;
}

interface NestedRange {
  name: string;
}

interface NestedCatalogPaint {
  id: string;
  name: string;
  reference: string | null;
  paint_type: string | null;
  hex_approx: string | null;
  paint_brands: NestedBrand | NestedBrand[] | null;
  paint_ranges: NestedRange | NestedRange[] | null;
}

interface UserPaintRow {
  id: string;
  user_id: string;
  paint_id: string | null;
  manual_brand: string | null;
  manual_name: string | null;
  manual_reference: string | null;
  manual_hex: string | null;
  status: string;
  notes: string | null;
  created_at: string;
  updated_at: string;
  paints: NestedCatalogPaint | NestedCatalogPaint[] | null;
}

interface CatalogPaintRow {
  id: string;
  name: string;
  reference: string | null;
  paint_type: string | null;
  hex_approx: string | null;
  paint_brands: NestedBrand | NestedBrand[] | null;
  paint_ranges: NestedRange | NestedRange[] | null;
}

const USER_PAINT_SELECT = `
  id, user_id, paint_id, manual_brand, manual_name, manual_reference, manual_hex,
  status, notes, created_at, updated_at,
  paints (
    id, name, reference, paint_type, hex_approx,
    paint_brands ( name ),
    paint_ranges ( name )
  )
`;

function mapUserPaint(row: UserPaintRow): UserPaint {
  const catalog = firstRelation(row.paints);
  const brand = firstRelation(catalog?.paint_brands);
  const range = firstRelation(catalog?.paint_ranges);
  const status: PaintStatus = isPaintStatus(row.status) ? row.status : 'available';

  return {
    id: row.id,
    userId: row.user_id,
    paintId: row.paint_id,
    manualBrand: row.manual_brand,
    manualName: row.manual_name,
    manualReference: row.manual_reference,
    manualHex: row.manual_hex,
    status,
    notes: row.notes,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    catalogName: catalog?.name ?? null,
    catalogReference: catalog?.reference ?? null,
    catalogType: catalog?.paint_type ?? null,
    catalogHex: catalog?.hex_approx ?? null,
    catalogBrand: brand?.name ?? null,
    catalogRange: range?.name ?? null,
  };
}

function mapCatalogPaint(row: CatalogPaintRow): CatalogPaint {
  return {
    id: row.id,
    name: row.name,
    reference: row.reference,
    paintType: row.paint_type,
    hexApprox: row.hex_approx,
    brandName: firstRelation(row.paint_brands)?.name ?? '',
    rangeName: firstRelation(row.paint_ranges)?.name ?? null,
  };
}

export async function listUserPaints(): Promise<UserPaint[]> {
  const supabase = requireClient();
  const rows: UserPaintRow[] = [];
  const pageSize = 500;
  for (let offset = 0; ; offset += pageSize) {
    const { data, error } = await supabase
      .from('user_paints')
      .select(USER_PAINT_SELECT)
      .order('updated_at', { ascending: false })
      .order('id')
      .range(offset, offset + pageSize - 1);
    throwIfError(error);
    const page = (data ?? []) as UserPaintRow[];
    rows.push(...page);
    if (page.length < pageSize) break;
  }
  return rows.map(mapUserPaint);
}

export async function getUserPaint(id: string): Promise<UserPaint | null> {
  const supabase = requireClient();
  const { data, error } = await supabase
    .from('user_paints')
    .select(USER_PAINT_SELECT)
    .eq('id', id)
    .maybeSingle();

  throwIfError(error);

  return data ? mapUserPaint(data as UserPaintRow) : null;
}

export async function listCatalogPaints(): Promise<CatalogPaint[]> {
  const supabase = requireClient();
  const pageSize = 1000;
  const rows: CatalogPaintRow[] = [];

  for (let from = 0; ; from += pageSize) {
    const { data, error } = await supabase
      .from('paints')
      .select(`
        id, name, reference, paint_type, hex_approx,
        paint_brands ( name ),
        paint_ranges ( name )
      `)
      .order('name', { ascending: true })
      .range(from, from + pageSize - 1);

    throwIfError(error);

    const page = (data ?? []) as CatalogPaintRow[];
    rows.push(...page);
    if (page.length < pageSize) {
      break;
    }
  }

  return rows.map(mapCatalogPaint);
}

export interface PaintFacet { brandName: string; rangeName: string | null; count: number }
export interface PaintPage { entries: CatalogPaint[]; hasMore: boolean }
export const PAINT_PAGE_SIZE = 40;

export async function listPaintFacets(): Promise<PaintFacet[]> {
  const { data, error } = await requireClient().from('paint_catalog_facets')
    .select('brand_name, range_name, paint_count').order('brand_name').order('range_name');
  throwIfError(error);
  return ((data ?? []) as { brand_name: string; range_name: string | null; paint_count: number }[])
    .map((row) => ({ brandName: row.brand_name, rangeName: row.range_name, count: row.paint_count }));
}

export async function listPaintPage(filters: CatalogPaintFilters, offset: number): Promise<PaintPage> {
  let query = requireClient().from('paint_catalog_browse')
    .select('id, name, reference, paint_type, hex_approx, brand_name, range_name');
  if (filters.brand !== 'all') query = query.eq('brand_name', filters.brand);
  if (filters.range !== 'all') query = query.eq('range_name', filters.range);
  if (filters.query.trim()) query = query.ilike('search_text', '%' + filters.query.trim().replace(/[\\%_]/g, '\\$&') + '%');
  // One extra record determines whether another page exists without an exact count scan.
  const { data, error } = await query.order('name').order('id').range(offset, offset + PAINT_PAGE_SIZE);
  throwIfError(error);
  const rows = (data ?? []) as (Omit<CatalogPaintRow, 'paint_brands' | 'paint_ranges'> & { brand_name: string; range_name: string | null })[];
  return { entries: rows.slice(0, PAINT_PAGE_SIZE).map((row) => ({
    id: row.id, name: row.name, reference: row.reference, paintType: row.paint_type, hexApprox: row.hex_approx,
    brandName: row.brand_name, rangeName: row.range_name,
  })), hasMore: rows.length > PAINT_PAGE_SIZE };
}

export async function createManualPaint(input: {
  name: string;
  brand: string;
  reference: string;
  hex: string;
  status: PaintStatus;
  notes: string;
}): Promise<UserPaint> {
  const supabase = requireClient();
  const userId = await requireUserId();
  const { data, error } = await supabase
    .from('user_paints')
    .insert({
      user_id: userId,
      paint_id: null,
      manual_name: input.name.trim(),
      manual_brand: optionalText(input.brand),
      manual_reference: optionalText(input.reference),
      manual_hex: optionalText(input.hex),
      status: input.status,
      notes: optionalText(input.notes),
    })
    .select(USER_PAINT_SELECT)
    .single();

  if (error || !data) {
    throw new Error(error?.message ?? 'No se pudo guardar la pintura.');
  }

  return mapUserPaint(data as UserPaintRow);
}

export async function addCatalogPaint(paintId: string): Promise<UserPaint> {
  const supabase = requireClient();
  const userId = await requireUserId();
  const existing = await supabase
    .from('user_paints')
    .select(USER_PAINT_SELECT)
    .eq('paint_id', paintId)
    .maybeSingle();

  throwIfError(existing.error);
  if (existing.data) {
    return mapUserPaint(existing.data as UserPaintRow);
  }

  const { data, error } = await supabase
    .from('user_paints')
    .insert({
      user_id: userId,
      paint_id: paintId,
      status: 'available',
    })
    .select(USER_PAINT_SELECT)
    .single();

  if (error || !data) {
    throw new Error(error?.message ?? 'No se pudo añadir la pintura del catálogo.');
  }

  return mapUserPaint(data as UserPaintRow);
}

export async function updateUserPaint(
  id: string,
  patch: {
    manualName?: string | null;
    manualBrand?: string | null;
    manualReference?: string | null;
    manualHex?: string | null;
    status?: PaintStatus;
    notes?: string | null;
  },
): Promise<UserPaint> {
  const supabase = requireClient();
  const payload: Record<string, string | null> = {};

  if (patch.manualName !== undefined) {
    payload.manual_name = optionalText(patch.manualName);
  }
  if (patch.manualBrand !== undefined) {
    payload.manual_brand = optionalText(patch.manualBrand);
  }
  if (patch.manualReference !== undefined) {
    payload.manual_reference = optionalText(patch.manualReference);
  }
  if (patch.manualHex !== undefined) {
    payload.manual_hex = optionalText(patch.manualHex);
  }
  if (patch.status !== undefined) {
    payload.status = patch.status;
  }
  if (patch.notes !== undefined) {
    payload.notes = optionalText(patch.notes);
  }

  const { data, error } = await supabase
    .from('user_paints')
    .update(payload)
    .eq('id', id)
    .select(USER_PAINT_SELECT)
    .single();

  if (error || !data) {
    throw new Error(error?.message ?? 'No se pudo actualizar la pintura.');
  }

  return mapUserPaint(data as UserPaintRow);
}

export async function deleteUserPaint(id: string): Promise<void> {
  const supabase = requireClient();
  const { error } = await supabase.from('user_paints').delete().eq('id', id);
  throwIfError(error);
}
