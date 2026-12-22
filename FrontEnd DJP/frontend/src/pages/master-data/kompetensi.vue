<script setup lang="ts">
import { onMounted, reactive, ref, watch } from 'vue'

interface KompetensiItem {
  id: number
  kode: string
  nama: string
  kategori: string
  definisi_kompetensi?: string
  urutan: number
  created_at?: string
}

const API_BASE = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8088'

// State
const listData = ref<KompetensiItem[]>([])
const categories = ref<string[]>([])
const isLoading = ref(false)
const totalEntries = ref(0)
const totalPages = ref(1)
const currentPage = ref(1)
const itemsPerPage = ref(10)
const searchQuery = ref('')
const selectedCategory = ref('Semua Kategori')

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
  kategori: 'KOMPETENSI INTI (SOFT)',
  definisi_kompetensi: '',
  urutan: 1,
})

// Delete Dialog State
const deleteDialog = ref(false)
const isDeleting = ref(false)
const itemToDelete = ref<KompetensiItem | null>(null)

// Category options for dropdown
const categoryOptions = ref<string[]>(['Semua Kategori'])

// Fetch Categories
const fetchCategories = async () => {
  try {
    const res = await fetch(`${API_BASE}/api/kompetensi/categories`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      categories.value = json.data
      categoryOptions.value = ['Semua Kategori', ...json.data]
    }
  }
  catch (err) {
    console.error('Gagal mengambil kategori kompetensi:', err)
  }
}

// Fetch Kompetensi List
const fetchKompetensi = async () => {
  isLoading.value = true
  try {
    const params = new URLSearchParams()
    params.append('page', currentPage.value.toString())
    params.append('limit', itemsPerPage.value.toString())
    if (searchQuery.value.trim()) {
      params.append('search', searchQuery.value.trim())
    }
    if (selectedCategory.value && selectedCategory.value !== 'Semua Kategori') {
      params.append('kategori', selectedCategory.value)
    }

    const res = await fetch(`${API_BASE}/api/kompetensi/list?${params.toString()}`)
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
    console.error('Gagal mengambil data kompetensi:', err)
    showToast('Gagal terhubung ke server backend', 'error')
  }
  finally {
    isLoading.value = false
  }
}

// Watch filters
watch([currentPage, itemsPerPage, selectedCategory], () => {
  fetchKompetensi()
})

let searchTimeout: any = null
watch(searchQuery, () => {
  clearTimeout(searchTimeout)
  searchTimeout = setTimeout(() => {
    currentPage.value = 1
    fetchKompetensi()
  }, 400)
})

// Helper: Badge Color by Category
const getCategoryColor = (cat: string) => {
  const upper = (cat || '').toUpperCase()
  if (upper.includes('INTI')) return 'primary'
  if (upper.includes('MANAJERIAL')) return 'warning'
  if (upper.includes('TEKNIS')) return 'info'
  if (upper.includes('PERILAKU')) return 'success'
  return 'secondary'
}

// Modal Handlers
const openAddModal = () => {
  isEditing.value = false
  editingId.value = null

  formData.kode = ''
  formData.nama = ''
  formData.kategori = categories.value.length > 0 ? categories.value[0] : 'KOMPETENSI INTI (SOFT)'
  formData.definisi_kompetensi = ''
  formData.urutan = totalEntries.value + 1

  isModalVisible.value = true
}

const openEditModal = (item: KompetensiItem) => {
  isEditing.value = true
  editingId.value = item.id

  formData.kode = item.kode
  formData.nama = item.nama
  formData.kategori = item.kategori || ''
  formData.definisi_kompetensi = item.definisi_kompetensi || ''
  formData.urutan = item.urutan || 1

  isModalVisible.value = true
}

// Save (Create / Update)
const saveItem = async () => {
  if (!formData.kode.trim()) {
    showToast('Kode kompetensi wajib diisi!', 'warning')
    return
  }
  if (!formData.nama.trim()) {
    showToast('Nama kompetensi wajib diisi!', 'warning')
    return
  }

  isSaving.value = true
  try {
    let url = `${API_BASE}/api/kompetensi/create`
    if (isEditing.value && editingId.value !== null) {
      url = `${API_BASE}/api/kompetensi/update?id=${editingId.value}`
    }

    const payload = {
      id: editingId.value || 0,
      kode: formData.kode.trim(),
      nama: formData.nama.trim(),
      kategori: formData.kategori.trim(),
      definisi_kompetensi: (formData.definisi_kompetensi || '').trim(),
      urutan: Number(formData.urutan) || 1,
    }

    const res = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    })

    const result = await res.json()
    if (result.success) {
      showToast(isEditing.value ? 'Kompetensi berhasil diperbarui!' : 'Kompetensi berhasil ditambahkan!', 'success')
      isModalVisible.value = false
      fetchKompetensi()
      fetchCategories()
    }
    else {
      showToast(result.message || 'Gagal menyimpan data kompetensi', 'error')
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
const openDeleteDialog = (item: KompetensiItem) => {
  itemToDelete.value = item
  deleteDialog.value = true
}

const confirmDelete = async () => {
  if (!itemToDelete.value) return

  isDeleting.value = true
  try {
    const res = await fetch(`${API_BASE}/api/kompetensi/delete?id=${itemToDelete.value.id}`, {
      method: 'POST',
    })
    const result = await res.json()

    if (result.success) {
      showToast('Kompetensi berhasil dihapus dari database!', 'success')
      deleteDialog.value = false
      itemToDelete.value = null
      fetchKompetensi()
    }
    else {
      showToast(result.message || 'Gagal menghapus kompetensi', 'error')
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
  fetchCategories()
  fetchKompetensi()
})
</script>

<template>
  <div class="kompetensi-container">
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
                icon="tabler-brain"
                size="30"
                color="white"
              />
            </div>
            <div>
              <div class="d-flex align-center gap-2">
                <h5 class="text-h6 font-weight-bold mb-0" style="color: #005690;">
                  Master Data Standar Kompetensi
                </h5>
              </div>
              <span class="text-body-2 text-medium-emphasis">
                Kamus standar kompetensi inti, perilaku, dan teknis yang tersimpan di database <code>mst_kompetensi</code>.
              </span>
            </div>
          </div>

          <!-- Total Counter -->
          <div class="stat-pill">
            <span class="stat-number" style="color: #005690;">{{ totalEntries }}</span>
            <span class="stat-label">Total Kompetensi</span>
          </div>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Filter & Action Card -->
    <VCard class="mb-4 elevation-0 border" rounded="lg">
      <VCardText class="py-3 px-5">
        <div class="d-flex align-center justify-space-between flex-wrap gap-3">
          <div class="d-flex align-center flex-wrap gap-3">
            <!-- Category Filter -->
            <div style="min-width: 280px;">
              <VSelect
                v-model="selectedCategory"
                :items="categoryOptions"
                density="compact"
                hide-details
                variant="outlined"
                label="Kategori Kompetensi"
              />
            </div>

            <!-- Search input -->
            <div style="min-width: 280px;">
              <VTextField
                v-model="searchQuery"
                placeholder="Cari kode atau nama kompetensi..."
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
            Tambah Kompetensi
          </VBtn>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Data Table Card -->
    <VCard class="elevation-0 border" rounded="lg">
      <VTable class="text-no-wrap kompetensi-table">
        <thead>
          <tr>
            <th class="text-uppercase text-caption font-weight-bold text-center" style="width: 80px;">
              No / Urutan
            </th>
            <th class="text-uppercase text-caption font-weight-bold" style="width: 120px;">
              Kode
            </th>
            <th class="text-uppercase text-caption font-weight-bold">
              Nama Kompetensi
            </th>
            <th class="text-uppercase text-caption font-weight-bold">
              Kategori
            </th>
            <th class="text-uppercase text-caption font-weight-bold">
              Definisi Kompetensi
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
              <span class="text-body-2">Memuat data kompetensi dari database...</span>
            </td>
          </tr>

          <tr v-else-if="listData.length === 0">
            <td colspan="6" class="text-center py-6 text-medium-emphasis">
              <VIcon icon="tabler-folder-off" size="32" class="mb-1 d-block mx-auto text-disabled" />
              Tidak ada data kompetensi yang ditemukan.
            </td>
          </tr>

          <tr
            v-for="item in listData"
            :key="item.id"
            class="hover-row"
          >
            <td class="text-center">
              <span class="font-weight-medium text-caption text-medium-emphasis">#{{ item.urutan || '-' }}</span>
            </td>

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
              <span class="font-weight-bold text-body-2 text-high-emphasis">
                {{ item.nama }}
              </span>
            </td>

            <td>
              <VChip
                size="small"
                :color="getCategoryColor(item.kategori)"
                variant="outlined"
                class="font-weight-medium"
              >
                {{ item.kategori }}
              </VChip>
            </td>

            <td style="min-width: 280px; max-width: 420px; white-space: normal; word-break: break-word; line-height: 1.45; padding-top: 10px; padding-bottom: 10px;">
              <span class="text-body-2 text-medium-emphasis">
                {{ item.definisi_kompetensi || '-' }}
              </span>
            </td>

            <td class="text-center">
              <div class="d-inline-flex gap-1">
                <VBtn
                  icon
                  variant="text"
                  size="small"
                  color="info"
                  title="Edit Kompetensi"
                  @click="openEditModal(item)"
                >
                  <VIcon icon="tabler-edit" size="18" />
                </VBtn>

                <VBtn
                  icon
                  variant="text"
                  size="small"
                  color="error"
                  title="Hapus Kompetensi"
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
            dari <strong>{{ totalEntries }}</strong> kompetensi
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

    <!-- 👉 Dialog: Tambah / Edit Kompetensi -->
    <VDialog
      v-model="isModalVisible"
      max-width="600"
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
              {{ isEditing ? 'Edit Standar Kompetensi' : 'Tambah Standar Kompetensi' }}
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
                Kode Kompetensi <span class="text-error">*</span>
              </label>
              <VTextField
                v-model="formData.kode"
                placeholder="Contoh: INT, ACH"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>

            <!-- Urutan -->
            <VCol cols="12" sm="8">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Nomor Urut / Index
              </label>
              <VTextField
                v-model.number="formData.urutan"
                type="number"
                placeholder="1"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>

            <!-- Nama Kompetensi -->
            <VCol cols="12">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Nama Kompetensi <span class="text-error">*</span>
              </label>
              <VTextField
                v-model="formData.nama"
                placeholder="Contoh: Integrity, Strategic Thinking"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>

            <!-- Kategori -->
            <VCol cols="12">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Kategori Kompetensi <span class="text-error">*</span>
              </label>
              <VCombobox
                v-model="formData.kategori"
                :items="categories"
                density="compact"
                variant="outlined"
                placeholder="Pilih atau ketik kategori baru..."
                hide-details
              />
            </VCol>

            <!-- Definisi Kompetensi -->
            <VCol cols="12">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Definisi Kompetensi
              </label>
              <VTextarea
                v-model="formData.definisi_kompetensi"
                placeholder="Masukkan definisi kompetensi..."
                density="compact"
                variant="outlined"
                rows="3"
                auto-grow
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
            {{ isEditing ? 'Simpan Perubahan' : 'Tambah Kompetensi' }}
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
          <span class="text-h6 font-weight-bold text-error">Hapus Kompetensi</span>
        </VCardTitle>

        <VCardText class="px-5 py-3">
          <p class="text-body-2 mb-2">
            Apakah Anda yakin ingin menghapus kompetensi ini dari database?
          </p>
          <div v-if="itemToDelete" class="pa-3 rounded bg-grey-lighten-4 border">
            <div class="text-caption text-medium-emphasis">Kode: {{ itemToDelete.kode }}</div>
            <div class="text-subtitle-2 font-weight-bold text-high-emphasis">{{ itemToDelete.nama }}</div>
            <div class="text-caption text-primary">{{ itemToDelete.kategori }}</div>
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
.kompetensi-container {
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

.kompetensi-table thead tr th {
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
