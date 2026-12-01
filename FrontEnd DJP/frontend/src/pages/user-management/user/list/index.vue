<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'

const API_BASE = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8088'

interface UserItem {
  id: number
  username: string
  full_name: string
  email: string
  nik: string
  nip: string
  divisi: string
  job_title: string
  jenjang: string
  role_id: number
  status: string
  last_login: string | null
}

const userList = ref<UserItem[]>([])
const isLoading = ref(false)
const searchQuery = ref('')
const statusFilter = ref('ALL')
const page = ref(1)
const limit = ref(15)
const totalItems = ref(0)
const totalPages = ref(1)

// Reset Password Modal
const isResetModalOpen = ref(false)
const targetUser = ref<UserItem | null>(null)
const newPassword = ref('')
const isResetting = ref(false)

// Menu Permissions Modal
const isPermModalOpen = ref(false)
const targetPermUser = ref<UserItem | null>(null)
const isLoadingPerm = ref(false)
const isSavingPerm = ref(false)
const selectedMenus = ref<string[]>([])

const availableMenuOptions = [
  { code: 'djp-master', title: 'DJP: Master Data DJP' },
  { code: 'djp-input', title: 'DJP: Input DJP Baru' },
  { code: 'djp-assignment-tju', title: 'DJP: Assignment TJU Pegawai' },
  { code: 'djp-inbox-mca', title: 'DJP: Inbox MCA (Approval)' },
  { code: 'djp-dokumen', title: 'DJP: Dokumen DJP' },
  { code: 'people-report-dashboard', title: 'People Report: Dashboard People Report' },
  { code: 'people-report-master', title: 'People Report: Master Data' },
  { code: 'people-report-shl', title: 'People Report: Asesmen Kompetensi SHL' },
  { code: 'realisasi-training', title: 'Realisasi & Training' },
  { code: 'user-access-management', title: 'Manajemen Akses User' },
]

const openPermModal = async (user: UserItem) => {
  targetPermUser.value = user
  isLoadingPerm.value = true
  isPermModalOpen.value = true
  selectedMenus.value = []

  try {
    const res = await fetch(`${API_BASE}/api/admin/users/permissions?user_id=${user.id}`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      selectedMenus.value = json.data
    }
  } catch (err) {
    console.error('Gagal mengambil permissions:', err)
  } finally {
    isLoadingPerm.value = false
  }
}

const savePermissions = async () => {
  if (!targetPermUser.value) return
  isSavingPerm.value = true
  try {
    const res = await fetch(`${API_BASE}/api/admin/users/permissions`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        user_id: targetPermUser.value.id,
        allowed_menus: selectedMenus.value,
        updated_by: 'Super Admin / SDM',
      }),
    })
    const json = await res.json()
    if (json.success) {
      showToast(`Hak akses menu untuk ${targetPermUser.value.full_name} berhasil disimpan!`, 'success')
      isPermModalOpen.value = false
    } else {
      showToast(json.message || 'Gagal menyimpan hak akses menu', 'error')
    }
  } catch (err) {
    showToast('Terjadi kesalahan jaringan saat menyimpan hak akses menu', 'error')
  } finally {
    isSavingPerm.value = false
  }
}

const toggleSelectAllMenus = () => {
  if (selectedMenus.value.length === availableMenuOptions.length) {
    selectedMenus.value = []
  } else {
    selectedMenus.value = availableMenuOptions.map(m => m.code)
  }
}

// Toast / Notification
const snackbar = ref({
  show: false,
  message: '',
  color: 'success',
})

const showToast = (message: string, color: 'success' | 'error' = 'success') => {
  snackbar.value = { show: true, message, color }
}

const fetchUsers = async () => {
  isLoading.value = true
  try {
    const params = new URLSearchParams()
    if (searchQuery.value.trim()) params.set('search', searchQuery.value.trim())
    if (statusFilter.value !== 'ALL') params.set('status', statusFilter.value)
    params.set('page', String(page.value))
    params.set('limit', String(limit.value))

    const res = await fetch(`${API_BASE}/api/admin/users?${params.toString()}`)
    const json = await res.json()
    if (json.success && json.data) {
      userList.value = json.data.items || []
      totalItems.value = json.data.total || 0
      totalPages.value = json.data.total_pages || 1
    } else {
      userList.value = []
      totalItems.value = 0
    }
  } catch (err) {
    console.error('Failed to load users:', err)
    showToast('Gagal memuat data pengguna', 'error')
  } finally {
    isLoading.value = false
  }
}

// Toggle Access Status
const toggleStatus = async (user: UserItem) => {
  const nextStatus = user.status === 'ACTIVE' ? 'INACTIVE' : 'ACTIVE'
  try {
    const res = await fetch(`${API_BASE}/api/admin/users/status`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ id: user.id, status: nextStatus }),
    })
    const json = await res.json()
    if (json.success) {
      user.status = nextStatus
      showToast(`Akses login untuk ${user.full_name} berhasil diubah ke ${nextStatus}`, 'success')
    } else {
      showToast(json.message || 'Gagal mengubah status', 'error')
    }
  } catch (err) {
    console.error('Error toggling status:', err)
    showToast('Terjadi kesalahan jaringan', 'error')
  }
}

// Open Reset Password Dialog
const openResetModal = (user: UserItem) => {
  targetUser.value = user
  newPassword.value = ''
  isResetModalOpen.value = true
}

const executeResetPassword = async () => {
  const pwd = newPassword.value.trim()
  if (!targetUser.value || !pwd) {
    showToast('Password baru tidak boleh kosong', 'error')
    return
  }
  if (pwd.length < 12) {
    showToast('Password minimal 12 karakter', 'error')
    return
  }
  if (!/\d/.test(pwd)) {
    showToast('Password harus mengandung minimal 1 angka (0-9)', 'error')
    return
  }
  if (!/[!@#$%^&*()_+\-=\[\]{}|;':",./<>?`~\\]/.test(pwd)) {
    showToast('Password harus mengandung minimal 1 karakter spesial (!@#$%^&*...)', 'error')
    return
  }

  isResetting.value = true
  try {
    const res = await fetch(`${API_BASE}/api/admin/users/reset-password`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ id: targetUser.value.id, password: newPassword.value.trim() }),
    })
    const json = await res.json()
    if (json.success) {
      showToast(`Password untuk ${targetUser.value.full_name} berhasil diperbarui!`, 'success')
      isResetModalOpen.value = false
    } else {
      showToast(json.message || 'Gagal mereset password', 'error')
    }
  } catch (err) {
    console.error('Reset password error:', err)
    showToast('Terjadi kesalahan jaringan', 'error')
  } finally {
    isResetting.value = false
  }
}

watch([searchQuery, statusFilter], () => {
  page.value = 1
  fetchUsers()
})

watch(page, () => {
  fetchUsers()
})

onMounted(() => {
  fetchUsers()
})
</script>

<template>
  <div class="user-access-management pb-8">
    <!-- Top Header Card -->
    <VCard class="mb-5 pa-5 rounded-xl border elevation-1 bg-surface">
      <div class="d-flex align-center justify-space-between flex-wrap gap-4">
        <div>
          <div class="d-flex align-center gap-2 mb-1">
            <VAvatar color="primary" variant="tonal" size="38" class="rounded-lg">
              <VIcon icon="tabler-shield-lock" size="22" color="primary" />
            </VAvatar>
            <h1 class="text-h5 font-weight-bold mb-0">
              Manajemen Akses Login Pegawai
            </h1>
          </div>
          <p class="text-caption text-medium-emphasis mb-0">
            Kelola izin login aplikasi untuk setiap pegawai, atur status aktif/nonaktif, dan reset password secara terpusat.
          </p>
        </div>

        <div class="d-flex align-center gap-3">
          <VChip color="primary" variant="tonal" class="font-weight-bold">
            Total Terdaftar: {{ totalItems }} Akun
          </VChip>
        </div>
      </div>
    </VCard>

    <!-- Filters & Table Card -->
    <VCard class="rounded-xl border elevation-1 bg-surface overflow-hidden">
      <!-- Toolbar -->
      <div class="pa-4 border-b d-flex align-center justify-space-between flex-wrap gap-3">
        <div class="d-flex align-center gap-3 flex-grow-1" style="max-width: 450px;">
          <VTextField
            v-model="searchQuery"
            placeholder="Cari nama, NIP, NIK, username, divisi..."
            prepend-inner-icon="tabler-search"
            density="compact"
            variant="outlined"
            hide-details
            clearable
          />
        </div>

        <div class="d-flex align-center gap-3">
          <VSelect
            v-model="statusFilter"
            :items="[
              { title: 'Semua Status', value: 'ALL' },
              { title: 'Aktif (Diberikan Akses)', value: 'ACTIVE' },
              { title: 'Nonaktif (Akses Dicabut)', value: 'INACTIVE' },
            ]"
            density="compact"
            variant="outlined"
            hide-details
            style="width: 220px;"
          />
          <VBtn
            variant="tonal"
            color="secondary"
            prepend-icon="tabler-rotate-clockwise"
            size="small"
            @click="fetchUsers"
          >
            Refresh
          </VBtn>
        </div>
      </div>

      <!-- Users Table -->
      <VTable class="modern-user-table" hover>
        <thead>
          <tr>
            <th class="font-weight-bold" style="width: 60px;">ID</th>
            <th class="font-weight-bold">Nama Pegawai & Username</th>
            <th class="font-weight-bold">NIP / NIK</th>
            <th class="font-weight-bold">Jabatan & Divisi</th>
            <th class="text-center font-weight-bold">Status Login</th>
            <th class="text-center font-weight-bold">Aksi Akses</th>
          </tr>
        </thead>
        <tbody>
          <tr v-if="isLoading">
            <td colspan="6" class="text-center py-8">
              <VProgressCircular indeterminate size="32" color="primary" />
              <div class="text-caption text-medium-emphasis mt-2">Memuat daftar pengguna...</div>
            </td>
          </tr>
          <tr v-else-if="userList.length === 0">
            <td colspan="6" class="text-center py-8 text-medium-emphasis">
              Tidak ada data pegawai yang sesuai dengan pencarian.
            </td>
          </tr>
          <tr v-else v-for="u in userList" :key="u.id">
            <td class="text-caption font-weight-bold text-medium-emphasis">#{{ u.id }}</td>
            <td>
              <div class="font-weight-bold text-body-2">{{ u.full_name }}</div>
              <div class="text-caption text-medium-emphasis d-flex align-center gap-1">
                <VIcon icon="tabler-user" size="14" />
                <span>{{ u.username }}</span>
                <span v-if="u.email">&bull; {{ u.email }}</span>
              </div>
            </td>
            <td>
              <div class="text-body-2 font-weight-medium">NIP: {{ u.nip || '-' }}</div>
              <div class="text-caption text-medium-emphasis">NIK: {{ u.nik || '-' }}</div>
            </td>
            <td>
              <div class="text-body-2 font-weight-medium">{{ u.job_title || '-' }}</div>
              <div class="text-caption text-medium-emphasis">{{ u.divisi || '-' }}</div>
            </td>
            <td class="text-center">
              <VChip
                size="small"
                :color="u.status === 'ACTIVE' ? 'success' : 'error'"
                variant="flat"
                class="font-weight-bold"
              >
                {{ u.status === 'ACTIVE' ? 'AKTIF (DIIZINKAN)' : 'NONAKTIF' }}
              </VChip>
            </td>
            <td class="text-center">
              <div class="d-flex align-center justify-center gap-2">
                <!-- Toggle Button -->
                <VBtn
                  size="x-small"
                  :color="u.status === 'ACTIVE' ? 'error' : 'success'"
                  :variant="u.status === 'ACTIVE' ? 'tonal' : 'flat'"
                  :prepend-icon="u.status === 'ACTIVE' ? 'tabler-lock' : 'tabler-lock-open'"
                  @click="toggleStatus(u)"
                >
                  {{ u.status === 'ACTIVE' ? 'Cabut Akses' : 'Beri Akses' }}
                </VBtn>

                <!-- Set Permissions Button -->
                <VBtn
                  size="x-small"
                  variant="outlined"
                  color="warning"
                  prepend-icon="tabler-adjustments"
                  title="Atur Hak Akses Menu"
                  @click="openPermModal(u)"
                >
                  Hak Akses
                </VBtn>

                <!-- Set Password Button -->
                <VBtn
                  icon="tabler-key"
                  size="x-small"
                  variant="outlined"
                  color="primary"
                  title="Ganti / Reset Password Akun"
                  @click="openResetModal(u)"
                />
              </div>
            </td>
          </tr>
        </tbody>
      </VTable>

      <!-- Pagination Footer -->
      <div class="pa-4 border-t d-flex align-center justify-space-between flex-wrap gap-2">
        <span class="text-caption text-medium-emphasis">
          Menampilkan Halaman {{ page }} dari {{ totalPages }} (Total {{ totalItems }} pegawai)
        </span>
        <VPagination
          v-model="page"
          :length="totalPages"
          :total-visible="5"
          density="compact"
        />
      </div>
    </VCard>

    <!-- Dialog Atur Hak Akses Menu -->
    <VDialog v-model="isPermModalOpen" max-width="580px">
      <VCard class="rounded-xl pa-2 bg-surface">
        <VCardTitle class="d-flex align-center justify-space-between pt-4 px-4 font-weight-bold">
          <div class="d-flex align-center gap-2">
            <VIcon icon="tabler-adjustments" color="warning" />
            <span>Atur Hak Akses Menu Pegawai</span>
          </div>
          <VBtn
            size="x-small"
            variant="tonal"
            color="primary"
            @click="toggleSelectAllMenus"
          >
            {{ selectedMenus.length === availableMenuOptions.length ? 'Batalkan Semua' : 'Pilih Semua Menu' }}
          </VBtn>
        </VCardTitle>

        <VCardText class="px-4 py-3">
          <div class="pa-3 mb-3 border rounded-lg bg-slate-50 text-caption">
            Pegawai: <strong>{{ targetPermUser?.full_name }}</strong> &bull; {{ targetPermUser?.divisi }}
            <div class="text-medium-emphasis mt-1">
              Pilih menu yang diizinkan untuk dibuka oleh pegawai ini. Jika tidak ada yang dicentang, sistem menerapkan aturan standar divisinya.
            </div>
          </div>

          <div v-if="isLoadingPerm" class="text-center py-6">
            <VProgressCircular indeterminate size="32" color="primary" />
            <div class="text-caption text-medium-emphasis mt-2">Memuat preferensi akses...</div>
          </div>

          <div v-else class="d-flex flex-column gap-1">
            <VCheckbox
              v-for="menu in availableMenuOptions"
              :key="menu.code"
              v-model="selectedMenus"
              :label="menu.title"
              :value="menu.code"
              density="compact"
              hide-details
              color="primary"
            />
          </div>
        </VCardText>

        <VCardActions class="px-4 pb-4 border-t d-flex justify-end gap-2">
          <VBtn variant="tonal" color="default" @click="isPermModalOpen = false">Batal</VBtn>
          <VBtn color="primary" :loading="isSavingPerm" @click="savePermissions">Simpan Hak Akses</VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- Dialog Reset Password -->
    <VDialog v-model="isResetModalOpen" max-width="460px">
      <VCard class="rounded-xl pa-2 bg-surface">
        <VCardTitle class="d-flex align-center gap-2 pt-4 px-4 font-weight-bold">
          <VIcon icon="tabler-key" color="primary" />
          <span>Reset Password Pengguna</span>
        </VCardTitle>
        <VCardText class="px-4 py-3">
          <p class="text-body-2 mb-2">
            Atur password baru untuk akun <strong>{{ targetUser?.full_name }}</strong> (Username: <code>{{ targetUser?.username }}</code>). Password akan otomatis dienkripsi dengan bcrypt dan diupdate ke database.
          </p>

          <div class="text-caption text-primary mb-3 pa-2 rounded-lg border border-primary" style="background-color: rgba(var(--v-theme-primary), 0.04);">
            Minimal <strong>12 karakter</strong>, mengandung minimal <strong>1 angka</strong> dan <strong>1 karakter spesial</strong>.
          </div>

          <VTextField
            v-model="newPassword"
            label="Password Baru *"
            type="password"
            placeholder="Minimal 12 karakter, ada angka & simbol..."
            variant="outlined"
            density="compact"
            hide-details="auto"
            class="mb-3"
          />
        </VCardText>
        <VCardActions class="px-4 pb-4 border-t d-flex justify-end gap-2">
          <VBtn variant="tonal" color="default" @click="isResetModalOpen = false">Batal</VBtn>
          <VBtn color="primary" :loading="isResetting" @click="executeResetPassword">Simpan Password</VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- Snackbar -->
    <VSnackbar v-model="snackbar.show" :color="snackbar.color" timeout="3500" location="top right">
      {{ snackbar.message }}
    </VSnackbar>
  </div>
</template>

<style scoped>
.modern-user-table th {
  background-color: rgba(var(--v-theme-on-surface), 0.04);
  white-space: nowrap;
}
.modern-user-table td {
  padding: 12px 16px;
  border-bottom: 1px solid rgba(var(--v-border-color), var(--v-border-opacity));
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
