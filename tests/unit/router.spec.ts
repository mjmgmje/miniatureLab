import { describe, expect, it } from 'vitest';

import router, { TAB_PATHS } from '@/router';

describe('router', () => {
  it('redirige la raíz a Explorar', () => {
    const root = router.getRoutes().find((route) => route.path === '/');
    expect(root?.redirect).toBe('/tabs/explore');
  });

  it('expone las cinco pestañas y proyectos desde Colección', () => {
    const paths = router.getRoutes().map((route) => route.path);
    for (const tabPath of TAB_PATHS) {
      expect(paths).toContain(tabPath);
    }
    expect(paths).toContain('/tabs/collection/projects');
  });

  it('expone login y el callback de OAuth', () => {
    const paths = router.getRoutes().map((route) => route.path);
    expect(paths).toContain('/login');
    expect(paths).toContain('/auth/callback');
  });
});
