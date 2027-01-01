import { beforeEach, describe, expect, it, vi } from 'vitest';

import { listPaintPage } from '@/services/paintService';
import { getRecipe, listSchemesForMiniature } from '@/services/schemeService';

const { from, query } = vi.hoisted(() => {
  const builder = {
    select: vi.fn().mockReturnThis(), eq: vi.fn().mockReturnThis(),
    ilike: vi.fn().mockReturnThis(), order: vi.fn().mockReturnThis(),
    range: vi.fn(), maybeSingle: vi.fn(),
    then: (resolve: (value: unknown) => void) => resolve({ data: [], error: null }),
  };
  return { from: vi.fn(() => builder), query: builder };
});
vi.mock('@/services/requireClient', () => ({ requireClient: () => ({ from }) }));

describe('progressive loading queries', () => {
  beforeEach(() => vi.clearAllMocks());
  it('queries the scheme and recipe IDs together even when no schemes exist', async () => {
    expect(await listSchemesForMiniature('mini')).toEqual([]);
    expect(from).toHaveBeenCalledTimes(1);
    expect(query.select).toHaveBeenCalledWith(expect.stringContaining('painting_recipes!painting_recipes_scheme_id_fkey'));
  });
  it('loads one current recipe tree, filters progress by version and preserves zone order', async () => {
    query.maybeSingle.mockResolvedValue({
      error: null, data: { id: 'r', user_miniature_id: 'm', scheme_id: 's', current_version_id: 'v',
        current_version: { id: 'v', version_number: 2, notes: null, recipe_zones: [
          { id: 'z2', name: 'Second', sort_order: 2, recipe_steps: [] },
          { id: 'z1', name: 'First', sort_order: 1, recipe_steps: [{
            id: 'step', name: 'Base', sort_order: 0, recipe_step_paints: [{ id: 'p', paint_id: 'paint', paints: { name: 'Red', hex_approx: '#FF0000' } }],
            user_step_progress: [{ recipe_version_id: 'other', is_done: true }, { recipe_version_id: 'v', is_done: false }],
          }] },
        ] } },
    });
    const result = await getRecipe('r');
    expect(from).toHaveBeenCalledTimes(1);
    expect(result?.zones.map((zone) => zone.id)).toEqual(['z1', 'z2']);
    expect(result?.zones[0]?.steps[0]?.done).toBe(false);
    expect(result?.zones[0]?.steps[0]?.paints[0]?.hex).toBe('#FF0000');
  });
  it('filters paints before requesting only 40 rows plus a lookahead, in stable order', async () => {
    query.range.mockResolvedValue({ error: null, data: Array.from({ length: 41 }, (_, i) => ({ id: String(i), name: 'Paint', brand_name: 'Brand' })) });
    const result = await listPaintPage({ query: '100%_', brand: 'Brand', range: 'Range' }, 40);
    expect(query.eq).toHaveBeenCalledWith('brand_name', 'Brand');
    expect(query.eq).toHaveBeenCalledWith('range_name', 'Range');
    expect(query.ilike).toHaveBeenCalledWith('search_text', '%100\\%\\_%');
    expect(query.order).toHaveBeenCalledWith('id');
    expect(query.range).toHaveBeenCalledWith(40, 80);
    expect(result.entries).toHaveLength(40);
    expect(result.hasMore).toBe(true);
  });
});
