<template>
  <div class="ml-load-switch" :aria-busy="pending">
    <Transition name="ml-load">
      <div v-if="pending" key="pending" class="ml-load-layer">
        <slot name="pending" />
      </div>
    </Transition>
    <Transition name="ml-load">
      <div v-if="!pending" key="ready" class="ml-load-layer">
        <slot />
      </div>
    </Transition>
  </div>
</template>

<script setup lang="ts">
defineProps<{
  pending: boolean;
}>();
</script>
