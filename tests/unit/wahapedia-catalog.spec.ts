import { readFileSync } from 'node:fs';
import { describe, expect, it, vi } from 'vitest';

import { listCatalogMiniatures } from '@/services/catalogLookupService';

const { range, query } = vi.hoisted(() => {
  const range = vi.fn();
  const query = { select: vi.fn(), eq: vi.fn(), order: vi.fn(), range };
  query.select.mockReturnValue(query);
  query.eq.mockReturnValue(query);
  query.order.mockReturnValue(query);
  return { range, query };
});
vi.mock('@/services/requireClient', () => ({ requireClient: () => ({ from: () => query }) }));

describe('Wahapedia catalog integration', () => {
  it('fetches all pages with an ID tie-breaker', async () => {
    const row = { id: 'id', name_en: 'Unit', name_es: null, game_id: 'g', faction_id: 'f', games: null, factions: null };
    range.mockResolvedValueOnce({ data: Array.from({ length: 500 }, (_, i) => ({ ...row, id: String(i) })), error: null });
    range.mockResolvedValueOnce({ data: [{ ...row, id: '500' }], error: null });
    const result = await listCatalogMiniatures();
    expect(result).toHaveLength(501);
    expect(query.order).toHaveBeenCalledWith('id');
    expect(range).toHaveBeenCalledWith(0, 499);
    expect(range).toHaveBeenCalledWith(500, 999);
  });
  it('uses the existing tables and restricts writes to the server role', () => {
    const sql = readFileSync('supabase/migrations/20261220210000_wahapedia_catalog.sql', 'utf8');
    expect(sql).not.toContain('create table');
    expect(sql).toContain('public.catalog_external_ids');
    expect(sql).toContain('public.catalog_assets');
    expect(sql).toContain('public.catalog_sync_runs');
    expect(sql).toContain('from public, anon, authenticated');
    expect(sql).toContain("status = 'retired'");
  });
});
