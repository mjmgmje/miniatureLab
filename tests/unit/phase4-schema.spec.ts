import { readdirSync, readFileSync } from 'node:fs';
import path from 'node:path';
import { describe, expect, it } from 'vitest';

const root = path.resolve(import.meta.dirname, '../..');
const migrationsDir = path.join(root, 'supabase/migrations');

function readMigrations(): string {
  return readdirSync(migrationsDir)
    .filter((file) => file.endsWith('.sql'))
    .sort()
    .map((file) => readFileSync(path.join(migrationsDir, file), 'utf8'))
    .join('\n');
}

describe('migración de fase 4', () => {
  const sql = readMigrations();

  it('añade esquema manual, portadas de proyecto y RLS de fotos', () => {
    expect(sql).toContain('custom_scheme');
    expect(sql).toContain('project_id');
    expect(sql).toContain('owns_project');
    expect(sql).toContain('miniature_photos_target');
    expect(sql).toContain('application/pdf');
  });

  it('no importa catálogos externos ni siembra miniaturas', () => {
    const phase4 = readFileSync(
      path.join(migrationsDir, '20261220180000_phase4_collection.sql'),
      'utf8',
    );
    const withoutComments = phase4.replace(/--.*$/gm, '');
    expect(withoutComments).not.toMatch(/wahapedia|bsdata|warhammer\.com/i);
    expect(phase4).not.toContain('insert into public.catalog_miniatures');
    expect(phase4).not.toContain('insert into public.factions');
  });

  it('conserva allowlist, login y RLS de fase 2', () => {
    expect(sql).toContain('hook_restrict_signup_by_allowlist');
    expect(sql).toContain('is_authorized()');
    expect(sql).toContain("'user-private'");
    expect(sql).toContain('user_miniatures_own');
    expect(sql).toContain('projects_own');
  });
});

describe('cliente de colección', () => {
  it('no simula Supabase ni inventa miniaturas de catálogo', () => {
    const collection = readFileSync(path.join(root, 'src/stores/collection.ts'), 'utf8');
    const storage = readFileSync(path.join(root, 'src/services/storageService.ts'), 'utf8');
    const catalog = readFileSync(path.join(root, 'src/services/catalogLookupService.ts'), 'utf8');

    expect(collection).toContain('isSupabaseConfigured');
    expect(storage).toContain('user-private');
    expect(storage).toContain('StorageBucketError');
    expect(catalog).toContain("from('catalog_miniatures')");
    expect(catalog).not.toMatch(/Stormcast|sampleMiniature|fakeCatalog/i);
  });
});
