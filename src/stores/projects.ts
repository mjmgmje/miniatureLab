import { defineStore } from 'pinia';
import { computed, ref, watch } from 'vue';

import { useCachedResource } from '@/composables/useCachedResource';
import { isSupabaseConfigured } from '@/config/publicEnv';
import { projectProgress, type CollectionItem } from '@/domain/collection';
import type { ProjectRecord } from '@/domain/project';
import { cacheScope, fetchCached, readSnapshot, replaceSnapshot, USER_TTL } from '@/services/dataCache';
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

  const membership = computed(() => {
    const map = new Map<string, CollectionItem[]>();
    for (const item of collection.value) {
      if (!item.projectId) continue;
      const rows = map.get(item.projectId) ?? [];
      rows.push(item);
      map.set(item.projectId, rows);
    }
    return map;
  });
  function miniaturesFor(projectId: string): CollectionItem[] {
    return membership.value.get(projectId) ?? [];
  }

  function progressFor(projectId: string): number {
    return projectProgress(miniaturesFor(projectId));
  }

  const refreshProjects = () => resource.refresh();
  async function refresh(): Promise<void> {
    await Promise.all([refreshProjects().then(() => { void refreshCovers().catch(() => undefined); }), collectionStore.refreshItems()]);
  }

  function peekProject(id: string): ProjectRecord | null {
    const list = projects.value.find((row) => row.id === id);
    const snapshot = readSnapshot<ProjectRecord | null>('project-detail:' + id);
    const detail = snapshot?.value;
    if (snapshot && detail === null && Date.now() - snapshot.at < USER_TTL) return null;
    if (detail && (!list || detail.updatedAt > list.updatedAt)) return detail;
    return list ?? null;
  }

  async function loadProject(id: string): Promise<ProjectRecord | null> {
    const cached = peekProject(id);
    if (cached && resource.fresh() && projects.value.some((row) => row.id === id)) return cached;
    try { return await fetchCached('project-detail:' + id, USER_TTL, () => getProject(id)); }
    catch (error) { if (cached && cacheScope.value === cached.userId) return cached; throw error; }
  }

  function upsert(project: ProjectRecord): void {
    if (project.userId !== cacheScope.value) return;
    replaceSnapshot('project-detail:' + project.id, project);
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
    replaceSnapshot('project-detail:' + id, null);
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
    hasCollection: computed(() => collectionStore.hasItems),
    coverUrls,
    miniaturesFor,
    progressFor,
    refresh,
    refreshProjects,
    loadProject,
    peekProject,
    addProject,
    saveProject,
    removeProject,
    uploadCover,
    setMembership,
  };
});
