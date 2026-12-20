<template>
  <ion-page>
    <ion-tabs>
      <ion-router-outlet />
      <ion-tab-bar slot="bottom">
        <ion-tab-button tab="explore" href="/tabs/explore">
          <ion-icon aria-hidden="true" :icon="compassOutline" />
          <ion-label>{{ t('tabs.explore') }}</ion-label>
        </ion-tab-button>
        <ion-tab-button tab="collection" href="/tabs/collection">
          <ion-icon aria-hidden="true" :icon="albumsOutline" />
          <ion-label>{{ t('tabs.collection') }}</ion-label>
        </ion-tab-button>
        <ion-tab-button tab="lab" href="/tabs/lab">
          <ion-icon aria-hidden="true" :icon="flaskOutline" />
          <ion-label>{{ t('tabs.lab') }}</ion-label>
        </ion-tab-button>
        <ion-tab-button tab="paints" href="/tabs/paints">
          <ion-icon aria-hidden="true" :icon="colorPaletteOutline" />
          <ion-label>{{ t('tabs.paints') }}</ion-label>
        </ion-tab-button>
        <ion-tab-button tab="profile" href="/tabs/profile">
          <ion-icon aria-hidden="true" :icon="personOutline" />
          <ion-label>{{ t('tabs.profile') }}</ion-label>
        </ion-tab-button>
      </ion-tab-bar>
    </ion-tabs>
  </ion-page>
</template>

<script setup lang="ts">
import {
  IonIcon,
  IonLabel,
  IonPage,
  IonRouterOutlet,
  IonTabBar,
  IonTabButton,
  IonTabs,
} from '@ionic/vue';
import {
  albumsOutline,
  colorPaletteOutline,
  compassOutline,
  flaskOutline,
  personOutline,
} from 'ionicons/icons';
import { useI18n } from 'vue-i18n';

const { t } = useI18n();
</script>
