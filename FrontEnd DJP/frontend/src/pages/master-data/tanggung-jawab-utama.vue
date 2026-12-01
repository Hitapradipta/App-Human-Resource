<script setup lang="ts">
import { onMounted, reactive, ref, watch } from 'vue'

interface TJUItem {
  id: number
  id_tju: string
  job_title: string
  tanggung_jawab_utama: string
  output: string
  kpi: string
  tingkat_kepentingan: string
  kewenangan: string
}

const API_BASE = 'http://localhost:8088'

// State
const listData = ref<TJUItem[]>([])
const isLoading = ref(false)
const totalEntries = ref(0)
const totalPages = ref(1)
const currentPage = ref(1)
const itemsPerPage = ref(10)
const searchQuery = ref('')
const selectedJobTitle = ref('Semua Jabatan')
const jobTitleList = ref<string[]>(['Semua Jabatan'])

// Snackbar notification
const snackbar = ref({
  show: false,
  message: '',
  color: 'success',
})

const showToast = (message: string, color: 'success' | 'error' | 'warning' = 'success') => {
  snackbar.value = { show: true, message, color }
}

// Modal Form State
const isModalVisible = ref(false)
const isEditing = ref(false)
const editingId = ref<number | null>(null)
const isSaving = ref(false)

const formData = reactive({
  id_tju: '',
  job_title: '',
  tanggung_jawab_utama: '',
  output: '',
  kpi: '',
  tingkat_kepentingan: '',
  kewenangan: '',
})

// Delete Dialog State
const deleteDialog = ref(false)
const isDeleting = ref(false)
const itemToDelete = ref<TJUItem | null>(null)

// API: Fetch Job Titles
const fetchJobTitles = async () => {
  try {
    const res = await fetch(`${API_BASE}/api/tju/job-titles`)
    const data = await res.json()
    if (data.success && Array.isArray(data.data)) {
      jobTitleList.value = ['Semua Jabatan', ...data.data]
    }
  }
  catch (err) {
    console.error('Gagal mengambil daftar jabatan:', err)
  }
}

// API: Fetch TJU list with pagination & search
const fetchTJU = async () => {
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

    const res = await fetch(`${API_BASE}/api/tju/list?${params.toString()}`)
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
    console.error('Gagal mengambil data TJU:', err)
    showToast('Gagal terhubung ke database TJU', 'error')
  }
  finally {
    isLoading.value = false
  }
}

// Debounce search
let searchTimer: any = null
watch(searchQuery, () => {
  clearTimeout(searchTimer)
  searchTimer = setTimeout(() => {
    currentPage.value = 1
    fetchTJU()
  }, 350)
})

watch([selectedJobTitle, itemsPerPage], () => {
  currentPage.value = 1
  fetchTJU()
})

watch(currentPage, () => {
  fetchTJU()
})

// Modal Open Handlers
const openAddModal = () => {
  isEditing.value = false
  editingId.value = null

  formData.id_tju = ''
  formData.job_title = selectedJobTitle.value !== 'Semua Jabatan' ? selectedJobTitle.value : ''
  formData.tanggung_jawab_utama = ''
  formData.output = ''
  formData.kpi = ''
  formData.tingkat_kepentingan = '15%'
  formData.kewenangan = ''

  isModalVisible.value = true
}

const openEditModal = (item: TJUItem) => {
  isEditing.value = true
  editingId.value = item.id

  formData.id_tju = item.id_tju || ''
  formData.job_title = item.job_title || ''
  formData.tanggung_jawab_utama = item.tanggung_jawab_utama || ''
  formData.output = item.output || ''
  formData.kpi = item.kpi || ''
  formData.tingkat_kepentingan = item.tingkat_kepentingan || ''
  formData.kewenangan = item.kewenangan || ''

  isModalVisible.value = true
}

// API: Save / Create / Update TJU
const saveItem = async () => {
  if (!formData.tanggung_jawab_utama.trim()) {
    showToast('Nama Tanggung Jawab Utama wajib diisi!', 'warning')
    return
  }

  isSaving.value = true
  try {
    if (isEditing.value && editingId.value !== null) {
      // Update
      const res = await fetch(`${API_BASE}/api/tju/update?id=${editingId.value}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          id: editingId.value,
          id_tju: formData.id_tju,
          job_title: formData.job_title,
          tanggung_jawab_utama: formData.tanggung_jawab_utama,
          output: formData.output,
          kpi: formData.kpi,
          tingkat_kepentingan: formData.tingkat_kepentingan,
          kewenangan: formData.kewenangan,
        }),
      })
      const result = await res.json()
      if (result.success) {
        showToast('Data TJU berhasil diperbarui di database!')
        isModalVisible.value = false
        fetchTJU()
      }
      else {
        showToast(result.message || 'Gagal memperbarui data TJU', 'error')
      }
    }
    else {
      // Create
      const res = await fetch(`${API_BASE}/api/tju/create`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          id_tju: formData.id_tju,
          job_title: formData.job_title,
          tanggung_jawab_utama: formData.tanggung_jawab_utama,
          output: formData.output,
          kpi: formData.kpi,
          tingkat_kepentingan: formData.tingkat_kepentingan,
          kewenangan: formData.kewenangan,
        }),
      })
      const result = await res.json()
      if (result.success) {
        showToast('Data TJU berhasil ditambahkan ke database!')
        isModalVisible.value = false
        fetchTJU()
        fetchJobTitles()
      }
      else {
        showToast(result.message || 'Gagal menambah data TJU', 'error')
      }
    }
  }
  catch (err) {
    console.error('Error saving TJU:', err)
    showToast('Terjadi kesalahan saat menyimpan data TJU', 'error')
  }
  finally {
    isSaving.value = false
  }
}

// Delete Handler
const openDeleteDialog = (item: TJUItem) => {
  itemToDelete.value = item
  deleteDialog.value = true
}

const confirmDelete = async () => {
  if (!itemToDelete.value) return

  isDeleting.value = true
  try {
    const res = await fetch(`${API_BASE}/api/tju/delete?id=${itemToDelete.value.id}`, {
      method: 'DELETE',
    })
    const result = await res.json()
    if (result.success) {
      showToast('Data TJU berhasil dihapus dari database!')
      deleteDialog.value = false
      itemToDelete.value = null
      fetchTJU()
    }
    else {
      showToast(result.message || 'Gagal menghapus data', 'error')
    }
  }
  catch (err) {
    console.error('Error deleting TJU:', err)
    showToast('Terjadi kesalahan saat menghapus data', 'error')
  }
  finally {
    isDeleting.value = false
  }
}

onMounted(() => {
  fetchJobTitles()
  fetchTJU()
})
</script>

<template>
  <div class="djp-container">
    <!-- 👉 Banner / Header Card -->
    <VCard class="mb-5 elevation-0 border" rounded="lg">
      <VCardText class="d-flex align-center justify-space-between py-4 px-5 flex-wrap gap-4">
        <div class="d-flex align-center gap-x-4">
          <div
            class="d-flex align-center justify-center rounded-lg"
            style="width: 48px; height: 48px; background-color: #E8F1F8;"
          >
            <VIcon
              icon="tabler-award"
              size="28"
              style="color: #005690;"
            />
          </div>
          <div>
            <div class="d-flex align-center gap-2">
              <h5 class="text-h6 font-weight-bold mb-0" style="color: #005690;">
                Master Tanggung Jawab Utama (TJU)
              </h5>
              <VChip size="x-small" color="success" variant="flat" class="font-weight-bold">
                Terkoneksi Database (tju_import_staging)
              </VChip>
            </div>
            <span class="text-body-2 text-medium-emphasis">
              Pengelolaan tugas pokok, output, KPI, dan kewenangan jabatan berbasis database PostgreSQL.
            </span>
          </div>
        </div>

        <div class="d-flex align-center gap-2">
          <VBtn
            variant="outlined"
            size="small"
            color="secondary"
            class="text-capitalize"
            :loading="isLoading"
            @click="fetchTJU"
          >
            <VIcon start icon="tabler-refresh" size="16" />
            Refresh
          </VBtn>
          <VChip
            size="small"
            variant="outlined"
            class="font-weight-medium px-3 text-caption"
            style="border-color: #CBD5E1; color: #005690;"
          >
            <VIcon
              start
              size="15"
              icon="tabler-database"
            />
            Total: {{ totalEntries }} TJU
          </VChip>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Table Container Card -->
    <VCard class="elevation-0 border" rounded="lg">
      <VCardText class="pb-3 pt-4 px-5">
        <!-- Controls Toolbar -->
        <div class="d-flex align-center justify-space-between flex-wrap gap-3">
          <div class="d-flex align-center flex-wrap gap-3 flex-grow-1">
            <!-- Entries per page -->
            <div style="width: 90px;">
              <VSelect
                v-model="itemsPerPage"
                :items="[10, 25, 50, 100]"
                density="compact"
                variant="outlined"
                hide-details
              />
            </div>

            <!-- Filter Jabatan -->
            <div style="width: 320px; max-width: 100%;">
              <VAutocomplete
                v-model="selectedJobTitle"
                :items="jobTitleList"
                density="compact"
                variant="outlined"
                hide-details
                placeholder="Filter Jabatan..."
                prepend-inner-icon="tabler-briefcase"
                clearable
              />
            </div>

            <!-- Search input -->
            <div style="width: 280px; max-width: 100%;">
              <VTextField
                v-model="searchQuery"
                placeholder="Cari uraian, KPI, output..."
                density="compact"
                variant="outlined"
                hide-details
                append-inner-icon="tabler-search"
                clearable
              />
            </div>
          </div>

          <!-- Add Button -->
          <VBtn
            prepend-icon="tabler-plus"
            class="text-capitalize font-weight-bold px-4"
            style="background-color: #005690; color: #fff;"
            @click="openAddModal"
          >
            Tambah TJU Baru
          </VBtn>
        </div>
      </VCardText>

      <VDivider />

      <!-- Progress bar -->
      <VProgressLinear
        v-if="isLoading"
        indeterminate
        color="primary"
        height="3"
      />

      <!-- Data Table -->
      <VTable density="comfortable" class="djp-table">
        <thead>
          <tr style="background-color: rgba(var(--v-theme-on-surface), 0.04);">
            <th class="text-caption font-weight-bold text-medium-emphasis" style="width: 50px;">
              NO
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis" style="width: 90px;">
              NO TJU
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis" style="width: 220px;">
              JABATAN (JOB TITLE)
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis" style="min-width: 250px;">
              TANGGUNG JAWAWAB UTAMA
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis" style="min-width: 200px;">
              OUTPUT
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis" style="min-width: 200px;">
              INDIKATOR KINERJA (KPI)
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis text-center" style="width: 100px;">
              BOBOT
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis" style="min-width: 160px;">
              KEWENANGAN
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis text-center" style="width: 110px;">
              AKSI
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="(item, index) in listData"
            :key="item.id"
            class="table-row-hover"
          >
            <td class="text-body-2 text-medium-emphasis">
              {{ (currentPage - 1) * itemsPerPage + index + 1 }}.
            </td>
            <td>
              <VChip
                size="small"
                variant="flat"
                class="font-weight-bold"
                style="background-color: #E8F1F8; color: #005690;"
              >
                {{ item.id_tju || '-' }}
              </VChip>
            </td>
            <td>
              <div class="d-flex align-center gap-2">
                <VIcon icon="tabler-briefcase" size="16" class="text-medium-emphasis flex-shrink-0" />
                <span class="text-body-2 font-weight-semibold text-high-emphasis">
                  {{ item.job_title }}
                </span>
              </div>
            </td>
            <td>
              <div class="text-body-2 font-weight-medium text-high-emphasis text-wrap py-2" style="max-width: 320px;">
                {{ item.tanggung_jawab_utama }}
              </div>
            </td>
            <td>
              <div class="text-caption text-medium-emphasis text-wrap py-2" style="max-width: 240px;">
                {{ item.output || '-' }}
              </div>
            </td>
            <td>
              <div class="text-caption text-medium-emphasis text-wrap py-2" style="max-width: 240px; white-space: pre-line;">
                {{ item.kpi || '-' }}
              </div>
            </td>
            <td class="text-center">
              <VChip
                v-if="item.tingkat_kepentingan"
                size="small"
                variant="flat"
                class="font-weight-bold"
                style="background-color: #FEF3C7; color: #B45309;"
              >
                {{ item.tingkat_kepentingan }}
              </VChip>
              <span v-else class="text-caption text-disabled">-</span>
            </td>
            <td>
              <div class="text-caption text-medium-emphasis text-wrap py-2" style="max-width: 200px;">
                {{ item.kewenangan || '-' }}
              </div>
            </td>
            <td class="text-center">
              <div class="d-flex align-center justify-center gap-1">
                <IconBtn
                  size="small"
                  variant="text"
                  color="primary"
                  title="Ubah Data"
                  @click="openEditModal(item)"
                >
                  <VIcon size="18" icon="tabler-edit" />
                </IconBtn>
                <IconBtn
                  size="small"
                  variant="text"
                  color="error"
                  title="Hapus"
                  @click="openDeleteDialog(item)"
                >
                  <VIcon size="18" icon="tabler-trash" />
                </IconBtn>
              </div>
            </td>
          </tr>

          <!-- Empty State -->
          <tr v-if="!isLoading && listData.length === 0">
            <td colspan="9" class="text-center py-8 text-medium-emphasis">
              <VIcon icon="tabler-file-search" size="40" class="mb-2 text-disabled d-block mx-auto" />
              <div class="font-weight-medium">Tidak ada data Tanggung Jawab Utama yang cocok.</div>
              <div class="text-caption text-disabled mt-1">Coba sesuaikan kata kunci pencarian atau filter jabatan.</div>
            </td>
          </tr>
        </tbody>
      </VTable>

      <VDivider />

      <!-- Footer Pagination -->
      <VCardText class="d-flex align-center justify-space-between pt-4 pb-4 px-5 flex-wrap gap-2">
        <span class="text-body-2 text-medium-emphasis">
          Menampilkan {{ totalEntries === 0 ? 0 : (currentPage - 1) * itemsPerPage + 1 }} sampai {{ Math.min(currentPage * itemsPerPage, totalEntries) }} dari {{ totalEntries }} data
        </span>

        <div class="d-flex align-center gap-1">
          <VBtn
            size="small"
            variant="outlined"
            :disabled="currentPage === 1"
            class="text-capitalize"
            @click="currentPage--"
          >
            Sebelumnya
          </VBtn>
          <VBtn
            size="small"
            variant="flat"
            style="background-color: #005690; color: #fff;"
          >
            Halaman {{ currentPage }} dari {{ totalPages }}
          </VBtn>
          <VBtn
            size="small"
            variant="outlined"
            :disabled="currentPage >= totalPages"
            class="text-capitalize"
            @click="currentPage++"
          >
            Berikutnya
          </VBtn>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Modal Form: Tambah / Ubah TJU (Live Database) -->
    <VDialog v-model="isModalVisible" max-width="650" persistent>
      <VCard rounded="lg" class="pa-2">
        <VCardTitle class="d-flex align-center justify-space-between pt-4 px-5">
          <div class="d-flex align-center gap-2">
            <VIcon
              :icon="isEditing ? 'tabler-edit' : 'tabler-plus'"
              size="22"
              style="color: #005690;"
            />
            <span class="text-h6 font-weight-bold" style="color: #005690; font-size: 16px;">
              {{ isEditing ? 'Ubah Data TJU (Database Realtime)' : 'Tambah Data TJU Baru (Otomatis Masuk Database)' }}
            </span>
          </div>
          <IconBtn size="small" @click="isModalVisible = false">
            <VIcon icon="tabler-x" size="20" />
          </IconBtn>
        </VCardTitle>

        <VDivider class="my-2" />

        <VCardText class="px-5 pt-3">
          <VForm @submit.prevent="saveItem">
            <VRow>
              <!-- Jabatan (Job Title) -->
              <VCol cols="12" md="8">
                <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">
                  Jabatan / Posisi Kerja (Job Title) *
                </label>
                <VCombobox
                  v-model="formData.job_title"
                  :items="jobTitleList.filter(j => j !== 'Semua Jabatan')"
                  density="compact"
                  variant="outlined"
                  placeholder="Pilih atau ketik nama jabatan..."
                  prepend-inner-icon="tabler-briefcase"
                  clearable
                />
              </VCol>

              <!-- No / ID TJU -->
              <VCol cols="12" md="4">
                <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">
                  No / Kode TJU
                </label>
                <VTextField
                  v-model="formData.id_tju"
                  density="compact"
                  variant="outlined"
                  placeholder="Contoh: 1, 2, atau TJU-01"
                />
              </VCol>

              <!-- Tanggung Jawab Utama -->
              <VCol cols="12">
                <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">
                  Uraian Tanggung Jawab Utama *
                </label>
                <VTextarea
                  v-model="formData.tanggung_jawab_utama"
                  rows="3"
                  density="compact"
                  variant="outlined"
                  placeholder="Uraikan tanggung jawab utama posisi ini secara spesifik..."
                />
              </VCol>

              <!-- Output -->
              <VCol cols="12">
                <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">
                  Output / Hasil Kerja
                </label>
                <VTextarea
                  v-model="formData.output"
                  rows="2"
                  density="compact"
                  variant="outlined"
                  placeholder="Hasil nyata yang dihasilkan (misal: Laporan Bulanan, Draft SOP, dll)..."
                />
              </VCol>

              <!-- KPI -->
              <VCol cols="12">
                <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">
                  Indikator Kinerja Utama (KPI)
                </label>
                <VTextarea
                  v-model="formData.kpi"
                  rows="2"
                  density="compact"
                  variant="outlined"
                  placeholder="Ukuran keberhasilan (misal: Ketepatan waktu penyusunan 100%, dll)..."
                />
              </VCol>

              <!-- Tingkat Kepentingan / Bobot -->
              <VCol cols="12" md="6">
                <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">
                  Tingkat Kepentingan / Bobot
                </label>
                <VTextField
                  v-model="formData.tingkat_kepentingan"
                  density="compact"
                  variant="outlined"
                  placeholder="Contoh: 20%, 30%, 15%"
                />
              </VCol>

              <!-- Kewenangan -->
              <VCol cols="12" md="6">
                <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">
                  Kewenangan
                </label>
                <VTextField
                  v-model="formData.kewenangan"
                  density="compact"
                  variant="outlined"
                  placeholder="Contoh: Mengumpulkan data dan menyusun draft"
                />
              </VCol>
            </VRow>
          </VForm>
        </VCardText>

        <VDivider class="my-2" />

        <VCardActions class="px-5 pb-4 pt-2 d-flex justify-end gap-3">
          <VBtn
            variant="tonal"
            color="secondary"
            class="px-5 rounded-lg text-capitalize"
            :disabled="isSaving"
            @click="isModalVisible = false"
          >
            Batal
          </VBtn>
          <VBtn
            variant="flat"
            class="px-5 rounded-lg text-capitalize font-weight-bold"
            style="background-color: #005690; color: #fff;"
            :loading="isSaving"
            @click="saveItem"
          >
            {{ isEditing ? 'Simpan Perubahan' : 'Tambah ke Database' }}
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- 👉 Confirm Delete Dialog -->
    <VDialog v-model="deleteDialog" max-width="440" persistent>
      <VCard rounded="lg" class="pa-4 text-center">
        <div
          class="d-flex align-center justify-center rounded-circle mx-auto mb-3"
          style="width: 56px; height: 56px; background-color: #FEE2E2;"
        >
          <VIcon
            icon="tabler-alert-triangle"
            size="32"
            color="error"
          />
        </div>
        <h4 class="text-h6 font-weight-bold mb-2">Hapus Data TJU?</h4>
        <p class="text-body-2 text-medium-emphasis mb-4">
          Apakah Anda yakin ingin menghapus Tanggung Jawab Utama untuk jabatan
          <strong>{{ itemToDelete?.job_title }}</strong>?<br />
          <em>"{{ itemToDelete?.tanggung_jawab_utama }}"</em>
          <br /><br />
          <span class="text-error font-weight-semibold">Data akan langsung dihapus dari tabel tju_import_staging database!</span>
        </p>
        <div class="d-flex justify-center gap-3">
          <VBtn
            variant="tonal"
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
        </div>
      </VCard>
    </VDialog>

    <!-- Toast Snackbar -->
    <VSnackbar
      v-model="snackbar.show"
      :color="snackbar.color"
      location="top right"
      :timeout="3500"
    >
      {{ snackbar.message }}
    </VSnackbar>
  </div>
</template>

<style scoped>
.djp-container {
  max-width: 100%;
}
.table-row-hover:hover {
  background-color: rgba(var(--v-theme-on-surface), 0.04);
}
.djp-table th {
  white-space: nowrap;
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
