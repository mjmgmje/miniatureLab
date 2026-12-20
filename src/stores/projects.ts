import { defineStore } from 'pinia';
import { computed, ref } from 'vue';

import { isSupabaseConfigured } from '@/config/publicEnv';
import { projectProgress, type CollectionItem } from '@/domain/collection';
import type { ProjectRecord } from '@/domain/project';
import { listCollection } from '@/services/collectionService';
import {
  assignMiniatureToProject,
  createProject,
  deleteProject,
  getProject,
  listProjects,
  resolveProjectCoverUrl,
  setProjectCover,
  updateProject,
} from '@/services/projectService';

export const useProjectsStore = defineStore('projects', () => {
  const configured = computed(() => isSupabaseConfigured());
  const loading = ref(false);
  const errorMessage = ref<string | null>(null);
  const projects = ref<ProjectRecord[]>([]);
  const collection = ref<CollectionItem[]>([]);
  const coverUrls = ref<Record<string, string>>({});

  function setError(error: unknown): void {
    errorMessage.value = error instanceof Error ? error.message : 'No se pudieron cargar los proyectos.';
  }

  function miniaturesFor(projectId: string): CollectionItem[] {
    return collection.value.filter((item) => item.projectId === projectId);
  }

  function progressFor(projectId: string): number {
    return projectProgress(miniaturesFor(projectId));
  }

  async function refresh(): Promise<void> {
    errorMessage.value = null;
    if (!configured.value) {
      projects.value = [];
      collection.value = [];
      return;
    }

    loading.value = true;
    try {
      const [nextProjects, nextCollection] = await Promise.all([
        listProjects(),
        listCollection(),
      ]);
      projects.value = nextProjects;
      collection.value = nextCollection;
      const urls: Record<string, string> = {};
      await Promise.all(
        nextProjects.map(async (project) => {
          const url = await resolveProjectCoverUrl(project);
          if (url) {
            urls[project.id] = url;
          }
        }),
      );
      coverUrls.value = urls;
    } catch (error) {
      setError(error);
    } finally {
      loading.value = false;
    }
  }

  async function loadProject(id: string): Promise<ProjectRecord | null> {
    return getProject(id);
  }

  async function addProject(input: {
    name: string;
    description: string;
    gameId: string | null;
    factionId: string | null;
  }): Promise<ProjectRecord> {
    const created = await createProject(input);
    await refresh();
    return created;
  }

  async function saveProject(
    id: string,
    patch: {
      name?: string;
      description?: string | null;
      gameId?: string | null;
      factionId?: string | null;
    },
  ): Promise<ProjectRecord> {
    const updated = await updateProject(id, patch);
    await refresh();
    return updated;
  }

  async function removeProject(id: string): Promise<void> {
    await deleteProject(id);
    await refresh();
  }

  async function uploadCover(id: string, file: File): Promise<void> {
    await setProjectCover(id, file);
    await refresh();
  }

  async function setMembership(miniatureId: string, projectId: string | null): Promise<void> {
    await assignMiniatureToProject(miniatureId, projectId);
    await refresh();
  }

  return {
    configured,
    loading,
    errorMessage,
    projects,
    collection,
    coverUrls,
    miniaturesFor,
    progressFor,
    refresh,
    loadProject,
    addProject,
    saveProject,
    removeProject,
    uploadCover,
    setMembership,
  };
});
