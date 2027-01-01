import { loadCatalogEntry } from '@/services/catalogEntities';
import { listCatalogPage } from '@/services/catalogLookupService';
import { cacheScope, CATALOG_TTL, fetchCached } from '@/services/dataCache';
import { useCollectionStore } from '@/stores/collection';
import { usePaintsStore } from '@/stores/paints';
import { useProjectsStore } from '@/stores/projects';
import { useSchemeStore } from '@/stores/scheme';

export function prefetchRoute(name: unknown, id: string): void {
  if (!cacheScope.value) return;
  let task: Promise<unknown> | undefined;
  switch (name) {
    case 'explore':
    case 'catalog-add': {
      const filters = { query: '', game: 'all', faction: 'all' };
      task = fetchCached('miniatures:' + JSON.stringify(filters) + ':0', CATALOG_TTL, () => listCatalogPage(filters, 0));
      break;
    }
    case 'collection': task = useCollectionStore().refreshItems(); break;
    case 'paints': task = usePaintsStore().refresh(); break;
    case 'projects': task = useProjectsStore().refreshProjects(); break;
    case 'collection-item':
      if (id) {
        task = useCollectionStore().loadItem(id);
        void useSchemeStore().schemesFor(id).catch(() => undefined);
      }
      break;
    case 'catalog-detail':
    case 'catalog-add-detail': if (id) task = loadCatalogEntry(id); break;
    case 'paint-detail': if (id) task = usePaintsStore().loadPaint(id); break;
    case 'project-detail': if (id) task = useProjectsStore().loadProject(id); break;
  }
  void task?.catch(() => undefined); // The destination owns loading/error feedback.
}
