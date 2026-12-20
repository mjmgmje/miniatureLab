import { createRouter, createWebHistory } from '@ionic/vue-router';
import type { RouteRecordRaw } from 'vue-router';

import TabsPage from '@/views/TabsPage.vue';

export const TAB_PATHS = [
  '/tabs/explore',
  '/tabs/collection',
  '/tabs/lab',
  '/tabs/paints',
  '/tabs/profile',
] as const;

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    redirect: '/tabs/explore',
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
        path: 'collection',
        name: 'collection',
        component: () => import('@/views/CollectionPage.vue'),
      },
      {
        path: 'collection/projects',
        name: 'projects',
        component: () => import('@/views/ProjectsPage.vue'),
      },
      {
        path: 'lab',
        name: 'lab',
        component: () => import('@/views/LabPage.vue'),
      },
      {
        path: 'paints',
        name: 'paints',
        component: () => import('@/views/PaintsPage.vue'),
      },
      {
        path: 'profile',
        name: 'profile',
        component: () => import('@/views/ProfilePage.vue'),
      },
    ],
  },
];

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes,
});

export default router;
