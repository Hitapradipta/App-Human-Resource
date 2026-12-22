<script setup lang="ts">
import { useUserScope } from '@/composables/useUserScope'
import { computed, onMounted, reactive, ref, watch } from 'vue'

const API_BASE = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8088'

interface ShlRecord {
  id: number
  tahun: number
  tanggal: string
  nama_pegawai: string
  nip: string
  people_report_id?: number

  // OPQ
  opq_persuasive?: number
  opq_controlling?: number
  opq_outspoken?: number
  opq_independent_minded?: number
  opq_outgoing?: number
  opq_affiliative?: number
  opq_socially_confident?: number
  opq_modest?: number
  opq_democratic?: number
  opq_caring?: number
  opq_data_rational?: number
  opq_evaluative?: number
  opq_behavioural?: number
  opq_conventional?: number
  opq_conceptual?: number
  opq_innovative?: number
  opq_variety_seeking?: number
  opq_adaptable?: number
  opq_forward_thinking?: number
  opq_detail_conscious?: number
  opq_conscientious?: number
  opq_rule_following?: number
  opq_relaxed?: number
  opq_worrying?: number
  opq_tough_minded?: number
  opq_optimistic?: number
  opq_trusting?: number
  opq_emotionally_controlled?: number
  opq_vigorous?: number
  opq_competitive?: number
  opq_achieving?: number
  opq_decisive?: number
  opq_consistency?: number

  // Kompetensi Lama
  orientasi_pelanggan_rating?: number
  orientasi_pelanggan_standar?: number
  kepemimpinan_rating?: number
  kepemimpinan_standar?: number
  penyelesaian_masalah_secara_kreatif_rating?: number
  penyelesaian_masalah_secara_kreatif_standar?: number
  kolaborasi_rating?: number
  kolaborasi_standar?: number
  literasi_digital_rating?: number
  literasi_digital_standar?: number

  // Kompetensi Baru
  integrity_rating?: number
  integrity_standar?: number
  achievement_orientation_rating?: number
  achievement_orientation_standar?: number
  customer_focus_rating?: number
  customer_focus_standar?: number
  digital_literacy_rating?: number
  digital_literacy_standar?: number
  innovation_rating?: number
  innovation_standar?: number
  teamwork_rating?: number
  teamwork_standar?: number
  building_strategic_partnership_rating?: number
  building_strategic_partnership_standar?: number
  global_business_savvy_rating?: number
  global_business_savvy_standar?: number
  leadership_rating?: number
  leadership_standar?: number
  managing_work_rating?: number
  managing_work_standar?: number
  problem_solving_decision_making_rating?: number
  problem_solving_decision_making_standar?: number

  // Kognitif
  kemampuan_verbal_raw_score?: number
  kemampuan_verbal_akurasi?: number
  kemampuan_verbal_percentile?: number
  kemampuan_numerikal_raw_score?: number
  kemampuan_numerikal_akurasi?: number
  kemampuan_numerikal_percentile?: number
}

// State
const listData = ref<ShlRecord[]>([])
const isLoading = ref(false)
const selectedYear = ref<string>('ALL')
const yearList = ref<string[]>(['ALL'])
const searchQuery = ref('')
const currentPage = ref(1)
const itemsPerPage = ref(10)
const totalEntries = ref(0)
const totalPages = ref(1)

// Detail Modal
const isDetailOpen = ref(false)
const selectedDetail = ref<ShlRecord | null>(null)
const activeTab = ref<'competency' | 'cognitive' | 'opq'>('competency')
const selectedOpqCategory = ref<'ALL' | 'relationship' | 'thinking' | 'feelings'>('ALL')

// Form Modal (Add / Edit)
const isFormOpen = ref(false)
const isEditing = ref(false)
const isSaving = ref(false)
const formItem = reactive<Partial<ShlRecord>>({
  tahun: new Date().getFullYear(),
  tanggal: new Date().toISOString().substring(0, 10),
  nama_pegawai: '',
  nip: '',
})

// Delete Dialog
const isDeleteOpen = ref(false)
const itemToDelete = ref<ShlRecord | null>(null)
const isDeleting = ref(false)

// Toast / Snackbar
const snackbar = ref({
  show: false,
  message: '',
  color: 'success',
})

const showToast = (message: string, color: 'success' | 'error' | 'warning' = 'success') => {
  snackbar.value = { show: true, message, color }
}

// Fetch Years
const fetchYears = async () => {
  try {
    const res = await fetch(`${API_BASE}/api/shl/years`)
    const data = await res.json()
    if (data.success && Array.isArray(data.data)) {
      yearList.value = ['ALL', ...data.data.map(String)]
    }
  } catch (err) {
    console.error('Failed to fetch years', err)
  }
}

// Fetch List
const fetchData = async () => {
  isLoading.value = true
  try {
    const params = new URLSearchParams()
    if (selectedYear.value !== 'ALL') {
      params.append('year', selectedYear.value)
    }
    if (searchQuery.value.trim()) {
      params.append('search', searchQuery.value.trim())
    }
    params.append('page', String(currentPage.value))
    params.append('limit', String(itemsPerPage.value))

    const res = await fetch(`${API_BASE}/api/shl/list?${params.toString()}`)
    const json = await res.json()
    if (json.success && json.data) {
      const { matchesUserNip, isSdmOrAdmin } = useUserScope()
      const rows = json.data.data || []
      const scopedRows = isSdmOrAdmin.value ? rows : rows.filter((r: any) => matchesUserNip(r.nip))
      listData.value = scopedRows
      totalEntries.value = isSdmOrAdmin.value ? (json.data.total || 0) : scopedRows.length
      totalPages.value = isSdmOrAdmin.value ? (json.data.total_pages || 1) : 1
    }
  } catch (err) {
    showToast('Gagal memuat data SHL', 'error')
  } finally {
    isLoading.value = false
  }
}

// Summary Statistics
const summaryStats = computed(() => {
  const total = totalEntries.value
  let sumVerbalPct = 0
  let countVerbalPct = 0
  let sumNumPct = 0
  let countNumPct = 0
  let sumConsistency = 0
  let countConsistency = 0

  listData.value.forEach(item => {
    if (item.kemampuan_verbal_percentile != null) {
      sumVerbalPct += item.kemampuan_verbal_percentile
      countVerbalPct++
    }
    if (item.kemampuan_numerikal_percentile != null) {
      sumNumPct += item.kemampuan_numerikal_percentile
      countNumPct++
    }
    if (item.opq_consistency != null) {
      sumConsistency += item.opq_consistency
      countConsistency++
    }
  })

  return {
    total,
    avgVerbal: countVerbalPct > 0 ? (sumVerbalPct / countVerbalPct).toFixed(1) : '-',
    avgNum: countNumPct > 0 ? (sumNumPct / countNumPct).toFixed(1) : '-',
    avgConsistency: countConsistency > 0 ? (sumConsistency / countConsistency).toFixed(1) : '-',
  }
})

// Competencies extraction for detail modal
const getCompetencies = (item: ShlRecord) => {
  if (item.tahun >= 2022 && item.integrity_rating !== null && item.integrity_rating !== undefined) {
    // Model Baru (11 kompetensi)
    return [
      { name: 'Integrity', code: 'INT', category: 'KOMPETENSI INTI', rating: item.integrity_rating, standard: item.integrity_standar },
      { name: 'Achievement Orientation', code: 'ACH', category: 'KOMPETENSI INTI', rating: item.achievement_orientation_rating, standard: item.achievement_orientation_standar },
      { name: 'Customer Focus', code: 'CSO', category: 'KOMPETENSI INTI', rating: item.customer_focus_rating, standard: item.customer_focus_standar },
      { name: 'Digital Literacy', code: 'DIL', category: 'KOMPETENSI INTI', rating: item.digital_literacy_rating, standard: item.digital_literacy_standar },
      { name: 'Innovation', code: 'INV', category: 'KOMPETENSI INTI', rating: item.innovation_rating, standard: item.innovation_standar },
      { name: 'Teamwork', code: 'TWK', category: 'KOMPETENSI INTI', rating: item.teamwork_rating, standard: item.teamwork_standar },
      { name: 'Building Strategic Partnership', code: 'BSP', category: 'MANAJERIAL', rating: item.building_strategic_partnership_rating, standard: item.building_strategic_partnership_standar },
      { name: 'Global Business Savvy', code: 'GBS', category: 'MANAJERIAL', rating: item.global_business_savvy_rating, standard: item.global_business_savvy_standar },
      { name: 'Leadership', code: 'LED', category: 'MANAJERIAL', rating: item.leadership_rating, standard: item.leadership_standar },
      { name: 'Managing Work', code: 'MGW', category: 'MANAJERIAL', rating: item.managing_work_rating, standard: item.managing_work_standar },
      { name: 'Problem Solving & Decision Making', code: 'PSD', category: 'MANAJERIAL', rating: item.problem_solving_decision_making_rating, standard: item.problem_solving_decision_making_standar },
    ]
  } else {
    // Model Lama (5 kompetensi)
    return [
      { name: 'Orientasi Pelanggan', code: 'OP', category: 'KOMPETENSI DASAR', rating: item.orientasi_pelanggan_rating, standard: item.orientasi_pelanggan_standar },
      { name: 'Kepemimpinan', code: 'LDR', category: 'KOMPETENSI DASAR', rating: item.kepemimpinan_rating, standard: item.kepemimpinan_standar },
      { name: 'Penyelesaian Masalah Secara Kreatif', code: 'PMSK', category: 'KOMPETENSI DASAR', rating: item.penyelesaian_masalah_secara_kreatif_rating, standard: item.penyelesaian_masalah_secara_kreatif_standar },
      { name: 'Kolaborasi', code: 'KLB', category: 'KOMPETENSI DASAR', rating: item.kolaborasi_rating, standard: item.kolaborasi_standar },
      { name: 'Literasi Digital', code: 'LTD', category: 'KOMPETENSI DASAR', rating: item.literasi_digital_rating, standard: item.literasi_digital_standar },
    ]
  }
}

// OPQ categories (3 Kategori Utama besar: Relationship with People, Thinking Style, Feelings and Emotions)
const getOpqCategories = (item: ShlRecord) => {
  const allCategories = [
    {
      id: 'relationship',
      title: 'Relationship with People',
      subtitle: 'Gaya berinteraksi, mempengaruhi, dan berempati terhadap orang lain',
      icon: 'tabler-users',
      themeColor: '#4f46e5',
      dimCount: '3 Sub Category',
      subgroups: [
        {
          name: 'Influence',
          labelIndo: 'Mempengaruhi Orang Lain',
          color: '#4f46e5',
          items: [
            { label: 'Persuasive (Mempengaruhi)', val: item.opq_persuasive },
            { label: 'Controlling (Mengendalikan)', val: item.opq_controlling },
            { label: 'Outspoken (Terbuka/Tegas)', val: item.opq_outspoken },
            { label: 'Independent Minded (Mandiri Berpikir)', val: item.opq_independent_minded },
          ],
        },
        {
          name: 'Sociability',
          labelIndo: 'Sosialisasi & Keramahan',
          color: '#0284c7',
          items: [
            { label: 'Outgoing (Ramah/Supel)', val: item.opq_outgoing },
            { label: 'Affiliative (Mudah Bergabung)', val: item.opq_affiliative },
            { label: 'Socially Confident (Percaya Diri)', val: item.opq_socially_confident },
          ],
        },
        {
          name: 'Empathy',
          labelIndo: 'Empati & Kepedulian',
          color: '#059669',
          items: [
            { label: 'Modest (Rendah Hati)', val: item.opq_modest },
            { label: 'Democratic (Demokratis)', val: item.opq_democratic },
            { label: 'Caring (Peduli Sesama)', val: item.opq_caring },
          ],
        },
      ],
    },
    {
      id: 'thinking',
      title: 'Thinking Style',
      subtitle: 'Pendekatan analisis masalah, daya cipta, inovasi, dan struktur kerja',
      icon: 'tabler-bulb',
      themeColor: '#7c3aed',
      dimCount: '3 Sub Category',
      subgroups: [
        {
          name: 'Analysis',
          labelIndo: 'Kemampuan Analisis Data & Perilaku',
          color: '#d97706',
          items: [
            { label: 'Data Rational (Rasional Data)', val: item.opq_data_rational },
            { label: 'Evaluative (Kritis/Evaluatif)', val: item.opq_evaluative },
            { label: 'Behavioural (Memahami Perilaku)', val: item.opq_behavioural },
          ],
        },
        {
          name: 'Creativity & Change',
          labelIndo: 'Kreativitas & Daya Adaptasi',
          color: '#8b5cf6',
          items: [
            { label: 'Conventional (Konvensional)', val: item.opq_conventional },
            { label: 'Conceptual (Konseptual)', val: item.opq_conceptual },
            { label: 'Innovative (Inovatif)', val: item.opq_innovative },
            { label: 'Variety Seeking (Menyukai Variasi)', val: item.opq_variety_seeking },
            { label: 'Adaptable (Mudah Beradaptasi)', val: item.opq_adaptable },
          ],
        },
        {
          name: 'Structure',
          labelIndo: 'Keteraturan, Detail & Kepatuhan Aturan',
          color: '#0891b2',
          items: [
            { label: 'Forward Thinking (Visioner)', val: item.opq_forward_thinking },
            { label: 'Detail Conscious (Teliti pada Detail)', val: item.opq_detail_conscious },
            { label: 'Conscientious (Bersungguh-sungguh)', val: item.opq_conscientious },
            { label: 'Rule Following (Patuhi Aturan)', val: item.opq_rule_following },
          ],
        },
      ],
    },
    {
      id: 'feelings',
      title: 'Feelings and Emotions',
      subtitle: 'Ketahanan emosi di bawah tekanan, optimisme, dan daya dorong berprestasi',
      icon: 'tabler-heart-rate-monitor',
      themeColor: '#e11d48',
      dimCount: '2 Sub Category',
      subgroups: [
        {
          name: 'Emotion',
          labelIndo: 'Ketenangan & Pengendalian Emosi',
          color: '#dc2626',
          items: [
            { label: 'Relaxed (Rileks/Tenang)', val: item.opq_relaxed },
            { label: 'Worrying (Kecemasan)', val: item.opq_worrying },
            { label: 'Tough Minded (Tahan Tekanan)', val: item.opq_tough_minded },
            { label: 'Optimistic (Optimis)', val: item.opq_optimistic },
            { label: 'Trusting (Percaya Orang Lain)', val: item.opq_trusting },
            { label: 'Emotionally Controlled (Kontrol Emosi)', val: item.opq_emotionally_controlled },
          ],
        },
        {
          name: 'Dynamism',
          labelIndo: 'Daya Juang & Kecepatan Keputusan',
          color: '#db2777',
          items: [
            { label: 'Vigorous (Penuh Energi)', val: item.opq_vigorous },
            { label: 'Competitive (Kompetitif)', val: item.opq_competitive },
            { label: 'Achieving (Berorientasi Prestasi)', val: item.opq_achieving },
            { label: 'Decisive (Tegas Mengambil Keputusan)', val: item.opq_decisive },
          ],
        },
      ],
    },
  ]

  if (selectedOpqCategory.value === 'ALL') {
    return allCategories
  }
  return allCategories.filter(c => c.id === selectedOpqCategory.value)
}

// Helpers
const openDetail = (item: ShlRecord) => {
  selectedDetail.value = item
  activeTab.value = 'competency'
  selectedOpqCategory.value = 'ALL'
  isDetailOpen.value = true
}

const openAddModal = () => {
  isEditing.value = false
  Object.assign(formItem, {
    id: undefined,
    tahun: selectedYear.value !== 'ALL' ? Number(selectedYear.value) : new Date().getFullYear(),
    tanggal: new Date().toISOString().substring(0, 10),
    nama_pegawai: '',
    nip: '',
    kemampuan_verbal_raw_score: 15,
    kemampuan_verbal_akurasi: 60,
    kemampuan_verbal_percentile: 50,
    kemampuan_numerikal_raw_score: 8,
    kemampuan_numerikal_akurasi: 50,
    kemampuan_numerikal_percentile: 50,
  })
  isFormOpen.value = true
}

const openEditModal = (item: ShlRecord) => {
  isEditing.value = true
  Object.assign(formItem, JSON.parse(JSON.stringify(item)))
  if (formItem.tanggal && formItem.tanggal.includes('T')) {
    formItem.tanggal = formItem.tanggal.split('T')[0]
  }
  isFormOpen.value = true
}

const saveForm = async () => {
  if (!formItem.nama_pegawai || !formItem.tahun || !formItem.tanggal) {
    showToast('Harap isi Nama Pegawai, Tahun, dan Tanggal Asesmen', 'warning')
    return
  }

  isSaving.value = true
  try {
    const url = isEditing.value ? `${API_BASE}/api/shl/update` : `${API_BASE}/api/shl/create`
    const method = isEditing.value ? 'PUT' : 'POST'

    const res = await fetch(url, {
      method,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(formItem),
    })

    const json = await res.json()
    if (json.success) {
      showToast(isEditing.value ? 'Berhasil memperbarui data SHL' : 'Berhasil menambahkan data SHL', 'success')
      isFormOpen.value = false
      fetchData()
    } else {
      showToast(json.message || 'Gagal menyimpan data', 'error')
    }
  } catch (err) {
    showToast('Terjadi kesalahan koneksi', 'error')
  } finally {
    isSaving.value = false
  }
}

const confirmDelete = (item: ShlRecord) => {
  itemToDelete.value = item
  isDeleteOpen.value = true
}

const executeDelete = async () => {
  if (!itemToDelete.value) return
  isDeleting.value = true
  try {
    const res = await fetch(`${API_BASE}/api/shl/delete?id=${itemToDelete.value.id}`, { method: 'DELETE' })
    const json = await res.json()
    if (json.success) {
      showToast('Data SHL berhasil dihapus', 'success')
      isDeleteOpen.value = false
      fetchData()
    } else {
      showToast(json.message || 'Gagal menghapus data', 'error')
    }
  } catch (err) {
    showToast('Terjadi kesalahan koneksi', 'error')
  } finally {
    isDeleting.value = false
  }
}

const getPercentileColor = (pct?: number) => {
  if (pct == null) return 'grey'
  if (pct >= 70) return 'success'
  if (pct >= 40) return 'primary'
  return 'warning'
}

watch([selectedYear, searchQuery, currentPage], () => {
  fetchData()
})

onMounted(() => {
  fetchYears()
  fetchData()
})
</script>

<template>
  <div class="shl-page-container">
    <!-- Header Banner -->
    <VCard class="mb-6 elevation-2 rounded-xl header-card">
      <div class="d-flex flex-wrap align-center justify-space-between pa-6">
        <div>
          <div class="d-flex align-center gap-3 mb-1">
            <VAvatar color="primary" variant="tonal" size="44" class="rounded-lg">
              <VIcon icon="tabler-certificate" size="26" color="primary" />
            </VAvatar>
            <div>
              <h1 class="text-h4 font-weight-bold mb-0">Asesmen Kompetensi SHL</h1>
              <p class="text-subtitle-2 text-medium-emphasis mb-0">
                Pusat Data Hasil Asesmen Pegawai: OPQ Personality, UCF Competency Framework & Cognitive Ability
              </p>
            </div>
          </div>
        </div>
        <div class="d-flex align-center gap-3">
          <VBtn color="primary" prepend-icon="tabler-plus" class="rounded-lg" @click="openAddModal">
            Tambah Asesmen
          </VBtn>
          <VBtn variant="tonal" color="secondary" prepend-icon="tabler-refresh" :loading="isLoading" @click="fetchData">
            Refresh
          </VBtn>
        </div>
      </div>
    </VCard>

    <!-- KPI Summary Row -->
    <VRow class="mb-6">
      <VCol cols="12" sm="6" md="3">
        <VCard class="pa-4 rounded-xl elevation-1 metric-card border-l-4 border-l-primary">
          <div class="d-flex justify-space-between align-center mb-1">
            <span class="text-caption text-medium-emphasis font-weight-bold text-uppercase">Total Terasesmen</span>
            <VIcon icon="tabler-users" size="22" color="primary" />
          </div>
          <div class="text-h4 font-weight-bold text-primary">{{ summaryStats.total }}</div>
          <div class="text-caption text-medium-emphasis mt-1">Data Asesmen Terdaftar</div>
        </VCard>
      </VCol>

      <VCol cols="12" sm="6" md="3">
        <VCard class="pa-4 rounded-xl elevation-1 metric-card border-l-4 border-l-info">
          <div class="d-flex justify-space-between align-center mb-1">
            <span class="text-caption text-medium-emphasis font-weight-bold text-uppercase">Rata-Rata Verbal</span>
            <VIcon icon="tabler-vocabulary" size="22" color="info" />
          </div>
          <div class="text-h4 font-weight-bold text-info">{{ summaryStats.avgVerbal }}%</div>
          <div class="text-caption text-medium-emphasis mt-1">Percentile Rank Kemampuan Verbal</div>
        </VCard>
      </VCol>

      <VCol cols="12" sm="6" md="3">
        <VCard class="pa-4 rounded-xl elevation-1 metric-card border-l-4 border-l-success">
          <div class="d-flex justify-space-between align-center mb-1">
            <span class="text-caption text-medium-emphasis font-weight-bold text-uppercase">Rata-Rata Numerikal</span>
            <VIcon icon="tabler-math-symbols" size="22" color="success" />
          </div>
          <div class="text-h4 font-weight-bold text-success">{{ summaryStats.avgNum }}%</div>
          <div class="text-caption text-medium-emphasis mt-1">Percentile Rank Numerikal</div>
        </VCard>
      </VCol>

      <VCol cols="12" sm="6" md="3">
        <VCard class="pa-4 rounded-xl elevation-1 metric-card border-l-4 border-l-purple">
          <div class="d-flex justify-space-between align-center mb-1">
            <span class="text-caption text-medium-emphasis font-weight-bold text-uppercase">Konsistensi OPQ</span>
            <VIcon icon="tabler-chart-dots" size="22" color="purple" />
          </div>
          <div class="text-h4 font-weight-bold text-purple">{{ summaryStats.avgConsistency }} / 10</div>
          <div class="text-caption text-medium-emphasis mt-1">Rata-Rata Indeks Konsistensi</div>
        </VCard>
      </VCol>
    </VRow>

    <!-- Filters & Main Table -->
    <VCard class="rounded-xl elevation-2">
      <!-- Filter Bar -->
      <div class="pa-4 border-b d-flex flex-wrap align-center justify-space-between gap-4">
        <div class="d-flex align-center gap-3 flex-wrap flex-grow-1">
          <!-- Year Selector -->
          <div style="min-width: 160px;">
            <VSelect
              v-model="selectedYear"
              :items="yearList"
              label="Tahun Asesmen"
              density="compact"
              variant="outlined"
              hide-details
              prepend-inner-icon="tabler-calendar"
            />
          </div>

          <!-- Search Input -->
          <div style="min-width: 280px;" class="flex-grow-1">
            <VTextField
              v-model="searchQuery"
              placeholder="Cari nama pegawai atau NIP..."
              density="compact"
              variant="outlined"
              hide-details
              clearable
              prepend-inner-icon="tabler-search"
            />
          </div>
        </div>

        <div class="text-caption text-medium-emphasis">
          Menampilkan <strong>{{ listData.length }}</strong> dari <strong>{{ totalEntries }}</strong> data
        </div>
      </div>

      <!-- Table -->
      <VTable hover class="shl-table">
        <thead>
          <tr>
            <th class="font-weight-bold text-uppercase text-caption">No</th>
            <th class="font-weight-bold text-uppercase text-caption">Pegawai</th>
            <th class="font-weight-bold text-uppercase text-caption">Tahun / Tanggal</th>
            <th class="font-weight-bold text-uppercase text-caption">Kemampuan Verbal</th>
            <th class="font-weight-bold text-uppercase text-caption">Kemampuan Numerikal</th>
            <th class="font-weight-bold text-uppercase text-caption">Konsistensi OPQ</th>
            <th class="font-weight-bold text-uppercase text-caption text-center">Aksi</th>
          </tr>
        </thead>
        <tbody>
          <tr v-if="isLoading">
            <td colspan="7" class="text-center py-6">
              <VProgressCircular indeterminate color="primary" />
              <div class="text-caption text-medium-emphasis mt-2">Memuat data asesmen SHL...</div>
            </td>
          </tr>
          <tr v-else-if="listData.length === 0">
            <td colspan="7" class="text-center py-6 text-medium-emphasis">
              <VIcon icon="tabler-folder-off" size="32" class="mb-2" />
              <div>Tidak ada data asesmen SHL yang cocok.</div>
            </td>
          </tr>
          <tr v-for="(item, idx) in listData" :key="item.id">
            <td class="text-caption text-medium-emphasis">
              {{ (currentPage - 1) * itemsPerPage + idx + 1 }}
            </td>
            <td>
              <div class="font-weight-bold text-body-2">{{ item.nama_pegawai }}</div>
              <div class="text-caption text-medium-emphasis">NIP: {{ item.nip || '-' }}</div>
            </td>
            <td>
              <VChip size="small" color="primary" variant="tonal" class="font-weight-bold mb-1">
                {{ item.tahun }}
              </VChip>
              <div class="text-caption text-medium-emphasis">
                {{ item.tanggal ? item.tanggal.split('T')[0] : '-' }}
              </div>
            </td>
            <td>
              <div class="d-flex align-center gap-2">
                <VChip size="small" :color="getPercentileColor(item.kemampuan_verbal_percentile)" variant="flat" class="font-weight-bold">
                  {{ item.kemampuan_verbal_percentile != null ? item.kemampuan_verbal_percentile + ' %ile' : '-' }}
                </VChip>
                <span class="text-caption text-medium-emphasis">
                  (Skor: {{ item.kemampuan_verbal_raw_score ?? '-' }}, Akurasi: {{ item.kemampuan_verbal_akurasi ?? '-' }}%)
                </span>
              </div>
            </td>
            <td>
              <div class="d-flex align-center gap-2">
                <VChip size="small" :color="getPercentileColor(item.kemampuan_numerikal_percentile)" variant="flat" class="font-weight-bold">
                  {{ item.kemampuan_numerikal_percentile != null ? item.kemampuan_numerikal_percentile + ' %ile' : '-' }}
                </VChip>
                <span class="text-caption text-medium-emphasis">
                  (Skor: {{ item.kemampuan_numerikal_raw_score ?? '-' }}, Akurasi: {{ item.kemampuan_numerikal_akurasi ?? '-' }}%)
                </span>
              </div>
            </td>
            <td>
              <VChip
                size="small"
                :color="(item.opq_consistency ?? 0) >= 7 ? 'purple' : 'default'"
                variant="tonal"
                class="font-weight-bold"
              >
                {{ item.opq_consistency ?? '-' }} / 10
              </VChip>
            </td>
            <td class="text-center">
              <div class="d-flex align-center justify-center gap-1">
                <VBtn size="small" color="primary" variant="tonal" prepend-icon="tabler-report" @click="openDetail(item)">
                  Detail Laporan
                </VBtn>
                <VBtn size="small" icon="tabler-pencil" variant="text" color="default" @click="openEditModal(item)" />
                <VBtn size="small" icon="tabler-trash" variant="text" color="error" @click="confirmDelete(item)" />
              </div>
            </td>
          </tr>
        </tbody>
      </VTable>

      <!-- Pagination -->
      <div v-if="totalPages > 1" class="d-flex justify-center pa-4 border-t">
        <VPagination v-model="currentPage" :length="totalPages" total-visible="7" density="comfortable" />
      </div>
    </VCard>

    <!-- Modal Detail Laporan Lengkap SHL -->
    <VDialog v-model="isDetailOpen" max-width="950px" scrollable>
      <VCard class="rounded-xl overflow-hidden" v-if="selectedDetail">
        <VCardTitle class="pa-5 bg-primary text-white d-flex align-center justify-space-between">
          <div>
            <div class="text-h6 font-weight-bold text-white mb-0">
              Laporan Asesmen SHL: {{ selectedDetail.nama_pegawai }}
            </div>
            <div class="text-caption text-white opacity-80">
              Tahun: {{ selectedDetail.tahun }} | Tanggal Asesmen: {{ selectedDetail.tanggal ? selectedDetail.tanggal.split('T')[0] : '-' }} | NIP: {{ selectedDetail.nip || '-' }}
            </div>
          </div>
          <VBtn icon="tabler-x" variant="text" color="white" @click="isDetailOpen = false" />
        </VCardTitle>

        <!-- Tabs Navigation -->
        <div class="bg-grey-lighten-4 px-4 pt-2 border-b">
          <VTabs v-model="activeTab" color="primary" density="comfortable">
            <VTab value="competency" class="font-weight-bold">
              <VIcon icon="tabler-award" class="mr-2" size="18" />
              Kompetensi Perilaku (UCF)
            </VTab>
            <VTab value="cognitive" class="font-weight-bold">
              <VIcon icon="tabler-brain" class="mr-2" size="18" />
              Kemampuan Kognitif
            </VTab>
            <VTab value="opq" class="font-weight-bold">
              <VIcon icon="tabler-user-check" class="mr-2" size="18" />
              Gaya Kerja & OPQ Profile
            </VTab>
          </VTabs>
        </div>

        <VCardText class="pa-6" style="max-height: 600px;">
          <!-- Tab 1: Kompetensi Perilaku -->
          <div v-if="activeTab === 'competency'">
            <div class="mb-4 d-flex justify-space-between align-center">
              <div>
                <h3 class="text-h6 font-weight-bold mb-0">Evaluasi Standar vs Aktual Kompetensi</h3>
                <p class="text-caption text-medium-emphasis mb-0">
                  {{ selectedDetail.tahun >= 2022 ? 'Model Standar Kompetensi SMF (11 Kompetensi Inti & Manajerial)' : 'Model Standar Kompetensi Lama' }}
                </p>
              </div>
            </div>

            <VTable density="compact" class="border rounded-lg">
              <thead class="bg-grey-lighten-4">
                <tr>
                  <th class="font-weight-bold">Nama Kompetensi</th>
                  <th class="font-weight-bold text-center">Standar</th>
                  <th class="font-weight-bold text-center">Rating Aktual</th>
                  <th class="font-weight-bold text-center">Gap</th>
                  <th class="font-weight-bold text-center">Status Pemenuhan</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="c in getCompetencies(selectedDetail)" :key="c.name">
                  <td>
                    <div class="font-weight-bold">{{ c.name }}</div>
                    <div class="text-caption text-medium-emphasis">{{ c.category }} ({{ c.code }})</div>
                  </td>
                  <td class="text-center font-weight-bold">{{ c.standard ?? '-' }}</td>
                  <td class="text-center font-weight-bold text-primary">{{ c.rating ?? '-' }}</td>
                  <td class="text-center">
                    <span
                      v-if="c.rating != null && c.standard != null"
                      :class="(c.rating - c.standard) < 0 ? 'text-error font-weight-bold' : 'text-success font-weight-bold'"
                    >
                      {{ (c.rating - c.standard) > 0 ? '+' + (c.rating - c.standard) : (c.rating - c.standard) }}
                    </span>
                    <span v-else>-</span>
                  </td>
                  <td class="text-center">
                    <VChip
                      v-if="c.rating != null && c.standard != null"
                      size="small"
                      :color="c.rating >= c.standard ? 'success' : 'warning'"
                      variant="tonal"
                      class="font-weight-bold"
                    >
                      {{ c.rating >= c.standard ? 'Memenuhi Standar' : 'Perlu Pengembangan' }}
                    </VChip>
                    <span v-else class="text-medium-emphasis">-</span>
                  </td>
                </tr>
              </tbody>
            </VTable>
          </div>

          <!-- Tab 2: Kemampuan Kognitif -->
          <div v-if="activeTab === 'cognitive'">
            <div class="mb-4">
              <h3 class="text-h6 font-weight-bold mb-0">Hasil Tes Kemampuan Kognitif (Verify Ability Test)</h3>
              <p class="text-caption text-medium-emphasis mb-0">Uji daya nalar kritis verbal dan numerikal</p>
            </div>

            <VRow>
              <!-- Verbal -->
              <VCol cols="12" md="6">
                <VCard class="pa-5 rounded-xl border elevation-0 bg-blue-grey-lighten-5">
                  <div class="d-flex align-center gap-3 mb-3">
                    <VAvatar color="info" variant="flat" size="40">
                      <VIcon icon="tabler-vocabulary" color="white" />
                    </VAvatar>
                    <div>
                      <h4 class="font-weight-bold mb-0">Kemampuan Verbal</h4>
                      <span class="text-caption text-medium-emphasis">Pemahaman dan analisis teks tertulis</span>
                    </div>
                  </div>

                  <div class="my-5 text-center">
                    <div class="font-weight-bold text-info" style="font-size: 3.8rem; line-height: 1;">
                      {{ selectedDetail.kemampuan_verbal_percentile ?? '-' }}
                      <span class="text-h5 text-medium-emphasis font-weight-medium ml-1">%ile</span>
                    </div>
                  </div>

                  <VDivider class="my-3" />

                  <div class="d-flex justify-space-between py-1">
                    <span class="text-caption text-medium-emphasis">Raw Score (Jawaban Benar):</span>
                    <span class="font-weight-bold">{{ selectedDetail.kemampuan_verbal_raw_score ?? '-' }}</span>
                  </div>
                  <div class="d-flex justify-space-between py-1">
                    <span class="text-caption text-medium-emphasis">Tingkat Akurasi:</span>
                    <span class="font-weight-bold">{{ selectedDetail.kemampuan_verbal_akurasi ?? '-' }}%</span>
                  </div>
                </VCard>
              </VCol>

              <!-- Numerikal -->
              <VCol cols="12" md="6">
                <VCard class="pa-5 rounded-xl border elevation-0 bg-green-lighten-5">
                  <div class="d-flex align-center gap-3 mb-3">
                    <VAvatar color="success" variant="flat" size="40">
                      <VIcon icon="tabler-math-symbols" color="white" />
                    </VAvatar>
                    <div>
                      <h4 class="font-weight-bold mb-0">Kemampuan Numerikal</h4>
                      <span class="text-caption text-medium-emphasis">Logika perhitungan dan interpretasi data angka</span>
                    </div>
                  </div>

                  <div class="my-5 text-center">
                    <div class="font-weight-bold text-success" style="font-size: 3.8rem; line-height: 1;">
                      {{ selectedDetail.kemampuan_numerikal_percentile ?? '-' }}
                      <span class="text-h5 text-medium-emphasis font-weight-medium ml-1">%ile</span>
                    </div>
                  </div>

                  <VDivider class="my-3" />

                  <div class="d-flex justify-space-between py-1">
                    <span class="text-caption text-medium-emphasis">Raw Score (Jawaban Benar):</span>
                    <span class="font-weight-bold">{{ selectedDetail.kemampuan_numerikal_raw_score ?? '-' }}</span>
                  </div>
                  <div class="d-flex justify-space-between py-1">
                    <span class="text-caption text-medium-emphasis">Tingkat Akurasi:</span>
                    <span class="font-weight-bold">{{ selectedDetail.kemampuan_numerikal_akurasi ?? '-' }}%</span>
                  </div>
                </VCard>
              </VCol>
            </VRow>
          </div>

          <!-- Tab 3: OPQ Personality Profile -->
          <div v-if="activeTab === 'opq'">
            <!-- Header OPQ & Konsistensi -->
            <div class="mb-4 d-flex flex-wrap justify-space-between align-center gap-3">
              <div>
                <h3 class="text-h6 font-weight-bold mb-0">OPQ32r - Profil Gaya Kerja & Kepribadian</h3>
                <p class="text-caption text-medium-emphasis mb-0">
                  Dikelompokkan ke dalam 3 Kategori Utama (Sten Score 1 - 10)
                </p>
              </div>
              <VChip color="purple" variant="flat" class="font-weight-bold" prepend-icon="tabler-shield-check">
                Indeks Konsistensi: {{ selectedDetail.opq_consistency ?? '-' }} / 10
              </VChip>
            </div>

            <!-- Category Filter Pills -->
            <div class="d-flex flex-wrap gap-2 mb-6">
              <VBtn
                size="small"
                :variant="selectedOpqCategory === 'ALL' ? 'elevated' : 'outlined'"
                :color="selectedOpqCategory === 'ALL' ? 'primary' : 'default'"
                prepend-icon="tabler-layout-grid"
                @click="selectedOpqCategory = 'ALL'"
              >
                Semua Kategori (8 Sub Category)
              </VBtn>
              <VBtn
                size="small"
                :variant="selectedOpqCategory === 'relationship' ? 'elevated' : 'outlined'"
                color="indigo"
                prepend-icon="tabler-users"
                @click="selectedOpqCategory = 'relationship'"
              >
                Relationship with People
              </VBtn>
              <VBtn
                size="small"
                :variant="selectedOpqCategory === 'thinking' ? 'elevated' : 'outlined'"
                color="purple"
                prepend-icon="tabler-bulb"
                @click="selectedOpqCategory = 'thinking'"
              >
                Thinking Style
              </VBtn>
              <VBtn
                size="small"
                :variant="selectedOpqCategory === 'feelings' ? 'elevated' : 'outlined'"
                color="error"
                prepend-icon="tabler-heart-rate-monitor"
                @click="selectedOpqCategory = 'feelings'"
              >
                Feelings and Emotions
              </VBtn>
            </div>

            <!-- Categories Container -->
            <div class="d-flex flex-column gap-6">
              <VCard
                v-for="cat in getOpqCategories(selectedDetail)"
                :key="cat.id"
                class="rounded-xl border pa-5 elevation-0"
                :style="{ borderTop: `4px solid ${cat.themeColor} !important` }"
              >
                <!-- Category Header -->
                <div class="d-flex align-center justify-space-between mb-4 pb-3 border-b">
                  <div class="d-flex align-center gap-3">
                    <VAvatar :color="cat.themeColor" variant="tonal" size="42" class="rounded-lg">
                      <VIcon :icon="cat.icon" :color="cat.themeColor" size="24" />
                    </VAvatar>
                    <div>
                      <h4 class="text-h6 font-weight-bold mb-0" :style="{ color: cat.themeColor }">
                        {{ cat.title }}
                      </h4>
                      <p class="text-caption text-medium-emphasis mb-0">{{ cat.subtitle }}</p>
                    </div>
                  </div>
                  <VChip size="small" variant="tonal" :style="{ color: cat.themeColor }" class="font-weight-bold">
                    {{ cat.dimCount }}
                  </VChip>
                </div>

                <!-- Subgroups Grid -->
                <VRow>
                  <VCol
                    v-for="sub in cat.subgroups"
                    :key="sub.name"
                    cols="12"
                    :md="cat.subgroups.length === 2 ? 6 : 4"
                  >
                    <VCard class="pa-4 rounded-xl border elevation-0 bg-grey-lighten-5 h-100">
                      <div class="d-flex align-center justify-space-between mb-3">
                        <div class="text-subtitle-2 font-weight-bold" :style="{ color: sub.color }">
                          {{ sub.name }}
                        </div>
                      </div>
                      <div class="text-caption text-medium-emphasis mb-3" style="font-size: 0.75rem;">
                        {{ sub.labelIndo }}
                      </div>

                      <!-- Dimension Items -->
                      <div v-for="dim in sub.items" :key="dim.label" class="mb-3">
                        <div class="d-flex justify-space-between align-center mb-1">
                          <span class="text-caption font-weight-medium">{{ dim.label }}</span>
                          <span class="text-caption font-weight-bold" :style="{ color: sub.color }">
                            {{ dim.val ?? '-' }} / 10
                          </span>
                        </div>
                        <VProgressLinear
                          :model-value="(dim.val ?? 0) * 10"
                          :color="sub.color"
                          height="7"
                          rounded
                        />
                      </div>
                    </VCard>
                  </VCol>
                </VRow>
              </VCard>
            </div>
          </div>
        </VCardText>

        <VCardActions class="pa-4 bg-grey-lighten-4 border-t d-flex justify-end">
          <VBtn variant="tonal" color="default" @click="isDetailOpen = false">Tutup</VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- Modal Form Tambah / Edit -->
    <VDialog v-model="isFormOpen" max-width="650px">
      <VCard class="rounded-xl">
        <VCardTitle class="pa-5 border-b font-weight-bold">
          {{ isEditing ? 'Edit Data Asesmen SHL' : 'Tambah Data Asesmen SHL Baru' }}
        </VCardTitle>
        <VCardText class="pa-5">
          <VRow>
            <VCol cols="12" sm="6">
              <VTextField v-model="formItem.nama_pegawai" label="Nama Pegawai *" variant="outlined" density="compact" />
            </VCol>
            <VCol cols="12" sm="6">
              <VTextField v-model="formItem.nip" label="NIP" variant="outlined" density="compact" />
            </VCol>
            <VCol cols="12" sm="6">
              <VTextField v-model.number="formItem.tahun" label="Tahun Asesmen *" type="number" variant="outlined" density="compact" />
            </VCol>
            <VCol cols="12" sm="6">
              <VTextField v-model="formItem.tanggal" label="Tanggal Asesmen *" type="date" variant="outlined" density="compact" />
            </VCol>

            <VCol cols="12">
              <VDivider class="my-2" />
              <div class="text-subtitle-2 font-weight-bold mb-2 text-primary">Skor Kemampuan Kognitif</div>
            </VCol>

            <VCol cols="12" sm="4">
              <VTextField v-model.number="formItem.kemampuan_verbal_raw_score" label="Verbal Raw Score" type="number" variant="outlined" density="compact" />
            </VCol>
            <VCol cols="12" sm="4">
              <VTextField v-model.number="formItem.kemampuan_verbal_akurasi" label="Verbal Akurasi (%)" type="number" variant="outlined" density="compact" />
            </VCol>
            <VCol cols="12" sm="4">
              <VTextField v-model.number="formItem.kemampuan_verbal_percentile" label="Verbal Percentile" type="number" variant="outlined" density="compact" />
            </VCol>

            <VCol cols="12" sm="4">
              <VTextField v-model.number="formItem.kemampuan_numerikal_raw_score" label="Numerikal Raw Score" type="number" variant="outlined" density="compact" />
            </VCol>
            <VCol cols="12" sm="4">
              <VTextField v-model.number="formItem.kemampuan_numerikal_akurasi" label="Numerikal Akurasi (%)" type="number" variant="outlined" density="compact" />
            </VCol>
            <VCol cols="12" sm="4">
              <VTextField v-model.number="formItem.kemampuan_numerikal_percentile" label="Numerikal Percentile" type="number" variant="outlined" density="compact" />
            </VCol>

            <VCol cols="12">
              <VDivider class="my-2" />
              <div class="text-subtitle-2 font-weight-bold mb-2 text-primary">OPQ & Konsistensi</div>
            </VCol>
            <VCol cols="12" sm="6">
              <VTextField v-model.number="formItem.opq_consistency" label="Skor Konsistensi (1-10)" type="number" variant="outlined" density="compact" />
            </VCol>
          </VRow>
        </VCardText>
        <VCardActions class="pa-4 border-t d-flex justify-end gap-2">
          <VBtn variant="tonal" color="default" @click="isFormOpen = false">Batal</VBtn>
          <VBtn color="primary" :loading="isSaving" @click="saveForm">Simpan</VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- Modal Konfirmasi Hapus -->
    <VDialog v-model="isDeleteOpen" max-width="450px">
      <VCard class="rounded-xl pa-2">
        <VCardTitle class="font-weight-bold text-error">Hapus Data Asesmen SHL?</VCardTitle>
        <VCardText>
          Apakah Anda yakin ingin menghapus data asesmen untuk <strong>{{ itemToDelete?.nama_pegawai }}</strong> (Tahun {{ itemToDelete?.tahun }})? Tindakan ini tidak dapat dibatalkan.
        </VCardText>
        <VCardActions class="d-flex justify-end gap-2">
          <VBtn variant="tonal" color="default" @click="isDeleteOpen = false">Batal</VBtn>
          <VBtn color="error" :loading="isDeleting" @click="executeDelete">Hapus</VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- Snackbar -->
    <VSnackbar v-model="snackbar.show" :color="snackbar.color" timeout="3000" location="top right">
      {{ snackbar.message }}
    </VSnackbar>
  </div>
</template>

<style scoped>
.shl-page-container {
  padding: 1.5rem;
}

.header-card {
  background: linear-gradient(135deg, #ffffff 0%, #f8fafc 100%);
  border: 1px solid rgba(0, 0, 0, 0.05);
}

.metric-card {
  transition: transform 0.2s ease, box-shadow 0.2s ease;
}

.metric-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08) !important;
}

.border-l-4 {
  border-left-width: 4px !important;
  border-left-style: solid !important;
}

.border-l-primary { border-left-color: rgb(var(--v-theme-primary)) !important; }
.border-l-info { border-left-color: rgb(var(--v-theme-info)) !important; }
.border-l-success { border-left-color: rgb(var(--v-theme-success)) !important; }
.border-l-purple { border-left-color: #8b5cf6 !important; }

.shl-table th {
  white-space: nowrap;
  background-color: #f8fafc;
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
