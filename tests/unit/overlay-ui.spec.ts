import { mount } from '@vue/test-utils';
import { describe, expect, it } from 'vitest';
import { createMemoryHistory, createRouter } from 'vue-router';

import AppModal from '@/components/AppModal.vue';
import BottomSheet from '@/components/BottomSheet.vue';
import DetailHero from '@/components/DetailHero.vue';
import LoadMore from '@/components/LoadMore.vue';
import { i18n } from '@/i18n';

const router = createRouter({
  history: createMemoryHistory(),
  routes: [{ path: '/', component: { template: '<div />' } }],
});

const ionicStubs = {
  IonModal: { template: '<div class="ion-modal"><slot /></div>', props: ['isOpen'] },
  IonHeader: { template: '<div><slot /></div>' },
  IonToolbar: { template: '<div><slot /></div>' },
  IonTitle: { template: '<div><slot /></div>' },
  IonButtons: { template: '<div><slot /></div>' },
  IonContent: { template: '<div class="ion-content"><slot /></div>' },
  IonIcon: true,
};

describe('AppModal', () => {
  it('muestra el título, el cierre y el contenido', async () => {
    const wrapper = mount(AppModal, {
      props: {
        open: true,
        title: 'Filtros',
        closeLabel: 'Cerrar',
      },
      slots: { default: '<p>Opciones</p>' },
      global: { stubs: ionicStubs },
    });

    expect(wrapper.text()).toContain('Filtros');
    expect(wrapper.text()).toContain('Opciones');
    await wrapper.get('.ml-modal-close').trigger('click');
    expect(wrapper.emitted('close')).toHaveLength(1);
  });
});

describe('BottomSheet', () => {
  it('abre el diálogo y lo cierra desde el botón', async () => {
    const wrapper = mount(BottomSheet, {
      attachTo: document.body,
      props: {
        open: true,
        title: 'Añadir miniatura',
        kind: 'choice',
      },
      slots: { default: '<p>Catálogo</p>' },
      global: {
        plugins: [i18n, router],
        stubs: { IonIcon: true },
      },
    });

    expect(document.body.textContent).toContain('Añadir miniatura');
    expect(document.body.textContent).toContain('Catálogo');
    document.body.querySelector<HTMLButtonElement>('.ml-bottom-sheet-close')?.click();
    expect(wrapper.emitted('close')).toHaveLength(1);
    wrapper.unmount();
  });
});

describe('DetailHero', () => {
  it('muestra la imagen o el recambio vacío', () => {
    const withImage = mount(DetailHero, {
      props: { src: '/mini.jpg', alt: 'Troll' },
    });
    expect(withImage.get('img').attributes('src')).toBe('/mini.jpg');

    const empty = mount(DetailHero, {
      props: { emptyLabel: 'Sin imagen' },
    });
    expect(empty.get('.ml-detail-hero-empty').text()).toBe('Sin imagen');
  });
});

describe('LoadMore', () => {
  it('emite el clic de cargar más', async () => {
    const wrapper = mount(LoadMore, {
      props: { label: 'Cargar más' },
    });

    await wrapper.get('button').trigger('click');
    expect(wrapper.emitted('click')).toHaveLength(1);
    expect(wrapper.text()).toContain('Cargar más');
  });
});
