<template>
  <ion-page>
    <div class="ml-tab-content">
      <ion-router-outlet />
    </div>
    <nav class="ml-section-bar">
      <button
        v-for="tab in tabs"
        :key="tab.path"
        type="button"
        class="ml-section-button"
        :class="{ 'is-selected': isSelected(tab.path) }"
        :aria-current="isSelected(tab.path) ? 'page' : undefined"
        @click="openSection(tab.path)"
      >
        <ion-icon aria-hidden="true" :icon="tab.icon" />
        <span>{{ t(tab.label) }}</span>
      </button>
    </nav>
  </ion-page>
</template>

<script setup lang="ts">
import { IonIcon, IonPage, IonRouterOutlet, useIonRouter } from '@ionic/vue';
import {
  albumsOutline,
  colorPaletteOutline,
  compassOutline,
  personOutline,
} from 'ionicons/icons';
import { useI18n } from 'vue-i18n';
import { useRoute } from 'vue-router';

const { t } = useI18n();
const route = useRoute();
const ionRouter = useIonRouter();

// A single outlet, not Ionic's independent per-tab navigation stacks.
const tabs = [
  { path: '/tabs/explore', icon: compassOutline, label: 'tabs.explore' },
  { path: '/tabs/collection', icon: albumsOutline, label: 'tabs.collection' },
  { path: '/tabs/paints', icon: colorPaletteOutline, label: 'tabs.paints' },
  { path: '/tabs/profile', icon: personOutline, label: 'tabs.profile' },
];

function isSelected(path: string): boolean {
  return route.path === path || route.path.startsWith(`${path}/`);
}

function openSection(path: string): void {
  if (route.fullPath !== path) {
    ionRouter.navigate(path, 'root', 'replace');
  }
}
</script>

<style scoped>
.ml-tab-content {
  position: relative;
  flex: 1;
  min-height: 0;
  overflow: hidden;
}

.ml-section-bar {
  display: flex;
  flex: 0 0 auto;
  background: var(--ml-chrome);
  padding: 6px 8px calc(8px + env(safe-area-inset-bottom, 0px));
}

.ml-section-button {
  display: flex;
  flex: 1;
  min-width: 0;
  min-height: 56px;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 4px;
  border: 0;
  border-radius: 14px;
  background: transparent;
  color: var(--ml-chrome-muted);
  font: inherit;
  font-size: 12px;
  cursor: pointer;
}

.ml-section-button ion-icon {
  font-size: 24px;
}

.ml-section-button.is-selected {
  background: rgba(141, 106, 164, 0.38);
  color: var(--ml-chrome-text);
}

.ml-section-button:focus-visible {
  outline: 2px solid var(--ml-chrome-text);
  outline-offset: -2px;
}
</style>
