<template>
  <ion-page>
    <ion-header>
      <div class="ml-header" :class="{ 'is-compact': titlePlacement !== 'header' }">
        <div class="ml-header-brand-row">
          <button
            v-if="showBack"
            class="ml-back-button"
            type="button"
            :aria-label="backText || t('common.back')"
            @click="goBack"
          >
            <ion-icon :icon="chevronBackOutline" />
          </button>
          <BrandMark :label="titlePlacement === 'brand' ? title : undefined" />
        </div>
        <div v-if="titlePlacement === 'header'" class="ml-header-title-row">
          <div>
            <h1>{{ title }}</h1>
            <p v-if="subtitle" class="ml-header-subtitle">{{ subtitle }}</p>
          </div>
          <slot name="actions" />
        </div>
      </div>
    </ion-header>
    <ion-content :fullscreen="true">
      <div class="ml-page ml-stack">
        <div v-if="titlePlacement === 'content'" class="ml-page-title-row">
          <div>
            <h1>{{ title }}</h1>
            <p v-if="subtitle" class="ml-header-subtitle">{{ subtitle }}</p>
          </div>
          <slot name="actions" />
        </div>
        <slot />
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import { IonContent, IonHeader, IonIcon, IonPage } from '@ionic/vue';
import { chevronBackOutline } from 'ionicons/icons';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';

import BrandMark from '@/components/BrandMark.vue';

const props = withDefaults(
  defineProps<{
    title: string;
    subtitle?: string;
    showBack?: boolean;
    backHref?: string;
    backText?: string;
    titlePlacement?: 'header' | 'content' | 'brand';
  }>(),
  {
    subtitle: '',
    showBack: false,
    backHref: '/tabs/collection',
    backText: '',
    titlePlacement: 'header',
  },
);

const { t } = useI18n();
const router = useRouter();

function goBack(): void {
  if (window.history.length > 1) {
    router.back();
    return;
  }
  void router.replace(props.backHref);
}
</script>
