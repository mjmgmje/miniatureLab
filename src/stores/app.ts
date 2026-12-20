import { defineStore } from 'pinia';
import { computed, ref } from 'vue';

import { isSupabaseConfigured, readPublicEnv } from '@/config/publicEnv';
import {
  applyTheme,
  persistTheme,
  readStoredTheme,
  type AppTheme,
} from '@/domain/theme';
import { DEFAULT_LOCALE, type AppLocale, setAppLocale } from '@/i18n';

export const useAppStore = defineStore('app', () => {
  const locale = ref<AppLocale>(DEFAULT_LOCALE);
  const theme = ref<AppTheme>(readStoredTheme());
  const publicEnv = readPublicEnv();

  const supabaseConfigured = computed(() => isSupabaseConfigured(publicEnv));

  function changeLocale(nextLocale: AppLocale): void {
    locale.value = nextLocale;
    setAppLocale(nextLocale);
  }

  function changeTheme(nextTheme: AppTheme): void {
    theme.value = nextTheme;
    persistTheme(nextTheme);
    applyTheme(nextTheme);
  }

  function initializeTheme(): void {
    applyTheme(theme.value);
  }

  return {
    locale,
    theme,
    supabaseConfigured,
    changeLocale,
    changeTheme,
    initializeTheme,
  };
});
