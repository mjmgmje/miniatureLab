import type { Session } from '@supabase/supabase-js';
import { defineStore } from 'pinia';
import { computed, ref, watch } from 'vue';

import { isSupabaseConfigured } from '@/config/publicEnv';
import type { UserProfile } from '@/domain/profile';
import {
  assertAuthorizedSession,
  AuthUnauthorizedError,
  completeOAuthCallback,
  deleteOwnAccount,
  getCurrentSession,
  loadOwnProfile,
  registerNativeAuthListener,
  signInWithGoogle,
  signOut,
  subscribeToAuthChanges,
  updateOwnProfile,
} from '@/services/authService';
import { setCacheScope } from '@/services/dataCache';
import { useAppStore } from '@/stores/app';

export const useAuthStore = defineStore('auth', () => {
  const configured = computed(() => isSupabaseConfigured());
  const ready = ref(false);
  const busy = ref(false);
  const session = ref<Session | null>(null);
  const profile = ref<UserProfile | null>(null);
  watch(() => session.value?.user.id ?? null, setCacheScope, { flush: 'sync' });
  const errorMessage = ref<string | null>(null);

  const isAuthenticated = computed(() => session.value !== null);
  const email = computed(() => session.value?.user.email ?? null);

  let unsubscribeAuth: (() => void) | null = null;
  let unsubscribeNative: (() => void) | null = null;
  let initializePromise: Promise<void> | null = null;

  function setError(error: unknown): void {
    if (error instanceof Error && error.message) {
      errorMessage.value = error.message;
      return;
    }
    errorMessage.value = 'No se pudo completar la operación de cuenta.';
  }

  async function applySession(nextSession: Session | null): Promise<void> {
    if (!nextSession) {
      setCacheScope(null);
      session.value = null;
      profile.value = null;
      return;
    }

    const authorized = await assertAuthorizedSession(nextSession);
    session.value = authorized;
    if (!authorized) {
      profile.value = null;
      return;
    }

    profile.value = await loadOwnProfile();
    const appStore = useAppStore();
    if (profile.value.locale !== appStore.locale) {
      appStore.changeLocale(profile.value.locale);
    }
  }

  async function initialize(): Promise<void> {
    if (ready.value) {
      return;
    }

    if (!initializePromise) {
      initializePromise = (async () => {
        errorMessage.value = null;

        if (!configured.value) {
          ready.value = true;
          return;
        }

        try {
          const current = await getCurrentSession();
          await applySession(current);
        } catch (error) {
          session.value = null;
          profile.value = null;
          if (!(error instanceof AuthUnauthorizedError)) {
            setError(error);
          } else {
            errorMessage.value = error.message;
          }
        }

        unsubscribeAuth = subscribeToAuthChanges((nextSession) => {
          void applySession(nextSession).catch((error: unknown) => {
            session.value = null;
            profile.value = null;
            setError(error);
          });
        });

        unsubscribeNative = await registerNativeAuthListener(
          async (nextSession) => {
            await applySession(nextSession);
          },
          (error) => {
            setError(error);
          },
        );

        ready.value = true;
      })();
    }

    await initializePromise;
  }

  async function loginWithGoogle(): Promise<void> {
    busy.value = true;
    errorMessage.value = null;
    try {
      await signInWithGoogle();
    } catch (error) {
      setError(error);
      throw error;
    } finally {
      busy.value = false;
    }
  }

  async function syncSessionFromClient(): Promise<void> {
    if (!configured.value) {
      return;
    }

    try {
      const current = await getCurrentSession();
      if (!current) {
        return;
      }

      await applySession(current);
    } catch (error) {
      session.value = null;
      profile.value = null;
      setError(error);
    }
  }

  async function finishCallback(url: string): Promise<void> {
    busy.value = true;
    errorMessage.value = null;
    try {
      const nextSession = await completeOAuthCallback(url);
      await applySession(nextSession);
      if (!session.value) {
        await syncSessionFromClient();
      }
    } catch (error) {
      try {
        await syncSessionFromClient();
      } catch {
        session.value = null;
        profile.value = null;
      }

      if (!session.value) {
        setError(error);
        throw error;
      }
    } finally {
      busy.value = false;
    }
  }

  async function logout(): Promise<void> {
    busy.value = true;
    errorMessage.value = null;
    try {
      await signOut();
      setCacheScope(null);
      session.value = null;
      profile.value = null;
    } catch (error) {
      setError(error);
      throw error;
    } finally {
      busy.value = false;
    }
  }

  async function saveProfile(displayName: string, locale: 'es' | 'en'): Promise<void> {
    busy.value = true;
    errorMessage.value = null;
    try {
      profile.value = await updateOwnProfile({ displayName, locale });
      useAppStore().changeLocale(locale);
    } catch (error) {
      setError(error);
      throw error;
    } finally {
      busy.value = false;
    }
  }

  async function removeAccount(): Promise<void> {
    busy.value = true;
    errorMessage.value = null;
    try {
      await deleteOwnAccount();
      setCacheScope(null);
      session.value = null;
      profile.value = null;
    } catch (error) {
      setError(error);
      throw error;
    } finally {
      busy.value = false;
    }
  }

  function dispose(): void {
    unsubscribeAuth?.();
    unsubscribeNative?.();
    unsubscribeAuth = null;
    unsubscribeNative = null;
  }

  return {
    configured,
    ready,
    busy,
    session,
    profile,
    errorMessage,
    isAuthenticated,
    email,
    initialize,
    syncSessionFromClient,
    loginWithGoogle,
    finishCallback,
    logout,
    saveProfile,
    removeAccount,
    dispose,
  };
});
