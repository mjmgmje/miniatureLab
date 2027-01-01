import { createRouter, createWebHistory } from '@ionic/vue-router';
import type { RouteRecordRaw } from 'vue-router';

import { POST_AUTH_PATH } from '@/config/authConstants';
import { isPublicAuthPath } from '@/config/authRedirect';
import { isSupabaseConfigured } from '@/config/publicEnv';
import { useAuthStore } from '@/stores/auth';
import TabsPage from '@/views/TabsPage.vue';

export const TAB_PATHS = [
  '/tabs/explore',
  '/tabs/collection',
  '/tabs/paints',
  '/tabs/profile',
] as const;

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    redirect: '/tabs/explore',
  },
  {
    path: '/login',
    name: 'login',
    component: () => import('@/views/LoginPage.vue'),
  },
  {
    path: '/auth/callback',
    name: 'auth-callback',
    component: () => import('@/views/AuthCallbackPage.vue'),
  },
  {
    path: '/tabs/',
    component: TabsPage,
    children: [
      {
        path: '',
        redirect: '/tabs/explore',
      },
      {
        path: 'explore',
        name: 'explore',
        component: () => import('@/views/ExplorePage.vue'),
      },
      {
        path: 'explore/:id',
        name: 'catalog-detail',
        component: () => import('@/views/CatalogDetailPage.vue'),
      },
      {
        path: 'collection',
        name: 'collection',
        component: () => import('@/views/CollectionPage.vue'),
      },
      {
        path: 'collection/custom/new',
        name: 'custom-miniature',
        component: () => import('@/views/CustomMiniaturePage.vue'),
      },
      {
        path: 'collection/catalog',
        name: 'catalog-add',
        component: () => import('@/views/CatalogAddPage.vue'),
      },
      {
        path: 'collection/catalog/:id',
        name: 'catalog-add-detail',
        component: () => import('@/views/CatalogDetailPage.vue'),
      },
      {
        path: 'collection/projects',
        name: 'projects',
        component: () => import('@/views/ProjectsPage.vue'),
      },
      {
        path: 'collection/projects/new',
        name: 'project-new',
        component: () => import('@/views/ProjectFormPage.vue'),
      },
      {
        path: 'collection/projects/:id',
        name: 'project-detail',
        component: () => import('@/views/ProjectDetailPage.vue'),
      },
      {
        path: 'collection/:id',
        name: 'collection-item',
        component: () => import('@/views/CollectionItemPage.vue'),
      },
      {
        path: 'lab',
        redirect: '/tabs/collection',
      },
      {
        path: 'lab/new',
        redirect: (to) => {
          const miniature = String(to.query.miniature ?? '');
          return miniature ? `/tabs/collection/${miniature}` : '/tabs/collection';
        },
      },
      {
        path: 'lab/recipes/:id',
        redirect: '/tabs/collection',
      },
      {
        path: 'lab/:id',
        redirect: '/tabs/collection',
      },
      {
        path: 'paints',
        name: 'paints',
        component: () => import('@/views/PaintsPage.vue'),
      },
      {
        path: 'paints/new',
        name: 'paint-new',
        component: () => import('@/views/PaintFormPage.vue'),
      },
      {
        path: 'paints/catalog',
        name: 'paint-catalog',
        component: () => import('@/views/PaintCatalogPage.vue'),
      },
      {
        path: 'paints/:id',
        name: 'paint-detail',
        component: () => import('@/views/PaintDetailPage.vue'),
      },
      {
        path: 'profile',
        name: 'profile',
        component: () => import('@/views/ProfilePage.vue'),
      },
      {
        path: 'profile/brands',
        name: 'profile-brands',
        component: () => import('@/views/PaintBrandsPage.vue'),
      },
    ],
  },
];

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes,
});

let navigationEpoch = 0;
router.beforeEach(async (to) => {
  const epoch = ++navigationEpoch;
  if (!isSupabaseConfigured()) {
    return true;
  }

  const authStore = useAuthStore();
  if (!authStore.ready) {
    await authStore.initialize();
  }

  if (!authStore.isAuthenticated) {
    await authStore.syncSessionFromClient();
  }

  if (authStore.isAuthenticated && to.path === '/login') {
    return POST_AUTH_PATH;
  }

  if (!authStore.isAuthenticated && !isPublicAuthPath(to.path)) {
    return '/login';
  }

  if (authStore.isAuthenticated && to.path.startsWith('/tabs/')) {
    // Start the authorized destination request while its lazy route chunk loads.
    const name = to.name;
    const id = String(to.params.id ?? '');
    void import('@/services/routePrefetch').then(({ prefetchRoute }) => {
      if (epoch === navigationEpoch) prefetchRoute(name, id);
    }).catch(() => undefined);
  }
  return true;
});

export default router;
