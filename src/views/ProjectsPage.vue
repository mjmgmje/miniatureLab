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
      <router-link
        v-for="project in projectsStore.projects"
        :key="project.id"
        class="ml-surface ml-card"
        :to="`/tabs/collection/projects/${project.id}`"
      >
        <img
          v-if="projectsStore.coverUrls[project.id]"
          class="ml-thumb"
          :src="projectsStore.coverUrls[project.id]"
          :alt="project.name"
        >
        <div v-else class="ml-thumb ml-thumb-fallback">{{ t('projects.cover') }}</div>
        <div class="ml-card-body">
          <h2>{{ project.name }}</h2>
          <p class="ml-muted">
            {{ t('projects.progressValue', { value: projectsStore.progressFor(project.id) }) }}
          </p>
          <div class="ml-progress">
            <span :style="{ width: `${projectsStore.progressFor(project.id)}%` }" />
          </div>
        </div>
      </router-link>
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
