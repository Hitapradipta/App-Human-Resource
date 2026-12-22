<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'

definePage({
  meta: {
    action: 'read',
    subject: 'Auth',
  },
})

interface KaryawanItem {
  id: number
  nip?: string
  nik?: string
  nama: string
  jabatan?: string
  posisi?: string
  fungsi_kerja?: string
  divisi?: string
  email?: string
  status_kepegawaian?: string
  status?: string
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
  return roleId === 1 || role.includes('super admin') || role === 'superadmin' || role === 'admin' || username === 'superadmin' || username === 'admin'
})

const items = ref<KaryawanItem[]>([])
const loading = ref(false)
const errorMessage = ref('')
const successMessage = ref('')
const searchQuery = ref('')
const statusFilter = ref('ALL')
const divisiFilter = ref('ALL')
const currentPage = ref(1)
const itemsPerPage = 25

// CRUD Dialog State
const isModalVisible = ref(false)
const isEditing = ref(false)
const isSaving = ref(false)
const isDeleteDialogVisible = ref(false)
const isDeleting = ref(false)
const itemToDelete = ref<KaryawanItem | null>(null)

const emptyForm = () => ({
  id: 0,
  nama: '',
  nip: '',
  jabatan: '',
  fungsi_kerja: '',
  divisi: '',
  email: '',
  status_kepegawaian: 'Tetap',
  status: 'Aktif',
})

const formData = reactive(emptyForm())

const statusOptions = [
  { title: 'Semua Status', value: 'ALL' },
  { title: 'Tetap', value: 'Tetap' },
  { title: 'Ahli Daya', value: 'Ahli Daya' },
  { title: 'PKWT', value: 'PKWT' },
  { title: 'PKWTT', value: 'PKWTT' },
]

const formStatusOptions = ['Tetap', 'Ahli Daya', 'PKWT', 'PKWTT']

const divisiOptions = computed(() => {
  const set = new Set<string>()
  for (const item of items.value) {
    if (item.divisi?.trim()) set.add(item.divisi.trim())
  }
  return ['ALL', ...Array.from(set).sort((a, b) => a.localeCompare(b))]
})

const matchesStatusFilter = (rawStatus: string | undefined, filterVal: string) => {
  if (filterVal === 'ALL') return true
  const st = (rawStatus || '').trim().toLowerCase()
  if (filterVal === 'Tetap') return st === 'tetap' || st === 'karyawan tetap'
  if (filterVal === 'Ahli Daya') return st === 'ahli daya' || st === 'outsourcing'
  return st === filterVal.toLowerCase()
}

const filteredItems = computed(() => {
  const q = searchQuery.value.trim().toLowerCase()
  return items.value.filter(item => {
    if (!matchesStatusFilter(item.status_kepegawaian, statusFilter.value)) return false
    if (divisiFilter.value !== 'ALL') {
      if ((item.divisi || '').trim() !== divisiFilter.value) return false
    }
    if (q) {
      const hay = [
        item.nama,
        item.nip,
        item.nik,
        item.jabatan,
        item.fungsi_kerja,
        item.divisi,
        item.email,
      ]
        .filter(Boolean)
        .join(' ')
        .toLowerCase()
      if (!hay.includes(q)) return false
    }
    return true
  })
})

const totalPages = computed(() => Math.max(1, Math.ceil(filteredItems.value.length / itemsPerPage)))
const paginatedItems = computed(() => {
  const start = (currentPage.value - 1) * itemsPerPage
  return filteredItems.value.slice(start, start + itemsPerPage)
})

const fetchKaryawan = async () => {
  if (!isSuperAdmin.value) return
  loading.value = true
  errorMessage.value = ''
  try {
    const res = await fetch(`${API_BASE}/api/people-report/list?limit=1000`)
    const json = await res.json()
    if (!res.ok || !json.success) {
      throw new Error(json.message || 'Gagal memuat data karyawan')
    }
    items.value = Array.isArray(json.data) ? json.data : (json.data?.items || [])
  } catch (err: any) {
    errorMessage.value = err?.message || 'Terjadi kesalahan saat memuat data karyawan'
  } finally {
    loading.value = false
  }
}

const openAdd = () => {
  isEditing.value = false
  Object.assign(formData, emptyForm())
  isModalVisible.value = true
}

const openEdit = (item: KaryawanItem) => {
  isEditing.value = true
  Object.assign(formData, {
    id: item.id,
    nama: item.nama || '',
    nip: item.nip || item.nik || '',
    jabatan: item.jabatan || item.posisi || '',
    fungsi_kerja: item.fungsi_kerja || '',
    divisi: item.divisi || '',
    email: item.email || '',
    status_kepegawaian: item.status_kepegawaian || 'Tetap',
    status: item.status || 'Aktif',
  })
  isModalVisible.value = true
}

const saveKaryawan = async () => {
  if (!formData.nama.trim()) {
    errorMessage.value = 'Nama Karyawan wajib diisi'
    return
  }
  isSaving.value = true
  errorMessage.value = ''
  successMessage.value = ''
  try {
    const url = isEditing.value
      ? `${API_BASE}/api/people-report/update`
      : `${API_BASE}/api/people-report/create`
    const method = isEditing.value ? 'PUT' : 'POST'
    const payload = {
      ...formData,
      nik: formData.nip,
      posisi: formData.fungsi_kerja || formData.jabatan,
    }
    const res = await fetch(url, {
      method,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    })
    const json = await res.json()
    if (!res.ok || !json.success) {
      throw new Error(json.message || 'Gagal menyimpan data karyawan')
    }
    successMessage.value = isEditing.value ? 'Data karyawan berhasil diperbarui' : 'Data karyawan berhasil ditambahkan'
    isModalVisible.value = false
    await fetchKaryawan()
  } catch (err: any) {
    errorMessage.value = err?.message || 'Terjadi kesalahan saat menyimpan data'
  } finally {
    isSaving.value = false
  }
}

const confirmDelete = (item: KaryawanItem) => {
  itemToDelete.value = item
  isDeleteDialogVisible.value = true
}

const deleteKaryawan = async () => {
  if (!itemToDelete.value) return
  isDeleting.value = true
  errorMessage.value = ''
  successMessage.value = ''
  try {
    const res = await fetch(`${API_BASE}/api/people-report/delete?id=${itemToDelete.value.id}`, {
      method: 'DELETE',
    })
    const json = await res.json()
    if (!res.ok || !json.success) {
      throw new Error(json.message || 'Gagal menghapus data karyawan')
    }
    successMessage.value = 'Data karyawan berhasil dihapus'
    isDeleteDialogVisible.value = false
    itemToDelete.value = null
    await fetchKaryawan()
  } catch (err: any) {
    errorMessage.value = err?.message || 'Terjadi kesalahan saat menghapus data'
  } finally {
    isDeleting.value = false
  }
}

const getStatusColor = (status?: string) => {
  const s = (status || '').trim().toLowerCase()
  if (s === 'tetap' || s === 'karyawan tetap') return 'primary'
  if (s === 'ahli daya' || s === 'outsourcing') return 'warning'
  if (s === 'pkwt') return 'info'
  if (s === 'pkwtt') return 'success'
  return 'secondary'
}

onMounted(() => {
  if (isSuperAdmin.value) {
    fetchKaryawan()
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
      Akses ditolak. Halaman Data Karyawan hanya dapat diakses oleh Admin.
    </VAlert>

    <VCard v-else>
      <VCardItem>
        <template #append>
          <VBtn color="primary" prepend-icon="tabler-plus" @click="openAdd">
            Tambah Karyawan
          </VBtn>
        </template>
        <VCardTitle>Data Karyawan ({{ filteredItems.length }})</VCardTitle>
        <VCardSubtitle>Daftar karyawan beserta filter status kepegawaian (Tetap, Ahli Daya, PKWT, PKWTT)</VCardSubtitle>
      </VCardItem>

      <VCardText>
        <VRow class="mb-4" align="center">
          <VCol cols="12" md="4">
            <VTextField
              v-model="searchQuery"
              label="Cari nama, NIP, jabatan, atau divisi"
              prepend-inner-icon="tabler-search"
              clearable
              density="compact"
            />
          </VCol>
          <VCol cols="12" md="3">
            <VSelect
              v-model="statusFilter"
              :items="statusOptions"
              label="Status Kepegawaian"
              density="compact"
            />
          </VCol>
          <VCol cols="12" md="3">
            <VSelect
              v-model="divisiFilter"
              :items="divisiOptions"
              label="Divisi / Unit Kerja"
              density="compact"
            />
          </VCol>
          <VCol cols="12" md="2" class="d-flex justify-end">
            <VBtn
              color="secondary"
              variant="tonal"
              :loading="loading"
              @click="fetchKaryawan"
            >
              Refresh
            </VBtn>
          </VCol>
        </VRow>

        <VAlert
          v-if="successMessage"
          type="success"
          variant="tonal"
          closable
          class="mb-4"
          @click:close="successMessage = ''"
        >
          {{ successMessage }}
        </VAlert>

        <VAlert
          v-if="errorMessage"
          type="error"
          variant="tonal"
          closable
          class="mb-4"
          @click:close="errorMessage = ''"
        >
          {{ errorMessage }}
        </VAlert>

        <VProgressLinear v-if="loading" indeterminate color="primary" class="mb-2" />

        <VTable density="comfortable" class="text-no-wrap">
          <thead>
            <tr>
              <th>Nama Karyawan</th>
              <th>NIP</th>
              <th>Jabatan</th>
              <th>Fungsi Kerja</th>
              <th>Divisi / Unit Kerja</th>
              <th>Status Kepegawaian</th>
              <th>Aksi</th>
            </tr>
          </thead>
          <tbody>
            <tr v-if="!loading && paginatedItems.length === 0">
              <td colspan="7" class="text-center py-6 text-medium-emphasis">
                Tidak ada data karyawan yang sesuai.
              </td>
            </tr>
            <tr v-for="item in paginatedItems" :key="item.id">
              <td class="font-weight-medium">{{ item.nama }}</td>
              <td>{{ item.nip || item.nik || '-' }}</td>
              <td>{{ item.jabatan || item.posisi || '-' }}</td>
              <td>{{ item.fungsi_kerja || '-' }}</td>
              <td>{{ item.divisi || '-' }}</td>
              <td>
                <VChip
                  size="small"
                  :color="getStatusColor(item.status_kepegawaian)"
                  variant="tonal"
                >
                  {{ item.status_kepegawaian || 'Belum Diisi' }}
                </VChip>
              </td>
              <td>
                <div class="d-flex gap-1">
                  <VBtn icon size="small" variant="text" color="primary" @click="openEdit(item)">
                    <VIcon icon="tabler-edit" size="18" />
                  </VBtn>
                  <VBtn icon size="small" variant="text" color="error" @click="confirmDelete(item)">
                    <VIcon icon="tabler-trash" size="18" />
                  </VBtn>
                </div>
              </td>
            </tr>
          </tbody>
        </VTable>

        <div v-if="totalPages > 1" class="d-flex justify-end mt-4">
          <VPagination v-model="currentPage" :length="totalPages" :total-visible="5" size="small" />
        </div>
      </VCardText>
    </VCard>

    <!-- Add / Edit Dialog -->
    <VDialog v-model="isModalVisible" max-width="600">
      <VCard>
        <VCardTitle class="pa-4 bg-primary text-white">
          {{ isEditing ? 'Edit Data Karyawan' : 'Tambah Data Karyawan' }}
        </VCardTitle>
        <VCardText class="pa-4">
          <VRow>
            <VCol cols="12" md="6">
              <VTextField v-model="formData.nama" label="Nama Karyawan *" density="compact" variant="outlined" />
            </VCol>
            <VCol cols="12" md="6">
              <VTextField v-model="formData.nip" label="NIP" density="compact" variant="outlined" />
            </VCol>
            <VCol cols="12" md="6">
              <VTextField v-model="formData.jabatan" label="Jabatan" density="compact" variant="outlined" />
            </VCol>
            <VCol cols="12" md="6">
              <VTextField v-model="formData.fungsi_kerja" label="Fungsi Kerja" density="compact" variant="outlined" />
            </VCol>
            <VCol cols="12" md="6">
              <VTextField v-model="formData.divisi" label="Divisi / Unit Kerja" density="compact" variant="outlined" />
            </VCol>
            <VCol cols="12" md="6">
              <VTextField v-model="formData.email" label="Email" density="compact" variant="outlined" />
            </VCol>
            <VCol cols="12" md="6">
              <VSelect
                v-model="formData.status_kepegawaian"
                :items="formStatusOptions"
                label="Status Kepegawaian"
                density="compact"
                variant="outlined"
              />
            </VCol>
            <VCol cols="12" md="6">
              <VSelect
                v-model="formData.status"
                :items="['Aktif', 'Non-Aktif']"
                label="Status"
                density="compact"
                variant="outlined"
              />
            </VCol>
          </VRow>
        </VCardText>
        <VCardActions class="pa-4 pt-0 justify-end">
          <VBtn variant="tonal" color="secondary" @click="isModalVisible = false">Batal</VBtn>
          <VBtn color="primary" :loading="isSaving" @click="saveKaryawan">Simpan</VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- Delete Confirmation Dialog -->
    <VDialog v-model="isDeleteDialogVisible" max-width="420">
      <VCard>
        <VCardTitle class="pa-4">Konfirmasi Hapus</VCardTitle>
        <VCardText class="pa-4 pt-0">
          Yakin ingin menghapus data karyawan <strong>{{ itemToDelete?.nama }}</strong>?
        </VCardText>
        <VCardActions class="pa-4 pt-0 justify-end">
          <VBtn variant="tonal" color="secondary" @click="isDeleteDialogVisible = false">Batal</VBtn>
          <VBtn color="error" :loading="isDeleting" @click="deleteKaryawan">Hapus</VBtn>
        </VCardActions>
      </VCard>
    </VDialog>
  </div>
</template>
