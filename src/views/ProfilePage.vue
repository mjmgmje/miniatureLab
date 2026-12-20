<template>
  <AppPage :title="t('profile.title')">
    <EmptyState :title="t('profile.emptyTitle')" :body="t('profile.emptyBody')" />
    <section class="ml-surface ml-empty">
      <p class="ml-note">
        {{ appStore.supabaseConfigured ? t('profile.supabasePresent') : t('profile.supabaseMissing') }}
      </p>
      <p class="ml-note ml-muted">{{ t('app.temporaryIcon') }}</p>
    </section>
    <section class="ml-surface ml-empty">
      <h2>{{ t('profile.language') }}</h2>
      <ion-segment :value="appStore.locale" @ion-change="onLocaleChange">
        <ion-segment-button value="es">
          <ion-label>{{ t('profile.spanish') }}</ion-label>
        </ion-segment-button>
        <ion-segment-button value="en">
          <ion-label>{{ t('profile.english') }}</ion-label>
        </ion-segment-button>
      </ion-segment>
    </section>
  </AppPage>
</template>

<script setup lang="ts">
import { IonLabel, IonSegment, IonSegmentButton } from '@ionic/vue';
import { useI18n } from 'vue-i18n';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { isAppLocale } from '@/i18n';
import { useAppStore } from '@/stores/app';

const { t } = useI18n();
const appStore = useAppStore();

function onLocaleChange(event: CustomEvent<{ value?: string | number | null }>): void {
  const value = event.detail.value;
  if (typeof value === 'string' && isAppLocale(value)) {
    appStore.changeLocale(value);
  }
}
</script>
