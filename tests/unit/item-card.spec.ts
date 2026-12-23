import { mount } from '@vue/test-utils';
import { describe, expect, it } from 'vitest';
import { createMemoryHistory, createRouter } from 'vue-router';

import ItemCard from '@/components/ItemCard.vue';

const router = createRouter({
  history: createMemoryHistory(),
  routes: [{ path: '/item/:id', component: { template: '<div />' } }],
});

function mountCard(props: Record<string, unknown>) {
  return mount(ItemCard, {
    props: {
      title: 'Intercessor',
      ...props,
    },
    global: {
      plugins: [router],
      stubs: { IonIcon: true },
    },
  });
}

describe('ItemCard', () => {
  it('muestra miniatura, título, subtítulo y enlace', () => {
    const wrapper = mountCard({
      subtitle: 'Ultramarines',
      to: '/item/1',
      imageSrc: '/mini.jpg',
      trailing: 'chevron',
    });

    expect(wrapper.get('a').attributes('href')).toBe('/item/1');
    expect(wrapper.get('img').attributes('src')).toBe('/mini.jpg');
    expect(wrapper.text()).toContain('Intercessor');
    expect(wrapper.text()).toContain('Ultramarines');
    expect(wrapper.find('.ml-chevron').exists()).toBe(true);
  });

  it('usa el recambio cuando no hay imagen y la muestra de color cuando hay swatch', () => {
    const fallback = mountCard({ fallback: 'Catálogo' });
    expect(fallback.get('.ml-thumb-fallback').text()).toBe('Catálogo');

    const paint = mountCard({
      title: 'Mephiston Red',
      swatch: '#9a1115',
    });
    expect(paint.find('img').exists()).toBe(false);
    expect(paint.get('.ml-paint-swatch').attributes('style')).toContain('background');
  });

  it('separa el enlace de la acción de añadir', async () => {
    const wrapper = mountCard({
      to: '/item/1',
      trailing: 'add',
      actionLabel: 'Añadir',
    });

    expect(wrapper.get('article').classes()).toContain('has-action');
    expect(wrapper.get('a').attributes('href')).toBe('/item/1');
    await wrapper.get('button').trigger('click');
    expect(wrapper.emitted('action')).toHaveLength(1);
  });
});
