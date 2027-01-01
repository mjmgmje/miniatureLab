import { readFileSync } from 'node:fs';
import path from 'node:path';
import { describe, expect, it } from 'vitest';

const root = path.resolve(import.meta.dirname, '../..');

describe('esquemas de pintura', () => {
  it('reutiliza las tablas de esquemas y recetas de la fase 2', () => {
    const schema = readFileSync(
      path.join(root, 'supabase/migrations/20261220170000_phase2_schema.sql'),
      'utf8',
    );
    expect(schema).toContain('create table public.painting_schemes');
    expect(schema).toContain('create table public.painting_recipes');
    expect(schema).toContain('create table public.recipe_zones');
    expect(schema).toContain('create table public.recipe_steps');
    expect(schema).toContain('create table public.recipe_step_paints');
    expect(schema).toContain('create table public.user_step_progress');
  });

  it('el cliente lee esquemas reales y llama a la IA solo en el servidor', () => {
    const service = readFileSync(path.join(root, 'src/services/schemeService.ts'), 'utf8');
    const store = readFileSync(path.join(root, 'src/stores/scheme.ts'), 'utf8');
    const page = readFileSync(path.join(root, 'src/views/CollectionItemPage.vue'), 'utf8');
    const schemes = readFileSync(path.join(root, 'src/composables/useMiniatureSchemes.ts'), 'utf8');
    const panel = readFileSync(path.join(root, 'src/components/MiniatureSchemePanel.vue'), 'utf8');
    const choice = readFileSync(path.join(root, 'src/components/SchemeChoiceModal.vue'), 'utf8');
    const editModal = readFileSync(path.join(root, 'src/components/SchemeEditModal.vue'), 'utf8');
    const nameSheet = readFileSync(path.join(root, 'src/components/NameSheet.vue'), 'utf8');
    const bottomSheet = readFileSync(path.join(root, 'src/components/BottomSheet.vue'), 'utf8');
    const ai = readFileSync(path.join(root, 'src/services/aiService.ts'), 'utf8');
    const edge = readFileSync(path.join(root, 'supabase/functions/miniature-ai/index.ts'), 'utf8');
    expect(service).toContain("from('painting_schemes')");
    expect(service).toContain("from('painting_recipes')");
    expect(service).toContain("from('recipe_steps')");
    expect(store).toContain('isSupabaseConfigured');
    expect(page).toContain('item.tab.scheme');
    expect(ai).toContain("invoke('miniature-ai'");
    expect(ai).toContain('No se simulan esquemas');
    expect(ai).toContain('FunctionsHttpError');
    expect(ai).not.toContain('OPENAI_API_KEY');
    expect(edge).toContain('OPENAI_API_KEY');
    expect(edge).toContain('OPENAI_TEXT_MODEL');
    expect(edge).toContain('gpt-6-luna');
    expect(edge).not.toContain('gpt-4o-mini');
    expect(edge).toContain('parts[]');
    expect(edge).toContain('layers[]');
    expect(edge).toContain('MiniPart');
    expect(edge).toContain('kind classic');
    expect(edge).toContain('alt1');
    expect(edge).toContain('alt2');
    expect(choice).toContain('selectScheme');
    expect(choice).toContain('onTouchEnd');
    expect(choice).toContain('ml-choice-arrow');
    expect(choice).toContain('ml-choice-dot');
    expect(choice).toContain('previewUrl');
    expect(edge).toContain('OPENAI_IMAGE_MODEL');
    expect(edge).toContain('images/edits');
    expect(edge).toContain('nombres exactos del inventario o del catálogo');
    expect(edge).toContain('alt1 y alt2 priorizan las pinturas del inventario');
    const referenceImage = readFileSync(path.join(root, 'supabase/functions/miniature-ai/reference-image.ts'), 'utf8');
    expect(referenceImage).toContain('catalog-reference');
    expect(edge).toContain('Edita la foto adjunta');
    expect(edge).not.toContain('nombre descriptivo manual');
    expect(page).toContain('SchemeChoiceModal');
    expect(ai).toContain("'select'");
    expect(edge).toContain("action === 'select'");
    expect(edge).toContain('return json({ options })');
    expect(panel).toContain('ml-paint-line');
    expect(panel).toContain("t('item.more')");
    expect(panel).not.toContain("t('item.edit')");
    expect(schemes).toContain("t('item.edit')");
    expect(page).toContain('SchemeEditModal');
    expect(editModal).toContain("t('scheme.description')");
    expect(editModal).toContain('schemeSummary');
    expect(editModal).toContain('NameSheet');
    expect(editModal).toContain("t('scheme.saveScheme')");
    expect(editModal).not.toContain('editAi');
    expect(nameSheet).toContain('BottomSheet');
    expect(nameSheet).toContain('ml-name-sheet-field');
    expect(nameSheet).toContain('suggestions');
    expect(bottomSheet).toContain('Teleport');
    const profile = readFileSync(path.join(root, 'src/views/ProfilePage.vue'), 'utf8');
    expect(profile).toContain('NameSheet');
    expect(schemes).toContain('onDeleteScheme');
    expect(service).toContain('preview_path');
    expect(service).not.toMatch(/openai|generateScheme|fakeRecipe/i);
  });
});
