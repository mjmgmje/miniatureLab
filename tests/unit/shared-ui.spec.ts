import { mount } from '@vue/test-utils';
import { describe, expect, it } from 'vitest';
import { createMemoryHistory, createRouter } from 'vue-router';

import ActionEmpty from '@/components/ActionEmpty.vue';
import FilterSelect from '@/components/FilterSelect.vue';
import FormField from '@/components/FormField.vue';
import PickerField from '@/components/PickerField.vue';
import StatusGroup from '@/components/StatusGroup.vue';

const router = createRouter({
  history: createMemoryHistory(),
  routes: [
    { path: '/catalog', component: { template: '<div />' } },
    { path: '/custom', component: { template: '<div />' } },
  ],
});

describe('StatusGroup', () => {
  it('muestra la etiqueta, el recuento y oculta el contenido al plegar', async () => {
    const wrapper = mount(StatusGroup, {
      props: {
        label: 'En proceso',
        count: 2,
        status: 'in_progress',
        collapsed: false,
      },
      slots: { default: '<p>Carta</p>' },
      global: { stubs: { IonIcon: true } },
    });

    expect(wrapper.text()).toContain('En proceso (2)');
    expect(wrapper.text()).toContain('Carta');

    await wrapper.setProps({ collapsed: true });
    expect(wrapper.text()).not.toContain('Carta');
    await wrapper.get('button').trigger('click');
    expect(wrapper.emitted('toggle')).toHaveLength(1);
  });
});

describe('ActionEmpty', () => {
  it('ofrece las dos acciones del inventario vacío', () => {
    const wrapper = mount(ActionEmpty, {
      props: {
        title: 'Sin miniaturas',
        body: 'Añade la primera',
        primaryTo: '/catalog',
        primaryLabel: 'Explorar catálogo',
        primaryIcon: 'layers',
        secondaryTo: '/custom',
        secondaryLabel: 'Añadir propia',
        secondaryIcon: 'add',
      },
      global: {
        plugins: [router],
        stubs: { IonIcon: true },
      },
    });

    expect(wrapper.text()).toContain('Sin miniaturas');
    expect(wrapper.get('.ml-action-empty-primary').attributes('href')).toBe('/catalog');
    expect(wrapper.get('.ml-action-empty-secondary').attributes('href')).toBe('/custom');
  });
});

describe('FormField', () => {
  it('emite el texto escrito', async () => {
    const wrapper = mount(FormField, {
      props: { label: 'Nombre', modelValue: '' },
    });

    await wrapper.get('input').setValue('Troll');
    expect(wrapper.emitted('update:modelValue')?.[0]).toEqual(['Troll']);
  });
});

describe('PickerField', () => {
  it('muestra el valor y abre el selector', async () => {
    const wrapper = mount(PickerField, {
      props: { label: 'Estado', value: 'Imprimada', status: 'primed' },
      global: { stubs: { IonIcon: true } },
    });

    expect(wrapper.text()).toContain('Imprimada');
    await wrapper.get('button').trigger('click');
    expect(wrapper.emitted('open')).toHaveLength(1);
  });
});

describe('FilterSelect', () => {
  it('reenvía el valor elegido', async () => {
    const wrapper = mount(FilterSelect, {
      props: {
        label: 'Estado',
        modelValue: 'all',
        options: [
          { value: 'all', label: 'Todos' },
          { value: 'primed', label: 'Imprimada' },
        ],
      },
      global: {
        stubs: {
          IonSelect: {
            template: '<div class="ion-select" @click="$emit(\'ionChange\', { detail: { value: \'primed\' } })"><slot /></div>',
          },
          IonSelectOption: { template: '<div><slot /></div>' },
        },
      },
    });

    await wrapper.get('.ion-select').trigger('click');
    expect(wrapper.emitted('update:modelValue')?.[0]).toEqual(['primed']);
  });
});
