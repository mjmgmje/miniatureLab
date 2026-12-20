<template>
  <AppPage
    :title="t('lab.recipeTitle')"
    :subtitle="recipe ? t('lab.recipeTitle') : ''"
    show-back
    :back-href="backHref"
    :back-text="t('lab.backToScheme')"
  >
    <EmptyState
      v-if="!labStore.configured"
      :title="t('lab.recipeTitle')"
      :body="t('lab.supabaseMissing')"
    />
    <p v-else-if="loading" class="ml-note">{{ t('common.loading') }}</p>
    <EmptyState
      v-else-if="!recipe"
      :show-chip="false"
      :title="t('lab.recipeMissing')"
      :body="t('lab.emptySchemesBody')"
    />
    <template v-else>
      <p v-if="missing.length" class="ml-note">
        {{ t('lab.missingPaints') }}: {{ missing.join(', ') }}
      </p>
      <p v-else-if="hasRecipePaints" class="ml-note">{{ t('lab.allPaintsOwned') }}</p>

      <section v-for="zone in recipe.zones" :key="zone.id" class="ml-surface ml-form ion-padding">
        <h2>{{ zone.name }}</h2>
        <p v-if="zone.steps.length === 0" class="ml-note">{{ t('lab.emptySteps') }}</p>
        <article v-for="step in zone.steps" :key="step.id" class="ml-stack">
          <label class="ml-check">
            <input
              type="checkbox"
              :checked="step.done"
              @change="onToggle(step.id, ($event.target as HTMLInputElement).checked)"
            >
            <strong>{{ step.name }}</strong>
          </label>
          <div
            v-for="paint in step.paints"
            :key="paint.id"
            class="ml-paint-line"
          >
            <span
              class="ml-step-swatch"
              :class="{ 'is-unknown': !paint.hex }"
              :style="paint.hex ? { background: paint.hex } : {}"
            />
            <span>{{ paint.parts != null && step.paints.length > 1 ? `${paint.parts} ${paint.label}` : paint.label }}</span>
          </div>
          <ion-select
            v-if="paintsStore.paints.length"
            :label="t('lab.addPaint')"
            label-placement="stacked"
            interface="popover"
            @ion-change="onAddPaint(step.id, String($event.detail.value ?? ''))"
          >
            <ion-select-option
              v-for="paint in paintsStore.paints"
              :key="paint.id"
              :value="paint.id"
            >
              {{ paintDisplayName(paint) }}
            </ion-select-option>
          </ion-select>
          <ion-input
            :label="t('lab.manualPaint')"
            label-placement="stacked"
            :value="manualPaintDrafts[step.id] || ''"
            @ion-input="manualPaintDrafts[step.id] = String($event.detail.value ?? '')"
          />
          <ion-input
            :label="t('lab.parts')"
            label-placement="stacked"
            type="number"
            :value="paintPartsDrafts[step.id] || ''"
            @ion-input="paintPartsDrafts[step.id] = String($event.detail.value ?? '')"
          />
          <ion-button fill="outline" @click="onAddManualPaint(step.id)">
            {{ t('lab.addManualPaint') }}
          </ion-button>
        </article>
        <ion-input
          :label="t('lab.stepName')"
          label-placement="stacked"
          :value="stepNameDrafts[zone.id] || ''"
          @ion-input="stepNameDrafts[zone.id] = String($event.detail.value ?? '')"
        />
        <ion-button fill="outline" @click="onAddStep(zone.id)">
          {{ t('lab.addStep') }}
        </ion-button>
      </section>

      <section class="ml-surface ml-form ion-padding">
        <p v-if="recipe.zones.length === 0" class="ml-note">{{ t('lab.emptyZones') }}</p>
        <ion-input
          :label="t('lab.zoneName')"
          label-placement="stacked"
          :value="zoneName"
          @ion-input="zoneName = String($event.detail.value ?? '')"
        />
        <ion-button color="primary" @click="onAddZone">
          {{ t('lab.addZone') }}
        </ion-button>
      </section>
      <p v-if="message" class="ml-note">{{ message }}</p>
    </template>
  </AppPage>
</template>

<script setup lang="ts">
import {
  IonButton,
  IonInput,
  IonSelect,
  IonSelectOption,
  onIonViewWillEnter,
} from '@ionic/vue';
import { computed, reactive, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useRoute } from 'vue-router';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import { applyResolvedPaintColors, missingPaintLabels, type PaintingRecipe } from '@/domain/lab';
import { paintDisplayName, paintHex } from '@/domain/paint';
import { useLabStore } from '@/stores/lab';
import { usePaintsStore } from '@/stores/paints';

const { t } = useI18n();
const route = useRoute();
const labStore = useLabStore();
const paintsStore = usePaintsStore();

const loading = ref(true);
const recipe = ref<PaintingRecipe | null>(null);
const zoneName = ref('');
const stepNameDrafts = reactive<Record<string, string>>({});
const manualPaintDrafts = reactive<Record<string, string>>({});
const paintPartsDrafts = reactive<Record<string, string>>({});
const message = ref<string | null>(null);

const backHref = computed(() =>
  recipe.value?.userMiniatureId
    ? `/tabs/collection/${recipe.value.userMiniatureId}`
    : '/tabs/collection',
);
const hasRecipePaints = computed(() =>
  Boolean(recipe.value?.zones.some((zone) => zone.steps.some((step) => step.paints.length > 0))),
);
const missing = computed(() => {
  if (!recipe.value) {
    return [];
  }
  const ownedIds = new Set(
    paintsStore.paints.map((paint) => paint.paintId).filter((id): id is string => Boolean(id)),
  );
  const ownedLabels = new Set(
    paintsStore.paints.map((paint) => paintDisplayName(paint).toLocaleLowerCase('es')),
  );
  return missingPaintLabels(recipe.value, ownedIds, ownedLabels);
});

onIonViewWillEnter(() => {
  void load();
});

async function load(): Promise<void> {
  loading.value = true;
  message.value = null;
  try {
    await paintsStore.refresh();
    const loaded = await labStore.loadRecipe(String(route.params.id ?? ''));
    recipe.value = loaded
      ? applyResolvedPaintColors(loaded, [
          ...paintsStore.paints.map((paint) => ({
            paintId: paint.paintId,
            label: paintDisplayName(paint),
            brand: paint.catalogBrand || paint.manualBrand,
            hex: paintHex(paint),
          })),
          ...paintsStore.catalog.map((paint) => ({
            id: paint.id,
            name: paint.name,
            brand: paint.brandName,
            hexApprox: paint.hexApprox,
          })),
        ])
      : null;
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  } finally {
    loading.value = false;
  }
}

async function onAddZone(): Promise<void> {
  if (!recipe.value || !zoneName.value.trim()) {
    message.value = t('lab.zoneRequired');
    return;
  }
  try {
    await labStore.addZone(recipe.value.versionId, zoneName.value, recipe.value.zones.length);
    zoneName.value = '';
    await load();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  }
}

async function onAddStep(zoneId: string): Promise<void> {
  const name = stepNameDrafts[zoneId]?.trim() ?? '';
  if (!recipe.value || !name) {
    message.value = t('lab.stepRequired');
    return;
  }
  const zone = recipe.value.zones.find((entry) => entry.id === zoneId);
  try {
    await labStore.addStep(zoneId, {
      name,
      sortOrder: zone?.steps.length ?? 0,
    });
    stepNameDrafts[zoneId] = '';
    await load();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  }
}

function parseParts(stepId: string): number | null {
  const raw = paintPartsDrafts[stepId]?.trim() ?? '';
  if (!raw) {
    return null;
  }
  const value = Number(raw);
  return Number.isFinite(value) && value > 0 ? value : null;
}

async function onAddPaint(stepId: string, userPaintId: string): Promise<void> {
  const paint = paintsStore.paints.find((entry) => entry.id === userPaintId);
  if (!paint) {
    return;
  }
  try {
    await labStore.addPaint(stepId, {
      paintId: paint.paintId,
      label: paintDisplayName(paint),
      parts: parseParts(stepId),
    });
    paintPartsDrafts[stepId] = '';
    await load();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  }
}

async function onAddManualPaint(stepId: string): Promise<void> {
  const label = manualPaintDrafts[stepId]?.trim() ?? '';
  if (!label) {
    message.value = t('lab.paintRequired');
    return;
  }
  try {
    await labStore.addPaint(stepId, { paintId: null, label, parts: parseParts(stepId) });
    manualPaintDrafts[stepId] = '';
    paintPartsDrafts[stepId] = '';
    await load();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  }
}

async function onToggle(stepId: string, done: boolean): Promise<void> {
  if (!recipe.value) {
    return;
  }
  try {
    await labStore.toggleStep(recipe.value.versionId, stepId, done);
    await load();
  } catch (error) {
    message.value = error instanceof Error ? error.message : t('lab.loadError');
  }
}
</script>
