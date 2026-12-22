import type { RouteRecordRaw } from 'vue-router/auto'

// 👉 Redirects
export const redirects: RouteRecordRaw[] = [
  {
    path: '/',
    name: 'index',
    redirect: () => ({ name: 'master-data-struktur-organisasi' }),
  },
]

export const routes: RouteRecordRaw[] = []
// coded by: Hita Pradipta Heroestyo
