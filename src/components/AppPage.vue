<template>
  <ion-page>
    <ion-header :translucent="true">
      <ion-toolbar>
        <ion-buttons v-if="showBack" slot="start">
          <ion-back-button :default-href="backHref" :text="backText || t('common.backToCollection')" />
        </ion-buttons>
        <ion-title>{{ title }}</ion-title>
      </ion-toolbar>
    </ion-header>
    <ion-content :fullscreen="true" class="ion-padding">
      <ion-header collapse="condense">
        <ion-toolbar>
          <ion-title size="large">{{ title }}</ion-title>
        </ion-toolbar>
      </ion-header>
      <div class="ml-page ml-stack">
        <BrandMark />
        <slot />
      </div>
    </ion-content>
  </ion-page>
</template>

<script setup lang="ts">
import {
  IonBackButton,
  IonButtons,
  IonContent,
  IonHeader,
  IonPage,
  IonTitle,
  IonToolbar,
} from '@ionic/vue';
import { useI18n } from 'vue-i18n';

import BrandMark from '@/components/BrandMark.vue';

withDefaults(
  defineProps<{
    title: string;
    showBack?: boolean;
    backHref?: string;
    backText?: string;
  }>(),
  {
    showBack: false,
    backHref: '/tabs/collection',
    backText: '',
  },
);

const { t } = useI18n();
</script>
