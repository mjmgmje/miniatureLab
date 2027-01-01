import { describe, expect, it, vi } from 'vitest';

import { listCatalogPage } from '@/services/catalogLookupService';

const { query } = vi.hoisted(() => {
  const builder = {
    select: vi.fn().mockReturnThis(), eq: vi.fn().mockReturnThis(),
    ilike: vi.fn().mockReturnThis(), order: vi.fn().mockReturnThis(),
    range: vi.fn().mockResolvedValue({ data: [], count: 132, error: null }),
  };
  return { query: builder };
});
vi.mock('@/services/requireClient', () => ({ requireClient: () => ({ from: () => query }) }));

describe('server-side miniature pagination', () => {
  it('filters before requesting a bounded, stably sorted page', async () => {
    const page = await listCatalogPage({ query: '100%_', game: 'game', faction: 'faction' }, 40);
    expect(query.eq).toHaveBeenCalledWith('game_id', 'game');
    expect(query.eq).toHaveBeenCalledWith('faction_id', 'faction');
    expect(query.ilike).toHaveBeenCalledWith('search_text', '%100\\%\\_%');
    expect(query.order).toHaveBeenCalledWith('name_en');
    expect(query.order).toHaveBeenCalledWith('id');
    expect(query.range).toHaveBeenCalledWith(40, 79);
    expect(page.total).toBe(132);
  });
});
