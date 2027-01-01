<template>
  <section class="ml-stack">
    <p v-if="error" class="ml-note">{{ error }}</p>
    <p v-if="pending" class="ml-note">{{ t('common.loading') }}</p>
    <EmptyState
      v-if="!hasContent && !pending && !error"
      :show-chip="false"
      :title="t('item.noRulesheetTitle')"
      :body="t('item.noRulesheet')"
    />

    <article v-if="showProfile" class="ml-surface ml-sheet-card">
      <div class="ml-sheet-card-head">
        <h2>{{ t('item.gameProfile') }}</h2>
        <span v-if="pointsLabel" class="ml-sheet-points">{{ pointsLabel }}</span>
      </div>
      <p v-if="sheet?.role" class="ml-muted">{{ sheet.role }}</p>
      <div v-if="profileStats.length" class="ml-sheet-stats">
        <div v-for="stat in profileStats" :key="stat.key" class="ml-sheet-stat">
          <ion-icon :icon="stat.icon" aria-hidden="true" />
          <span class="ml-muted">{{ t(`item.sheetStat.${stat.key}`) }}</span>
          <strong>{{ stat.value }}</strong>
        </div>
      </div>
      <div v-if="extraStats.length" class="ml-sheet-extra">
        <p v-for="stat in extraStats" :key="stat.key">
          <span class="ml-muted">{{ t(`item.sheetStat.${stat.key}`) }}</span>
          <strong>{{ stat.value }}</strong>
        </p>
      </div>
      <p v-if="sheet?.notes" class="ml-note">{{ sheet.notes }}</p>
    </article>

    <article v-if="showOriginal" class="ml-surface ml-sheet-card">
      <h2>{{ t('item.originalSheet') }}</h2>
      <div class="ml-sheet-source">
        <div class="ml-sheet-doc" aria-hidden="true">
          <ion-icon :icon="documentTextOutline" />
        </div>
        <div class="ml-sheet-actions">
          <a
            v-if="originalUrl"
            class="ml-sheet-link"
            :href="originalUrl"
            target="_blank"
            rel="noreferrer"
          >
            <span>{{ originalLinkLabel }}</span>
            <ion-icon :icon="openOutline" aria-hidden="true" />
          </a>
          <a
            v-if="rulesheetHref"
            class="ml-sheet-link"
            :href="rulesheetHref"
            target="_blank"
            rel="noreferrer"
          >
            <span>{{ rulesheetIsImage ? t('item.openSheetImage') : t('item.openRulesheet') }}</span>
            <ion-icon :icon="openOutline" aria-hidden="true" />
          </a>
        </div>
      </div>
      <DetailHero
        v-if="rulesheetHref && rulesheetIsImage"
        :src="rulesheetHref"
        :alt="t('item.rulesheet')"
      />
    </article>
  </section>
</template>

<script setup lang="ts">
import { IonIcon } from '@ionic/vue';
import {
  documentTextOutline,
  heartOutline,
  locateOutline,
  openOutline,
  shieldOutline,
  walkOutline,
} from 'ionicons/icons';
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import DetailHero from '@/components/DetailHero.vue';
import EmptyState from '@/components/EmptyState.vue';
import {
  catalogSheetHasProfile,
  catalogSheetPointsLabel,
  type CatalogSheet,
} from '@/domain/catalogSheet';

const props = defineProps<{
  sheet: CatalogSheet | null;
  pending?: boolean;
  error?: string | null;
  customRulesheetUrl?: string | null;
  customRulesheetIsImage?: boolean;
}>();

const { t } = useI18n();

const pointsLabel = computed(() => catalogSheetPointsLabel(props.sheet?.stats.cost ?? null));
const showProfile = computed(() => catalogSheetHasProfile(props.sheet));
const originalUrl = computed(() => props.sheet?.sheetUrl ?? null);
const rulesheetHref = computed(() => props.customRulesheetUrl || props.sheet?.rulesheetUrl || null);
const rulesheetIsImage = computed(() =>
  props.customRulesheetUrl ? Boolean(props.customRulesheetIsImage) : Boolean(props.sheet?.rulesheetIsImage),
);
const showOriginal = computed(() => Boolean(originalUrl.value || rulesheetHref.value));
const hasContent = computed(() => showProfile.value || showOriginal.value);

const originalLinkLabel = computed(() => {
  if (props.sheet?.sourceSlug === 'wahapedia-aos4' || props.sheet?.sourceName?.toLowerCase().includes('wahapedia')) {
    return t('item.openWahapedia');
  }
  return t('item.openOriginal');
});

const profileStats = computed(() => {
  const stats = props.sheet?.stats;
  if (!stats) {
    return [];
  }
  return [
    { key: 'move', value: stats.move, icon: walkOutline },
    { key: 'save', value: stats.save, icon: shieldOutline },
    { key: 'control', value: stats.control, icon: locateOutline },
    { key: 'health', value: stats.health, icon: heartOutline },
  ].filter((entry): entry is { key: 'move' | 'save' | 'control' | 'health'; value: string; icon: string } =>
    Boolean(entry.value),
  );
});

const extraStats = computed(() => {
  const stats = props.sheet?.stats;
  if (!stats) {
    return [];
  }
  return [
    { key: 'unitSize', value: stats.unitSize },
    { key: 'ward', value: stats.ward },
  ].filter((entry): entry is { key: 'unitSize' | 'ward'; value: string } => Boolean(entry.value));
});
</script>
