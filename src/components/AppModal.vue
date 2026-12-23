<template>
  <ion-modal :class="modalClass" :is-open="open" @did-dismiss="$emit('close')">
    <ion-header>
      <ion-toolbar>
        <slot name="start" />
        <ion-title>{{ title }}</ion-title>
        <slot name="end">
          <ion-buttons slot="end">
            <button class="ml-modal-close" type="button" @click="$emit('close')">
              {{ closeLabel }}
            </button>
          </ion-buttons>
        </slot>
      </ion-toolbar>
    </ion-header>
    <ion-content>
      <slot />
    </ion-content>
    <slot name="footer" />
    <slot name="overlay" />
  </ion-modal>
</template>

<script setup lang="ts">
import {
  IonButtons,
  IonContent,
  IonHeader,
  IonModal,
  IonTitle,
  IonToolbar,
} from '@ionic/vue';

withDefaults(
  defineProps<{
    open: boolean;
    title: string;
    closeLabel?: string;
    modalClass?: string;
  }>(),
  {
    closeLabel: '',
    modalClass: '',
  },
);

defineEmits<{
  close: [];
}>();
</script>
