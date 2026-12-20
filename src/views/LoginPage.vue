<template>
  <ion-page>
    <ion-header>
      <div class="ml-header">
        <div class="ml-header-brand-row">
          <BrandMark />
        </div>
        <div class="ml-header-title-row">
          <div>
            <h1>{{ t('auth.loginTitle') }}</h1>
          </div>
        </div>
      </div>
    </ion-header>
    <ion-content :fullscreen="true">
      <div class="ml-page ml-stack">
        <section class="ml-surface ml-empty">
          <p class="ml-muted">{{ t('auth.loginBody') }}</p>
          <p v-if="!authStore.configured" class="ml-note">{{ t('profile.supabaseMissing') }}</p>
          <p v-else-if="authStore.errorMessage" class="ml-note">{{ authStore.errorMessage }}</p>
          <ion-button
            v-if="authStore.configured"
            expand="block"
            color="primary"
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
import { IonButton, IonContent, IonHeader, IonPage } from '@ionic/vue';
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
