import { readFileSync } from 'node:fs';
import path from 'node:path';
import { describe, expect, it } from 'vitest';

const root = path.resolve(import.meta.dirname, '../..');

describe('migración de fase 5', () => {
  const phase5 = readFileSync(
    path.join(root, 'supabase/migrations/20261220190000_phase5_paints.sql'),
    'utf8',
  );
  const catalogSchema = readFileSync(
    path.join(root, 'supabase/migrations/20261220200000_phase5_paint_catalog.sql'),
    'utf8',
  );
  const seed = readFileSync(path.join(root, 'supabase/seed/paint-catalog.sql'), 'utf8');

  it('añade el color manual y los identificadores del catálogo', () => {
    expect(phase5).toContain('manual_hex');
    expect(phase5).not.toContain('insert into public.paints');
    expect(catalogSchema).toContain('external_id');
    expect(catalogSchema).toContain('paints_source_external_uidx');
  });

  it('siembra el catálogo real de Paint Commons sin inventar hex', () => {
    expect(seed).toContain('https://github.com/paintcommons/catalog');
    expect(seed).toContain("values ('vallejo', 'Vallejo')");
    expect(seed).toContain("values ('citadel', 'Citadel')");
    expect(seed).toContain("values ('the-army-painter', 'The Army Painter')");
    expect(seed).toContain('insert into public.paints');
    const hexes = seed.match(/#[0-9A-Fa-f]{6}/g) ?? [];
    expect(hexes.length).toBeGreaterThan(1000);
    expect(hexes.every((hex) => /^#[0-9A-F]{6}$/.test(hex))).toBe(true);
  });

  it('el cliente lee el inventario real y no inventa pinturas', () => {
    const service = readFileSync(path.join(root, 'src/services/paintService.ts'), 'utf8');
    const store = readFileSync(path.join(root, 'src/stores/paints.ts'), 'utf8');
    expect(service).toContain("from('user_paints')");
    expect(service).toContain("from('paints')");
    expect(service).toContain('.range(');
    expect(store).toContain('isSupabaseConfigured');
    expect(service).not.toMatch(/samplePaint|fakePaint/i);
  });
});
