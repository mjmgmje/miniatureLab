import { mount } from '@vue/test-utils';
import { describe, expect, it } from 'vitest';

import EmptyState from '@/components/EmptyState.vue';
import { i18n } from '@/i18n';
import es from '@/i18n/locales/es';

describe('EmptyState', () => {
  it('muestra un estado vacío honesto sin datos inventados', () => {
    const wrapper = mount(EmptyState, {
      props: {
        title: es.explore.emptyTitle,
        body: es.explore.emptyBody,
      },
      global: {
        plugins: [i18n],
      },
    });

    expect(wrapper.text()).toContain('El catálogo aún no está disponible');
    expect(wrapper.text()).toContain('no muestra datos de ejemplo');
    expect(wrapper.text()).not.toMatch(/Stormcast|Citadel|Mephiston|Abaddon/i);
  });
});
