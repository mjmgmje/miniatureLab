import { loadOwnProfile } from '@/services/authService';
import { listCollection } from '@/services/collectionService';
import { listUserPaints } from '@/services/paintService';
import { listProjects } from '@/services/projectService';
import { getRecipe, listSchemes } from '@/services/schemeService';

export async function exportOwnData(): Promise<void> {
  const [profile, collection, projects, paints, schemes] = await Promise.all([
    loadOwnProfile(),
    listCollection(),
    listProjects(),
    listUserPaints(),
    listSchemes(),
  ]);

  const recipes = [];
  for (const scheme of schemes) {
    if (!scheme.recipeId) {
      continue;
    }
    const recipe = await getRecipe(scheme.recipeId);
    if (recipe) {
      recipes.push(recipe);
    }
  }

  const payload = {
    exportedAt: new Date().toISOString(),
    profile,
    collection,
    projects,
    paints,
    schemes,
    recipes,
  };

  const blob = new Blob([JSON.stringify(payload, null, 2)], { type: 'application/json' });
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = 'miniaturelab-datos.json';
  link.click();
  URL.revokeObjectURL(url);
}
