<template>
  <component
    :is="rootTag"
    ref="root"
    class="ml-surface ml-item-card"
    :class="cardClass"
    v-bind="rootBind"
  >
    <component
      :is="mainTag"
      class="ml-item-card-main"
      v-bind="mainBind"
    >
      <span
        v-if="swatch != null"
        class="ml-paint-swatch"
        :style="{ background: swatch }"
      />
      <img
        v-else-if="imageSrc"
        class="ml-thumb"
        :src="imageSrc"
        loading="lazy"
        decoding="async"
        :alt="imageAlt || title"
      >
      <div v-else class="ml-thumb ml-thumb-fallback">{{ fallback }}</div>

      <div class="ml-item-card-copy">
        <h2>{{ title }}</h2>
        <p v-if="subtitle" class="ml-muted">{{ subtitle }}</p>
        <span v-if="ownedLabel" class="ml-owned-chip">
          <ion-icon :icon="checkmarkOutline" aria-hidden="true" />
          {{ ownedLabel }}
        </span>
        <div v-if="progress !== undefined" class="ml-progress">
          <span :style="{ width: `${progress}%` }" />
        </div>
      </div>

      <ion-icon
        v-if="trailing === 'chevron'"
        class="ml-chevron"
        :icon="chevronForwardOutline"
      />
    </component>

    <span
      v-if="trailing === 'owned'"
      class="ml-catalog-owned"
      :aria-label="actionLabel || ownedLabel"
    >
      <ion-icon :icon="checkmarkOutline" aria-hidden="true" />
    </span>
    <button
      v-else-if="trailing === 'add' || trailing === 'remove'"
      class="ml-catalog-add"
      type="button"
      :disabled="actionDisabled"
      :aria-label="actionLabel"
      @click="$emit('action')"
    >
      <ion-icon
        :icon="trailing === 'remove' ? removeOutline : addOutline"
        aria-hidden="true"
      />
    </button>
  </component>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import {
  addOutline,
  checkmarkOutline,
  chevronForwardOutline,
  removeOutline,
} from 'ionicons/icons';
import { computed, onMounted, onUnmounted, ref } from 'vue';

export type ItemCardTrailing = 'none' | 'chevron' | 'add' | 'remove' | 'owned';
export type ItemCardSize = 'default' | 'project' | 'dense';

const props = withDefaults(
  defineProps<{
    title: string;
    subtitle?: string;
    to?: string;
    imageSrc?: string | null;
    imageAlt?: string;
    fallback?: string;
    swatch?: string | null;
    trailing?: ItemCardTrailing;
    actionLabel?: string;
    actionDisabled?: boolean;
    ownedLabel?: string;
    progress?: number;
    size?: ItemCardSize;
  }>(),
  {
    subtitle: '',
    to: '',
    imageSrc: null,
    imageAlt: '',
    fallback: '',
    trailing: 'none',
    actionLabel: '',
    actionDisabled: false,
    ownedLabel: '',
    size: 'default',
  },
);

const emit = defineEmits<{
  action: [];
  visible: [];
}>();
const root = ref<HTMLElement | { $el: HTMLElement } | null>(null);
let observer: IntersectionObserver | null = null;
onMounted(() => {
  const el = root.value instanceof HTMLElement ? root.value : root.value?.$el;
  if (!el || typeof IntersectionObserver === 'undefined') { emit('visible'); return; }
  observer = new IntersectionObserver((entries) => {
    if (entries.some((entry) => entry.isIntersecting)) emit('visible');
  }, { rootMargin: '250px' });
  observer.observe(el);
});
onUnmounted(() => observer?.disconnect());

const hasAction = computed(
  () => props.trailing === 'add' || props.trailing === 'remove' || props.trailing === 'owned',
);

const rootTag = computed(() => {
  if (hasAction.value || !props.to) {
    return 'article';
  }
  return 'router-link';
});

const mainTag = computed(() => (hasAction.value && props.to ? 'router-link' : 'div'));

const rootBind = computed(() => {
  if (!hasAction.value && props.to) {
    return { to: props.to };
  }
  return {};
});

const mainBind = computed(() => {
  if (hasAction.value && props.to) {
    return { to: props.to };
  }
  return {};
});

const cardClass = computed(() => ({
  'has-action': hasAction.value,
  'has-chevron': props.trailing === 'chevron',
  'is-project': props.size === 'project',
  'is-dense': props.size === 'dense',
}));
</script>
