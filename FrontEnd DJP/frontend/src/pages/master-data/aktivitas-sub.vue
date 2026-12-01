<script setup lang="ts">
import { computed, onMounted, reactive, ref, watch } from 'vue'

interface AktivitasItem {
  id: number
  kode: string
  job_title: string
  tanggung_jawab_utama: string
  aktivitas: string
  sub_aktivitas: string
  satuan: string
  target: number
  status: string
  created_at?: string
}

const API_BASE = 'http://localhost:8088'

// State
const listData = ref<AktivitasItem[]>([])
const isLoading = ref(false)
const totalEntries = ref(0)
const totalPages = ref(1)
const currentPage = ref(1)
const itemsPerPage = ref(10)
const searchQuery = ref('')
const selectedJobTitle = ref('Semua Jabatan')
const selectedStatus = ref('Semua Status')
const jobTitleList = ref<string[]>(['Semua Jabatan'])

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
const modalTJUList = ref<string[]>([])

const formData = reactive({
  kode: '',
  job_title: '',
  tanggung_jawab_utama: '',
  aktivitas: '',
  sub_aktivitas: '',
  satuan: 'Dokumen',
  target: 10,
  status: 'Aktif',
})

// Delete Dialog State
const deleteDialog = ref(false)
const isDeleting = ref(false)
const itemToDelete = ref<AktivitasItem | null>(null)

const statusOptions = ['Semua Status', 'Aktif', 'Nonaktif']
const satuanList = [
  'Dokumen',
  'Laporan',
  'Kajian',
  'Pegawai',
  'Surat',
  'Sistem',
  'Berkas',
  'Orang',
  'Rapat',
  'Presentasi',
]

// API: Fetch Job Titles
const fetchJobTitles = async () => {
  try {
    const res = await fetch(`${API_BASE}/api/aktivitas/job-titles`)
    const data = await res.json()
    if (data.success && Array.isArray(data.data)) {
      jobTitleList.value = ['Semua Jabatan', ...data.data]
    }
  }
  catch (err) {
    console.error('Gagal mengambil daftar jabatan aktivitas:', err)
  }
}

// API: Fetch TJU list for a selected job in modal
const fetchTJUsForJob = async (jobTitle: string) => {
  if (!jobTitle || jobTitle === 'Semua Jabatan') {
    modalTJUList.value = []
    return
  }
  try {
    const res = await fetch(`${API_BASE}/api/aktivitas/tju-list?job_title=${encodeURIComponent(jobTitle)}`)
    const data = await res.json()
    if (data.success && Array.isArray(data.data)) {
      modalTJUList.value = data.data
    }
  }
  catch (err) {
    console.error('Gagal mengambil daftar TJU:', err)
  }
}

// Watch job_title in form to update available TJUs
watch(() => formData.job_title, newJob => {
  if (newJob) {
    fetchTJUsForJob(newJob)
  }
})

// API: Fetch paginated Aktivitas list
const fetchAktivitas = async () => {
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
    if (selectedStatus.value && selectedStatus.value !== 'Semua Status') {
      params.append('status', selectedStatus.value)
    }

    const res = await fetch(`${API_BASE}/api/aktivitas/list?${params.toString()}`)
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
    console.error('Gagal mengambil data aktivitas:', err)
    showToast('Gagal terhubung ke server backend', 'error')
  }
  finally {
    isLoading.value = false
  }
}

// Auto reload on filter changes
watch([currentPage, itemsPerPage, selectedJobTitle, selectedStatus], () => {
  fetchAktivitas()
})

let searchTimeout: any = null
watch(searchQuery, () => {
  clearTimeout(searchTimeout)
  searchTimeout = setTimeout(() => {
    currentPage.value = 1
    fetchAktivitas()
  }, 400)
})

// Modal Open Handlers
const openAddModal = () => {
  isEditing.value = false
  editingId.value = null

  formData.kode = `ACT-${String(totalEntries.value + 1).padStart(4, '0')}`
  formData.job_title = selectedJobTitle.value !== 'Semua Jabatan' ? selectedJobTitle.value : ''
  formData.tanggung_jawab_utama = ''
  formData.aktivitas = ''
  formData.sub_aktivitas = ''
  formData.satuan = 'Dokumen'
  formData.target = 10
  formData.status = 'Aktif'

  if (formData.job_title) {
    fetchTJUsForJob(formData.job_title)
  }

  isModalVisible.value = true
}

const openEditModal = (item: AktivitasItem) => {
  isEditing.value = true
  editingId.value = item.id

  formData.kode = item.kode || `ACT-${String(item.id).padStart(4, '0')}`
  formData.job_title = item.job_title
  formData.tanggung_jawab_utama = item.tanggung_jawab_utama
  formData.aktivitas = item.aktivitas
  formData.sub_aktivitas = item.sub_aktivitas || ''
  formData.satuan = item.satuan || 'Dokumen'
  formData.target = item.target || 10
  formData.status = item.status || 'Aktif'

  fetchTJUsForJob(item.job_title)
  isModalVisible.value = true
}

// Save (Create or Update)
const saveItem = async () => {
  if (!formData.aktivitas.trim()) {
    showToast('Nama aktivitas wajib diisi!', 'warning')
    return
  }
  if (!formData.job_title.trim()) {
    showToast('Jabatan (Job Title) wajib dipilih!', 'warning')
    return
  }

  isSaving.value = true
  try {
    let url = `${API_BASE}/api/aktivitas/create`
    if (isEditing.value && editingId.value !== null) {
      url = `${API_BASE}/api/aktivitas/update?id=${editingId.value}`
    }

    const payload = {
      id: editingId.value || 0,
      kode: formData.kode,
      job_title: formData.job_title,
      tanggung_jawab_utama: formData.tanggung_jawab_utama,
      aktivitas: formData.aktivitas,
      sub_aktivitas: formData.sub_aktivitas,
      satuan: formData.satuan,
      target: Number(formData.target),
      status: formData.status,
    }

    const res = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    })

    const result = await res.json()
    if (result.success) {
      showToast(isEditing.value ? 'Aktivitas berhasil diperbarui!' : 'Aktivitas berhasil ditambahkan!', 'success')
      isModalVisible.value = false
      fetchAktivitas()
    }
    else {
      showToast(result.message || 'Gagal menyimpan data aktivitas', 'error')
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
const openDeleteDialog = (item: AktivitasItem) => {
  itemToDelete.value = item
  deleteDialog.value = true
}

const confirmDelete = async () => {
  if (!itemToDelete.value) return

  isDeleting.value = true
  try {
    const res = await fetch(`${API_BASE}/api/aktivitas/delete?id=${itemToDelete.value.id}`, {
      method: 'POST',
    })
    const result = await res.json()

    if (result.success) {
      showToast('Aktivitas berhasil dihapus dari database!', 'success')
      deleteDialog.value = false
      itemToDelete.value = null
      fetchAktivitas()
    }
    else {
      showToast(result.message || 'Gagal menghapus data', 'error')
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
  fetchAktivitas()
})
</script>

<template>
  <div class="aktivitas-sub-container">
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
                icon="tabler-list-check"
                size="30"
                color="white"
              />
            </div>
            <div>
              <div class="d-flex align-center gap-2">
                <h5 class="text-h6 font-weight-bold mb-0" style="color: #005690;">
                  Master Data Aktivitas & Sub-Aktivitas
                </h5>
                <VChip size="x-small" color="primary" variant="flat" class="font-weight-bold">
                  Database Real-time
                </VChip>
              </div>
              <span class="text-body-2 text-medium-emphasis">
                Katalog rincian aktivitas dan sub-aktivitas pekerjaan tersinkronisasi langsung dengan tabel <code>aktivita_pekerjaan</code>.
              </span>
            </div>
          </div>

          <!-- Total Counter -->
          <div class="stat-pill">
            <span class="stat-number" style="color: #005690;">{{ totalEntries }}</span>
            <span class="stat-label">Total Aktivitas</span>
          </div>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Filter & Action Card -->
    <VCard class="mb-4 elevation-0 border" rounded="lg">
      <VCardText class="py-3 px-5">
        <div class="d-flex align-center justify-space-between flex-wrap gap-3">
          <div class="d-flex align-center flex-wrap gap-3">
            <!-- Job Title Filter -->
            <div style="min-width: 280px;">
              <VSelect
                v-model="selectedJobTitle"
                :items="jobTitleList"
                density="compact"
                hide-details
                variant="outlined"
                prepend-inner-icon="tabler-briefcase"
              />
            </div>

            <!-- Status Filter -->
            <div style="width: 170px;">
              <VSelect
                v-model="selectedStatus"
                :items="statusOptions"
                density="compact"
                hide-details
                variant="outlined"
              />
            </div>

            <!-- Search input -->
            <div style="min-width: 250px;">
              <VTextField
                v-model="searchQuery"
                placeholder="Cari aktivitas / sub / TJU..."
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
            Tambah Aktivitas
          </VBtn>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Data Table Card -->
    <VCard class="elevation-0 border" rounded="lg">
      <VTable class="text-no-wrap aktivitas-table">
        <thead>
          <tr>
            <th class="text-uppercase text-caption font-weight-bold" style="width: 100px;">
              Kode
            </th>
            <th class="text-uppercase text-caption font-weight-bold" style="width: 220px;">
              Jabatan / Fungsi
            </th>
            <th class="text-uppercase text-caption font-weight-bold" style="width: 260px;">
              Tanggung Jawab Utama (TJU)
            </th>
            <th class="text-uppercase text-caption font-weight-bold">
              Nama Aktivitas & Sub-Aktivitas
            </th>
            <th class="text-uppercase text-caption font-weight-bold text-center" style="width: 120px;">
              Output / Satuan
            </th>
            <th class="text-uppercase text-caption font-weight-bold text-center" style="width: 100px;">
              Status
            </th>
            <th class="text-uppercase text-caption font-weight-bold text-center" style="width: 120px;">
              Aksi
            </th>
          </tr>
        </thead>

        <tbody>
          <tr v-if="isLoading">
            <td colspan="7" class="text-center py-6">
              <VProgressCircular indeterminate color="primary" class="mr-2" />
              <span class="text-body-2">Memuat data dari database...</span>
            </td>
          </tr>

          <tr v-else-if="listData.length === 0">
            <td colspan="7" class="text-center py-6 text-medium-emphasis">
              <VIcon icon="tabler-folder-off" size="32" class="mb-1 d-block mx-auto text-disabled" />
              Tidak ada data aktivitas yang sesuai.
            </td>
          </tr>

          <tr
            v-for="item in listData"
            :key="item.id"
            class="hover-row"
          >
            <td>
              <VChip
                size="small"
                color="primary"
                variant="tonal"
                class="font-weight-bold"
              >
                {{ item.kode || `ACT-${String(item.id).padStart(4, '0')}` }}
              </VChip>
            </td>

            <td>
              <span class="font-weight-bold text-high-emphasis text-body-2">{{ item.job_title }}</span>
            </td>

            <td>
              <span class="text-body-2 text-medium-emphasis line-clamp-2">{{ item.tanggung_jawab_utama }}</span>
            </td>

            <td>
              <div class="d-flex flex-column">
                <span class="font-weight-medium text-high-emphasis text-body-2">
                  {{ item.aktivitas }}
                </span>
                <span v-if="item.sub_aktivitas" class="text-caption text-medium-emphasis mt-0.5">
                  Sub: {{ item.sub_aktivitas }}
                </span>
              </div>
            </td>

            <td class="text-center">
              <VChip size="x-small" color="secondary" variant="outlined">
                {{ item.target || 10 }} {{ item.satuan || 'Dokumen' }}
              </VChip>
            </td>

            <td class="text-center">
              <VChip
                size="x-small"
                :color="item.status === 'Aktif' || !item.status ? 'success' : 'secondary'"
                variant="tonal"
                class="font-weight-bold"
              >
                {{ item.status || 'Aktif' }}
              </VChip>
            </td>

            <td class="text-center">
              <div class="d-flex align-center justify-center gap-1">
                <VBtn
                  icon
                  variant="text"
                  size="x-small"
                  color="warning"
                  @click="openEditModal(item)"
                >
                  <VIcon icon="tabler-pencil" size="18" />
                  <VTooltip activator="parent" location="top">Edit Aktivitas</VTooltip>
                </VBtn>
                <VBtn
                  icon
                  variant="text"
                  size="x-small"
                  color="error"
                  @click="openDeleteDialog(item)"
                >
                  <VIcon icon="tabler-trash" size="18" />
                  <VTooltip activator="parent" location="top">Hapus Aktivitas</VTooltip>
                </VBtn>
              </div>
            </td>
          </tr>
        </tbody>
      </VTable>

      <!-- 👉 Pagination Footer -->
      <VDivider />
      <div class="d-flex align-center justify-space-between flex-wrap gap-3 py-3 px-5">
        <div class="d-flex align-center gap-2 text-body-2 text-medium-emphasis">
          <span>Menampilkan</span>
          <VSelect
            v-model="itemsPerPage"
            :items="[10, 25, 50, 100]"
            density="compact"
            hide-details
            variant="outlined"
            style="width: 80px;"
          />
          <span>dari {{ totalEntries }} data (Halaman {{ currentPage }} dari {{ totalPages }})</span>
        </div>

        <VPagination
          v-model="currentPage"
          :length="totalPages"
          :total-visible="5"
          density="compact"
          color="primary"
        />
      </div>
    </VCard>

    <!-- 👉 Modal Add / Edit Aktivitas -->
    <VDialog
      v-model="isModalVisible"
      max-width="700"
      persistent
    >
      <VCard rounded="lg">
        <VCardTitle class="pa-5 pb-3 d-flex align-center justify-space-between">
          <div class="d-flex align-center gap-2">
            <VIcon
              :icon="isEditing ? 'tabler-pencil' : 'tabler-plus'"
              color="primary"
              size="22"
            />
            <span class="text-h6 font-weight-bold" style="color: #005690;">
              {{ isEditing ? 'Edit Aktivitas Pekerjaan' : 'Tambah Aktivitas Baru' }}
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
            <!-- Kode & Status -->
            <VCol cols="12" sm="6">
              <VTextField
                v-model="formData.kode"
                label="Kode Aktivitas"
                placeholder="ACT-0001"
                density="compact"
                variant="outlined"
              />
            </VCol>
            <VCol cols="12" sm="6">
              <VSelect
                v-model="formData.status"
                :items="['Aktif', 'Nonaktif']"
                label="Status Aktivitas"
                density="compact"
                variant="outlined"
              />
            </VCol>

            <!-- Jabatan (Job Title) -->
            <VCol cols="12">
              <VCombobox
                v-model="formData.job_title"
                :items="jobTitleList.filter(j => j !== 'Semua Jabatan')"
                label="Jabatan (Job Title) *"
                placeholder="Pilih atau ketik jabatan..."
                density="compact"
                variant="outlined"
                clearable
              />
            </VCol>

            <!-- Tanggung Jawab Utama (TJU) -->
            <VCol cols="12">
              <VCombobox
                v-model="formData.tanggung_jawab_utama"
                :items="modalTJUList"
                label="Tanggung Jawab Utama (TJU)"
                placeholder="Pilih atau ketik TJU yang berelasi..."
                density="compact"
                variant="outlined"
                clearable
              />
            </VCol>

            <!-- Nama Aktivitas -->
            <VCol cols="12">
              <VTextarea
                v-model="formData.aktivitas"
                label="Nama Aktivitas Pekerjaan *"
                placeholder="Masukkan rincian aktivitas pekerjaan..."
                rows="2"
                density="compact"
                variant="outlined"
              />
            </VCol>

            <!-- Sub Aktivitas -->
            <VCol cols="12">
              <VTextField
                v-model="formData.sub_aktivitas"
                label="Sub-Aktivitas / Detail Langkah (Opsional)"
                placeholder="Contoh: Pemeriksaan kelengkapan berkas verifikasi..."
                density="compact"
                variant="outlined"
              />
            </VCol>

            <!-- Satuan & Target -->
            <VCol cols="12" sm="6">
              <VCombobox
                v-model="formData.satuan"
                :items="satuanList"
                label="Satuan Output"
                density="compact"
                variant="outlined"
              />
            </VCol>
            <VCol cols="12" sm="6">
              <VTextField
                v-model="formData.target"
                label="Target Kuantitatif"
                type="number"
                density="compact"
                variant="outlined"
              />
            </VCol>
          </VRow>
        </VCardText>

        <VDivider />

        <VCardActions class="pa-4 d-flex justify-end gap-2">
          <VBtn
            variant="outlined"
            color="secondary"
            :disabled="isSaving"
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
            {{ isEditing ? 'Simpan Perubahan' : 'Tambah Aktivitas' }}
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- 👉 Delete Confirmation Dialog -->
    <VDialog
      v-model="deleteDialog"
      max-width="450"
    >
      <VCard rounded="lg">
        <VCardTitle class="pa-5 pb-2 d-flex align-center gap-2">
          <VIcon icon="tabler-alert-triangle" color="error" size="24" />
          <span class="text-h6 font-weight-bold">Konfirmasi Hapus</span>
        </VCardTitle>

        <VCardText class="pa-5 py-2 text-body-2">
          Apakah Anda yakin ingin menghapus aktivitas berikut dari database?
          <div class="mt-3 pa-3 rounded bg-grey-100 dark:bg-grey-900 border">
            <div class="font-weight-bold text-primary">{{ itemToDelete?.kode }}</div>
            <div class="text-caption text-medium-emphasis">{{ itemToDelete?.job_title }}</div>
            <div class="text-body-2 mt-1">{{ itemToDelete?.aktivitas }}</div>
          </div>
        </VCardText>

        <VCardActions class="pa-4 d-flex justify-end gap-2">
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
            Hapus Data
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- 👉 Global Toast Snackbar -->
    <VSnackbar
      v-model="snackbar.show"
      :color="snackbar.color"
      timeout="3500"
      location="top right"
    >
      {{ snackbar.message }}
    </VSnackbar>
  </div>
</template>

<style scoped>
.aktivitas-sub-container {
  padding: 0;
}

.stat-pill {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 6px 16px;
  background-color: rgba(var(--v-theme-on-surface), 0.04);
  border: 1px solid rgba(var(--v-border-color), var(--v-border-opacity));
  border-radius: 8px;
  min-width: 110px;
}

.stat-number {
  font-size: 1.25rem;
  font-weight: 700;
  line-height: 1.2;
}

.stat-label {
  font-size: 0.75rem;
  color: #64748B;
}

.hover-row:hover {
  background-color: rgba(var(--v-theme-on-surface), 0.04) !important;
}

.line-clamp-2 {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
