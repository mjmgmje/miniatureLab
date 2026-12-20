<template>
  <ion-page>
    <ion-content :fullscreen="true" class="ion-padding">
      <div class="ml-page ml-stack">
        <BrandMark />
        <section class="ml-surface ml-empty">
          <h1>{{ t('auth.loginTitle') }}</h1>
          <p class="ml-muted">{{ t('auth.loginBody') }}</p>
          <p v-if="!authStore.configured" class="ml-note">{{ t('profile.supabaseMissing') }}</p>
          <p v-else-if="authStore.errorMessage" class="ml-note">{{ authStore.errorMessage }}</p>
          <ion-button
            v-if="authStore.configured"
            expand="block"
            color="secondary"
            :disabled="authStore.busy"
            @click="onLogin"
          >
            {{ t('auth.googleButton') }}
          </ion-button>
        </section>
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { IonButton, IonContent, IonPage } from '@ionic/vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import BrandMark from '@/components/BrandMark.vue';
import { POST_AUTH_PATH } from '@/config/authConstants';
import { useAuthStore } from '@/stores/auth';

const { t } = useI18n();
const router = useRouter();
const authStore = useAuthStore();

async function onLogin(): Promise<void> {
  await authStore.loginWithGoogle();
  if (authStore.isAuthenticated) {
    await router.replace(POST_AUTH_PATH);
  }
}
</script>
