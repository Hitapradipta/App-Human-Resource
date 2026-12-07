<script setup lang="ts">
import { computed, onMounted, reactive, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import OrgNode, { type SOTreeNode } from '@/components/djp/OrgNode.vue'

const router = useRouter()
const API_BASE = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8088'

// Year & SKD Selection
const skdList = ref<any[]>([])
const activeSKD = ref<any>(null)
const selectedYear = ref(2025)

const availableYears = computed(() => {
  if (skdList.value.length > 0) {
    const yrs = skdList.value.map(s => s.year)
    return Array.from(new Set(yrs)).sort((a, b) => a - b)
  }
  return [2025, 2026, 2027]
})

// SKD PDF Viewer State
const isPdfViewerOpen = ref(false)

// Generate SO Modal State
const isGenerateModalOpen = ref(false)
const isParsingPdf = ref(false)
const isGeneratingSO = ref(false)
const selectedPdfFile = ref<File | null>(null)
const fileInputRef = ref<HTMLInputElement | null>(null)

const generateForm = reactive({
  year: 2026,
  nomor_skd: '',
  skd_code: '',
  perihal: '',
  tanggal_penetapan: '',
  tanggal_berlaku: '',
  baseline_year: 2025,
  temp_file_path: '',
  file_name: '',
})

// Delete Year Dialog State
const deleteYearDialog = ref(false)
const isDeletingYear = ref(false)

// State
const rawTree = ref<SOTreeNode[]>([])
const flatList = ref<any[]>([])
const isLoading = ref(true)
const selectedDirectorate = ref('all')
const searchQuery = ref('')
const activeNode = ref<SOTreeNode | null>(null)
const isDetailDrawerOpen = ref(false)
const viewMode = ref<'chart' | 'table'>('chart')

// Toast / Snackbar
const snackbar = ref({
  show: false,
  message: '',
  color: 'success',
})

const showToast = (message: string, color: 'success' | 'error' | 'warning' = 'success') => {
  snackbar.value = { show: true, message, color }
}

// Zoom and Pan
const zoomLevel = ref(0.9)
const chartContainerRef = ref<HTMLElement | null>(null)

// Expanded state map
const expandedMap = ref<Record<number, boolean>>({})

// Modal CRUD State for SO
const isModalVisible = ref(false)
const isEditing = ref(false)
const editingId = ref<number | null>(null)
const isSaving = ref(false)

const formData = reactive({
  name: '',
  code: '',
  parent_id: null as number | null,
  level: 'Kepala Bagian',
  description: '',
  year: 2026,
})

// Delete Dialog State
const deleteDialog = ref(false)
const isDeleting = ref(false)
const itemToDelete = ref<any | null>(null)

// Level Options
const levelOptions = [
  'Direksi',
  'Kepala Divisi',
  'Deputi Direktur',
  'Kepala Bagian',
  'Staf',
]

// Parent Options derived from flatList
const parentOptions = computed(() => {
  const options = [{ id: null, title: '-- Tidak Ada Atasan (Direksi / Root) --' }]
  for (const item of flatList.value) {
    if (isEditing.value && item.id === editingId.value) continue
    options.push({
      id: item.id,
      title: `${item.name} (${item.code || '-'})`,
    })
  }
  return options
})

// Stats
const stats = computed(() => {
  const total = flatList.value.length || 0
  const direksi = flatList.value.filter(i => i.level === 'Direksi').length || 0
  const divisi = flatList.value.filter(i => i.level === 'Kepala Divisi' || i.level === 'Deputi Direktur').length || 0
  const bagian = flatList.value.filter(i => i.level === 'Kepala Bagian').length || 0
  const staf = flatList.value.filter(i => i.level === 'Staf').length || 0

  return { total, direksi, divisi, bagian, staf }
})

// Fetch tree and list for selected year
const fetchData = async (year: number = selectedYear.value) => {
  isLoading.value = true
  try {
    const [treeRes, listRes] = await Promise.all([
      fetch(`${API_BASE}/api/so/tree?year=${year}`),
      fetch(`${API_BASE}/api/so/list?year=${year}`),
    ])

    const treeData = await treeRes.json()
    const listData = await listRes.json()

    if (treeData.success && Array.isArray(treeData.data)) {
      rawTree.value = treeData.data

      // Expand level 1 & 2 by default
      const exp: Record<number, boolean> = {}
      const initExpanded = (nodes: SOTreeNode[], depth: number) => {
        for (const n of nodes) {
          exp[n.id] = depth <= 2
          if (n.children && n.children.length > 0) {
            initExpanded(n.children, depth + 1)
          }
        }
      }
      initExpanded(rawTree.value, 1)
      expandedMap.value = exp
    }
    else {
      rawTree.value = []
    }

    if (listData.success && Array.isArray(listData.data)) {
      flatList.value = listData.data
    }
    else {
      flatList.value = []
    }
  }
  catch (err) {
    console.error('Gagal mengambil struktur organisasi:', err)
    showToast('Gagal memuat struktur organisasi dari server', 'error')
  }
  finally {
    isLoading.value = false
  }
}

// Watch year change
watch(selectedYear, (newYear) => {
  updateActiveSKD()
  fetchData(newYear)
})

// Update active SKD object based on selectedYear
const updateActiveSKD = () => {
  const match = skdList.value.find(s => s.year === selectedYear.value)
  if (match) {
    activeSKD.value = match
  } else {
    activeSKD.value = {
      year: selectedYear.value,
      nomor_skd: `No. S-443/SKD/DIR/SMF/VII/${selectedYear.value}`,
      skd_code: '443',
      perihal: `PENYESUAIAN STRUKTUR ORGANISASI PT SARANA MULTIGRIYA FINANSIAL (PERSERO) TAHUN ${selectedYear.value}`,
      tanggal_penetapan: '9 Juli ' + selectedYear.value,
      tanggal_berlaku: '14 Juli ' + selectedYear.value,
      file_path: '/skd/SKD_S-443_2025_Struktur_Organisasi.pdf',
      total_positions: flatList.value.length || 101,
    }
  }
}

// Fetch list of SKD documents
const fetchSKDList = async () => {
  try {
    const res = await fetch(`${API_BASE}/api/skd/list`)
    const data = await res.json()
    if (data.success && Array.isArray(data.data)) {
      skdList.value = data.data
      updateActiveSKD()
    }
  } catch (err) {
    console.error('Gagal mengambil daftar SKD:', err)
  }
}

// Open Generate Modal
const openGenerateModal = () => {
  const nextYr = Math.max(...availableYears.value, 2025) + 1
  generateForm.year = nextYr
  generateForm.nomor_skd = `No. S-443/SKD/DIR/SMF/VII/${nextYr}`
  generateForm.skd_code = '443'
  generateForm.perihal = `PENYESUAIAN STRUKTUR ORGANISASI PT SARANA MULTIGRIYA FINANSIAL (PERSERO) TAHUN ${nextYr}`
  generateForm.tanggal_penetapan = ''
  generateForm.tanggal_berlaku = ''
  generateForm.baseline_year = availableYears.value.includes(nextYr - 1) ? (nextYr - 1) : 2025
  generateForm.temp_file_path = ''
  generateForm.file_name = ''
  selectedPdfFile.value = null
  if (fileInputRef.value) fileInputRef.value.value = ''
  isGenerateModalOpen.value = true
}

// Handle PDF upload and auto-extraction
const handlePdfUpload = async (event: Event) => {
  const target = event.target as HTMLInputElement
  if (!target.files || target.files.length === 0) return

  const file = target.files[0]
  if (!file.name.toLowerCase().endsWith('.pdf')) {
    showToast('Harap upload dokumen dalam format PDF!', 'warning')
    return
  }

  selectedPdfFile.value = file
  isParsingPdf.value = true

  try {
    const fd = new FormData()
    fd.append('pdf', file)

    const res = await fetch(`${API_BASE}/api/skd/parse-pdf`, {
      method: 'POST',
      body: fd,
    })
    const result = await res.json()

    if (result.success && result.data) {
      const d = result.data
      if (d.nomor_skd) generateForm.nomor_skd = d.nomor_skd
      if (d.skd_code) generateForm.skd_code = d.skd_code
      if (d.tahun) generateForm.year = d.tahun
      if (d.perihal) generateForm.perihal = d.perihal
      if (d.tanggal_penetapan) generateForm.tanggal_penetapan = d.tanggal_penetapan
      if (d.tanggal_berlaku) generateForm.tanggal_berlaku = d.tanggal_berlaku
      generateForm.temp_file_path = d.temp_file_path || ''
      generateForm.file_name = d.file_name || file.name
      showToast('Dokumen SKD Direksi berhasil dianalisis otomatis!', 'success')
    } else {
      showToast(result.message || 'Gagal membaca dokumen SKD', 'error')
    }
  } catch (err: any) {
    showToast(`Error: ${err.message || 'Gagal membaca PDF'}`, 'error')
  } finally {
    isParsingPdf.value = false
  }
}

// Submit Generate SO from SKD
const submitGenerateSO = async () => {
  if (!generateForm.nomor_skd.trim()) {
    showToast('Nomor SKD wajib diisi!', 'warning')
    return
  }
  if (!generateForm.year || generateForm.year < 2020) {
    showToast('Tahun periode SO wajib valid!', 'warning')
    return
  }
  if (!generateForm.temp_file_path && !selectedPdfFile.value) {
    showToast('Dokumen SKD (PDF) wajib di-upload!', 'warning')
    return
  }

  isGeneratingSO.value = true
  try {
    let res: Response
    if (selectedPdfFile.value) {
      const fd = new FormData()
      fd.append('pdf', selectedPdfFile.value)
      fd.append('year', String(generateForm.year))
      fd.append('nomor_skd', generateForm.nomor_skd)
      fd.append('perihal', generateForm.perihal)
      fd.append('tanggal_penetapan', generateForm.tanggal_penetapan)
      fd.append('tanggal_berlaku', generateForm.tanggal_berlaku)
      fd.append('baseline_year', String(generateForm.baseline_year || 2025))
      fd.append('temp_file_path', generateForm.temp_file_path)

      res = await fetch(`${API_BASE}/api/so/generate-from-skd`, {
        method: 'POST',
        body: fd,
      })
    } else {
      res = await fetch(`${API_BASE}/api/so/generate-from-skd`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(generateForm),
      })
    }

    const result = await res.json()
    if (result.success) {
      showToast(`Struktur Organisasi Tahun ${generateForm.year} berhasil dibuat sesuai SKD ${generateForm.nomor_skd}!`, 'success')
      isGenerateModalOpen.value = false
      await fetchSKDList()
      selectedYear.value = generateForm.year
      updateActiveSKD()
      await fetchData(generateForm.year)
    } else {
      showToast(result.message || 'Gagal men-generate Struktur Organisasi', 'error')
    }
  } catch (err: any) {
    showToast(`Error: ${err.message || 'Gagal generate SO'}`, 'error')
  } finally {
    isGeneratingSO.value = false
  }
}

// Delete Year SO
const confirmDeleteYear = async () => {
  if (selectedYear.value <= 2025) {
    showToast('Struktur Organisasi baseline 2025 tidak boleh dihapus!', 'warning')
    return
  }

  isDeletingYear.value = true
  try {
    const res = await fetch(`${API_BASE}/api/so/delete-year?year=${selectedYear.value}`, {
      method: 'POST',
    })
    const result = await res.json()
    if (result.success) {
      showToast(`Struktur Organisasi Tahun ${selectedYear.value} berhasil dihapus!`, 'success')
      deleteYearDialog.value = false
      selectedYear.value = 2025
      await fetchSKDList()
      updateActiveSKD()
      await fetchData(2025)
    } else {
      showToast(result.message || 'Gagal menghapus SO tahun', 'error')
    }
  } catch (err: any) {
    showToast(`Error: ${err.message || 'Gagal menghapus SO tahun'}`, 'error')
  } finally {
    isDeletingYear.value = false
  }
}

// Computed PDF viewer URL
const pdfViewerUrl = computed(() => {
  if (!activeSKD.value?.file_path) return `${API_BASE}/skd/SKD_S-443_2025_Struktur_Organisasi.pdf`
  if (activeSKD.value.file_path.startsWith('http')) return activeSKD.value.file_path
  return `${API_BASE}${activeSKD.value.file_path}`
})

// Filtered Tree by Directorate
const filteredTree = computed(() => {
  if (selectedDirectorate.value === 'all') {
    return rawTree.value
  }
  const dirId = Number(selectedDirectorate.value)
  // Check either exact id or by code index
  return rawTree.value.filter((r, idx) => r.id === dirId || (idx + 1) === dirId)
})

// Filtered Flat List for Table View & Search
const filteredFlatList = computed(() => {
  return flatList.value.filter(item => {
    if (selectedDirectorate.value !== 'all') {
      const dirId = Number(selectedDirectorate.value)
      const codePrefix = `${selectedYear.value}/443/${dirId}`
      const altPrefix = `2025/443/${dirId}`
      if (item.code && !item.code.startsWith(codePrefix) && !item.code.startsWith(altPrefix)) {
        return false
      }
    }

    if (searchQuery.value.trim()) {
      const q = searchQuery.value.toLowerCase().trim()
      const match =
        item.name.toLowerCase().includes(q) ||
        (item.code && item.code.toLowerCase().includes(q)) ||
        (item.parent_name && item.parent_name.toLowerCase().includes(q)) ||
        (item.level && item.level.toLowerCase().includes(q))
      if (!match) return false
    }

    return true
  })
})

// Toggle Node Children
const handleToggleNode = (id: number) => {
  expandedMap.value[id] = !expandedMap.value[id]
}

// Select Node
const handleSelectNode = (node: SOTreeNode) => {
  activeNode.value = node
  isDetailDrawerOpen.value = true
}

// Expand / Collapse All
const expandAll = () => {
  const exp: Record<number, boolean> = {}
  for (const item of flatList.value) {
    exp[item.id] = true
  }
  expandedMap.value = exp
}

const collapseAll = () => {
  const exp: Record<number, boolean> = {}
  for (const item of flatList.value) {
    exp[item.id] = false
  }
  expandedMap.value = exp
}

// Zoom Handlers
const zoomIn = () => {
  if (zoomLevel.value < 1.6) zoomLevel.value = Math.round((zoomLevel.value + 0.1) * 10) / 10
}

const zoomOut = () => {
  if (zoomLevel.value > 0.4) zoomLevel.value = Math.round((zoomLevel.value - 0.1) * 10) / 10
}

const resetZoom = () => {
  zoomLevel.value = 0.9
}

// Navigate to Distinct Job Profile Preview / Form
const openDJP = (node: SOTreeNode) => {
  if (node.job_misi_id) {
    router.push({
      path: '/master-data/tanggung-jawab-utama',
      query: { job_title: node.name },
    })
  }
  else {
    router.push({
      path: '/transaksi-assignment-tju',
      query: { job_title: node.name },
    })
  }
}

// Modal Handlers: Add Position
const openAddModal = () => {
  isEditing.value = false
  editingId.value = null

  formData.name = ''
  formData.code = `${selectedYear.value}/443/`
  formData.parent_id = null
  formData.level = 'Kepala Bagian'
  formData.description = ''
  formData.year = selectedYear.value

  isModalVisible.value = true
}

// Modal Handlers: Edit Position
const openEditModal = (item: any) => {
  isEditing.value = true
  editingId.value = item.id

  formData.name = item.name || ''
  formData.code = item.code || ''
  formData.parent_id = item.parent_id || null
  formData.level = item.level || 'Kepala Bagian'
  formData.description = item.description || ''
  formData.year = item.year || selectedYear.value

  isModalVisible.value = true
}

// Save (Create / Update SO)
const saveSO = async () => {
  if (!formData.name.trim()) {
    showToast('Nama posisi / jabatan wajib diisi!', 'warning')
    return
  }

  isSaving.value = true
  try {
    let url = `${API_BASE}/api/so/create`
    if (isEditing.value && editingId.value !== null) {
      url = `${API_BASE}/api/so/update?id=${editingId.value}`
    }

    const payload = {
      id: editingId.value || 0,
      name: formData.name.trim(),
      code: formData.code.trim(),
      parent_id: formData.parent_id,
      level: formData.level,
      description: formData.description.trim(),
      year: formData.year || selectedYear.value,
    }

    const res = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    })

    const result = await res.json()
    if (result.success) {
      showToast(isEditing.value ? 'Posisi struktur organisasi berhasil diperbarui!' : 'Posisi struktur organisasi berhasil ditambahkan!', 'success')
      isModalVisible.value = false
      if (isDetailDrawerOpen.value && editingId.value === activeNode.value?.id) {
        isDetailDrawerOpen.value = false
      }
      fetchData(selectedYear.value)
    }
    else {
      showToast(result.message || 'Gagal menyimpan posisi struktur organisasi', 'error')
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
const openDeleteDialog = (item: any) => {
  itemToDelete.value = item
  deleteDialog.value = true
}

const confirmDelete = async () => {
  if (!itemToDelete.value) return

  isDeleting.value = true
  try {
    const res = await fetch(`${API_BASE}/api/so/delete?id=${itemToDelete.value.id}`, {
      method: 'POST',
    })
    const result = await res.json()

    if (result.success) {
      showToast('Posisi struktur organisasi berhasil dihapus!', 'success')
      deleteDialog.value = false
      if (isDetailDrawerOpen.value && activeNode.value?.id === itemToDelete.value.id) {
        isDetailDrawerOpen.value = false
      }
      itemToDelete.value = null
      fetchData(selectedYear.value)
    }
    else {
      showToast(result.message || 'Gagal menghapus posisi', 'error')
    }
  }
  catch (err: any) {
    showToast(`Error: ${err.message || 'Gagal menghapus posisi'}`, 'error')
  }
  finally {
    isDeleting.value = false
  }
}

onMounted(async () => {
  await fetchSKDList()
  if (availableYears.value.length > 0) {
    selectedYear.value = availableYears.value[availableYears.value.length - 1]
  }
  updateActiveSKD()
  await fetchData(selectedYear.value)
})
</script>

<template>
  <div class="so-page-container">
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
                icon="tabler-sitemap"
                size="30"
                color="white"
              />
            </div>
            <div>
              <div class="d-flex align-center gap-2 flex-wrap">
                <h5 class="text-h6 font-weight-bold mb-0" style="color: #005690;">
                  Bagan Struktur Organisasi PT SMF (Persero)
                </h5>
                <VChip size="small" color="primary" variant="flat" class="font-weight-bold">
                  Tahun {{ selectedYear }} (Aktif)
                </VChip>
                <VChip size="x-small" color="secondary" variant="outlined" class="font-weight-medium">
                  {{ activeSKD?.nomor_skd || ('SKD No. S-443/SKD/DIR/SMF/VII/' + selectedYear) }}
                </VChip>
                <VBtn
                  size="x-small"
                  variant="tonal"
                  color="primary"
                  prepend-icon="tabler-file-text"
                  class="font-weight-bold"
                  @click="isPdfViewerOpen = true"
                >
                  Lihat Dokumen SKD (PDF)
                </VBtn>
              </div>
              <div class="text-caption text-medium-emphasis mt-1">
                <span class="font-weight-semibold text-high-emphasis">Perihal:</span> {{ activeSKD?.perihal || 'PENYESUAIAN STRUKTUR ORGANISASI PT SMF (PERSERO)' }} &bull;
                <span class="font-weight-semibold text-high-emphasis">Tanggal Berlaku:</span> {{ activeSKD?.tanggal_berlaku || '-' }} &bull;
                <span class="font-weight-semibold text-high-emphasis">Tanggal Penetapan:</span> {{ activeSKD?.tanggal_penetapan || '-' }}
              </div>
            </div>
          </div>

          <!-- Quick Statistics -->
          <div class="d-flex align-center gap-2 flex-wrap">
            <div class="stat-pill">
              <span class="stat-number" style="color: #005690;">{{ stats.total }}</span>
              <span class="stat-label">Total Posisi</span>
            </div>
            <div class="stat-pill">
              <span class="stat-number" style="color: #F59E0B;">{{ stats.direksi }}</span>
              <span class="stat-label">Direksi</span>
            </div>
            <div class="stat-pill">
              <span class="stat-number" style="color: #0D9488;">{{ stats.divisi }}</span>
              <span class="stat-label">Divisi / Deputi</span>
            </div>
            <div class="stat-pill">
              <span class="stat-number" style="color: #D97706;">{{ stats.bagian }}</span>
              <span class="stat-label">Bagian</span>
            </div>
            <div class="stat-pill">
              <span class="stat-number" style="color: #64748B;">{{ stats.staf }}</span>
              <span class="stat-label">Staf</span>
            </div>
          </div>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Controls Toolbar Card -->
    <VCard class="mb-4 elevation-0 border" rounded="lg">
      <VCardText class="py-3 px-5">
        <div class="d-flex align-center justify-space-between flex-wrap gap-3">
          <!-- Left Controls: Year Selector & Directorate Filter & Search -->
          <div class="d-flex align-center flex-wrap gap-3">
            <!-- Year Selector Tabs -->
            <div class="d-flex align-center gap-1 border rounded-lg px-2 py-1" style="background-color: rgba(var(--v-theme-on-surface), 0.04);">
              <VIcon icon="tabler-calendar" size="18" color="primary" class="me-1" />
              <span class="text-caption font-weight-bold text-medium-emphasis me-1">Periode SO:</span>
              <VBtnToggle
                v-model="selectedYear"
                mandatory
                density="compact"
                color="primary"
                variant="flat"
                rounded="sm"
              >
                <VBtn
                  v-for="yr in availableYears"
                  :key="yr"
                  :value="yr"
                  size="x-small"
                  class="font-weight-bold px-3"
                >
                  {{ yr }}
                </VBtn>
              </VBtnToggle>
            </div>

            <!-- Directorate Tabs -->
            <VTabs
              v-model="selectedDirectorate"
              density="compact"
              color="primary"
              class="border rounded-lg"
              style="background-color: rgba(var(--v-theme-on-surface), 0.03);"
            >
              <VTab value="all" class="text-capitalize text-body-2 font-weight-medium">
                Semua Direktorat
              </VTab>
              <VTab value="1" class="text-capitalize text-body-2 font-weight-medium">
                Direktorat Utama
              </VTab>
              <VTab value="2" class="text-capitalize text-body-2 font-weight-medium">
                Direktorat Bisnis
              </VTab>
              <VTab value="3" class="text-capitalize text-body-2 font-weight-medium">
                Keuangan & MR
              </VTab>
            </VTabs>

            <!-- Search input -->
            <div style="width: 240px;">
              <VTextField
                v-model="searchQuery"
                placeholder="Cari posisi, kode, atasan..."
                density="compact"
                variant="outlined"
                hide-details
                append-inner-icon="tabler-search"
                clearable
              />
            </div>
          </div>

          <!-- Right Controls: Add Button, Zoom & View Mode -->
          <div class="d-flex align-center flex-wrap gap-2">
            <!-- Generate SO Baru (Upload SKD) Button -->
            <VBtn
              color="success"
              size="small"
              class="text-capitalize font-weight-bold"
              prepend-icon="tabler-file-upload"
              style="background: linear-gradient(135deg, #059669 0%, #10B981 100%); color: white;"
              @click="openGenerateModal"
            >
              Generate SO Baru (Upload SKD)
            </VBtn>

            <!-- Add Position Button -->
            <VBtn
              color="primary"
              size="small"
              class="text-capitalize font-weight-bold"
              prepend-icon="tabler-plus"
              @click="openAddModal"
            >
              Tambah Posisi
            </VBtn>

            <!-- Delete Year Button (only if selectedYear > 2025) -->
            <VBtn
              v-if="selectedYear > 2025"
              color="error"
              size="small"
              variant="tonal"
              class="text-capitalize font-weight-medium"
              prepend-icon="tabler-trash"
              @click="deleteYearDialog = true"
            >
              Hapus SO {{ selectedYear }}
            </VBtn>

            <VDivider vertical class="mx-1" style="height: 24px;" />

            <!-- View Mode Switch -->
            <VBtnToggle
              v-model="viewMode"
              mandatory
              density="compact"
              color="primary"
              variant="outlined"
              rounded="lg"
            >
              <VBtn value="chart" size="small" class="text-capitalize">
                <VIcon start icon="tabler-chart-dots" size="16" />
                Bagan Visual
              </VBtn>
              <VBtn value="table" size="small" class="text-capitalize">
                <VIcon start icon="tabler-list" size="16" />
                Tabel Hirarki
              </VBtn>
            </VBtnToggle>

            <!-- Zoom Controls (Only in Chart Mode) -->
            <template v-if="viewMode === 'chart'">
              <VDivider vertical class="mx-1" style="height: 24px;" />

              <VBtn
                size="small"
                variant="outlined"
                title="Perkecil (-)"
                @click="zoomOut"
              >
                <VIcon icon="tabler-minus" size="16" />
              </VBtn>
              <span class="text-caption font-weight-bold px-1" style="min-width: 44px; text-align: center;">
                {{ Math.round(zoomLevel * 100) }}%
              </span>
              <VBtn
                size="small"
                variant="outlined"
                title="Perbesar (+)"
                @click="zoomIn"
              >
                <VIcon icon="tabler-plus" size="16" />
              </VBtn>
              <VBtn
                size="small"
                variant="outlined"
                title="Reset Zoom"
                @click="resetZoom"
              >
                <VIcon icon="tabler-zoom-reset" size="16" />
              </VBtn>

              <VDivider vertical class="mx-1" style="height: 24px;" />

              <!-- Expand/Collapse all -->
              <VBtn
                size="small"
                variant="tonal"
                color="secondary"
                class="text-capitalize font-weight-medium"
                @click="expandAll"
              >
                <VIcon start icon="tabler-arrows-maximize" size="15" />
                Buka Semua
              </VBtn>
              <VBtn
                size="small"
                variant="tonal"
                color="secondary"
                class="text-capitalize font-weight-medium"
                @click="collapseAll"
              >
                <VIcon start icon="tabler-arrows-minimize" size="15" />
                Tutup Semua
              </VBtn>
            </template>
          </div>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Loading Indicator -->
    <div v-if="isLoading" class="text-center py-12">
      <VProgressCircular indeterminate color="primary" size="48" />
      <div class="mt-3 text-body-2 text-medium-emphasis">Memuat struktur organisasi {{ selectedYear }} dari database...</div>
    </div>

    <!-- 👉 View 1: Chart Tree Canvas -->
    <div
      v-else-if="viewMode === 'chart'"
      ref="chartContainerRef"
      class="chart-canvas-wrapper elevation-0 border rounded-lg"
    >
      <!-- Organization Governance Top Header -->
      <div class="gov-header text-center py-3">
        <div class="d-inline-flex align-center gap-3 px-4 py-2 rounded-pill gov-box">
          <div class="gov-item">
            <span class="gov-badge">RUPS</span>
            <span class="gov-text">Rapat Umum Pemegang Saham</span>
          </div>
          <VIcon icon="tabler-arrows-exchange" size="16" color="white" />
          <div class="gov-item">
            <span class="gov-badge dekom">DEWAN KOMISARIS</span>
            <span class="gov-text">Komite Audit &bull; Pemantau Risiko &bull; Remunerasi</span>
          </div>
        </div>
        <div class="gov-connector-line"></div>
      </div>

      <!-- Tree Zoomable Stage -->
      <div
        class="chart-zoom-stage"
        :style="{ transform: `scale(${zoomLevel})`, transformOrigin: 'top center' }"
      >
        <div class="chart-tree-root">
          <div
            v-for="rootNode in filteredTree"
            :key="rootNode.id"
            class="directorate-column"
          >
            <OrgNode
              :node="rootNode"
              :active-id="activeNode?.id || null"
              :expanded-map="expandedMap"
              :search-query="searchQuery"
              @select="handleSelectNode"
              @toggle="handleToggleNode"
              @view-djp="openDJP"
            />
          </div>
        </div>
      </div>
    </div>

    <!-- 👉 View 2: Table Explorer -->
    <VCard v-else class="elevation-0 border" rounded="lg">
      <VTable density="comfortable" class="djp-table">
        <thead>
          <tr style="background-color: rgba(var(--v-theme-on-surface), 0.04);">
            <th class="text-caption font-weight-bold" style="width: 50px;">NO</th>
            <th class="text-caption font-weight-bold" style="width: 140px;">KODE DOKUMEN</th>
            <th class="text-caption font-weight-bold">NAMA JABATAN / UNIT</th>
            <th class="text-caption font-weight-bold" style="width: 130px;">LEVEL</th>
            <th class="text-caption font-weight-bold">ATASAN LANGSUNG</th>
            <th class="text-caption font-weight-bold text-center" style="width: 110px;">BAWAHAN</th>
            <th class="text-caption font-weight-bold text-center" style="width: 140px;">AKSI</th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="(item, index) in filteredFlatList"
            :key="item.id"
            class="table-row-hover"
            @click="handleSelectNode(item)"
          >
            <td class="text-caption text-medium-emphasis">
              {{ index + 1 }}.
            </td>
            <td>
              <span class="font-weight-bold text-body-2" style="color: #005690; font-family: monospace;">
                {{ item.code }}
              </span>
            </td>
            <td>
              <div class="d-flex align-center gap-2">
                <span class="text-body-2 font-weight-semibold text-high-emphasis">
                  {{ item.name }}
                </span>
                <VChip
                  v-if="item.job_misi_id"
                  size="x-small"
                  color="info"
                  variant="flat"
                  class="font-weight-bold"
                >
                  DJP Ada
                </VChip>
              </div>
            </td>
            <td>
              <VChip
                size="small"
                variant="flat"
                class="font-weight-bold"
                :color="item.level === 'Direksi' ? 'primary' : item.level === 'Kepala Divisi' ? 'info' : item.level === 'Kepala Bagian' ? 'warning' : 'secondary'"
              >
                {{ item.level }}
              </VChip>
            </td>
            <td class="text-body-2 text-medium-emphasis">
              {{ item.parent_name || '-' }}
            </td>
            <td class="text-center">
              <VChip
                v-if="item.children_count > 0"
                size="small"
                variant="outlined"
                color="primary"
                class="font-weight-bold"
              >
                {{ item.children_count }} Posisi
              </VChip>
              <span v-else class="text-caption text-disabled">-</span>
            </td>
            <td class="text-center">
              <div class="d-flex align-center justify-center gap-1">
                <IconBtn
                  size="small"
                  color="primary"
                  title="Lihat Detail"
                  @click.stop="handleSelectNode(item)"
                >
                  <VIcon size="18" icon="tabler-eye" />
                </IconBtn>
                <IconBtn
                  size="small"
                  color="warning"
                  title="Edit Posisi"
                  @click.stop="openEditModal(item)"
                >
                  <VIcon size="18" icon="tabler-edit" />
                </IconBtn>
                <IconBtn
                  size="small"
                  color="error"
                  title="Hapus Posisi"
                  @click.stop="openDeleteDialog(item)"
                >
                  <VIcon size="18" icon="tabler-trash" />
                </IconBtn>
                <IconBtn
                  size="small"
                  color="info"
                  title="Lihat Tanggung Jawab Utama"
                  @click.stop="openDJP(item)"
                >
                  <VIcon size="18" icon="tabler-file-text" />
                </IconBtn>
              </div>
            </td>
          </tr>

          <tr v-if="filteredFlatList.length === 0">
            <td colspan="7" class="text-center py-8 text-medium-emphasis">
              Tidak ada data posisi organisasi yang cocok dengan pencarian pada periode {{ selectedYear }}.
            </td>
          </tr>
        </tbody>
      </VTable>
    </VCard>

    <!-- 👉 Detail Modal Dialog -->
    <VDialog v-model="isDetailDrawerOpen" max-width="560">
      <VCard v-if="activeNode" rounded="lg" class="pa-4">
        <VCardTitle class="d-flex align-center justify-space-between pb-2 px-2">
          <div class="d-flex align-center gap-2">
            <div
              class="d-flex align-center justify-center rounded-lg"
              style="width: 36px; height: 36px; background-color: #E8F1F8;"
            >
              <VIcon icon="tabler-briefcase" size="20" style="color: #005690;" />
            </div>
            <div>
              <span class="text-h6 font-weight-bold d-block" style="color: #005690; font-size: 16px;">
                Detail Posisi Struktur Organisasi
              </span>
              <span class="text-caption text-medium-emphasis">Informasi posisi & hierarki SMF Periode {{ selectedYear }}</span>
            </div>
          </div>
          <IconBtn size="small" @click="isDetailDrawerOpen = false">
            <VIcon icon="tabler-x" size="20" />
          </IconBtn>
        </VCardTitle>

        <VDivider class="my-3" />

        <VCardText class="px-2 pt-1 pb-3">
          <div class="pa-3 rounded-lg mb-4" style="background-color: rgba(var(--v-theme-on-surface), 0.04); border: 1px solid rgba(var(--v-border-color), var(--v-border-opacity));">
            <div class="d-flex align-center justify-space-between mb-2">
              <VChip size="small" color="primary" variant="flat" class="font-weight-bold">
                {{ activeNode.level }}
              </VChip>
              <span class="font-weight-bold text-caption text-medium-emphasis" style="font-family: monospace;">
                KODE: {{ activeNode.code }}
              </span>
            </div>
            <h5 class="text-h6 font-weight-bold mb-1" style="color: rgba(var(--v-theme-on-surface), var(--v-high-emphasis-opacity));">
              {{ activeNode.name }}
            </h5>
            <div v-if="activeNode.parent_name" class="text-caption text-medium-emphasis">
              <VIcon icon="tabler-arrow-up" size="14" class="me-1 text-primary" />
              Atasan Langsung: <strong>{{ activeNode.parent_name }}</strong>
            </div>
            <div v-if="activeNode.description" class="text-caption text-medium-emphasis mt-2">
              {{ activeNode.description }}
            </div>
          </div>

          <!-- Subordinates List -->
          <div class="mb-3">
            <h6 class="text-subtitle-2 font-weight-bold text-high-emphasis mb-2 d-flex align-center justify-space-between">
              <span>Bawahan Langsung (Subordinates)</span>
              <VChip size="x-small" color="secondary" variant="outlined">
                {{ activeNode.children?.length || 0 }} Posisi
              </VChip>
            </h6>

            <div
              v-if="activeNode.children && activeNode.children.length > 0"
              class="border rounded-lg pa-2"
              style="max-height: 180px; overflow-y: auto;"
            >
              <div
                v-for="sub in activeNode.children"
                :key="sub.id"
                class="d-flex align-center justify-space-between py-1 px-2 rounded hover-bg"
              >
                <div class="d-flex align-center gap-2">
                  <VIcon icon="tabler-user" size="14" color="secondary" />
                  <span class="text-body-2 font-weight-medium">{{ sub.name }}</span>
                </div>
                <span class="text-caption text-disabled font-monospace">{{ sub.code }}</span>
              </div>
            </div>
            <div
              v-else
              class="pa-3 text-caption text-medium-emphasis text-center border rounded-lg"
              style="background-color: rgba(var(--v-theme-on-surface), 0.04);"
            >
              Tidak memiliki bawahan langsung struktural (posisi staf / unit pelaksana).
            </div>
          </div>
        </VCardText>

        <VDivider class="my-2" />

        <VCardActions class="px-2 pt-2 d-flex justify-space-between flex-wrap gap-2">
          <div class="d-flex gap-2">
            <VBtn
              variant="tonal"
              color="secondary"
              class="text-capitalize"
              @click="isDetailDrawerOpen = false"
            >
              Tutup
            </VBtn>
            <VBtn
              variant="outlined"
              color="warning"
              class="text-capitalize"
              prepend-icon="tabler-edit"
              @click="openEditModal(activeNode)"
            >
              Edit Posisi
            </VBtn>
            <VBtn
              variant="outlined"
              color="error"
              class="text-capitalize"
              prepend-icon="tabler-trash"
              @click="openDeleteDialog(activeNode)"
            >
              Hapus
            </VBtn>
          </div>

          <VBtn
            variant="flat"
            class="text-capitalize font-weight-bold"
            style="background-color: #005690; color: #fff;"
            prepend-icon="tabler-file-text"
            @click="openDJP(activeNode); isDetailDrawerOpen = false;"
          >
            Lihat TJU
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- 👉 Dialog: Tambah / Edit Posisi SO -->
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
              {{ isEditing ? 'Edit Posisi Struktur Organisasi' : 'Tambah Posisi Struktur Organisasi' }}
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
            <!-- Periode Tahun -->
            <VCol cols="12" sm="4">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Periode Tahun <span class="text-error">*</span>
              </label>
              <VSelect
                v-model="formData.year"
                :items="availableYears"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>

            <!-- Level Jabatan -->
            <VCol cols="12" sm="8">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Tingkat / Level Jabatan <span class="text-error">*</span>
              </label>
              <VSelect
                v-model="formData.level"
                :items="levelOptions"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>

            <!-- Nama Jabatan -->
            <VCol cols="12">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Nama Jabatan / Posisi <span class="text-error">*</span>
              </label>
              <VTextField
                v-model="formData.name"
                placeholder="Contoh: Kepala Bagian Transformasi Digital"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>

            <!-- Kode Dokumen / Posisi -->
            <VCol cols="12">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Kode Dokumen Posisi
              </label>
              <VTextField
                v-model="formData.code"
                :placeholder="`${formData.year}/443/...`"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>

            <!-- Atasan Langsung -->
            <VCol cols="12">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Atasan Langsung (Parent Position)
              </label>
              <VAutocomplete
                v-model="formData.parent_id"
                :items="parentOptions"
                item-title="title"
                item-value="id"
                density="compact"
                variant="outlined"
                placeholder="Pilih atau cari atasan langsung..."
                clearable
                hide-details
              />
            </VCol>

            <!-- Deskripsi Unit / Jabatan -->
            <VCol cols="12">
              <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                Deskripsi / Keterangan Tambahan
              </label>
              <VTextarea
                v-model="formData.description"
                placeholder="Deskripsi singkat tugas atau lingkup posisi..."
                rows="3"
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
            @click="saveSO"
          >
            {{ isEditing ? 'Simpan Perubahan' : 'Tambah Posisi' }}
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- 👉 Dialog: Konfirmasi Hapus Posisi -->
    <VDialog
      v-model="deleteDialog"
      max-width="450"
    >
      <VCard rounded="lg">
        <VCardTitle class="pa-5 pb-2 d-flex align-center gap-2">
          <VIcon icon="tabler-alert-triangle" color="error" size="24" />
          <span class="text-h6 font-weight-bold text-error">Hapus Posisi Organisasi</span>
        </VCardTitle>

        <VCardText class="px-5 py-3">
          <p class="text-body-2 mb-2">
            Apakah Anda yakin ingin menghapus posisi ini dari Struktur Organisasi {{ selectedYear }}?
          </p>
          <div v-if="itemToDelete" class="pa-3 rounded bg-grey-lighten-4 border">
            <div class="text-caption text-medium-emphasis">Kode: {{ itemToDelete.code }}</div>
            <div class="text-subtitle-2 font-weight-bold text-high-emphasis">{{ itemToDelete.name }}</div>
            <div class="text-caption text-primary">Level: {{ itemToDelete.level }} (Tahun: {{ itemToDelete.year || selectedYear }})</div>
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
            Ya, Hapus Posisi
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- 👉 Dialog: PDF Viewer Dokumen Resmi SKD Direksi -->
    <VDialog
      v-model="isPdfViewerOpen"
      max-width="1100"
    >
      <VCard rounded="lg">
        <VCardTitle class="pa-4 px-5 d-flex align-center justify-space-between flex-wrap gap-2 border-b">
          <div class="d-flex align-center gap-2">
            <VIcon icon="tabler-file-text" color="primary" size="24" />
            <div>
              <div class="text-subtitle-1 font-weight-bold" style="color: #005690;">
                Dokumen Resmi SKD Direksi: {{ activeSKD?.nomor_skd || ('No. S-443/SKD/DIR/SMF/VII/' + selectedYear) }}
              </div>
              <div class="text-caption text-medium-emphasis">
                {{ activeSKD?.perihal || 'Penyesuaian Struktur Organisasi PT SMF (Persero)' }}
              </div>
            </div>
          </div>

          <div class="d-flex align-center gap-2">
            <VBtn
              size="small"
              variant="outlined"
              color="primary"
              prepend-icon="tabler-external-link"
              :href="pdfViewerUrl"
              target="_blank"
            >
              Buka di Tab Baru
            </VBtn>
            <VBtn
              size="small"
              variant="flat"
              color="primary"
              prepend-icon="tabler-download"
              :href="pdfViewerUrl"
              download
            >
              Unduh PDF
            </VBtn>
            <VBtn
              icon="tabler-x"
              variant="text"
              size="small"
              @click="isPdfViewerOpen = false"
            />
          </div>
        </VCardTitle>

        <VCardText class="pa-2 bg-grey-lighten-4">
          <iframe
            :src="pdfViewerUrl"
            style="width: 100%; height: 75vh; border: none; border-radius: 4px; background: white;"
          />
        </VCardText>
      </VCard>
    </VDialog>

    <!-- 👉 Dialog: Generate Struktur Organisasi Baru (Upload SKD) -->
    <VDialog
      v-model="isGenerateModalOpen"
      max-width="650"
      persistent
    >
      <VCard rounded="lg">
        <VCardTitle class="pa-5 pb-2 d-flex align-center justify-space-between">
          <div class="d-flex align-center gap-2">
            <div
              class="d-flex align-center justify-center rounded-lg"
              style="width: 38px; height: 38px; background: linear-gradient(135deg, #059669 0%, #10B981 100%);"
            >
              <VIcon icon="tabler-file-upload" size="22" color="white" />
            </div>
            <div>
              <div class="text-h6 font-weight-bold" style="color: #065F46;">
                Generate SO Baru dari Dokumen SKD
              </div>
              <div class="text-caption text-medium-emphasis">
                Upload dokumen SKD resmi (PDF) untuk membentuk SO tahun baru
              </div>
            </div>
          </div>
          <VBtn
            icon="tabler-x"
            variant="text"
            size="small"
            :disabled="isGeneratingSO"
            @click="isGenerateModalOpen = false"
          />
        </VCardTitle>

        <VCardText class="px-5 py-4">
          <!-- Step 1: File Upload Box -->
          <div class="mb-4">
            <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
              Upload Dokumen SKD Direksi (Format PDF) <span class="text-error">*</span>
            </label>
            <div
              class="border-dashed rounded-lg pa-4 text-center cursor-pointer transition-swing"
              style="border: 2px dashed #10B981; background: #F0FDF4;"
              @click="fileInputRef?.click()"
            >
              <input
                ref="fileInputRef"
                type="file"
                accept=".pdf,application/pdf"
                class="d-none"
                @change="handlePdfUpload"
              />
              <VIcon icon="tabler-cloud-upload" size="36" color="success" class="mb-2" />
              <div class="text-subtitle-2 font-weight-bold" style="color: #065F46;">
                {{ selectedPdfFile ? selectedPdfFile.name : 'Klik atau Drag & Drop file SKD Direksi (PDF) ke sini' }}
              </div>
              <div class="text-caption text-medium-emphasis mt-1">
                Sistem akan membaca Nomor SKD, Tahun, Tanggal Penetapan & Tanggal Berlaku secara otomatis
              </div>
            </div>

            <!-- Parsing Progress Indicator -->
            <div v-if="isParsingPdf" class="mt-2 d-flex align-center gap-2 pa-2 rounded bg-blue-lighten-5 text-caption text-primary">
              <VProgressCircular indeterminate size="16" width="2" color="primary" />
              <span>Sedang membaca dan menganalisis metadata dokumen SKD...</span>
            </div>
          </div>

          <!-- Step 2: Auto-Parsed Form Fields -->
          <VCard variant="outlined" class="pa-4 rounded-lg mb-3" style="background-color: rgba(var(--v-theme-on-surface), 0.03); border-color: rgba(var(--v-border-color), var(--v-border-opacity));">
            <div class="d-flex align-center justify-space-between mb-3">
              <span class="text-caption font-weight-bold text-uppercase" style="color: #005690;">
                Metadata SKD & Kode Posisi
              </span>
              <VChip v-if="generateForm.skd_code" size="x-small" color="success" variant="flat">
                Kode Prefix Posisi: {{ generateForm.year }}/{{ generateForm.skd_code }}/...
              </VChip>
            </div>

            <VRow dense>
              <!-- Nomor SKD -->
              <VCol cols="12">
                <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                  Nomor SKD Direksi <span class="text-error">*</span>
                </label>
                <VTextField
                  v-model="generateForm.nomor_skd"
                  placeholder="Contoh: No. S-443/SKD/DIR/SMF/VII/2026"
                  density="compact"
                  variant="outlined"
                  hide-details
                />
              </VCol>

              <!-- Tahun Periode -->
              <VCol cols="12" sm="6">
                <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                  Tahun Periode SO <span class="text-error">*</span>
                </label>
                <VTextField
                  v-model.number="generateForm.year"
                  type="number"
                  placeholder="2026"
                  density="compact"
                  variant="outlined"
                  hide-details
                />
              </VCol>

              <!-- Kode Prefix Posisi -->
              <VCol cols="12" sm="6">
                <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                  Kode Angka SKD (Prefix Posisi)
                </label>
                <VTextField
                  v-model="generateForm.skd_code"
                  placeholder="Contoh: 443"
                  density="compact"
                  variant="outlined"
                  hide-details
                />
              </VCol>

              <!-- Perihal -->
              <VCol cols="12">
                <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                  Perihal SKD
                </label>
                <VTextarea
                  v-model="generateForm.perihal"
                  placeholder="Perihal penyesuaian struktur organisasi..."
                  rows="2"
                  density="compact"
                  variant="outlined"
                  hide-details
                />
              </VCol>

              <!-- Tanggal Penetapan -->
              <VCol cols="12" sm="6">
                <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                  Tanggal Penetapan
                </label>
                <VTextField
                  v-model="generateForm.tanggal_penetapan"
                  placeholder="Contoh: 9 Juli 2026"
                  density="compact"
                  variant="outlined"
                  hide-details
                />
              </VCol>

              <!-- Tanggal Berlaku -->
              <VCol cols="12" sm="6">
                <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                  Tanggal Berlaku
                </label>
                <VTextField
                  v-model="generateForm.tanggal_berlaku"
                  placeholder="Contoh: 14 Juli 2026"
                  density="compact"
                  variant="outlined"
                  hide-details
                />
              </VCol>

              <!-- Baseline Year Dropdown -->
              <VCol cols="12">
                <label class="text-caption font-weight-bold text-high-emphasis mb-1 d-block">
                  Salin Hirarki Posisi Awal Dari Periode:
                </label>
                <VSelect
                  v-model="generateForm.baseline_year"
                  :items="availableYears"
                  density="compact"
                  variant="outlined"
                  hide-details
                >
                  <template #item="{ props: itemProps, item }">
                    <VListItem v-bind="itemProps" :subtitle="`SKD Tahun ${item.raw}`" />
                  </template>
                </VSelect>
                <span class="text-caption text-medium-emphasis">
                  Hirarki posisi akan disalin dan nomor kodenya disesuaikan otomatis mengikuti Nomor SKD baru.
                </span>
              </VCol>
            </VRow>
          </VCard>
        </VCardText>

        <VDivider />

        <VCardActions class="pa-4 px-5 d-flex justify-end gap-2">
          <VBtn
            variant="outlined"
            color="secondary"
            :disabled="isGeneratingSO"
            @click="isGenerateModalOpen = false"
          >
            Batal
          </VBtn>
          <VBtn
            color="success"
            variant="flat"
            :loading="isGeneratingSO"
            :disabled="!selectedPdfFile && !generateForm.temp_file_path"
            prepend-icon="tabler-sparkles"
            style="background: linear-gradient(135deg, #059669 0%, #10B981 100%); color: white;"
            @click="submitGenerateSO"
          >
            Generate Struktur Organisasi
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- 👉 Dialog: Konfirmasi Hapus SO Tahun Ini -->
    <VDialog
      v-model="deleteYearDialog"
      max-width="450"
    >
      <VCard rounded="lg">
        <VCardTitle class="pa-5 pb-2 d-flex align-center gap-2">
          <VIcon icon="tabler-alert-triangle" color="error" size="24" />
          <span class="text-h6 font-weight-bold text-error">Hapus Struktur Organisasi {{ selectedYear }}</span>
        </VCardTitle>

        <VCardText class="px-5 py-3">
          <p class="text-body-2 mb-2">
            Apakah Anda yakin ingin menghapus seluruh Struktur Organisasi untuk periode <strong>Tahun {{ selectedYear }}</strong>?
          </p>
          <div class="pa-3 rounded bg-red-lighten-5 border border-error text-caption text-error">
            Tindakan ini akan menghapus seluruh {{ stats.total }} posisi dan dokumen SKD terkait untuk tahun {{ selectedYear }}.
          </div>
        </VCardText>

        <VDivider />

        <VCardActions class="pa-4 px-5 d-flex justify-end gap-2">
          <VBtn
            variant="outlined"
            color="secondary"
            :disabled="isDeletingYear"
            @click="deleteYearDialog = false"
          >
            Batal
          </VBtn>
          <VBtn
            color="error"
            variant="flat"
            :loading="isDeletingYear"
            @click="confirmDeleteYear"
          >
            Ya, Hapus SO {{ selectedYear }}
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
.so-page-container {
  max-width: 100%;
}

.stat-pill {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  padding: 4px 12px;
  min-width: 76px;
}

.stat-number {
  font-size: 16px;
  font-weight: 800;
  line-height: 1.2;
}

.stat-label {
  font-size: 10px;
  color: #64748b;
  font-weight: 600;
  text-transform: uppercase;
}

/* Canvas styling */
.chart-canvas-wrapper {
  background: radial-gradient(circle at 50% 50%, rgba(var(--v-theme-surface), 1) 0%, rgba(var(--v-theme-background), 1) 100%);
  min-height: 700px;
  overflow-x: auto;
  overflow-y: auto;
  padding: 24px 20px 48px;
  position: relative;
}

.gov-header {
  position: relative;
  z-index: 3;
}

.gov-box {
  background: linear-gradient(135deg, #001f35 0%, #003b64 100%);
  box-shadow: 0 4px 12px rgba(0, 43, 73, 0.25);
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.gov-item {
  display: flex;
  align-items: center;
  gap: 8px;
}

.gov-badge {
  background: #f59e0b;
  color: #ffffff;
  font-size: 10px;
  font-weight: 800;
  padding: 2px 8px;
  border-radius: 4px;
}

.gov-badge.dekom {
  background: #0ea5e9;
}

.gov-text {
  color: #ffffff;
  font-size: 12px;
  font-weight: 600;
}

.gov-connector-line {
  width: 2px;
  height: 28px;
  background-color: #94a3b8;
  margin: 0 auto;
}

.chart-zoom-stage {
  transition: transform 0.2s ease-out;
  display: flex;
  justify-content: center;
  width: max-content;
  min-width: 100%;
}

.chart-tree-root {
  display: flex;
  justify-content: center;
  gap: 40px;
  padding: 10px 20px 40px;
}

.directorate-column {
  display: flex;
  flex-direction: column;
  align-items: center;
}

.hover-bg:hover {
  background-color: rgba(var(--v-theme-on-surface), 0.06);
}

.table-row-hover:hover {
  background-color: rgba(var(--v-theme-on-surface), 0.04);
  cursor: pointer;
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
