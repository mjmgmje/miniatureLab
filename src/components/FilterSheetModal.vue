<template>
  <ion-modal :is-open="open" @did-dismiss="$emit('close')">
    <ion-header>
      <ion-toolbar>
        <ion-title>{{ title }}</ion-title>
        <ion-buttons slot="end">
          <button class="ml-modal-close" type="button" @click="$emit('close')">
            {{ closeLabel }}
          </button>
        </ion-buttons>
      </ion-toolbar>
    </ion-header>
    <ion-content>
      <div class="ml-filter-sheet">
        <slot />
        <button class="ml-btn-secondary" type="button" @click="$emit('clear')">
          {{ clearLabel }}
        </button>
      </div>
    </ion-content>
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

defineProps<{
  open: boolean;
  title: string;
  closeLabel: string;
  clearLabel: string;
}>();

defineEmits<{
  close: [];
  clear: [];
}>();
</script>
