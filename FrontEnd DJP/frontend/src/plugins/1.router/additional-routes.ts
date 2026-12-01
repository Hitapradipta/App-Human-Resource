import type { RouteRecordRaw } from 'vue-router/auto'

// 👉 Redirects
export const redirects: RouteRecordRaw[] = [
  {
    path: '/',
    name: 'index',
    redirect: () => ({ name: 'master-data-tanggung-jawab-utama' }),
  },
]

export const routes: RouteRecordRaw[] = []
// coded by: Hita Pradipta Heroestyo
