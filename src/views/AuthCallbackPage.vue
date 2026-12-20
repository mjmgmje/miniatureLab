<template>
  <ion-page>
    <ion-content :fullscreen="true" class="ion-padding">
      <div class="ml-page ml-stack">
        <BrandMark />
        <section class="ml-surface ml-empty">
          <h1>{{ t('auth.callbackTitle') }}</h1>
          <p class="ml-muted">{{ statusText }}</p>
        </section>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { IonContent, IonPage } from '@ionic/vue';
import { computed, onMounted, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import BrandMark from '@/components/BrandMark.vue';
import { useAuthStore } from '@/stores/auth';

const { t } = useI18n();
const router = useRouter();
const authStore = useAuthStore();
const failed = ref(false);

const statusText = computed(() => {
  if (failed.value) {
    return authStore.errorMessage ?? t('auth.callbackError');
  }
  return t('auth.callbackBody');
});

onMounted(async () => {
  try {
    await authStore.finishCallback(window.location.href);
    await router.replace(authStore.isAuthenticated ? '/tabs/profile' : '/login');
  } catch {
    failed.value = true;
    await router.replace('/login');
  }
});
</script>
