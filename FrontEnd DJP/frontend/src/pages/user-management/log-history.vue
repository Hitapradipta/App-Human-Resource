<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'

definePage({
  meta: {
    action: 'read',
    subject: 'Auth',
  },
})

interface AccessLogItem {
  id: number
  user_id: number
  username: string
  full_name: string
  email: string
  role_name: string
  divisi: string
  ip_address: string
  user_agent: string
  status: string
  accessed_at: string
}

const API_BASE = (import.meta.env.VITE_API_BASE_URL || 'http://127.0.0.1:8088').replace(/\/$/, '')

const userData = useCookie<any>('userData')
const parsedUser = computed(() => {
  if (!userData.value) return null
  return typeof userData.value === 'string' ? JSON.parse(userData.value) : userData.value
})

const isSuperAdmin = computed(() => {
  if (!parsedUser.value) return false
  const role = String(parsedUser.value.role || '').toLowerCase()
  const roleId = Number(parsedUser.value.role_id)
  const username = String(parsedUser.value.username || '').toLowerCase()

  return roleId === 1 || role.includes('super admin') || username === 'superadmin' || username === 'admin'
})

const logs = ref<AccessLogItem[]>([])
const loading = ref(false)
const errorMessage = ref('')
const searchQuery = ref('')
const statusFilter = ref('ALL')

const statusOptions = [
  { title: 'Semua Status', value: 'ALL' },
  { title: 'Berhasil (SUCCESS)', value: 'SUCCESS' },
  { title: 'Gagal (FAILED)', value: 'FAILED' },
]

const headers = [
  { title: 'Waktu Akses', key: 'accessed_at', sortable: true },
  { title: 'Akun Digunakan', key: 'username', sortable: true },
  { title: 'Nama & Divisi', key: 'full_name', sortable: true },
  { title: 'Role', key: 'role_name', sortable: true },
  { title: 'IP Address', key: 'ip_address', sortable: false },
  { title: 'Status', key: 'status', sortable: true },
  { title: 'Browser / Perangkat', key: 'user_agent', sortable: false },
]

const formatDateTime = (iso: string) => {
  if (!iso) return '-'
  const d = new Date(iso)
  if (Number.isNaN(d.getTime())) return iso

  return d.toLocaleString('id-ID', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit',
  })
}

const fetchLogs = async (silent = false) => {
  if (!isSuperAdmin.value) return
  if (!silent) loading.value = true
  errorMessage.value = ''
  try {
    const params = new URLSearchParams()
    if (searchQuery.value.trim()) params.set('search', searchQuery.value.trim())
    if (statusFilter.value && statusFilter.value !== 'ALL') params.set('status', statusFilter.value)
    params.set('limit', '200')

    const res = await fetch(`${API_BASE}/api/admin/access-logs?${params.toString()}`)
    const json = await res.json()
    if (!res.ok || json.status === 'error') {
      throw new Error(json.message || 'Gagal memuat log history')
    }
    logs.value = Array.isArray(json.data) ? json.data : []
  } catch (err: any) {
    errorMessage.value = err?.message || 'Terjadi kesalahan saat memuat log history'
  } finally {
    if (!silent) loading.value = false
  }
}

let pollTimer: ReturnType<typeof setInterval> | null = null

onMounted(() => {
  if (isSuperAdmin.value) {
    fetchLogs()
    pollTimer = setInterval(() => {
      fetchLogs(true)
    }, 5000)
  }
})

onUnmounted(() => {
  if (pollTimer) {
    clearInterval(pollTimer)
    pollTimer = null
  }
})
</script>

<template>
  <div>
    <VAlert
      v-if="!isSuperAdmin"
      type="error"
      variant="tonal"
      class="mb-4"
    >
      Akses ditolak. Halaman Log History hanya dapat diakses oleh Super Admin.
    </VAlert>

    <VCard v-else>
      <VCardItem>
        <VCardTitle class="d-flex align-center gap-2">
          <VIcon icon="tabler-history" size="24" />
          <span>Log History Akses Aplikasi</span>
        </VCardTitle>
        <VCardSubtitle>
          Pantau siapa saja yang mengakses aplikasi DJP beserta akun yang digunakan.
        </VCardSubtitle>
      </VCardItem>

      <VDivider />

      <VCardText>
        <VRow class="mb-4" align="center">
          <VCol cols="12" md="5">
            <AppTextField
              v-model="searchQuery"
              placeholder="Cari username, nama, email, atau IP..."
              prepend-inner-icon="tabler-search"
              clearable
              @keyup.enter="fetchLogs"
            />
          </VCol>
          <VCol cols="12" md="3">
            <AppSelect
              v-model="statusFilter"
              :items="statusOptions"
              item-title="title"
              item-value="value"
              @update:model-value="fetchLogs"
            />
          </VCol>
          <VCol cols="12" md="4" class="d-flex justify-end gap-2">
            <VBtn
              color="primary"
              prepend-icon="tabler-refresh"
              :loading="loading"
              @click="fetchLogs"
            >
              Muat Ulang
            </VBtn>
          </VCol>
        </VRow>

        <VAlert
          v-if="errorMessage"
          type="error"
          variant="tonal"
          class="mb-4"
        >
          {{ errorMessage }}
        </VAlert>

        <div v-if="loading" class="text-center py-6">
          <VProgressCircular indeterminate color="primary" />
        </div>

        <VTable v-else class="text-no-wrap">
          <thead>
            <tr>
              <th>Waktu Akses</th>
              <th>Akun Digunakan</th>
              <th>Nama &amp; Divisi</th>
              <th>Role</th>
              <th>IP Address</th>
              <th>Status</th>
              <th>Browser / Perangkat</th>
            </tr>
          </thead>
          <tbody>
            <tr v-if="logs.length === 0">
              <td colspan="7" class="text-center py-6 text-medium-emphasis">
                Belum ada data log akses.
              </td>
            </tr>
            <tr v-for="item in logs" :key="item.id">
              <td>
                <span class="text-body-2">{{ formatDateTime(item.accessed_at) }}</span>
              </td>
              <td>
                <div class="d-flex flex-column">
                  <span class="font-weight-medium">{{ item.username || '-' }}</span>
                  <span v-if="item.email" class="text-caption text-medium-emphasis">{{ item.email }}</span>
                </div>
              </td>
              <td>
                <div class="d-flex flex-column">
                  <span>{{ item.full_name || '-' }}</span>
                  <span v-if="item.divisi" class="text-caption text-medium-emphasis">{{ item.divisi }}</span>
                </div>
              </td>
              <td>
                <VChip
                  v-if="item.role_name"
                  size="small"
                  color="primary"
                  variant="tonal"
                >
                  {{ item.role_name }}
                </VChip>
                <span v-else class="text-medium-emphasis">-</span>
              </td>
              <td>
                <span class="text-body-2">{{ item.ip_address || '-' }}</span>
              </td>
              <td>
                <VChip
                  size="small"
                  :color="item.status === 'SUCCESS' ? 'success' : 'error'"
                  variant="tonal"
                >
                  {{ item.status }}
                </VChip>
              </td>
              <td>
                <span
                  class="text-caption text-medium-emphasis d-inline-block text-truncate"
                  style="max-width: 260px;"
                  :title="item.user_agent"
                >
                  {{ item.user_agent || '-' }}
                </span>
              </td>
            </tr>
          </tbody>
        </VTable>
      </VCardText>
    </VCard>
  </div>
</template>
