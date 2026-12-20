import { defineStore } from 'pinia';
import { computed, ref } from 'vue';

import { isSupabaseConfigured, readPublicEnv } from '@/config/publicEnv';
import { DEFAULT_LOCALE, type AppLocale, setAppLocale } from '@/i18n';

export const useAppStore = defineStore('app', () => {
  const locale = ref<AppLocale>(DEFAULT_LOCALE);
  const publicEnv = readPublicEnv();

  const supabaseConfigured = computed(() => isSupabaseConfigured(publicEnv));

  function changeLocale(nextLocale: AppLocale): void {
    locale.value = nextLocale;
    setAppLocale(nextLocale);
  }

  return {
    locale,
    supabaseConfigured,
    changeLocale,
  };
});
