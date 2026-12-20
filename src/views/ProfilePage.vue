<template>
  <AppPage :title="t('profile.title')">
    <EmptyState
      v-if="!authStore.configured"
      :title="t('profile.emptyTitle')"
      :body="t('profile.supabaseMissing')"
    />

    <section v-else-if="!authStore.isAuthenticated" class="ml-surface ml-empty">
      <h2>{{ t('auth.loginTitle') }}</h2>
      <p class="ml-muted">{{ t('auth.loginBody') }}</p>
      <p v-if="authStore.errorMessage" class="ml-note">{{ authStore.errorMessage }}</p>
      <ion-button color="secondary" router-link="/login">
        {{ t('auth.googleButton') }}
      </ion-button>
    </section>

    <section v-else class="ml-surface ml-empty">
      <h2>{{ t('profile.accountTitle') }}</h2>
      <p class="ml-note">{{ authStore.email }}</p>
      <ion-input
        :label="t('profile.displayName')"
        label-placement="stacked"
        :value="displayName"
        @ion-input="onDisplayName"
      />
      <ion-button
        color="secondary"
        :disabled="authStore.busy"
        @click="onSaveProfile"
      >
        {{ t('profile.saveProfile') }}
      </ion-button>
      <ion-button fill="outline" :disabled="authStore.busy" @click="onLogout">
        {{ t('profile.signOut') }}
      </ion-button>
      <ion-button color="danger" fill="outline" :disabled="authStore.busy" @click="confirmDelete = true">
        {{ t('profile.deleteAccount') }}
      </ion-button>
      <p v-if="authStore.errorMessage" class="ml-note">{{ authStore.errorMessage }}</p>
      <p v-if="saved" class="ml-note">{{ t('profile.saved') }}</p>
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

    <section class="ml-surface ml-empty">
      <h2>{{ t('profile.theme') }}</h2>
      <ion-segment :value="appStore.theme" @ion-change="onThemeChange">
        <ion-segment-button value="grafito">
          <ion-label>{{ t('profile.themeGrafito') }}</ion-label>
        </ion-segment-button>
        <ion-segment-button value="piedra">
          <ion-label>{{ t('profile.themePiedra') }}</ion-label>
        </ion-segment-button>
      </ion-segment>
    </section>

    <ion-alert
      :is-open="confirmDelete"
      :header="t('profile.deleteAccount')"
      :message="t('profile.deleteConfirm')"
      :buttons="deleteButtons"
      @did-dismiss="confirmDelete = false"
    />
  </AppPage>
</template>

<script setup lang="ts">
import {
  IonAlert,
  IonButton,
  IonInput,
  IonLabel,
  IonSegment,
  IonSegmentButton,
} from '@ionic/vue';
import { computed, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { isAppTheme } from '@/domain/theme';
import { isAppLocale } from '@/i18n';
import { useAppStore } from '@/stores/app';
import { useAuthStore } from '@/stores/auth';

const { t } = useI18n();
const router = useRouter();
const appStore = useAppStore();
const authStore = useAuthStore();

const displayName = ref(authStore.profile?.displayName ?? '');
const saved = ref(false);
const confirmDelete = ref(false);

watch(
  () => authStore.profile?.displayName,
  (value) => {
    displayName.value = value ?? '';
  },
);

const deleteButtons = computed(() => [
  {
    text: t('profile.cancel'),
    role: 'cancel',
  },
  {
    text: t('profile.deleteAccount'),
    role: 'destructive',
    handler: () => {
      void onDeleteAccount();
    },
  },
]);

function onDisplayName(event: CustomEvent<{ value?: string | null }>): void {
  displayName.value = event.detail.value ?? '';
}

async function onSaveProfile(): Promise<void> {
  saved.value = false;
  await authStore.saveProfile(displayName.value, appStore.locale);
  saved.value = true;
}

async function onLogout(): Promise<void> {
  await authStore.logout();
  await router.replace('/login');
}

async function onDeleteAccount(): Promise<void> {
  await authStore.removeAccount();
  await router.replace('/login');
}

function onLocaleChange(event: CustomEvent<{ value?: string | number | null }>): void {
  const value = event.detail.value;
  if (typeof value === 'string' && isAppLocale(value)) {
    appStore.changeLocale(value);
    if (authStore.isAuthenticated) {
      void authStore.saveProfile(displayName.value, value);
    }
  }
}

function onThemeChange(event: CustomEvent<{ value?: string | number | null }>): void {
  const value = event.detail.value;
  if (typeof value === 'string' && isAppTheme(value)) {
    appStore.changeTheme(value);
  }
}
</script>
