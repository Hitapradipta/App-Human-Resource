<script setup lang="ts">
import { onMounted, reactive, ref, watch } from 'vue'

interface OutputItem {
  id: number
  kode: string
  nama: string
  tipe_fungsi: string
  keterangan: string
  status: string
  created_at?: string
  updated_at?: string
}

const API_BASE = 'http://localhost:8088'

// State
const listData = ref<OutputItem[]>([])
const isLoading = ref(false)
const totalEntries = ref(0)
const totalPages = ref(1)
const currentPage = ref(1)
const itemsPerPage = ref(10)
const searchQuery = ref('')
const selectedCategory = ref('Semua Status / Kategori')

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
  nama: '',
  tipe_fungsi: 'Operasional',
  keterangan: '',
  status: 'Aktif',
})

// Delete Dialog State
const deleteDialog = ref(false)
const isDeleting = ref(false)
const itemToDelete = ref<OutputItem | null>(null)

// Dropdown options
const categoryOptions = [
  'Semua Status / Kategori',
  'Aktif',
  'Nonaktif',
  'Operasional',
  'Strategis',
  'Administratif',
  'Manajerial',
]

const tipeFungsiList = [
  'Operasional',
  'Strategis',
  'Administratif',
  'Manajerial',
]

// API: Fetch Output list
const fetchOutput = async () => {
  isLoading.value = true
  try {
    const params = new URLSearchParams()
    params.append('page', currentPage.value.toString())
    params.append('limit', itemsPerPage.value.toString())
    if (searchQuery.value.trim()) {
      params.append('search', searchQuery.value.trim())
    }
    if (selectedCategory.value && selectedCategory.value !== 'Semua Status / Kategori') {
      params.append('tipe_fungsi', selectedCategory.value)
    }

    const res = await fetch(`${API_BASE}/api/output/list?${params.toString()}`)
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
    console.error('Gagal mengambil data output:', err)
    showToast('Gagal terhubung ke server backend', 'error')
  }
  finally {
    isLoading.value = false
  }
}

// Watch filters
watch([currentPage, itemsPerPage, selectedCategory], () => {
  fetchOutput()
})

let searchTimeout: any = null
watch(searchQuery, () => {
  clearTimeout(searchTimeout)
  searchTimeout = setTimeout(() => {
    currentPage.value = 1
    fetchOutput()
  }, 400)
})

// Modal Open Handlers
const openAddModal = () => {
  isEditing.value = false
  editingId.value = null

  const nextNum = totalEntries.value + 1
  formData.kode = `OUT-${String(nextNum).padStart(3, '0')}`
  formData.nama = ''
  formData.tipe_fungsi = 'Operasional'
  formData.keterangan = ''
  formData.status = 'Aktif'

  isModalVisible.value = true
}

const openEditModal = (item: OutputItem) => {
  isEditing.value = true
  editingId.value = item.id

  formData.kode = item.kode
  formData.nama = item.nama
  formData.tipe_fungsi = item.tipe_fungsi || 'Operasional'
  formData.keterangan = item.keterangan || ''
  formData.status = item.status || 'Aktif'

  isModalVisible.value = true
}

// Save (Create / Update)
const saveItem = async () => {
  if (!formData.nama.trim()) {
    showToast('Nama output wajib diisi!', 'warning')
    return
  }

  isSaving.value = true
  try {
    let url = `${API_BASE}/api/output/create`
    if (isEditing.value && editingId.value !== null) {
      url = `${API_BASE}/api/output/update?id=${editingId.value}`
    }

    const payload = {
      id: editingId.value || 0,
      kode: formData.kode,
      nama: formData.nama,
      tipe_fungsi: formData.tipe_fungsi,
      keterangan: formData.keterangan,
      status: formData.status,
    }

    const res = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    })

    const result = await res.json()
    if (result.success) {
      showToast(isEditing.value ? 'Output berhasil diperbarui!' : 'Output berhasil ditambahkan!', 'success')
      isModalVisible.value = false
      fetchOutput()
    }
    else {
      showToast(result.message || 'Gagal menyimpan data output', 'error')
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
const openDeleteDialog = (item: OutputItem) => {
  itemToDelete.value = item
  deleteDialog.value = true
}

const confirmDelete = async () => {
  if (!itemToDelete.value) return

  isDeleting.value = true
  try {
    const res = await fetch(`${API_BASE}/api/output/delete?id=${itemToDelete.value.id}`, {
      method: 'POST',
    })
    const result = await res.json()

    if (result.success) {
      showToast('Output berhasil dihapus dari database!', 'success')
      deleteDialog.value = false
      itemToDelete.value = null
      fetchOutput()
    }
    else {
      showToast(result.message || 'Gagal menghapus output', 'error')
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
  fetchOutput()
})
</script>

<template>
  <div class="satuan-output-container">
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
                icon="tabler-scale"
                size="30"
                color="white"
              />
            </div>
            <div>
              <div class="d-flex align-center gap-2">
                <h5 class="text-h6 font-weight-bold mb-0" style="color: #005690;">
                  Master Data Output
                </h5>
                <VChip size="x-small" color="primary" variant="flat" class="font-weight-bold">
                  Database Real-time
                </VChip>
              </div>
              <span class="text-body-2 text-medium-emphasis">
                Katalog standar output pekerjaan dan deliverables tugas yang tersimpan di database <code>mst_output</code>.
              </span>
            </div>
          </div>

          <!-- Total Counter -->
          <div class="stat-pill">
            <span class="stat-number" style="color: #005690;">{{ totalEntries }}</span>
            <span class="stat-label">Total Output</span>
          </div>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Filter & Action Card -->
    <VCard class="mb-4 elevation-0 border" rounded="lg">
      <VCardText class="py-3 px-5">
        <div class="d-flex align-center justify-space-between flex-wrap gap-3">
          <div class="d-flex align-center flex-wrap gap-3">
            <!-- Category / Status Filter -->
            <div style="width: 240px;">
              <VSelect
                v-model="selectedCategory"
                :items="categoryOptions"
                density="compact"
                hide-details
                variant="outlined"
              />
            </div>

            <!-- Search input -->
            <div style="min-width: 280px;">
              <VTextField
                v-model="searchQuery"
                placeholder="Cari output / kode / deskripsi..."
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
            Tambah Output
          </VBtn>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Data Table Card -->
    <VCard class="elevation-0 border" rounded="lg">
      <VTable class="text-no-wrap output-table">
        <thead>
          <tr>
            <th class="text-uppercase text-caption font-weight-bold" style="width: 120px;">
              Kode
            </th>
            <th class="text-uppercase text-caption font-weight-bold">
              Nama Output Kerja
            </th>
            <th class="text-uppercase text-caption font-weight-bold" style="width: 180px;">
              Tipe Fungsi
            </th>
            <th class="text-uppercase text-caption font-weight-bold">
              Keterangan
            </th>
            <th class="text-uppercase text-caption font-weight-bold text-center" style="width: 120px;">
              Status
            </th>
            <th class="text-uppercase text-caption font-weight-bold text-center" style="width: 120px;">
              Aksi
            </th>
          </tr>
        </thead>

        <tbody>
          <tr v-if="isLoading">
            <td colspan="6" class="text-center py-6">
              <VProgressCircular indeterminate color="primary" class="mr-2" />
              <span class="text-body-2">Memuat data output dari database...</span>
            </td>
          </tr>

          <tr v-else-if="listData.length === 0">
            <td colspan="6" class="text-center py-6 text-medium-emphasis">
              <VIcon icon="tabler-folder-off" size="32" class="mb-1 d-block mx-auto text-disabled" />
              Tidak ada data output yang ditemukan.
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
                {{ item.kode }}
              </VChip>
            </td>

            <td>
              <span class="font-weight-bold text-high-emphasis text-body-2">
                {{ item.nama }}
              </span>
            </td>

            <td>
              <VChip
                size="small"
                :color="item.tipe_fungsi === 'Strategis' ? 'info' : item.tipe_fungsi === 'Manajerial' ? 'warning' : 'secondary'"
                variant="tonal"
              >
                {{ item.tipe_fungsi || 'Operasional' }}
              </VChip>
            </td>

            <td>
              <span class="text-body-2 text-medium-emphasis">
                {{ item.keterangan || '-' }}
              </span>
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
                  <VTooltip activator="parent" location="top">Edit Output</VTooltip>
                </VBtn>
                <VBtn
                  icon
                  variant="text"
                  size="x-small"
                  color="error"
                  @click="openDeleteDialog(item)"
                >
                  <VIcon icon="tabler-trash" size="18" />
                  <VTooltip activator="parent" location="top">Hapus Output</VTooltip>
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
            :items="[10, 25, 50]"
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

    <!-- 👉 Modal Add / Edit Output -->
    <VDialog
      v-model="isModalVisible"
      max-width="550"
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
              {{ isEditing ? 'Edit Output' : 'Tambah Output Baru' }}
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
                label="Kode Output *"
                placeholder="OUT-001"
                density="compact"
                variant="outlined"
              />
            </VCol>
            <VCol cols="12" sm="6">
              <VSelect
                v-model="formData.status"
                :items="['Aktif', 'Nonaktif']"
                label="Status"
                density="compact"
                variant="outlined"
              />
            </VCol>

            <!-- Nama Output -->
            <VCol cols="12">
              <VTextField
                v-model="formData.nama"
                label="Nama Output Kerja *"
                placeholder="Contoh: Dokumen / Berkas, Laporan Keuangan..."
                density="compact"
                variant="outlined"
              />
            </VCol>

            <!-- Tipe Fungsi -->
            <VCol cols="12">
              <VSelect
                v-model="formData.tipe_fungsi"
                :items="tipeFungsiList"
                label="Tipe Fungsi"
                density="compact"
                variant="outlined"
              />
            </VCol>

            <!-- Keterangan -->
            <VCol cols="12">
              <VTextarea
                v-model="formData.keterangan"
                label="Keterangan / Deskripsi Output"
                placeholder="Deskripsi singkat mengenai output ini..."
                rows="2"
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
            {{ isEditing ? 'Simpan Perubahan' : 'Tambah Output' }}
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
          Apakah Anda yakin ingin menghapus data output berikut dari database?
          <div class="mt-3 pa-3 rounded bg-grey-100 dark:bg-grey-900 border">
            <div class="font-weight-bold text-primary">{{ itemToDelete?.kode }}</div>
            <div class="text-body-2 mt-1">{{ itemToDelete?.nama }}</div>
            <div class="text-caption text-medium-emphasis">{{ itemToDelete?.keterangan }}</div>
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
.satuan-output-container {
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
  min-width: 100px;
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
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
