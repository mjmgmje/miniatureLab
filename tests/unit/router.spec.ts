import { describe, expect, it } from 'vitest';

import router, { TAB_PATHS } from '@/router';

describe('router', () => {
  it('redirige la raíz a Explorar', () => {
    const root = router.getRoutes().find((route) => route.path === '/');
    expect(root?.redirect).toBe('/tabs/explore');
  });

  it('expone las cuatro pestañas y proyectos desde Colección', () => {
    const paths = router.getRoutes().map((route) => route.path);
    for (const tabPath of TAB_PATHS) {
      expect(paths).toContain(tabPath);
    }
    expect(TAB_PATHS).not.toContain('/tabs/lab');
    expect(paths).toContain('/tabs/collection/projects');
    expect(paths).toContain('/tabs/collection/custom/new');
    expect(paths).toContain('/tabs/collection/catalog');
    expect(paths).toContain('/tabs/explore/:id');
    expect(paths).toContain('/tabs/collection/catalog/:id');
    expect(paths).toContain('/tabs/collection/projects/new');
    expect(paths).toContain('/tabs/collection/:id');
    expect(paths).toContain('/tabs/collection/projects/:id');
    expect(paths).toContain('/tabs/paints/new');
    expect(paths).toContain('/tabs/paints/catalog');
    expect(paths).toContain('/tabs/paints/:id');
    expect(paths).toContain('/tabs/profile/brands');
    const legacyScheme = router.getRoutes().find((route) => route.path === '/tabs/lab/:id');
    const legacyRecipe = router.getRoutes().find((route) => route.path === '/tabs/lab/recipes/:id');
    expect(legacyScheme?.redirect).toBe('/tabs/collection');
    expect(legacyRecipe?.redirect).toBe('/tabs/collection');
  });

  it('expone login y el callback de OAuth', () => {
    const paths = router.getRoutes().map((route) => route.path);
    expect(paths).toContain('/login');
    expect(paths).toContain('/auth/callback');
  });
});
