<template>
  <section class="ml-action-empty">
    <img
      v-if="art"
      class="ml-action-empty-art"
      :src="art"
      alt=""
    >
    <h2>{{ title }}</h2>
    <p>{{ body }}</p>
    <router-link class="ml-action-empty-primary" :to="primaryTo">
      <ion-icon :icon="primaryIcon" aria-hidden="true" />
      {{ primaryLabel }}
    </router-link>
    <router-link class="ml-action-empty-secondary" :to="secondaryTo">
      <ion-icon :icon="secondaryIcon" aria-hidden="true" />
      {{ secondaryLabel }}
    </router-link>
  </section>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';

defineProps<{
  title: string;
  body: string;
  art?: string;
  primaryTo: string;
  primaryLabel: string;
  primaryIcon: string;
  secondaryTo: string;
  secondaryLabel: string;
  secondaryIcon: string;
}>();
</script>
