<script setup lang="ts">
import { onMounted, reactive, ref, watch } from 'vue'

interface SertifikatItem {
  id_sert: number
  kode: string
  nama_sertifikat: string
  job_title: string
  lembaga_penerbit: string
  masa_berlaku: string
  status: string
  created_at?: string
}

const API_BASE = 'http://localhost:8088'

// State
const listData = ref<SertifikatItem[]>([])
const jobTitles = ref<string[]>([])
const isLoading = ref(false)
const totalEntries = ref(0)
const totalPages = ref(1)
const currentPage = ref(1)
const itemsPerPage = ref(10)
const searchQuery = ref('')
const selectedJobTitle = ref('Semua Jabatan')

// Toast / Snackbar
const snackbar = ref({
  show: false,
  message: '',
  color: 'success',
})

const showToast = (message: string, color: 'success' | 'error' | 'warning' = 'success') => {
  snackbar.value = { show: true, message, color }
}

// Modal State
const isModalVisible = ref(false)
const isEditing = ref(false)
const editingId = ref<number | null>(null)
const isSaving = ref(false)

const formData = reactive({
  kode: '',
  nama_sertifikat: '',
  job_title: '',
  lembaga_penerbit: 'LSP / BNSP',
  masa_berlaku: '3 Tahun',
  status: 'Aktif',
})

// Delete Dialog State
const deleteDialog = ref(false)
const isDeleting = ref(false)
const itemToDelete = ref<SertifikatItem | null>(null)

// Dropdown options
const jobTitleOptions = ref<string[]>(['Semua Jabatan'])
const masaBerlakuOptions = ['1 Tahun', '2 Tahun', '3 Tahun', '4 Tahun', '5 Tahun', 'Seumur Hidup']
const statusOptions = ['Aktif', 'Wajib', 'Opsional', 'Nonaktif']

// Fetch Job Titles
const fetchJobTitles = async () => {
  try {
    const res = await fetch(`${API_BASE}/api/aktivitas/job-titles`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      jobTitles.value = json.data
      jobTitleOptions.value = ['Semua Jabatan', ...json.data]
    }
  }
  catch (err) {
    console.error('Gagal mengambil daftar jabatan:', err)
  }
}

// Fetch Sertifikat List
const fetchSertifikat = async () => {
  isLoading.value = true
  try {
    const params = new URLSearchParams()
    params.append('page', currentPage.value.toString())
    params.append('limit', itemsPerPage.value.toString())
    if (searchQuery.value.trim()) {
      params.append('search', searchQuery.value.trim())
    }
    if (selectedJobTitle.value && selectedJobTitle.value !== 'Semua Jabatan') {
      params.append('job_title', selectedJobTitle.value)
    }

    const res = await fetch(`${API_BASE}/api/sertifikat/list?${params.toString()}`)
    const json = await res.json()

    if (json.success && json.data) {
      listData.value = json.data.items || []
      totalEntries.value = json.data.total || 0
      totalPages.value = json.data.total_pages || 1
    }
    else {
      listData.value = []
      totalEntries.value = 0
      totalPages.value = 1
    }
  }
  catch (err) {
    console.error('Gagal mengambil data sertifikat:', err)
    showToast('Gagal terhubung ke server backend', 'error')
  }
  finally {
    isLoading.value = false
  }
}

// Watch filters
watch([currentPage, itemsPerPage, selectedJobTitle], () => {
  fetchSertifikat()
})

let searchTimeout: any = null
watch(searchQuery, () => {
  clearTimeout(searchTimeout)
  searchTimeout = setTimeout(() => {
    currentPage.value = 1
    fetchSertifikat()
  }, 400)
})

// Helper: Status Chip Color
const getStatusColor = (status: string) => {
  switch ((status || '').toLowerCase()) {
    case 'wajib':
      return 'error'
    case 'aktif':
      return 'success'
    case 'opsional':
      return 'info'
    case 'nonaktif':
      return 'secondary'
    default:
      return 'primary'
  }
}

// Modal Handlers
const openAddModal = () => {
  isEditing.value = false
  editingId.value = null

  const nextNum = totalEntries.value + 1
  formData.kode = `SRT-${String(nextNum).padStart(4, '0')}`
  formData.nama_sertifikat = ''
  formData.job_title = selectedJobTitle.value !== 'Semua Jabatan' ? selectedJobTitle.value : ''
  formData.lembaga_penerbit = 'LSP / BNSP'
  formData.masa_berlaku = '3 Tahun'
  formData.status = 'Aktif'

  isModalVisible.value = true
}

const openEditModal = (item: SertifikatItem) => {
  isEditing.value = true
  editingId.value = item.id_sert

  formData.kode = item.kode || ''
  formData.nama_sertifikat = item.nama_sertifikat || ''
  formData.job_title = item.job_title || ''
  formData.lembaga_penerbit = item.lembaga_penerbit || 'LSP / BNSP'
  formData.masa_berlaku = item.masa_berlaku || '3 Tahun'
  formData.status = item.status || 'Aktif'

  isModalVisible.value = true
}

// Save (Create / Update)
const saveItem = async () => {
  if (!formData.nama_sertifikat.trim()) {
    showToast('Nama sertifikat wajib diisi!', 'warning')
    return
  }

  isSaving.value = true
  try {
    let url = `${API_BASE}/api/sertifikat/create`
    if (isEditing.value && editingId.value !== null) {
      url = `${API_BASE}/api/sertifikat/update?id=${editingId.value}`
    }

    const payload = {
      id_sert: editingId.value || 0,
      kode: formData.kode.trim(),
      nama_sertifikat: formData.nama_sertifikat.trim(),
      job_title: formData.job_title.trim(),
      lembaga_penerbit: formData.lembaga_penerbit.trim(),
      masa_berlaku: formData.masa_berlaku.trim(),
      status: formData.status,
    }

    const res = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    })

    const result = await res.json()
    if (result.success) {
      showToast(isEditing.value ? 'Sertifikat berhasil diperbarui!' : 'Sertifikat berhasil ditambahkan!', 'success')
      isModalVisible.value = false
      fetchSertifikat()
    }
    else {
      showToast(result.message || 'Gagal menyimpan data sertifikat', 'error')
    }
  }
  catch (err: any) {
    showToast(`Error: ${err.message || 'Gagal menyimpan data'}`, 'error')
  }
  finally {
    isSaving.value = false
  }
}

// Delete Handlers
const openDeleteDialog = (item: SertifikatItem) => {
  itemToDelete.value = item
  deleteDialog.value = true
}

const confirmDelete = async () => {
  if (!itemToDelete.value) return

  isDeleting.value = true
  try {
    const res = await fetch(`${API_BASE}/api/sertifikat/delete?id=${itemToDelete.value.id_sert}`, {
      method: 'POST',
    })
    const result = await res.json()

    if (result.success) {
      showToast('Sertifikat berhasil dihapus dari database!', 'success')
      deleteDialog.value = false
      itemToDelete.value = null
      fetchSertifikat()
    }
    else {
      showToast(result.message || 'Gagal menghapus sertifikat', 'error')
    }
  }
  catch (err: any) {
    showToast(`Error: ${err.message || 'Gagal menghapus data'}`, 'error')
  }
  finally {
    isDeleting.value = false
  }
}

onMounted(() => {
  fetchJobTitles()
  fetchSertifikat()
})
</script>

<template>
  <div class="sertifikat-container">
    <!-- 👉 Banner Card -->
    <VCard class="mb-4 elevation-0 border" rounded="lg">
      <VCardText class="py-4 px-5">
        <div class="d-flex align-center justify-space-between flex-wrap gap-4">
          <div class="d-flex align-center gap-x-4">
            <div
              class="d-flex align-center justify-center rounded-lg"
              style="width: 50px; height: 50px; background: linear-gradient(135deg, #002B49 0%, #005690 100%);"
            >
              <VIcon
                icon="tabler-certificate"
                size="30"
                color="white"
              />
            </div>
            <div>
              <div class="d-flex align-center gap-2">
                <h5 class="text-h6 font-weight-bold mb-0" style="color: #005690;">
                  Master Data Sertifikat & Lisensi Profesi
                </h5>
                <VChip size="x-small" color="primary" variant="flat" class="font-weight-bold">
                  Database Real-time
                </VChip>
              </div>
              <span class="text-body-2 text-medium-emphasis">
                Katalog persyaratan sertifikasi, sertifikat keahlian, dan lisensi profesi yang tersimpan di tabel <code>sertifikat</code>.
              </span>
            </div>
          </div>

          <!-- Total Counter -->
          <div class="stat-pill">
            <span class="stat-number" style="color: #005690;">{{ totalEntries }}</span>
            <span class="stat-label">Total Sertifikat</span>
          </div>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Filter & Action Card -->
    <VCard class="mb-4 elevation-0 border" rounded="lg">
      <VCardText class="py-3 px-5">
        <div class="d-flex align-center justify-space-between flex-wrap gap-3">
          <div class="d-flex align-center flex-wrap gap-3">
            <!-- Jabatan Filter -->
            <div style="min-width: 280px; max-width: 360px;">
              <VAutocomplete
                v-model="selectedJobTitle"
                :items="jobTitleOptions"
                density="compact"
                hide-details
                variant="outlined"
                label="Filter Terkait Jabatan"
              />
            </div>

            <!-- Search input -->
            <div style="min-width: 280px;">
              <VTextField
                v-model="searchQuery"
                placeholder="Cari nama sertifikat, kode, penerbit..."
                density="compact"
                hide-details
                variant="outlined"
                prepend-inner-icon="tabler-search"
                clearable
              />
            </div>
          </div>

          <VBtn
            color="primary"
            class="text-capitalize"
            prepend-icon="tabler-plus"
            @click="openAddModal"
          >
            Tambah Sertifikat
          </VBtn>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Data Table Card -->
    <VCard class="elevation-0 border" rounded="lg">
      <VTable class="text-no-wrap sertifikat-table">
        <thead>
          <tr>
            <th class="text-uppercase text-caption font-weight-bold" style="width: 120px;">
              Kode
            </th>
            <th class="text-uppercase text-caption font-weight-bold">
              Nama Sertifikat / Sertifikasi
            </th>
            <th class="text-uppercase text-caption font-weight-bold" style="width: 260px;">
              Terkait Jabatan
            </th>
            <th class="text-uppercase text-caption font-weight-bold" style="width: 180px;">
              Lembaga Penerbit
            </th>
            <th class="text-uppercase text-caption font-weight-bold" style="width: 130px;">
              Masa Berlaku
            </th>
            <th class="text-uppercase text-caption font-weight-bold text-center" style="width: 110px;">
              Status
            </th>
            <th class="text-uppercase text-caption font-weight-bold text-center" style="width: 110px;">
              Aksi
            </th>
          </tr>
        </thead>

        <tbody>
          <tr v-if="isLoading">
            <td colspan="7" class="text-center py-6">
              <VProgressCircular indeterminate color="primary" class="mr-2" />
              <span class="text-body-2">Memuat data sertifikat dari database...</span>
            </td>
          </tr>

          <tr v-else-if="listData.length === 0">
            <td colspan="7" class="text-center py-6 text-medium-emphasis">
              <VIcon icon="tabler-folder-off" size="32" class="mb-1 d-block mx-auto text-disabled" />
              Tidak ada data sertifikat yang ditemukan.
            </td>
          </tr>

          <tr
            v-for="item in listData"
            :key="item.id_sert"
            class="hover-row"
          >
            <td>
              <VChip
                size="small"
                color="primary"
                variant="tonal"
                class="font-weight-bold"
              >
                {{ item.kode || `SRT-${String(item.id_sert).padStart(4, '0')}` }}
              </VChip>
            </td>

            <td>
              <span class="font-weight-bold text-body-2 text-high-emphasis">
                {{ item.nama_sertifikat }}
              </span>
            </td>

            <td>
              <div class="d-flex align-center gap-1">
                <VIcon icon="tabler-briefcase" size="16" color="secondary" />
                <span class="text-body-2 font-weight-medium">
                  {{ item.job_title || '-' }}
                </span>
              </div>
            </td>

            <td>
              <span class="text-caption text-medium-emphasis">
                {{ item.lembaga_penerbit || '-' }}
              </span>
            </td>

            <td>
              <span class="text-caption text-high-emphasis">
                {{ item.masa_berlaku || '-' }}
              </span>
            </td>

            <td class="text-center">
              <VChip
                size="small"
                :color="getStatusColor(item.status)"
                variant="flat"
                class="font-weight-medium text-capitalize"
              >
                {{ item.status || 'Aktif' }}
              </VChip>
            </td>

            <td class="text-center">
              <div class="d-inline-flex gap-1">
                <VBtn
                  icon
                  variant="text"
                  size="small"
                  color="info"
                  title="Edit Sertifikat"
                  @click="openEditModal(item)"
                >
                  <VIcon icon="tabler-edit" size="18" />
                </VBtn>

                <VBtn
                  icon
                  variant="text"
                  size="small"
                  color="error"
                  title="Hapus Sertifikat"
                  @click="openDeleteDialog(item)"
                >
                  <VIcon icon="tabler-trash" size="18" />
                </VBtn>
              </div>
            </td>
          </tr>
        </tbody>
      </VTable>

      <VDivider />

      <!-- 👉 Pagination Footer -->
      <div class="d-flex align-center justify-space-between flex-wrap gap-4 py-3 px-5">
        <div class="d-flex align-center gap-2">
          <span class="text-caption text-medium-emphasis">Tampilkan</span>
          <div style="width: 80px;">
            <VSelect
              v-model="itemsPerPage"
              :items="[10, 25, 50, 100]"
              density="compact"
              hide-details
              variant="outlined"
            />
          </div>
          <span class="text-caption text-medium-emphasis">
            dari <strong>{{ totalEntries }}</strong> sertifikat
          </span>
        </div>

        <VPagination
          v-model="currentPage"
          :length="totalPages"
          :total-visible="5"
          density="compact"
          rounded="circle"
        />
      </div>
    </VCard>

    <!-- 👉 Dialog: Tambah / Edit Sertifikat -->
    <VDialog
      v-model="isModalVisible"
      max-width="650"
      persistent
    >
      <VCard rounded="lg">
        <VCardTitle class="pa-5 pb-3 d-flex align-center justify-space-between">
          <div class="d-flex align-center gap-2">
            <VIcon
              :icon="isEditing ? 'tabler-edit' : 'tabler-plus'"
              color="primary"
              size="22"
            />
            <span class="text-h6 font-weight-bold">
              {{ isEditing ? 'Edit Sertifikat / Lisensi' : 'Tambah Sertifikat / Lisensi' }}
            </span>
          </div>
          <VBtn
            icon
            variant="text"
            size="small"
            @click="isModalVisible = false"
          >
            <VIcon icon="tabler-x" size="20" />
          </VBtn>
        </VCardTitle>

        <VDivider />

        <VCardText class="pa-5">
          <VRow>
            <!-- Kode -->
            <VCol cols="12" sm="4">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Kode Sertifikat
              </label>
              <VTextField
                v-model="formData.kode"
                placeholder="Contoh: SRT-0015"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>

            <!-- Status -->
            <VCol cols="12" sm="4">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Status
              </label>
              <VSelect
                v-model="formData.status"
                :items="statusOptions"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>

            <!-- Masa Berlaku -->
            <VCol cols="12" sm="4">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Masa Berlaku
              </label>
              <VCombobox
                v-model="formData.masa_berlaku"
                :items="masaBerlakuOptions"
                density="compact"
                variant="outlined"
                placeholder="3 Tahun"
                hide-details
              />
            </VCol>

            <!-- Nama Sertifikat -->
            <VCol cols="12">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Nama Sertifikat / Lisensi <span class="text-error">*</span>
              </label>
              <VTextField
                v-model="formData.nama_sertifikat"
                placeholder="Contoh: Manajemen Risiko (BSMR/ERM/QRM)"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>

            <!-- Terkait Jabatan -->
            <VCol cols="12">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Terkait Posisi / Jabatan
              </label>
              <VAutocomplete
                v-model="formData.job_title"
                :items="jobTitles"
                density="compact"
                variant="outlined"
                placeholder="Pilih atau cari jabatan..."
                clearable
                hide-details
              />
            </VCol>

            <!-- Lembaga Penerbit -->
            <VCol cols="12">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Lembaga / Instansi Penerbit
              </label>
              <VTextField
                v-model="formData.lembaga_penerbit"
                placeholder="Contoh: BNSP / LSP Perbankan / BSMR"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>
          </VRow>
        </VCardText>

        <VDivider />

        <VCardActions class="pa-4 px-5 d-flex justify-end gap-2">
          <VBtn
            variant="outlined"
            color="secondary"
            @click="isModalVisible = false"
          >
            Batal
          </VBtn>
          <VBtn
            color="primary"
            variant="flat"
            :loading="isSaving"
            @click="saveItem"
          >
            {{ isEditing ? 'Simpan Perubahan' : 'Tambah Sertifikat' }}
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- 👉 Dialog: Konfirmasi Hapus -->
    <VDialog
      v-model="deleteDialog"
      max-width="450"
    >
      <VCard rounded="lg">
        <VCardTitle class="pa-5 pb-2 d-flex align-center gap-2">
          <VIcon icon="tabler-alert-triangle" color="error" size="24" />
          <span class="text-h6 font-weight-bold text-error">Hapus Sertifikat</span>
        </VCardTitle>

        <VCardText class="px-5 py-3">
          <p class="text-body-2 mb-2">
            Apakah Anda yakin ingin menghapus data sertifikat ini dari database?
          </p>
          <div v-if="itemToDelete" class="pa-3 rounded bg-grey-lighten-4 border">
            <div class="text-caption text-medium-emphasis">Kode: {{ itemToDelete.kode }}</div>
            <div class="text-subtitle-2 font-weight-bold text-high-emphasis">{{ itemToDelete.nama_sertifikat }}</div>
            <div class="text-caption text-primary">Jabatan: {{ itemToDelete.job_title || '-' }}</div>
          </div>
        </VCardText>

        <VDivider />

        <VCardActions class="pa-4 px-5 d-flex justify-end gap-2">
          <VBtn
            variant="outlined"
            color="secondary"
            :disabled="isDeleting"
            @click="deleteDialog = false"
          >
            Batal
          </VBtn>
          <VBtn
            color="error"
            variant="flat"
            :loading="isDeleting"
            @click="confirmDelete"
          >
            Ya, Hapus Data
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- 👉 Toast / Snackbar -->
    <VSnackbar
      v-model="snackbar.show"
      :color="snackbar.color"
      timeout="3000"
      location="top right"
    >
      <div class="d-flex align-center gap-2">
        <VIcon
          :icon="snackbar.color === 'success' ? 'tabler-check' : snackbar.color === 'error' ? 'tabler-alert-circle' : 'tabler-info-circle'"
          size="20"
          color="white"
        />
        <span>{{ snackbar.message }}</span>
      </div>
    </VSnackbar>
  </div>
</template>

<style scoped>
.sertifikat-container {
  padding: 0;
}

.stat-pill {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  justify-content: center;
  background-color: rgba(0, 86, 144, 0.08);
  padding: 8px 16px;
  border-radius: 8px;
  border: 1px solid rgba(0, 86, 144, 0.15);
}

.stat-number {
  font-size: 1.5rem;
  font-weight: 700;
  line-height: 1.2;
}

.stat-label {
  font-size: 0.75rem;
  color: #6c757d;
  font-weight: 500;
  text-transform: uppercase;
}

.sertifikat-table thead tr th {
  background-color: rgba(var(--v-theme-on-surface), 0.04) !important;
  color: rgba(var(--v-theme-on-surface), var(--v-medium-emphasis-opacity)) !important;
  border-bottom: 2px solid rgba(var(--v-border-color), var(--v-border-opacity)) !important;
  padding-top: 10px !important;
  padding-bottom: 10px !important;
}

.hover-row:hover {
  background-color: rgba(var(--v-theme-on-surface), 0.04) !important;
  transition: background-color 0.2s ease;
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
