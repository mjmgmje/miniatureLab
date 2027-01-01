import { defineStore } from 'pinia';
import { computed, ref, watch } from 'vue';

import { useCachedResource } from '@/composables/useCachedResource';
import { isSupabaseConfigured } from '@/config/publicEnv';
import { projectProgress, type CollectionItem } from '@/domain/collection';
import type { ProjectRecord } from '@/domain/project';
import { cacheScope, USER_TTL } from '@/services/dataCache';
import {
  createProject,
  deleteProject,
  getProject,
  listProjects,
  setProjectCover,
  updateProject,
} from '@/services/projectService';
import { PRIVATE_BUCKET, signPaths } from '@/services/storageService';
import { useCollectionStore } from '@/stores/collection';

export const useProjectsStore = defineStore('projects', () => {
  const configured = computed(() => isSupabaseConfigured());
  const collectionStore = useCollectionStore();
  const resource = useCachedResource('projects', () => [] as ProjectRecord[], USER_TTL, listProjects);
  const { data: projects, loading, error: errorMessage } = resource;
  const collection = computed(() => collectionStore.items);
  const coverUrls = ref<Record<string, string>>({});
  watch(cacheScope, () => { coverUrls.value = {}; }, { flush: 'sync' });
  let coverEpoch = 0;
  async function refreshCovers(): Promise<void> {
    const owner = cacheScope.value;
    const epoch = ++coverEpoch;
    const rows = projects.value;
    const urls = await signPaths(PRIVATE_BUCKET, rows.flatMap((project) => project.coverStoragePath ? [project.coverStoragePath] : []));
    if (owner !== cacheScope.value || epoch !== coverEpoch) return;
    coverUrls.value = Object.fromEntries(rows.flatMap((project) => project.coverStoragePath && urls[project.coverStoragePath]
      ? [[project.id, urls[project.coverStoragePath]!]] : []));
  }

  function miniaturesFor(projectId: string): CollectionItem[] {
    return collection.value.filter((item) => item.projectId === projectId);
  }

  function progressFor(projectId: string): number {
    return projectProgress(miniaturesFor(projectId));
  }

  const refreshProjects = () => resource.refresh();
  async function refresh(): Promise<void> {
    await Promise.all([refreshProjects(), collectionStore.refreshItems()]);
    void refreshCovers();
  }

  async function loadProject(id: string): Promise<ProjectRecord | null> {
    const cached = projects.value.find((project) => project.id === id);
    if (cached && resource.fresh()) return cached;
    try { return await getProject(id); }
    catch (error) { if (cached) return cached; throw error; }
  }

  function upsert(project: ProjectRecord): void {
    if (project.userId !== cacheScope.value) return;
    resource.update((rows) => [project, ...rows.filter((row) => row.id !== project.id)]);
  }

  async function addProject(input: {
    name: string;
    description: string;
    gameId: string | null;
    factionId: string | null;
  }): Promise<ProjectRecord> {
    const created = await createProject(input);
    upsert(created);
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
    upsert(updated);
    collectionStore.updateProjectReferences(updated.id, updated.name);
    return updated;
  }

  async function removeProject(id: string): Promise<void> {
    const owner = cacheScope.value;
    await deleteProject(id);
    if (owner !== cacheScope.value) return;
    resource.update((rows) => rows.filter((row) => row.id !== id));
    collectionStore.updateProjectReferences(id, null);
  }

  async function uploadCover(id: string, file: File): Promise<void> {
    upsert(await setProjectCover(id, file));
    void refreshCovers();
  }

  async function setMembership(miniatureId: string, projectId: string | null): Promise<void> {
    await collectionStore.saveItem(miniatureId, { projectId });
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
    refreshProjects,
    loadProject,
    addProject,
    saveProject,
    removeProject,
    uploadCover,
    setMembership,
  };
});
