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

const TABLES = [
  'games',
  'factions',
  'catalog_sources',
  'catalog_miniatures',
  'catalog_external_ids',
  'miniature_variants',
  'catalog_assets',
  'catalog_sync_runs',
  'allowed_users',
  'profiles',
  'projects',
  'user_miniatures',
  'paint_brands',
  'paint_ranges',
  'paints',
  'user_paints',
  'painting_schemes',
  'painting_recipes',
  'recipe_versions',
  'recipe_zones',
  'recipe_steps',
  'recipe_step_paints',
  'user_step_progress',
  'miniature_photos',
  'ai_conversations',
  'ai_messages',
  'ai_usage',
] as const;

describe('migraciones de fase 2', () => {
  const sql = readMigrations();

  it('crea el modelo revisado y activa RLS en todas las tablas', () => {
    for (const table of TABLES) {
      expect(sql).toContain(`create table public.${table}`);
      expect(sql).toContain(`alter table public.${table} enable row level security`);
    }

    expect(sql).not.toContain('create table public.miniature_references');
    expect(sql).not.toContain('create table public.project_miniatures');
    expect(sql).not.toContain('create table public.custom_miniatures');
    expect(sql).not.toContain('create table public.rulesheet_assets');
  });

  it('siembra solo juegos del brief y el email autorizado', () => {
    const phase2 = [
      '20261220170000_phase2_schema.sql',
      '20261220170100_phase2_rls_auth_storage.sql',
    ]
      .map((file) => readFileSync(path.join(migrationsDir, file), 'utf8'))
      .join('\n');
    const withoutComments = phase2.replace(/--.*$/gm, '');
    expect(phase2).toContain("'age-of-sigmar'");
    expect(phase2).toContain("'mbellidolama@gmail.com'");
    expect(withoutComments).not.toMatch(/wahapedia|bsdata|citadel|mephiston/i);
    expect(phase2).not.toContain('service_role');
  });

  it('protege el alta, el perfil y el storage privado', () => {
    expect(sql).toContain('hook_restrict_signup_by_allowlist');
    expect(sql).toContain('enforce_allowlist_before_signup');
    expect(sql).toContain('delete_own_account');
    expect(sql).toContain("'user-private'");
    expect(sql).toContain('public = false');
    expect(sql).toContain('storage.foldername(name)');
  });
});

describe('cliente de autenticación', () => {
  it('usa PKCE, persistencia y el navegador del sistema', () => {
    const client = readFileSync(path.join(root, 'src/services/supabaseClient.ts'), 'utf8');
    const auth = readFileSync(path.join(root, 'src/services/authService.ts'), 'utf8');

    expect(client).toContain("flowType: 'pkce'");
    expect(client).toContain('persistSession: true');
    expect(client).toContain('autoRefreshToken: true');
    expect(auth).toContain('skipBrowserRedirect: isNative');
    expect(auth).toContain('Browser.open');
    expect(auth).toContain('exchangeCodeForSession');
    expect(auth).not.toMatch(/InAppBrowser|WebView/);
  });
});
