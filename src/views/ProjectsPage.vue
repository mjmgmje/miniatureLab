<template>
  <AppPage :title="t('projects.title')" show-back>
    <template #actions>
      <router-link
        v-if="projectsStore.configured"
        class="ml-icon-button"
        to="/tabs/collection/projects/new"
        :aria-label="t('projects.create')"
      >
        <ion-icon :icon="addOutline" />
      </router-link>
    </template>
    <EmptyState
      v-if="!projectsStore.configured"
      :title="t('projects.emptyTitle')"
      :body="t('projects.supabaseMissing')"
    />
    <template v-else>
      <p v-if="projectsStore.errorMessage" class="ml-note">{{ projectsStore.errorMessage }}</p>
      <LoadFade :pending="showSkeleton">
        <template #pending>
          <LoadingSkeleton variant="list" />
        </template>
      <EmptyState
        v-if="projectsStore.projects.length === 0"
        :show-chip="false"
        :title="t('projects.emptyTitle')"
        :body="t('projects.emptyBody')"
      />
      <ItemCard
        v-for="project in projectsStore.projects"
        :key="project.id"
        :title="project.name"
        :subtitle="projectsStore.hasCollection ? t('projects.progressValue', { value: projectsStore.progressFor(project.id) }) : t('common.loading')"
        :to="`/tabs/collection/projects/${project.id}`"
        :image-src="projectsStore.coverUrls[project.id]"
        :fallback="t('projects.cover')"
        :progress="projectsStore.hasCollection ? projectsStore.progressFor(project.id) : undefined"
        size="project"
      />
      </LoadFade>
    </template>
  </AppPage>
</template>

<script setup lang="ts">
import { IonIcon, onIonViewWillEnter } from '@ionic/vue';
import { addOutline } from 'ionicons/icons';
import { computed } from 'vue';
import { useI18n } from 'vue-i18n';

import AppPage from '@/components/AppPage.vue';
import EmptyState from '@/components/EmptyState.vue';
import ItemCard from '@/components/ItemCard.vue';
import LoadFade from '@/components/LoadFade.vue';
import LoadingSkeleton from '@/components/LoadingSkeleton.vue';
import { useProjectsStore } from '@/stores/projects';

const { t } = useI18n();
const projectsStore = useProjectsStore();
const showSkeleton = computed(
  () => projectsStore.loading && projectsStore.projects.length === 0,
);

onIonViewWillEnter(() => {
  void projectsStore.refresh();
});
</script>
