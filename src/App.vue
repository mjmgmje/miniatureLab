<template>
  <ion-app>
    <ion-router-outlet v-if="routeReady" />
    <div v-else class="ml-startup" role="status" aria-live="polite">
      <BrandMark />
      <ion-spinner v-if="!startupFailed" name="crescent" />
      <button v-else class="ml-btn-primary" type="button" @click="retry">{{ t('common.retry') }}</button>
    </div>
  </ion-app>
</template>

<script setup lang="ts">
import { IonApp, IonRouterOutlet, IonSpinner } from '@ionic/vue';
import { ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import BrandMark from '@/components/BrandMark.vue';

const router = useRouter();
const { t } = useI18n();
const routeReady = ref(false);
const startupFailed = ref(false);
void router.isReady().then(() => { routeReady.value = true; }).catch(() => { startupFailed.value = true; });

function retry(): void { window.location.reload(); }
</script>

<style scoped>
.ml-startup {
  flex: 1;
  display: grid;
  place-content: center;
  justify-items: center;
  gap: 20px;
  background: var(--ml-chrome);
  color: var(--ml-chrome-text);
}
</style>
