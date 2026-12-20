<template>
  <AppPage :title="t('profile.title')" title-placement="content">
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

    <template v-else>
      <button class="ml-profile-hero" type="button" @click="nameOpen = true">
        <span class="ml-avatar">{{ initials }}</span>
        <span>
          <strong>{{ shownName }}</strong>
          <span class="ml-muted">{{ t('profile.googleAccount') }}</span>
        </span>
      </button>

      <p class="ml-profile-section">{{ t('profile.accountSection') }}</p>
      <section class="ml-surface ml-settings">
        <button class="ml-settings-row" type="button" @click="appearanceOpen = true">
          <ion-icon :icon="moonOutline" />
          <span>{{ t('profile.theme') }}</span>
          <span class="ml-settings-value">{{ themeLabel }}</span>
          <ion-icon :icon="chevronForwardOutline" />
        </button>
        <button class="ml-settings-row" type="button" @click="languageOpen = true">
          <ion-icon :icon="globeOutline" />
          <span>{{ t('profile.language') }}</span>
          <span class="ml-settings-value">{{ languageLabel }}</span>
          <ion-icon :icon="chevronForwardOutline" />
        </button>
        <button class="ml-settings-row" type="button" @click="openBrands">
          <ion-icon :icon="flaskOutline" />
          <span>{{ t('profile.paintBrands') }}</span>
          <ion-icon :icon="chevronForwardOutline" />
        </button>
        <button class="ml-settings-row" type="button" :disabled="exporting" @click="onExport">
          <ion-icon :icon="downloadOutline" />
          <span>{{ t('profile.exportData') }}</span>
          <ion-icon :icon="chevronForwardOutline" />
        </button>
        <button class="ml-settings-row is-signout" type="button" :disabled="authStore.busy" @click="onLogout">
          <ion-icon :icon="logOutOutline" />
          <span>{{ t('profile.signOut') }}</span>
          <ion-icon :icon="chevronForwardOutline" />
        </button>
      </section>

      <p v-if="message" class="ml-note">{{ message }}</p>
      <p v-if="authStore.errorMessage" class="ml-note">{{ authStore.errorMessage }}</p>
      <button class="ml-text-button ml-profile-delete" type="button" @click="confirmDelete = true">
        {{ t('profile.deleteAccount') }}
      </button>
    </template>

    <ion-modal :is-open="nameOpen" @did-dismiss="nameOpen = false">
      <ion-header>
        <ion-toolbar>
          <ion-title>{{ t('profile.displayName') }}</ion-title>
          <ion-buttons slot="end">
            <ion-button @click="nameOpen = false">{{ t('common.close') }}</ion-button>
          </ion-buttons>
        </ion-toolbar>
      </ion-header>
      <ion-content>
        <div class="ml-filter-sheet">
          <ion-input
            :label="t('profile.displayName')"
            label-placement="stacked"
            :value="displayName"
            @ion-input="displayName = String($event.detail.value ?? '')"
          />
          <ion-button color="primary" :disabled="authStore.busy" @click="onSaveProfile">
            {{ t('profile.saveProfile') }}
          </ion-button>
        </div>
      </ion-content>
    </ion-modal>

    <ion-action-sheet
      :is-open="appearanceOpen"
      :header="t('profile.theme')"
      :buttons="appearanceButtons"
      @did-dismiss="appearanceOpen = false"
    />
    <ion-action-sheet
      :is-open="languageOpen"
      :header="t('profile.language')"
      :buttons="languageButtons"
      @did-dismiss="languageOpen = false"
    />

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
  IonActionSheet,
  IonAlert,
  IonButton,
  IonButtons,
  IonContent,
  IonHeader,
  IonIcon,
  IonInput,
  IonModal,
  IonTitle,
  IonToolbar,
} from '@ionic/vue';
import {
  chevronForwardOutline,
  downloadOutline,
  flaskOutline,
  globeOutline,
  logOutOutline,
  moonOutline,
} from 'ionicons/icons';
import { computed, ref, watch } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { googleAccountName, profileDisplayName, profileInitials } from '@/domain/profileDisplay';
import { isAppLocale } from '@/i18n';
import { exportOwnData } from '@/services/exportService';
import { useAppStore } from '@/stores/app';
import { useAuthStore } from '@/stores/auth';

const { t } = useI18n();
const router = useRouter();
const appStore = useAppStore();
const authStore = useAuthStore();

const displayName = ref(authStore.profile?.displayName ?? '');
const nameOpen = ref(false);
const appearanceOpen = ref(false);
const languageOpen = ref(false);
const confirmDelete = ref(false);
const exporting = ref(false);
const message = ref<string | null>(null);

watch(
  () => authStore.profile?.displayName,
  (value) => {
    displayName.value = value ?? '';
  },
);

const shownName = computed(() =>
  profileDisplayName({
    displayName: authStore.profile?.displayName,
    googleName: googleAccountName(authStore.session?.user.user_metadata),
    email: authStore.email,
  }),
);
const initials = computed(() => profileInitials(shownName.value));
const themeLabel = computed(() =>
  appStore.theme === 'grafito' ? t('profile.themeDark') : t('profile.themeLight'),
);
const languageLabel = computed(() =>
  appStore.locale === 'en' ? t('profile.english') : t('profile.spanish'),
);

const appearanceButtons = computed(() => [
  {
    text: t('profile.themeDark'),
    handler: () => {
      appStore.changeTheme('grafito');
    },
  },
  {
    text: t('profile.themeLight'),
    handler: () => {
      appStore.changeTheme('piedra');
    },
  },
  { text: t('common.cancel'), role: 'cancel' as const },
]);
const languageButtons = computed(() => [
  {
    text: t('profile.spanish'),
    handler: () => {
      onLocaleChange('es');
    },
  },
  {
    text: t('profile.english'),
    handler: () => {
      onLocaleChange('en');
    },
  },
  { text: t('common.cancel'), role: 'cancel' as const },
]);
const deleteButtons = computed(() => [
  { text: t('profile.cancel'), role: 'cancel' },
  {
    text: t('profile.deleteAccount'),
    role: 'destructive',
    handler: () => {
      void onDeleteAccount();
    },
  },
]);

async function onSaveProfile(): Promise<void> {
  message.value = null;
  await authStore.saveProfile(displayName.value, appStore.locale);
  nameOpen.value = false;
  message.value = t('profile.saved');
}

async function onLogout(): Promise<void> {
  await authStore.logout();
  await router.replace('/login');
}

async function onDeleteAccount(): Promise<void> {
  await authStore.removeAccount();
  await router.replace('/login');
}

function onLocaleChange(value: string): void {
  if (!isAppLocale(value)) {
    return;
  }
  appStore.changeLocale(value);
  if (authStore.isAuthenticated) {
    void authStore.saveProfile(displayName.value || shownName.value, value);
  }
}

function openBrands(): void {
  void router.push('/tabs/profile/brands');
}

async function onExport(): Promise<void> {
  exporting.value = true;
  message.value = null;
  try {
    await exportOwnData();
    message.value = t('profile.exported');
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('profile.exportError');
  } finally {
    exporting.value = false;
  }
}
</script>
