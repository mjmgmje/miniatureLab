import { mount } from '@vue/test-utils';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { createMemoryHistory, createRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import TabsPage from '@/views/TabsPage.vue';
import { i18n } from '@/i18n';

const { navigate } = vi.hoisted(() => ({ navigate: vi.fn() }));

vi.mock('@ionic/vue', async (importOriginal) => ({
  ...await importOriginal<typeof import('@ionic/vue')>(),
  useIonRouter: () => ({ navigate }),
}));

const stub = { template: '<div><slot /></div>' };
const stubs = {
  IonPage: stub,
  IonRouterOutlet: stub,
  IonHeader: stub,
  IonContent: stub,
  IonIcon: true,
};

async function routerAt(path: string) {
  const router = createRouter({
    history: createMemoryHistory(),
    routes: [{ path: '/:pathMatch(.*)*', component: stub }],
  });
  await router.push(path);
  return router;
}

describe('section navigation', () => {
  beforeEach(() => { navigate.mockClear(); });

  it('switches to the requested root instead of restoring a previous tab detail', async () => {
    const router = await routerAt('/tabs/collection/miniature-1');
    const wrapper = mount(TabsPage, { global: { plugins: [router, i18n], stubs } });
    const buttons = wrapper.findAll('button');
    expect(buttons[1]!.attributes('aria-current')).toBe('page');
    await buttons[0]!.trigger('click');
    expect(navigate).toHaveBeenLastCalledWith('/tabs/explore', 'root', 'replace');
    await buttons[1]!.trigger('click');
    expect(navigate).toHaveBeenLastCalledWith('/tabs/collection', 'root', 'replace');
  });

  it('does not navigate again when already at the section root', async () => {
    const router = await routerAt('/tabs/paints');
    const wrapper = mount(TabsPage, { global: { plugins: [router, i18n], stubs } });
    await wrapper.findAll('button')[2]!.trigger('click');
    expect(navigate).not.toHaveBeenCalled();
  });

  it('uses the declared parent for the header back button regardless of prior routes', async () => {
    const router = await routerAt('/tabs/profile');
    await router.push('/tabs/collection/projects/project-1');
    const wrapper = mount(AppPage, {
      props: { title: 'Project', showBack: true, backHref: '/tabs/collection/projects' },
      global: { plugins: [router, i18n], stubs },
    });
    await wrapper.get('.ml-back-button').trigger('click');
    expect(navigate).toHaveBeenCalledWith('/tabs/collection/projects', 'root', 'replace');
  });
});
