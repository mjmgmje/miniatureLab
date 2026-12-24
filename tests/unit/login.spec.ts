import { flushPromises, mount } from '@vue/test-utils';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { reactive } from 'vue';
import { createI18n } from 'vue-i18n';

import { LOGIN_PATH, POST_AUTH_PATH } from '@/config/authConstants';
import en from '@/i18n/locales/en';
import es from '@/i18n/locales/es';
import LoginPage from '@/views/LoginPage.vue';

const mocks = vi.hoisted(() => ({
  useAuthStore: vi.fn(),
  useRoute: vi.fn(),
  replace: vi.fn(),
}));

vi.mock('@/stores/auth', () => ({ useAuthStore: mocks.useAuthStore }));
vi.mock('vue-router', async (importOriginal) => ({
  ...(await importOriginal<Record<string, unknown>>()),
  useRouter: () => ({ replace: mocks.replace }),
  useRoute: mocks.useRoute,
}));

function mountLogin(
  locale: 'es' | 'en' = 'es',
  { isAuthenticated = false, path = LOGIN_PATH } = {},
) {
  const auth = reactive({
    configured: true,
    busy: false,
    errorMessage: null as string | null,
    isAuthenticated,
    loginWithGoogle: vi.fn(async () => {}),
  });
  const route = reactive({ path });
  mocks.useRoute.mockReturnValue(route);
  mocks.useAuthStore.mockReturnValue(auth);
  const wrapper = mount(LoginPage, {
    global: {
      plugins: [createI18n({ legacy: false, locale, messages: { es, en } })],
      stubs: {
        IonPage: { template: '<div><slot /></div>' },
        IonContent: { template: '<div><slot /></div>' },
        IonIcon: true,
        IonSpinner: true,
      },
    },
  });
  return { wrapper, auth, route };
}

describe('login', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('shows the brand, local hero photo and Google access', () => {
    const { wrapper } = mountLogin();
    expect(wrapper.text()).toContain('MiniatureLab');
    expect(wrapper.get('h1').text()).toBe('Tu taller de miniaturas');
    expect(wrapper.get('.ml-login-hero-image').attributes('src')).toBe('/login-workbench.webp');
    expect(wrapper.get('.ml-login-hero-image').attributes('alt')).toBe('');
    expect(wrapper.get('button').text()).toBe('Continuar con Google');
    expect(wrapper.text()).toContain('Solo cuentas autorizadas');
  });

  it('keeps the existing Google authentication and authenticated redirect', async () => {
    const { wrapper, auth } = mountLogin();
    auth.loginWithGoogle.mockImplementation(async () => { auth.isAuthenticated = true; });
    await wrapper.get('button').trigger('click');
    await flushPromises();

    expect(auth.loginWithGoogle).toHaveBeenCalledOnce();
    expect(mocks.replace).toHaveBeenCalledWith(POST_AUTH_PATH);
  });

  it('redirects automatically when the native Google callback arrives after the login call ends', async () => {
    const { wrapper, auth } = mountLogin();
    await wrapper.get('button').trigger('click');
    await flushPromises();

    expect(auth.loginWithGoogle).toHaveBeenCalledOnce();
    expect(mocks.replace).not.toHaveBeenCalled();

    auth.isAuthenticated = true;
    await flushPromises();

    expect(mocks.replace).toHaveBeenCalledOnce();
    expect(mocks.replace).toHaveBeenCalledWith(POST_AUTH_PATH);
    expect(auth.loginWithGoogle).toHaveBeenCalledOnce();
  });

  it('redirects an already authenticated user without opening Google again', async () => {
    const { auth } = mountLogin('es', { isAuthenticated: true });
    await flushPromises();

    expect(mocks.replace).toHaveBeenCalledOnce();
    expect(mocks.replace).toHaveBeenCalledWith(POST_AUTH_PATH);
    expect(auth.loginWithGoogle).not.toHaveBeenCalled();
  });

  it('does not redirect from a cached login page while a different route is active', async () => {
    const { auth, route } = mountLogin();
    route.path = '/tabs/collection';
    auth.isAuthenticated = true;
    await flushPromises();

    expect(mocks.replace).not.toHaveBeenCalled();
  });

  it('disables the action and announces the busy state during login', async () => {
    const { wrapper, auth } = mountLogin('en');
    auth.busy = true;
    await wrapper.vm.$nextTick();

    const button = wrapper.get('button');
    expect(button.attributes('disabled')).toBeDefined();
    expect(button.attributes('aria-busy')).toBe('true');
    expect(button.text()).toBe('Connecting to Google…');
    await button.trigger('click');
    expect(auth.loginWithGoogle).not.toHaveBeenCalled();
  });

  it('shows authentication errors and allows retrying', async () => {
    const { wrapper, auth } = mountLogin();
    auth.errorMessage = 'No se pudo completar el acceso.';
    await wrapper.vm.$nextTick();

    expect(wrapper.get('[role="alert"]').text()).toBe(auth.errorMessage);
    expect(wrapper.get('button').attributes('disabled')).toBeUndefined();
  });

  it('does not simulate login when Supabase is not configured', async () => {
    const { wrapper, auth } = mountLogin();
    auth.configured = false;
    await wrapper.vm.$nextTick();

    expect(wrapper.find('button').exists()).toBe(false);
    expect(wrapper.get('[role="status"]').text()).toContain('Supabase no está configurado');
  });
});
