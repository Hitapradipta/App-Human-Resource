<script setup lang="ts">
import { useUserScope } from '@/composables/useUserScope'
// Realisasi & Training – Master Data (CRUD table) + Dashboard view
import { computed, onMounted, reactive, ref, watch } from 'vue'
import { useRoute } from 'vue-router'

const API_BASE = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8088'

interface RealisasiItem {
  id: number
  nomor_induk_pegawai: string
  nama_karyawan: string
  fungsi_kerja: string
  jabatan: string
  unit_kerja: string
  judul_pelatihan: string
  mulai: string | null
  selesai: string | null
  metode: string
  penyelenggara: string
  jenis_pelatihan: string
  kompetensi_utama: string
  kode_fungsi_kerja: string
  cluster_kompetensi: string
  kehadiran: string
  biaya_akomodasi: number
  biaya_konsumsi: number
  biaya_transportasi: number
  uang_saku: number
  biaya_training: number
  biaya_lainlain: number
  total: number
  tahun_anggaran: number
  jenis_kelamin: string
  direktorat: string
  pre_test: number
  post_test: number
  lulus_tidak_lulus: string
  nilai_evaluasi_pelaksanaan: number
  status_pelatihan: string
  status_pembayaran: string
  jam_mulai: string
  jam_selesai: string
  jumlah_hari: number
  durasi_jam: number
  arahan_direksi: string
  nip: string
}

interface Summary {
  total_peserta: number
  total_realisasi: number
  total_biaya_trainer: number
  total_biaya_konsumsi: number
  total_biaya_akomodasi: number
  total_uang_saku: number
  total_biaya_transportasi: number
  total_biaya_lainlain: number
  rata_rata_biaya: number
  avg_post_test: number
  avg_evaluasi: number
}

// ── View mode ──────────────────────────────────────────────────────────────────
const props = defineProps<{ forcedView?: 'dashboard' | 'masterdata' }>()
const route = useRoute()
const viewMode = ref<'dashboard' | 'masterdata'>(
  props.forcedView || ((route.query.view as string) === 'masterdata' ? 'masterdata' : 'dashboard'),
)
// Sync when nav query changes
watch(() => route.query.view, (v) => {
  viewMode.value = v === 'masterdata' ? 'masterdata' : 'dashboard'
})

// ── Filters ───────────────────────────────────────────────────────────────────
const selectedYear = ref<string>('ALL')
const yearList = ref<string[]>(['ALL'])
const searchQuery = ref('')
const selectedUnitKerja = ref('ALL')
const selectedJenisPelatihan = ref('ALL')

// ── State ─────────────────────────────────────────────────────────────────────
const listData = ref<RealisasiItem[]>([])
const allDashboardData = ref<RealisasiItem[]>([])
const dashboardTab = ref<'ringkasan' | 'realisasi' | 'detail_pelatihan' | 'detail_sertifikasi'>('ringkasan')
const pelatihanBreakdownModal = ref(false)
const realisasiYear = ref('ALL')
const pelatihanSearch = ref('')
const pelatihanYear = ref('ALL')
const pelatihanStatus = ref('ALL')
const sertifikasiSearch = ref('')
const sertifikasiYear = ref('ALL')
const sertifikasiStatus = ref('ALL')
const activeHighlights = reactive<{ gender: string | null; jenis: string | null; unit: string | null; judul: string | null }>({
  gender: null,
  jenis: null,
  unit: null,
  judul: null,
})
const dashYear = ref('ALL')
const hasActiveHighlights = computed(() =>
  Boolean(activeHighlights.gender || activeHighlights.jenis || activeHighlights.unit || activeHighlights.judul || dashYear.value !== 'ALL'),
)
const clearHighlights = () => {
  activeHighlights.gender = null
  activeHighlights.jenis = null
  activeHighlights.unit = null
  activeHighlights.judul = null
  dashYear.value = 'ALL'
}
const toggleHighlight = (type: 'jenis' | 'unit' | 'judul' | 'gender', value: string) => {
  activeHighlights[type] = activeHighlights[type] === value ? null : value
}
const summary = ref<Summary | null>(null)
const isLoading = ref(false)
const totalEntries = ref(0)
const totalPages = ref(1)
const currentPage = ref(1)
const itemsPerPage = ref(20)

// ── Snackbar ──────────────────────────────────────────────────────────────────
const snackbar = ref({ show: false, message: '', color: 'success' })
const showToast = (message: string, color: 'success' | 'error' | 'warning' = 'success') => {
  snackbar.value = { show: true, message, color }
}

// ── Dialog ────────────────────────────────────────────────────────────────────
const isModalVisible = ref(false)
const isEditing = ref(false)
const isSaving = ref(false)
const editingId = ref<number | null>(null)
const deleteDialog = ref(false)
const isDeleting = ref(false)
const itemToDelete = ref<RealisasiItem | null>(null)

const emptyForm = () => ({
  nomor_induk_pegawai: '',
  nama_karyawan: '',
  fungsi_kerja: '',
  jabatan: '',
  unit_kerja: '',
  judul_pelatihan: '',
  mulai: '',
  selesai: '',
  metode: '',
  penyelenggara: '',
  jenis_pelatihan: '',
  kompetensi_utama: '',
  kode_fungsi_kerja: '',
  cluster_kompetensi: '',
  kehadiran: 'Hadir',
  biaya_akomodasi: 0,
  biaya_konsumsi: 0,
  biaya_transportasi: 0,
  uang_saku: 0,
  biaya_training: 0,
  biaya_lainlain: 0,
  total: 0,
  tahun_anggaran: new Date().getFullYear(),
  jenis_kelamin: 'Laki-Laki',
  direktorat: '',
  pre_test: 0,
  post_test: 0,
  lulus_tidak_lulus: 'Lulus',
  nilai_evaluasi_pelaksanaan: 0,
  status_pelatihan: 'Done',
  status_pembayaran: 'Done',
  jam_mulai: '08:00',
  jam_selesai: '17:00',
  jumlah_hari: 1,
  durasi_jam: 0,
  arahan_direksi: '',
  nip: '',
})

const formData = reactive(emptyForm())

// ── Computed filter options ────────────────────────────────────────────────────
const unitKerjaOptions = computed(() => {
  const all = ['ALL', ...new Set(listData.value.map(x => x.unit_kerja).filter(Boolean))]
  return all
})
const jenisPelatihanOptions = computed(() => {
  const defaults = ['In House', 'Public Course', 'Sertifikasi', 'Sertifikasi Mandatory', 'Beasiswa', 'Keanggotaan']
  const fromData = listData.value.map(x => x.jenis_pelatihan).filter(Boolean)
  return ['ALL', ...new Set([...defaults, ...fromData])]
})

const getJenisPelatihanColor = (jenis: string) => {
  const key = (jenis || '').toLowerCase().trim()
  if (key === 'in house') return 'primary'
  if (key === 'public course') return 'info'
  if (key === 'sertifikasi mandatory') return '#E91E63'
  if (key === 'sertifikasi') return '#3F51B5'
  if (key === 'beasiswa') return '#7C4DFF'
  if (key === 'keanggotaan') return '#009688'
  return '#00ACC1'
}

// ── Format helpers ─────────────────────────────────────────────────────────────
const formatRp = (val: number) => {
  if (!val) return 'Rp0'
  return 'Rp' + val.toLocaleString('id-ID')
}
const formatDate = (val: string | null) => {
  if (!val) return '-'
  return val.split('T')[0]
}

// ── Fetch data ────────────────────────────────────────────────────────────────
const fetchYears = async () => {
  try {
    const res = await fetch(`${API_BASE}/api/realisasi-training/years`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      yearList.value = ['ALL', ...json.data.map(String)]
    }
  }
  catch (err) {
    console.error('Gagal mengambil tahun:', err)
  }
}

const fetchDashboardData = async () => {
  try {
    const params = new URLSearchParams()
    if (selectedYear.value !== 'ALL') params.append('year', selectedYear.value)
    if (searchQuery.value.trim()) params.append('search', searchQuery.value.trim())
    if (selectedUnitKerja.value !== 'ALL') params.append('unit_kerja', selectedUnitKerja.value)
    if (selectedJenisPelatihan.value !== 'ALL') params.append('jenis_pelatihan', selectedJenisPelatihan.value)
    params.append('page', '1')
    params.append('limit', '10000')

    const res = await fetch(`${API_BASE}/api/realisasi-training/list?${params.toString()}`)
    const json = await res.json()
    if (json.success) {
      const { matchesUserNip, isSdmOrAdmin } = useUserScope()
      const rows = json.data?.data || []
      allDashboardData.value = isSdmOrAdmin.value ? rows : rows.filter((r: any) => matchesUserNip(r.nip || r.nomor_induk_pegawai))
    }
  }
  catch (err) {
    console.error('Gagal mengambil data dashboard:', err)
  }
}

const highlightedDashboardData = computed(() => {
  let rows = allDashboardData.value
  if (dashYear.value !== 'ALL')
    rows = rows.filter(r => String(r.tahun_anggaran) === dashYear.value)
  if (activeHighlights.jenis)
    rows = rows.filter(r => (r.jenis_pelatihan || 'Lainnya').trim() === activeHighlights.jenis)
  if (activeHighlights.unit)
    rows = rows.filter(r => (r.unit_kerja || 'Lainnya').trim() === activeHighlights.unit)
  if (activeHighlights.judul)
    rows = rows.filter(r => (r.judul_pelatihan || '').trim() === activeHighlights.judul)
  if (activeHighlights.gender) {
    rows = rows.filter((r) => {
      const jk = (r.jenis_kelamin || '').toLowerCase()
      return activeHighlights.gender === 'Laki-Laki' ? jk.includes('laki') : jk.includes('perempuan')
    })
  }
  return rows
})

const dashboardStats = computed(() => {
  const rows = highlightedDashboardData.value
  const totalPeserta = rows.length
  const uniqueJudul = new Set(rows.map(r => (r.judul_pelatihan || '').trim()).filter(Boolean))
  const totalRealisasi = rows.reduce((s, r) => s + (r.total || 0), 0)
  const totalJam = rows.reduce((s, r) => s + (r.durasi_jam || 0), 0)

  const postTests = rows.map(r => r.post_test).filter(v => v > 0)
  const avgPostTest = postTests.length ? postTests.reduce((a, b) => a + b, 0) / postTests.length : 0

  const evals = rows.map(r => r.nilai_evaluasi_pelaksanaan).filter(v => v > 0)
  const avgEvaluasi = evals.length ? evals.reduce((a, b) => a + b, 0) / evals.length : 0

  let laki = 0
  let perempuan = 0
  let lulus = 0
  let tidakLulus = 0
  let hadir = 0
  let onGoing = 0
  let tidakHadir = 0

  const jenisMap: Record<string, number> = {}
  const judulMap: Record<string, number> = {}
  const unitMap: Record<string, { count: number; budget: number }> = {}

  for (const r of rows) {
    const jk = (r.jenis_kelamin || '').toLowerCase()
    if (jk.includes('laki')) laki++
    else if (jk.includes('perempuan')) perempuan++

    const ll = (r.lulus_tidak_lulus || '').toLowerCase()
    if (ll === 'lulus') lulus++
    else if (ll.includes('tidak')) tidakLulus++

    const kh = (r.kehadiran || '').toLowerCase()
    if (kh === 'hadir') hadir++
    else if (kh.includes('tidak')) tidakHadir++
    else onGoing++

    const jp = (r.jenis_pelatihan || 'Lainnya').trim()
    jenisMap[jp] = (jenisMap[jp] || 0) + 1

    const jdl = (r.judul_pelatihan || '').trim()
    if (jdl) judulMap[jdl] = (judulMap[jdl] || 0) + 1

    const uk = (r.unit_kerja || 'Lainnya').trim()
    if (!unitMap[uk]) unitMap[uk] = { count: 0, budget: 0 }
    unitMap[uk].count++
    unitMap[uk].budget += r.total || 0
  }

  const jenisBreakdown = Object.entries(jenisMap)
    .map(([label, count]) => ({ label, count, color: getJenisPelatihanColor(label) }))
    .sort((a, b) => b.count - a.count)

  const topJudul = Object.entries(judulMap)
    .map(([label, count]) => ({ label, count }))
    .sort((a, b) => b.count - a.count)
    .slice(0, 5)

  const topUnitKerja = Object.entries(unitMap)
    .map(([label, v]) => ({ label, count: v.count, budget: v.budget }))
    .sort((a, b) => b.budget - a.budget)
    .slice(0, 5)

  return {
    totalPeserta,
    totalPelatihan: uniqueJudul.size,
    totalRealisasi,
    totalJam: Number(totalJam.toFixed(1)),
    avgPostTest,
    avgEvaluasi,
    laki,
    perempuan,
    lulus,
    tidakLulus,
    hadir,
    onGoing,
    tidakHadir,
    jenisBreakdown,
    topJudul,
    topUnitKerja,
  }
})

const sertifikasiRows = computed(() =>
  allDashboardData.value.filter((r) => {
    if (!(r.jenis_pelatihan || '').toLowerCase().includes('sertifikasi')) return false
    if (sertifikasiYear.value !== 'ALL' && String(r.tahun_anggaran) !== sertifikasiYear.value) return false
    if (sertifikasiStatus.value !== 'ALL' && r.status_pelatihan !== sertifikasiStatus.value) return false
    if (sertifikasiSearch.value.trim()) {
      const q = sertifikasiSearch.value.toLowerCase().trim()
      if (!r.nama_karyawan?.toLowerCase().includes(q) && !r.judul_pelatihan?.toLowerCase().includes(q)) return false
    }
    return true
  }),
)

const sertifikasiStats = computed(() => {
  const rows = sertifikasiRows.value
  const total = rows.reduce((s, r) => s + (r.total || 0), 0)
  const avg = rows.length ? total / rows.length : 0
  return { count: rows.length, total, avg }
})

const pelatihanRows = computed(() =>
  allDashboardData.value.filter((r) => {
    if ((r.jenis_pelatihan || '').toLowerCase().includes('sertifikasi')) return false
    if (pelatihanYear.value !== 'ALL' && String(r.tahun_anggaran) !== pelatihanYear.value) return false
    if (pelatihanStatus.value !== 'ALL' && r.status_pelatihan !== pelatihanStatus.value) return false
    if (pelatihanSearch.value.trim()) {
      const q = pelatihanSearch.value.toLowerCase().trim()
      if (!r.nama_karyawan?.toLowerCase().includes(q) && !r.judul_pelatihan?.toLowerCase().includes(q)) return false
    }
    return true
  }),
)

const plafonYear = ref('ALL')
const plafonDivisi = ref('ALL')
const plafonDbList = ref<Array<{ id: number; divisi: string; id_divisi: string; plafond: number; tahun_anggaran: number }>>([])

const fetchPlafonData = async () => {
  try {
    const res = await fetch(`${API_BASE}/api/realisasi-training/plafon`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data))
      plafonDbList.value = json.data
  }
  catch (err) {
    console.error('Gagal mengambil data plafon:', err)
  }
}

const isPlafonCategory = (jenis: string) => {
  const jp = (jenis || '').toLowerCase().trim()
  return jp === 'public course' || jp === 'sertifikasi' || jp === 'sertifikasi mandatory'
}

const plafonDivisiList = computed(() => {
  const set = new Set<string>()
  for (const r of allDashboardData.value) {
    if (isPlafonCategory(r.jenis_pelatihan) && r.unit_kerja)
      set.add(r.unit_kerja.trim())
  }
  return ['ALL', ...Array.from(set).sort()]
})

const plafonFilteredRows = computed(() =>
  allDashboardData.value.filter((r) => {
    if (!isPlafonCategory(r.jenis_pelatihan)) return false
    if (plafonYear.value !== 'ALL' && String(r.tahun_anggaran) !== plafonYear.value) return false
    if (plafonDivisi.value !== 'ALL' && (r.unit_kerja || '').trim() !== plafonDivisi.value) return false
    return true
  }),
)

const plafonSummary = computed(() => {
  const realisasi = plafonFilteredRows.value.reduce((s, r) => s + (r.total || 0), 0)
  const totalPlafon = plafonDbList.value
    .filter((p) => {
      if (plafonYear.value !== 'ALL' && String(p.tahun_anggaran) !== plafonYear.value) return false
      if (plafonDivisi.value !== 'ALL' && p.divisi.trim().toLowerCase() !== plafonDivisi.value.trim().toLowerCase()) return false
      return true
    })
    .reduce((s, p) => s + (p.plafond || 0), 0)
  const sisa = totalPlafon - realisasi
  const pct = totalPlafon > 0 ? Math.min(100, Math.max(0, (realisasi / totalPlafon) * 100)) : 0
  return { totalPlafon, realisasi, sisa, pct }
})

const pelatihanBreakdownList = computed(() => {
  const map: Record<string, { judul: string; jenis: string; count: number }> = {}
  for (const r of highlightedDashboardData.value) {
    const jdl = (r.judul_pelatihan || '').trim()
    if (!jdl) continue
    if (!map[jdl]) map[jdl] = { judul: jdl, jenis: r.jenis_pelatihan || '-', count: 0 }
    map[jdl].count++
  }
  return Object.values(map).sort((a, b) => b.count - a.count)
})

const realisasiFilteredRows = computed(() => {
  if (realisasiYear.value === 'ALL') return allDashboardData.value
  return allDashboardData.value.filter(r => String(r.tahun_anggaran) === realisasiYear.value)
})

const realisasiCategoryTotals = computed(() => {
  const rows = realisasiFilteredRows.value
  const pelRows = rows.filter(r => !(r.jenis_pelatihan || '').toLowerCase().includes('sertifikasi'))
  const sertRows = rows.filter(r => (r.jenis_pelatihan || '').toLowerCase().includes('sertifikasi'))
  return {
    trainer: rows.reduce((s, r) => s + (r.biaya_training || 0), 0),
    konsumsi: rows.reduce((s, r) => s + (r.biaya_konsumsi || 0), 0),
    akomodasi: rows.reduce((s, r) => s + (r.biaya_akomodasi || 0), 0),
    uangSaku: rows.reduce((s, r) => s + (r.uang_saku || 0), 0),
    transportasi: rows.reduce((s, r) => s + (r.biaya_transportasi || 0), 0),
    lainlain: rows.reduce((s, r) => s + (r.biaya_lainlain || 0), 0),
    pelatihanCount: pelRows.length,
    pelatihanTotal: pelRows.reduce((s, r) => s + (r.total || 0), 0),
    sertifikasiCount: sertRows.length,
    sertifikasiTotal: sertRows.reduce((s, r) => s + (r.total || 0), 0),
  }
})

const realisasiTopByCategory = computed(() => {
  const rows = realisasiFilteredRows.value
  const topN = (getter: (r: RealisasiItem) => number) => {
    const map: Record<string, number> = {}
    for (const r of rows) {
      const val = getter(r) || 0
      if (val <= 0) continue
      const key = (r.judul_pelatihan || 'Lainnya').trim()
      map[key] = (map[key] || 0) + val
    }
    return Object.entries(map)
      .map(([label, value]) => ({ label, value }))
      .sort((a, b) => b.value - a.value)
      .slice(0, 6)
  }
  return [
    { title: 'Biaya Trainer', color: 'primary', items: topN(r => r.biaya_training) },
    { title: 'Biaya Konsumsi', color: 'info', items: topN(r => r.biaya_konsumsi) },
    { title: 'Biaya Akomodasi', color: '#7C4DFF', items: topN(r => r.biaya_akomodasi) },
    { title: 'Uang Saku', color: 'warning', items: topN(r => r.uang_saku) },
    { title: 'Biaya Transportasi', color: 'error', items: topN(r => r.biaya_transportasi) },
    { title: 'Biaya Lain-Lain', color: '#009688', items: topN(r => r.biaya_lainlain) },
  ]
})

const pelatihanStats = computed(() => {
  const rows = pelatihanRows.value
  const total = rows.reduce((s, r) => s + (r.total || 0), 0)
  const avg = rows.length ? total / rows.length : 0
  return { count: rows.length, total, avg }
})

const fetchData = async () => {
  isLoading.value = true
  try {
    const params = new URLSearchParams()
    if (selectedYear.value !== 'ALL') params.append('year', selectedYear.value)
    if (searchQuery.value.trim()) params.append('search', searchQuery.value.trim())
    if (selectedUnitKerja.value !== 'ALL') params.append('unit_kerja', selectedUnitKerja.value)
    if (selectedJenisPelatihan.value !== 'ALL') params.append('jenis_pelatihan', selectedJenisPelatihan.value)
    params.append('page', currentPage.value.toString())
    params.append('limit', itemsPerPage.value.toString())

    const res = await fetch(`${API_BASE}/api/realisasi-training/list?${params.toString()}`)
    const json = await res.json()
    if (json.success) {
      const { matchesUserNip, isSdmOrAdmin } = useUserScope()
      const rows = json.data?.data || []
      const scopedRows = isSdmOrAdmin.value ? rows : rows.filter((r: any) => matchesUserNip(r.nip || r.nomor_induk_pegawai))
      listData.value = scopedRows
      totalEntries.value = isSdmOrAdmin.value ? (json.data?.total || 0) : scopedRows.length
      totalPages.value = isSdmOrAdmin.value ? (json.data?.total_pages || 1) : 1
    }
  }
  catch (err) {
    showToast('Gagal mengambil data', 'error')
  }
  finally {
    isLoading.value = false
  }
}

const fetchSummary = async () => {
  try {
    const year = selectedYear.value !== 'ALL' ? selectedYear.value : ''
    const res = await fetch(`${API_BASE}/api/realisasi-training/summary${year ? `?year=${year}` : ''}`)
    const json = await res.json()
    if (json.success) summary.value = json.data
  }
  catch (err) {
    console.error('Gagal mengambil summary:', err)
  }
}

// ── Watch filters ─────────────────────────────────────────────────────────────
watch([() => formData.mulai, () => formData.selesai], ([mulai, selesai]) => {
  if (!mulai || !selesai) return
  const d1 = new Date(mulai)
  const d2 = new Date(selesai)
  if (Number.isNaN(d1.getTime()) || Number.isNaN(d2.getTime())) return
  const diffDays = Math.round((d2.getTime() - d1.getTime()) / (1000 * 60 * 60 * 24)) + 1
  if (diffDays > 0)
    formData.jumlah_hari = diffDays
})

watch([() => formData.jam_mulai, () => formData.jam_selesai, () => formData.jumlah_hari], () => {
  if (!formData.jam_mulai || !formData.jam_selesai) return
  const [h1, m1] = formData.jam_mulai.split(':').map(Number)
  const [h2, m2] = formData.jam_selesai.split(':').map(Number)
  if (Number.isNaN(h1) || Number.isNaN(m1) || Number.isNaN(h2) || Number.isNaN(m2)) return
  const diffHours = (h2 * 60 + m2 - (h1 * 60 + m1)) / 60
  if (diffHours <= 0) return
  const hari = formData.jumlah_hari && formData.jumlah_hari > 0 ? formData.jumlah_hari : 1
  formData.durasi_jam = Number((diffHours * hari).toFixed(2))
})

watch([selectedYear, searchQuery, selectedUnitKerja, selectedJenisPelatihan, currentPage], () => {
  fetchData()
  fetchSummary()
  fetchDashboardData()
})

// ── CRUD operations ───────────────────────────────────────────────────────────
const openAdd = () => {
  isEditing.value = false
  editingId.value = null
  Object.assign(formData, emptyForm())
  isModalVisible.value = true
}

const openEdit = (item: RealisasiItem) => {
  isEditing.value = true
  editingId.value = item.id
  Object.assign(formData, {
    ...item,
    mulai: item.mulai ? item.mulai.split('T')[0] : '',
    selesai: item.selesai ? item.selesai.split('T')[0] : '',
  })
  isModalVisible.value = true
}

const saveItem = async () => {
  if (!formData.nama_karyawan.trim()) {
    showToast('Nama Karyawan wajib diisi', 'error')
    return
  }
  isSaving.value = true
  try {
    const payload = { ...formData, id: editingId.value || undefined }
    const url = isEditing.value
      ? `${API_BASE}/api/realisasi-training/update`
      : `${API_BASE}/api/realisasi-training/create`
    const method = isEditing.value ? 'PUT' : 'POST'

    const res = await fetch(url, {
      method,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    })
    const json = await res.json()
    if (json.success) {
      showToast(isEditing.value ? 'Data berhasil diperbarui' : 'Data berhasil ditambahkan')
      isModalVisible.value = false
      fetchData()
      fetchSummary()
    }
    else {
      showToast(json.message || 'Gagal menyimpan', 'error')
    }
  }
  catch (err) {
    showToast('Terjadi kesalahan', 'error')
  }
  finally {
    isSaving.value = false
  }
}

const confirmDelete = (item: RealisasiItem) => {
  itemToDelete.value = item
  deleteDialog.value = true
}

const deleteItem = async () => {
  if (!itemToDelete.value) return
  isDeleting.value = true
  try {
    const res = await fetch(`${API_BASE}/api/realisasi-training/delete?id=${itemToDelete.value.id}`, {
      method: 'DELETE',
    })
    const json = await res.json()
    if (json.success) {
      showToast('Data berhasil dihapus')
      deleteDialog.value = false
      itemToDelete.value = null
      fetchData()
      fetchSummary()
    }
    else {
      showToast(json.message || 'Gagal menghapus', 'error')
    }
  }
  catch (err) {
    showToast('Terjadi kesalahan', 'error')
  }
  finally {
    isDeleting.value = false
  }
}

// ── Pegawai list for dropdown auto-fill ───────────────────────────────────────
const pegawaiList = ref<any[]>([])
const pegawaiOptions = computed(() =>
  pegawaiList.value
    .map(p => (p.nama || '').trim())
    .filter(Boolean)
    .sort((a, b) => a.localeCompare(b)),
)

const fetchPegawaiList = async () => {
  try {
    const res = await fetch(`${API_BASE}/api/people-report/list?limit=1000`)
    if (!res.ok) return
    const json = await res.json()
    if (json.success && json.data) {
      pegawaiList.value = Array.isArray(json.data) ? json.data : (json.data.items || [])
    }
  }
  catch (e) {
    console.error('Error fetching pegawai list:', e)
  }
}

const onSelectKaryawan = (selectedName: string | null) => {
  if (!selectedName) return
  const target = selectedName.trim().toLowerCase()
  const emp = pegawaiList.value.find(p => (p.nama || '').trim().toLowerCase() === target)
  if (emp) {
    formData.nomor_induk_pegawai = emp.nip || emp.nik || emp.no_karyawan || ''
    formData.fungsi_kerja = emp.fungsi_kerja || ''
    formData.unit_kerja = emp.unit_kerja || emp.divisi || ''
    formData.jabatan = emp.jabatan || emp.posisi || ''
  }
}

onMounted(async () => {
  await fetchYears()
  await Promise.all([fetchData(), fetchSummary(), fetchDashboardData(), fetchPlafonData(), fetchPegawaiList()])
})
</script>

<template>
  <div style="min-height:100vh; padding:0;">
    <!-- ── Header ─────────────────────────────────────────────────────────── -->
    <div
      style="background:rgb(var(--v-theme-primary));
             color:#fff; padding:20px 32px 16px; display:flex;
             align-items:center; justify-content:space-between; gap:16px; flex-wrap:wrap;"
    >
      <div>
        <div style="font-size:11px;font-weight:600;letter-spacing:1.5px;opacity:.7;text-transform:uppercase;">
          DASBOARD SDM
        </div>
        <div style="font-size:22px;font-weight:800;letter-spacing:.5px;">
          REALISASI DAN TRAINING
        </div>
      </div>
    </div>

    <!-- ── Filter bar (Master Data only) ──────────────────────────────────── -->
    <div v-if="viewMode === 'masterdata'" style="background:rgb(var(--v-theme-surface)); padding:12px 32px; display:flex; gap:12px; flex-wrap:wrap; align-items:center; border-bottom:1px solid rgba(var(--v-border-color), var(--v-border-opacity));">
      <!-- Year filter -->
      <div>
        <div style="font-size:11px;color:rgb(var(--v-theme-primary));font-weight:700;margin-bottom:2px;">Tahun Anggaran</div>
        <VSelect
          v-model="selectedYear"
          :items="yearList"
          density="compact"
          variant="outlined"
          style="min-width:120px;"
          hide-details
        />
      </div>

      <!-- Search -->
      <div style="flex:1;min-width:200px;">
        <div style="font-size:11px;color:rgb(var(--v-theme-primary));font-weight:700;margin-bottom:2px;">Cari Karyawan / Pelatihan</div>
        <VTextField
          v-model="searchQuery"
          density="compact"
          variant="outlined"
          placeholder="Ketik nama atau judul pelatihan..."
          prepend-inner-icon="tabler-search"
          clearable
          hide-details
        />
      </div>

      <!-- Unit Kerja -->
      <div>
        <div style="font-size:11px;color:rgb(var(--v-theme-primary));font-weight:700;margin-bottom:2px;">Unit Kerja</div>
        <VSelect
          v-model="selectedUnitKerja"
          :items="unitKerjaOptions"
          density="compact"
          variant="outlined"
          style="min-width:160px;"
          hide-details
        />
      </div>

      <!-- Jenis Pelatihan -->
      <div>
        <div style="font-size:11px;color:rgb(var(--v-theme-primary));font-weight:700;margin-bottom:2px;">Jenis Pelatihan</div>
        <VSelect
          v-model="selectedJenisPelatihan"
          :items="jenisPelatihanOptions"
          density="compact"
          variant="outlined"
          style="min-width:140px;"
          hide-details
        />
      </div>

      <!-- Add button (master data only) -->
      <div v-if="viewMode === 'masterdata'" style="margin-left:auto;">
        <VBtn color="primary" @click="openAdd">
          <VIcon start>tabler-plus</VIcon> Tambah Data
        </VBtn>
      </div>
    </div>

    <!-- ───────────────────────────────────────────────────────────────────── -->
    <!-- DASHBOARD VIEW                                                       -->
    <!-- ───────────────────────────────────────────────────────────────────── -->
    <div v-if="viewMode === 'dashboard'" style="padding:24px 32px;">
      <div class="d-flex align-center justify-space-between flex-wrap gap-2 mb-5">
        <VTabs v-model="dashboardTab" color="primary">
          <VTab value="ringkasan"><VIcon start icon="tabler-chart-pie" /> Pelatihan & Sertifikasi</VTab>
          <VTab value="realisasi"><VIcon start icon="tabler-cash" /> Realisasi Anggaran</VTab>
          <VTab value="detail_pelatihan"><VIcon start icon="tabler-school" /> Detail Pelatihan</VTab>
          <VTab value="detail_sertifikasi"><VIcon start icon="tabler-certificate" /> Detail Sertifikasi</VTab>
        </VTabs>
        <div class="d-flex align-center gap-2 flex-wrap">
          <VSelect
            v-if="dashboardTab === 'ringkasan'"
            v-model="dashYear"
            :items="yearList"
            label="Tahun"
            density="compact"
            variant="outlined"
            hide-details
            style="min-width:110px;"
          />
          <VChip
            v-if="dashboardTab === 'ringkasan' && hasActiveHighlights"
            color="primary"
            variant="tonal"
            closable
            @click:close="clearHighlights"
          >
            Reset Filter
          </VChip>
        </div>
      </div>

      <VWindow v-model="dashboardTab">
        <VWindowItem value="ringkasan">
      <!-- Top KPI Cards -->
      <VRow class="mb-4">
        <VCol cols="12" sm="6" md="3">
          <VCard class="pa-4 h-100 cursor-pointer" variant="outlined" @click="pelatihanBreakdownModal = true">
            <div class="d-flex align-center justify-space-between mb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis">TOTAL PELATIHAN</span>
              <VAvatar color="primary" variant="tonal" size="36"><VIcon icon="tabler-book" size="20" /></VAvatar>
            </div>
            <div class="text-h4 font-weight-bold">{{ dashboardStats.totalPelatihan }}</div>
            <div class="text-caption text-primary mt-1">Klik untuk lihat rincian program</div>
          </VCard>
        </VCol>
        <VCol cols="12" sm="6" md="3">
          <VCard class="pa-4 h-100" variant="outlined">
            <div class="d-flex align-center justify-space-between mb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis">TOTAL PESERTA</span>
              <VAvatar color="info" variant="tonal" size="36"><VIcon icon="tabler-users" size="20" /></VAvatar>
            </div>
            <div class="text-h4 font-weight-bold">{{ dashboardStats.totalPeserta.toLocaleString('id-ID') }}</div>
            <div class="text-caption text-medium-emphasis mt-1">Total keikutsertaan</div>
          </VCard>
        </VCol>
        <VCol cols="12" sm="6" md="3">
          <VCard class="pa-4 h-100" variant="outlined">
            <div class="d-flex align-center justify-space-between mb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis">TOTAL DURASI</span>
              <VAvatar color="success" variant="tonal" size="36"><VIcon icon="tabler-clock" size="20" /></VAvatar>
            </div>
            <div class="text-h4 font-weight-bold">{{ dashboardStats.totalJam.toLocaleString('id-ID') }} <span class="text-body-1 font-weight-medium">jam</span></div>
            <div class="text-caption text-medium-emphasis mt-1">Akumulasi jam pelatihan</div>
          </VCard>
        </VCol>
        <VCol cols="12" sm="6" md="3">
          <VCard class="pa-4 h-100" variant="outlined">
            <div class="d-flex align-center justify-space-between mb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis">TOTAL REALISASI ANGGARAN</span>
              <VAvatar color="warning" variant="tonal" size="36"><VIcon icon="tabler-cash" size="20" /></VAvatar>
            </div>
            <div class="text-h5 font-weight-bold text-primary">{{ formatRp(dashboardStats.totalRealisasi) }}</div>
            <div class="text-caption text-medium-emphasis mt-1">Rata-rata {{ summary ? formatRp(summary.rata_rata_biaya) : 'Rp0' }} / peserta</div>
          </VCard>
        </VCol>
      </VRow>

      <!-- Analytics Row 1 -->
      <VRow class="mb-4">
        <!-- Peserta & Gender + Evaluasi -->
        <VCol cols="12" md="4">
          <VCard class="pa-4 h-100" variant="outlined">
            <div class="text-subtitle-1 font-weight-bold mb-3 d-flex align-center gap-2">
              <VIcon icon="tabler-gender-bigender" color="primary" size="20" /> Peserta & Evaluasi
            </div>
            <div
              class="mb-3 pa-1 rounded cursor-pointer"
              :style="activeHighlights.gender && activeHighlights.gender !== 'Laki-Laki' ? 'opacity:0.45;' : ''"
              @click="toggleHighlight('gender', 'Laki-Laki')"
            >
              <div class="d-flex justify-space-between text-caption mb-1">
                <span>Laki-Laki</span>
                <span class="font-weight-bold">{{ dashboardStats.laki }} orang</span>
              </div>
              <VProgressLinear
                :model-value="dashboardStats.totalPeserta ? (dashboardStats.laki / dashboardStats.totalPeserta) * 100 : 0"
                color="primary"
                height="8"
                rounded
              />
            </div>
            <div
              class="mb-4 pa-1 rounded cursor-pointer"
              :style="activeHighlights.gender && activeHighlights.gender !== 'Perempuan' ? 'opacity:0.45;' : ''"
              @click="toggleHighlight('gender', 'Perempuan')"
            >
              <div class="d-flex justify-space-between text-caption mb-1">
                <span>Perempuan</span>
                <span class="font-weight-bold">{{ dashboardStats.perempuan }} orang</span>
              </div>
              <VProgressLinear
                :model-value="dashboardStats.totalPeserta ? (dashboardStats.perempuan / dashboardStats.totalPeserta) * 100 : 0"
                color="#E91E63"
                height="8"
                rounded
              />
            </div>
            <VDivider class="my-3" />
            <div class="d-flex justify-space-between text-center">
              <div class="flex-grow-1">
                <div class="text-caption text-medium-emphasis">Avg Post Test</div>
                <div class="text-h6 font-weight-bold text-primary">{{ dashboardStats.avgPostTest.toFixed(1) }}</div>
              </div>
              <VDivider vertical />
              <div class="flex-grow-1">
                <div class="text-caption text-medium-emphasis">Evaluasi Pengajar</div>
                <div class="text-h6 font-weight-bold text-primary">{{ dashboardStats.avgEvaluasi.toFixed(2) }}</div>
              </div>
            </div>
          </VCard>
        </VCol>

        <!-- Jenis Pelatihan -->
        <VCol cols="12" md="4">
          <VCard class="pa-3 h-100" variant="outlined">
            <div class="text-subtitle-2 font-weight-bold mb-2 d-flex align-center gap-2">
              <VIcon icon="tabler-category" color="info" size="18" /> Jenis Pelatihan
            </div>
            <VRow dense>
              <VCol
                v-for="jp in dashboardStats.jenisBreakdown"
                :key="jp.label"
                cols="6"
                class="cursor-pointer"
                :style="activeHighlights.jenis && activeHighlights.jenis !== jp.label ? 'opacity:0.45;' : ''"
                @click="toggleHighlight('jenis', jp.label)"
              >
                <div class="d-flex justify-space-between align-center text-caption mb-1">
                  <VChip size="x-small" :color="jp.color" variant="flat" class="text-white text-truncate" style="max-width:75%;">{{ jp.label }}</VChip>
                  <span class="font-weight-bold">{{ jp.count }}</span>
                </div>
                <VProgressLinear
                  :model-value="dashboardStats.totalPeserta ? (jp.count / dashboardStats.totalPeserta) * 100 : 0"
                  :color="jp.color"
                  height="5"
                  rounded
                />
              </VCol>
            </VRow>
          </VCard>
        </VCol>

        <!-- Kelulusan & Kehadiran (Pie / Donut Charts) -->
        <VCol cols="12" md="4">
          <VCard class="pa-4 h-100" variant="outlined">
            <div class="text-subtitle-1 font-weight-bold mb-3 d-flex align-center gap-2">
              <VIcon icon="tabler-checklist" color="success" size="20" /> Kelulusan & Kehadiran
            </div>
            <div class="d-flex justify-space-around align-center text-center my-2">
              <div>
                <VProgressCircular
                  :model-value="(dashboardStats.lulus + dashboardStats.tidakLulus) ? (dashboardStats.lulus / (dashboardStats.lulus + dashboardStats.tidakLulus)) * 100 : 0"
                  :size="90"
                  :width="12"
                  color="success"
                  bg-color="error"
                >
                  <span class="text-caption font-weight-bold">
                    {{ (dashboardStats.lulus + dashboardStats.tidakLulus) ? Math.round((dashboardStats.lulus / (dashboardStats.lulus + dashboardStats.tidakLulus)) * 100) : 0 }}%
                  </span>
                </VProgressCircular>
                <div class="text-caption font-weight-bold mt-2">Kelulusan</div>
                <div class="text-caption text-medium-emphasis">Lulus: {{ dashboardStats.lulus }} | Tdk: {{ dashboardStats.tidakLulus }}</div>
              </div>
              <div>
                <VProgressCircular
                  :model-value="dashboardStats.totalPeserta ? (dashboardStats.hadir / dashboardStats.totalPeserta) * 100 : 0"
                  :size="90"
                  :width="12"
                  color="primary"
                  bg-color="warning"
                >
                  <span class="text-caption font-weight-bold">
                    {{ dashboardStats.totalPeserta ? Math.round((dashboardStats.hadir / dashboardStats.totalPeserta) * 100) : 0 }}%
                  </span>
                </VProgressCircular>
                <div class="text-caption font-weight-bold mt-2">Kehadiran</div>
                <div class="text-caption text-medium-emphasis">Hadir: {{ dashboardStats.hadir }} | OG: {{ dashboardStats.onGoing }}</div>
              </div>
            </div>
          </VCard>
        </VCol>
      </VRow>

      <!-- Analytics Row 2 -->
      <VRow class="mb-5">
        <!-- Top Judul Pelatihan -->
        <VCol cols="12" md="6">
          <VCard class="pa-4 h-100" variant="outlined">
            <div class="text-subtitle-1 font-weight-bold mb-3 d-flex align-center gap-2">
              <VIcon icon="tabler-trophy" color="warning" size="20" /> Top Judul Pelatihan
            </div>
            <div
              v-for="item in dashboardStats.topJudul"
              :key="item.label"
              class="mb-3 pa-1 rounded cursor-pointer"
              :style="activeHighlights.judul && activeHighlights.judul !== item.label ? 'opacity:0.45;' : ''"
              @click="toggleHighlight('judul', item.label)"
            >
              <div class="d-flex justify-space-between text-caption mb-1">
                <span class="text-truncate" style="max-width:80%;">{{ item.label }}</span>
                <span class="font-weight-bold">{{ item.count }} peserta</span>
              </div>
              <VProgressLinear
                :model-value="dashboardStats.topJudul[0]?.count ? (item.count / dashboardStats.topJudul[0].count) * 100 : 0"
                color="info"
                height="7"
                rounded
              />
            </div>
          </VCard>
        </VCol>

        <!-- Anggaran & Peserta per Unit Kerja -->
        <VCol cols="12" md="6">
          <VCard class="pa-4 h-100" variant="outlined">
            <div class="text-subtitle-1 font-weight-bold mb-3 d-flex align-center gap-2">
              <VIcon icon="tabler-building" color="primary" size="20" /> Top Anggaran per Unit Kerja
            </div>
            <div
              v-for="uk in dashboardStats.topUnitKerja"
              :key="uk.label"
              class="mb-3 pa-1 rounded cursor-pointer"
              :style="activeHighlights.unit && activeHighlights.unit !== uk.label ? 'opacity:0.45;' : ''"
              @click="toggleHighlight('unit', uk.label)"
            >
              <div class="d-flex justify-space-between text-caption mb-1">
                <span class="text-truncate" style="max-width:60%;">{{ uk.label }} ({{ uk.count }})</span>
                <span class="font-weight-bold text-primary">{{ formatRp(uk.budget) }}</span>
              </div>
              <VProgressLinear
                :model-value="dashboardStats.topUnitKerja[0]?.budget ? (uk.budget / dashboardStats.topUnitKerja[0].budget) * 100 : 0"
                color="primary"
                height="7"
                rounded
              />
            </div>
          </VCard>
        </VCol>
      </VRow>
        </VWindowItem>

        <!-- TAB: DETAIL PELATIHAN -->
        <VWindowItem value="detail_pelatihan">
          <VCard class="pa-3 mb-4" variant="outlined">
            <div class="d-flex flex-wrap gap-3 align-center">
              <VTextField
                v-model="pelatihanSearch"
                placeholder="Cari nama karyawan / judul..."
                density="compact"
                variant="outlined"
                prepend-inner-icon="tabler-search"
                hide-details
                clearable
                style="min-width:240px;"
              />
              <VSelect
                v-model="pelatihanYear"
                :items="yearList"
                label="Tahun"
                density="compact"
                variant="outlined"
                hide-details
                style="max-width:130px;"
              />
              <VSelect
                v-model="pelatihanStatus"
                :items="['ALL', 'Done', 'On Going', 'Cancel']"
                label="Status"
                density="compact"
                variant="outlined"
                hide-details
                style="max-width:150px;"
              />
            </div>
          </VCard>
          <VRow class="mb-4">
            <VCol cols="12" sm="6">
              <VCard class="pa-4" variant="outlined">
                <div class="text-caption font-weight-bold text-medium-emphasis">RATA-RATA BIAYA PELATIHAN</div>
                <div class="text-h5 font-weight-bold text-primary mt-1">{{ formatRp(Math.round(pelatihanStats.avg)) }}</div>
              </VCard>
            </VCol>
            <VCol cols="12" sm="6">
              <VCard class="pa-4" variant="outlined">
                <div class="text-caption font-weight-bold text-medium-emphasis">TOTAL BIAYA PELATIHAN</div>
                <div class="text-h5 font-weight-bold text-success mt-1">{{ formatRp(pelatihanStats.total) }}</div>
              </VCard>
            </VCol>
          </VRow>
          <VCard variant="outlined">
            <VTable density="compact" style="font-size:13px;">
              <thead style="background:rgba(var(--v-theme-on-surface), 0.04);">
                <tr>
                  <th>Nama Karyawan</th>
                  <th>Jenis Pelatihan</th>
                  <th>Judul Pelatihan</th>
                  <th>Status</th>
                  <th class="text-right">Total Anggaran</th>
                  <th>Lulus/Tidak</th>
                  <th>Tahun</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="r in pelatihanRows.slice(0, 100)" :key="r.id">
                  <td class="font-weight-medium">{{ r.nama_karyawan }}</td>
                  <td><VChip size="x-small" :color="getJenisPelatihanColor(r.jenis_pelatihan)" variant="flat" class="text-white">{{ r.jenis_pelatihan }}</VChip></td>
                  <td>{{ r.judul_pelatihan }}</td>
                  <td><VChip size="x-small" :color="r.status_pelatihan === 'Done' ? 'success' : 'warning'" variant="flat">{{ r.status_pelatihan }}</VChip></td>
                  <td class="text-right">{{ formatRp(r.total) }}</td>
                  <td>{{ r.lulus_tidak_lulus || '-' }}</td>
                  <td>{{ r.tahun_anggaran }}</td>
                </tr>
              </tbody>
            </VTable>
          </VCard>
        </VWindowItem>

        <!-- TAB: DETAIL SERTIFIKASI -->
        <VWindowItem value="detail_sertifikasi">
          <VCard class="pa-3 mb-4" variant="outlined">
            <div class="d-flex flex-wrap gap-3 align-center">
              <VTextField
                v-model="sertifikasiSearch"
                placeholder="Cari nama karyawan / sertifikasi..."
                density="compact"
                variant="outlined"
                prepend-inner-icon="tabler-search"
                hide-details
                clearable
                style="min-width:240px;"
              />
              <VSelect
                v-model="sertifikasiYear"
                :items="yearList"
                label="Tahun"
                density="compact"
                variant="outlined"
                hide-details
                style="max-width:130px;"
              />
              <VSelect
                v-model="sertifikasiStatus"
                :items="['ALL', 'Done', 'On Going', 'Cancel']"
                label="Status"
                density="compact"
                variant="outlined"
                hide-details
                style="max-width:150px;"
              />
            </div>
          </VCard>
          <VRow class="mb-4">
            <VCol cols="12" sm="6">
              <VCard class="pa-4" variant="outlined">
                <div class="text-caption font-weight-bold text-medium-emphasis">RATA-RATA BIAYA SERTIFIKASI</div>
                <div class="text-h5 font-weight-bold text-primary mt-1">{{ formatRp(Math.round(sertifikasiStats.avg)) }}</div>
              </VCard>
            </VCol>
            <VCol cols="12" sm="6">
              <VCard class="pa-4" variant="outlined">
                <div class="text-caption font-weight-bold text-medium-emphasis">TOTAL BIAYA SERTIFIKASI</div>
                <div class="text-h5 font-weight-bold text-success mt-1">{{ formatRp(sertifikasiStats.total) }}</div>
              </VCard>
            </VCol>
          </VRow>
          <VCard variant="outlined">
            <VTable density="compact" style="font-size:13px;">
              <thead style="background:rgba(var(--v-theme-on-surface), 0.04);">
                <tr>
                  <th>Nama Karyawan</th>
                  <th>Jenis Pelatihan</th>
                  <th>Judul Sertifikasi</th>
                  <th>Status</th>
                  <th class="text-right">Total Anggaran</th>
                  <th>Lulus/Tidak</th>
                  <th>Tahun</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="r in sertifikasiRows.slice(0, 100)" :key="r.id">
                  <td class="font-weight-medium">{{ r.nama_karyawan }}</td>
                  <td><VChip size="x-small" :color="getJenisPelatihanColor(r.jenis_pelatihan)" variant="flat" class="text-white">{{ r.jenis_pelatihan }}</VChip></td>
                  <td>{{ r.judul_pelatihan }}</td>
                  <td><VChip size="x-small" :color="r.status_pelatihan === 'Done' ? 'success' : 'warning'" variant="flat">{{ r.status_pelatihan }}</VChip></td>
                  <td class="text-right">{{ formatRp(r.total) }}</td>
                  <td>{{ r.lulus_tidak_lulus || '-' }}</td>
                  <td>{{ r.tahun_anggaran }}</td>
                </tr>
              </tbody>
            </VTable>
          </VCard>
        </VWindowItem>

        <!-- TAB: PLAFON -->
        <VWindowItem value="plafon">
          <VCard class="pa-3 mb-4" variant="outlined">
            <div class="d-flex flex-wrap gap-3 align-center">
              <VSelect
                v-model="plafonDivisi"
                :items="plafonDivisiList"
                label="Divisi / Unit Kerja"
                density="compact"
                variant="outlined"
                hide-details
                style="min-width:260px;"
              />
              <VSelect
                v-model="plafonYear"
                :items="yearList"
                label="Tahun Anggaran"
                density="compact"
                variant="outlined"
                hide-details
                style="max-width:160px;"
              />
            </div>
          </VCard>

          <VRow class="mb-4">
            <VCol cols="12" sm="4">
              <VCard class="pa-4" variant="outlined">
                <div class="text-caption font-weight-bold text-medium-emphasis">TOTAL PLAFON</div>
                <div class="text-h5 font-weight-bold mt-1">{{ formatRp(Math.round(plafonSummary.totalPlafon)) }}</div>
              </VCard>
            </VCol>
            <VCol cols="12" sm="4">
              <VCard class="pa-4" variant="outlined">
                <div class="text-caption font-weight-bold text-medium-emphasis">SISA PLAFON</div>
                <div class="text-h5 font-weight-bold mt-1" :class="plafonSummary.sisa < 0 ? 'text-error' : 'text-info'">{{ formatRp(Math.round(plafonSummary.sisa)) }}</div>
              </VCard>
            </VCol>
            <VCol cols="12" sm="4">
              <VCard class="pa-4" variant="outlined">
                <div class="text-caption font-weight-bold text-medium-emphasis">REALISASI PLAFON</div>
                <div class="text-h5 font-weight-bold text-primary mt-1">{{ formatRp(Math.round(plafonSummary.realisasi)) }}</div>
              </VCard>
            </VCol>
          </VRow>

          <VRow>
            <VCol cols="12" md="4">
              <VCard class="pa-5 d-flex flex-column align-center justify-center text-center" variant="outlined">
                <div class="text-subtitle-1 font-weight-bold mb-4">Persentase Penyerapan</div>
                <VProgressCircular
                  :model-value="plafonSummary.pct"
                  :size="170"
                  :width="22"
                  color="primary"
                  bg-color="info"
                >
                  <div class="text-h5 font-weight-bold">{{ plafonSummary.pct.toFixed(1) }}%</div>
                </VProgressCircular>
                <div class="d-flex gap-4 mt-5 text-caption">
                  <div class="d-flex align-center gap-1">
                    <VIcon icon="tabler-circle-filled" color="primary" size="12" /> Realisasi
                  </div>
                  <div class="d-flex align-center gap-1">
                    <VIcon icon="tabler-circle-filled" color="info" size="12" /> Sisa Budget
                  </div>
                </div>
              </VCard>
            </VCol>
            <VCol cols="12" md="8">
              <VCard variant="outlined" class="h-100">
                <VTable density="compact" style="font-size:13px;">
                  <thead style="background:rgba(var(--v-theme-on-surface), 0.04);">
                    <tr>
                      <th>Nama Karyawan</th>
                      <th>Unit Kerja</th>
                      <th>Judul Pelatihan</th>
                      <th class="text-right">Total</th>
                      <th>Status</th>
                      <th>Jenis</th>
                    </tr>
                  </thead>
                  <tbody>
                    <tr v-for="r in plafonFilteredRows.slice(0, 50)" :key="r.id">
                      <td class="font-weight-medium">{{ r.nama_karyawan }}</td>
                      <td>{{ r.unit_kerja }}</td>
                      <td>{{ r.judul_pelatihan }}</td>
                      <td class="text-right">{{ formatRp(r.total) }}</td>
                      <td><VChip size="x-small" :color="r.status_pelatihan === 'Done' ? 'success' : 'warning'" variant="flat">{{ r.status_pelatihan }}</VChip></td>
                      <td><VChip size="x-small" :color="getJenisPelatihanColor(r.jenis_pelatihan)" variant="flat" class="text-white">{{ r.jenis_pelatihan }}</VChip></td>
                    </tr>
                  </tbody>
                </VTable>
              </VCard>
            </VCol>
          </VRow>
        </VWindowItem>

        <!-- TAB: REALISASI ANGGARAN -->
        <VWindowItem value="realisasi">
          <VCard class="pa-3 mb-4" variant="outlined">
            <div class="d-flex flex-wrap gap-3 align-center justify-space-between">
              <span class="text-subtitle-2 font-weight-bold">Filter Realisasi Anggaran</span>
              <VSelect
                v-model="realisasiYear"
                :items="yearList"
                label="Tahun Anggaran"
                density="compact"
                variant="outlined"
                hide-details
                style="max-width:160px;"
              />
            </div>
          </VCard>

          <VRow class="mb-4">
            <VCol cols="12" sm="6">
              <VCard class="pa-4 cursor-pointer" variant="outlined" @click="dashboardTab = 'detail_pelatihan'">
                <div class="d-flex align-center justify-space-between mb-1">
                  <span class="text-caption font-weight-bold text-medium-emphasis">DETAIL PELATIHAN</span>
                  <VIcon icon="tabler-school" color="primary" size="20" />
                </div>
                <div class="text-h5 font-weight-bold text-primary">{{ formatRp(realisasiCategoryTotals.pelatihanTotal) }}</div>
                <div class="text-caption text-medium-emphasis mt-1">{{ realisasiCategoryTotals.pelatihanCount }} peserta • Klik untuk lihat detail</div>
              </VCard>
            </VCol>
            <VCol cols="12" sm="6">
              <VCard class="pa-4 cursor-pointer" variant="outlined" @click="dashboardTab = 'detail_sertifikasi'">
                <div class="d-flex align-center justify-space-between mb-1">
                  <span class="text-caption font-weight-bold text-medium-emphasis">DETAIL SERTIFIKASI</span>
                  <VIcon icon="tabler-certificate" color="info" size="20" />
                </div>
                <div class="text-h5 font-weight-bold text-info">{{ formatRp(realisasiCategoryTotals.sertifikasiTotal) }}</div>
                <div class="text-caption text-medium-emphasis mt-1">{{ realisasiCategoryTotals.sertifikasiCount }} peserta • Klik untuk lihat detail</div>
              </VCard>
            </VCol>
          </VRow>

          <VRow class="mb-4">
            <VCol v-for="(c, i) in [
              { label: 'Biaya Trainer', val: realisasiCategoryTotals.trainer, icon: 'tabler-school', color: 'primary' },
              { label: 'Biaya Konsumsi', val: realisasiCategoryTotals.konsumsi, icon: 'tabler-tools-kitchen', color: 'info' },
              { label: 'Biaya Akomodasi', val: realisasiCategoryTotals.akomodasi, icon: 'tabler-building', color: '#7C4DFF' },
              { label: 'Uang Saku', val: realisasiCategoryTotals.uangSaku, icon: 'tabler-wallet', color: 'warning' },
              { label: 'Biaya Transportasi', val: realisasiCategoryTotals.transportasi, icon: 'tabler-bus', color: 'error' },
              { label: 'Biaya Lain-Lain', val: realisasiCategoryTotals.lainlain, icon: 'tabler-dots-circle-horizontal', color: '#009688' },
            ]" :key="i" cols="12" sm="6" md="4">
              <VCard class="pa-4" variant="outlined">
                <div class="d-flex align-center justify-space-between mb-2">
                  <span class="text-caption font-weight-bold text-medium-emphasis">{{ c.label.toUpperCase() }}</span>
                  <VIcon :color="c.color" :icon="c.icon" size="22" />
                </div>
                <div class="text-h5 font-weight-bold">{{ formatRp(c.val) }}</div>
              </VCard>
            </VCol>
          </VRow>

          <VRow>
            <VCol v-for="cat in realisasiTopByCategory" :key="cat.title" cols="12" md="4">
              <VCard class="pa-4 h-100" variant="outlined">
                <div class="text-subtitle-1 font-weight-bold mb-3">{{ cat.title }}</div>
                <div v-if="cat.items.length === 0" class="text-caption text-medium-emphasis">Tidak ada data</div>
                <div v-for="it in cat.items" :key="it.label" class="mb-3">
                  <div class="d-flex justify-space-between text-caption mb-1">
                    <span class="text-truncate" style="max-width:60%;">{{ it.label }}</span>
                    <span class="font-weight-bold">{{ formatRp(it.value) }}</span>
                  </div>
                  <VProgressLinear
                    :model-value="cat.items[0]?.value ? (it.value / cat.items[0].value) * 100 : 0"
                    :color="cat.color"
                    height="7"
                    rounded
                  />
                </div>
              </VCard>
            </VCol>
          </VRow>
        </VWindowItem>
      </VWindow>

      <!-- Modal Pembagian Total Pelatihan -->
      <VDialog v-model="pelatihanBreakdownModal" max-width="700" scrollable>
        <VCard>
          <VCardTitle class="d-flex align-center justify-space-between pa-4">
            <span class="text-h6 font-weight-bold">Daftar Program Pelatihan ({{ pelatihanBreakdownList.length }})</span>
            <VBtn icon="tabler-x" variant="text" size="small" @click="pelatihanBreakdownModal = false" />
          </VCardTitle>
          <VDivider />
          <VCardText class="pa-0" style="max-height:460px;">
            <VTable density="compact" style="font-size:13px;">
              <thead style="background:rgba(var(--v-theme-on-surface), 0.04);">
                <tr>
                  <th>No</th>
                  <th>Judul Pelatihan</th>
                  <th>Jenis</th>
                  <th class="text-right">Peserta</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="(p, idx) in pelatihanBreakdownList" :key="p.judul">
                  <td>{{ idx + 1 }}</td>
                  <td class="font-weight-medium">{{ p.judul }}</td>
                  <td><VChip size="x-small" :color="getJenisPelatihanColor(p.jenis)" variant="flat" class="text-white">{{ p.jenis }}</VChip></td>
                  <td class="text-right font-weight-bold">{{ p.count }}</td>
                </tr>
              </tbody>
            </VTable>
          </VCardText>
        </VCard>
      </VDialog>
    </div>

    <!-- ───────────────────────────────────────────────────────────────────── -->
    <!-- MASTER DATA VIEW (CRUD)                                              -->
    <!-- ───────────────────────────────────────────────────────────────────── -->
    <div v-else style="padding:24px 32px;">
      <div style="background:rgb(var(--v-theme-surface));border-radius:12px;overflow:hidden;box-shadow:0 2px 8px rgba(0,0,0,.08);border:1px solid rgba(var(--v-border-color), var(--v-border-opacity));">
        <div style="background:rgb(var(--v-theme-primary));padding:12px 20px;color:#fff;font-weight:700;font-size:14px;display:flex;align-items:center;justify-content:space-between;">
          <span>Master Data Realisasi Training — {{ totalEntries }} records</span>
          <VBtn color="white" variant="outlined" size="small" @click="openAdd">
            <VIcon start>tabler-plus</VIcon> Tambah
          </VBtn>
        </div>
        <VTable style="font-size:13px; white-space:nowrap;">
          <thead style="background:rgba(var(--v-theme-on-surface), 0.04);">
            <tr>
              <th class="text-left">No</th>
              <th class="text-left">NIP</th>
              <th class="text-left">Nama Karyawan</th>
              <th class="text-left">Jenis Kelamin</th>
              <th class="text-left">Jabatan</th>
              <th class="text-left">Fungsi Kerja</th>
              <th class="text-left">Unit Kerja</th>
              <th class="text-left">Direktorat</th>
              <th class="text-left">Judul Pelatihan</th>
              <th class="text-left">Jenis Pelatihan</th>
              <th class="text-left">Metode</th>
              <th class="text-left">Penyelenggara</th>
              <th class="text-left">Kompetensi Utama</th>
              <th class="text-left">Cluster Kompetensi</th>
              <th class="text-left">Mulai</th>
              <th class="text-left">Selesai</th>
              <th class="text-left">Jam Mulai</th>
              <th class="text-left">Jam Selesai</th>
              <th class="text-right">Jml Hari</th>
              <th class="text-right">Durasi</th>
              <th class="text-left">Kehadiran</th>
              <th class="text-right">Pre Test</th>
              <th class="text-right">Post Test</th>
              <th class="text-left">Lulus / Tidak</th>
              <th class="text-right">Nilai Evaluasi</th>
              <th class="text-left">Status Pelatihan</th>
              <th class="text-left">Status Pembayaran</th>
              <th class="text-left">Arahan Direksi</th>
              <th class="text-right">Biaya Akomodasi</th>
              <th class="text-right">Biaya Konsumsi</th>
              <th class="text-right">Biaya Transportasi</th>
              <th class="text-right">Uang Saku</th>
              <th class="text-right">Biaya Training</th>
              <th class="text-right">Biaya Lain-Lain</th>
              <th class="text-right">Total</th>
              <th class="text-left">Tahun</th>
              <th class="text-center">Aksi</th>
            </tr>
          </thead>
          <tbody>
            <tr v-if="isLoading">
              <td colspan="37" class="text-center pa-6"><VProgressCircular indeterminate color="primary" /></td>
            </tr>
            <tr v-else-if="listData.length === 0">
              <td colspan="37" class="text-center pa-6 text-grey">Tidak ada data</td>
            </tr>
            <tr
              v-for="(item, idx) in listData"
              :key="item.id"
              :style="idx % 2 === 1 ? 'background:rgba(var(--v-theme-on-surface), 0.02)' : ''"
            >
              <td style="font-size:12px;color:#aaa;">{{ (currentPage - 1) * itemsPerPage + idx + 1 }}</td>
              <td style="font-size:11px;color:#888;">{{ item.nip || item.nomor_induk_pegawai || '-' }}</td>
              <td style="font-weight:600;">{{ item.nama_karyawan || '-' }}</td>
              <td>{{ item.jenis_kelamin || '-' }}</td>
              <td>{{ item.jabatan || '-' }}</td>
              <td>{{ item.fungsi_kerja || '-' }}</td>
              <td>{{ item.unit_kerja || '-' }}</td>
              <td>{{ item.direktorat || '-' }}</td>
              <td style="max-width:260px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;" :title="item.judul_pelatihan">{{ item.judul_pelatihan || '-' }}</td>
              <td>
                <VChip size="x-small" :color="getJenisPelatihanColor(item.jenis_pelatihan)" variant="flat" class="text-white">{{ item.jenis_pelatihan || '-' }}</VChip>
              </td>
              <td>{{ item.metode || '-' }}</td>
              <td>{{ item.penyelenggara || '-' }}</td>
              <td>{{ item.kompetensi_utama || '-' }}</td>
              <td>{{ item.cluster_kompetensi || '-' }}</td>
              <td>{{ formatDate(item.mulai) }}</td>
              <td>{{ formatDate(item.selesai) }}</td>
              <td>{{ item.jam_mulai || '-' }}</td>
              <td>{{ item.jam_selesai || '-' }}</td>
              <td class="text-right">{{ item.jumlah_hari || 0 }}</td>
              <td class="text-right">{{ item.durasi_jam ? item.durasi_jam + ' jam' : '-' }}</td>
              <td>{{ item.kehadiran || '-' }}</td>
              <td class="text-right">{{ item.pre_test ?? 0 }}</td>
              <td class="text-right">{{ item.post_test ?? 0 }}</td>
              <td>
                <VChip size="x-small" :color="item.lulus_tidak_lulus === 'Lulus' ? 'success' : item.lulus_tidak_lulus === 'Tidak Lulus' ? 'error' : 'default'" variant="tonal">
                  {{ item.lulus_tidak_lulus || '-' }}
                </VChip>
              </td>
              <td class="text-right">{{ item.nilai_evaluasi_pelaksanaan ?? 0 }}</td>
              <td>
                <VChip size="x-small" :color="item.status_pelatihan === 'Done' ? 'success' : item.status_pelatihan === 'Cancel' ? 'error' : 'warning'" variant="flat">{{ item.status_pelatihan || '-' }}</VChip>
              </td>
              <td>{{ item.status_pembayaran || '-' }}</td>
              <td>{{ item.arahan_direksi || '-' }}</td>
              <td class="text-right">{{ formatRp(item.biaya_akomodasi) }}</td>
              <td class="text-right">{{ formatRp(item.biaya_konsumsi) }}</td>
              <td class="text-right">{{ formatRp(item.biaya_transportasi) }}</td>
              <td class="text-right">{{ formatRp(item.uang_saku) }}</td>
              <td class="text-right">{{ formatRp(item.biaya_training) }}</td>
              <td class="text-right">{{ formatRp(item.biaya_lainlain) }}</td>
              <td class="text-right font-weight-bold">{{ formatRp(item.total) }}</td>
              <td style="font-weight:700;color:rgb(var(--v-theme-primary));">{{ item.tahun_anggaran }}</td>
              <td class="text-center">
                <VBtn icon size="x-small" color="primary" variant="tonal" @click="openEdit(item)" class="mr-1">
                  <VIcon size="16">tabler-edit</VIcon>
                </VBtn>
                <VBtn icon size="x-small" color="error" variant="tonal" @click="confirmDelete(item)">
                  <VIcon size="16">tabler-trash</VIcon>
                </VBtn>
              </td>
            </tr>
          </tbody>
        </VTable>
        <!-- Pagination -->
        <div style="display:flex;justify-content:space-between;align-items:center;padding:12px 20px;border-top:1px solid #f0eaff;">
          <span style="font-size:12px;color:#888;">{{ listData.length }} dari {{ totalEntries }} data</span>
          <VPagination
            v-model="currentPage"
            :length="totalPages"
            :total-visible="7"
            color="primary"
            rounded
            size="small"
          />
        </div>
      </div>
    </div>

    <!-- ── Add / Edit Dialog ──────────────────────────────────────────────── -->
    <VDialog v-model="isModalVisible" max-width="860" scrollable>
      <VCard>
        <VCardTitle style="background:rgb(var(--v-theme-primary));color:#fff;padding:16px 24px;font-weight:700;">
          {{ isEditing ? 'Edit' : 'Tambah' }} Realisasi Training
        </VCardTitle>
        <VCardText style="padding:24px;">
          <VRow>
            <VCol cols="12" md="6">
              <div class="text-caption text-purple font-weight-bold mb-1">Nama Karyawan *</div>
              <VAutocomplete
                v-model="formData.nama_karyawan"
                :items="pegawaiOptions"
                placeholder="Pilih nama karyawan..."
                density="compact"
                variant="outlined"
                clearable
                hide-details
                class="mb-3"
                @update:model-value="onSelectKaryawan"
              />

              <div class="text-caption text-purple font-weight-bold mb-1">NIP / Nomor Induk Pegawai</div>
              <VTextField v-model="formData.nomor_induk_pegawai" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Fungsi Kerja</div>
              <VTextField v-model="formData.fungsi_kerja" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Jabatan</div>
              <VTextField v-model="formData.jabatan" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Unit Kerja</div>
              <VTextField v-model="formData.unit_kerja" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Judul Pelatihan</div>
              <VTextField v-model="formData.judul_pelatihan" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Jenis Pelatihan</div>
              <VSelect
                v-model="formData.jenis_pelatihan"
                :items="['In House', 'Public Course', 'Sertifikasi', 'Sertifikasi Mandatory', 'Beasiswa', 'Keanggotaan']"
                density="compact"
                variant="outlined"
                hide-details
                class="mb-3"
              />

              <div class="text-caption text-purple font-weight-bold mb-1">Metode</div>
              <VSelect
                v-model="formData.metode"
                :items="['Online', 'Offline', 'Hybrid']"
                density="compact"
                variant="outlined"
                hide-details
                class="mb-3"
              />

              <div class="text-caption text-purple font-weight-bold mb-1">Penyelenggara</div>
              <VTextField v-model="formData.penyelenggara" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Kompetensi Utama</div>
              <VTextField v-model="formData.kompetensi_utama" density="compact" variant="outlined" hide-details class="mb-3" />

              <VRow>
                <VCol cols="6">
                  <div class="text-caption text-purple font-weight-bold mb-1">Mulai</div>
                  <VTextField v-model="formData.mulai" type="date" density="compact" variant="outlined" hide-details />
                </VCol>
                <VCol cols="6">
                  <div class="text-caption text-purple font-weight-bold mb-1">Selesai</div>
                  <VTextField v-model="formData.selesai" type="date" density="compact" variant="outlined" hide-details />
                </VCol>
              </VRow>

              <VRow class="mt-1">
                <VCol cols="6">
                  <div class="text-caption text-purple font-weight-bold mb-1">Jam Mulai</div>
                  <VTextField v-model="formData.jam_mulai" type="time" density="compact" variant="outlined" hide-details />
                </VCol>
                <VCol cols="6">
                  <div class="text-caption text-purple font-weight-bold mb-1">Jam Selesai</div>
                  <VTextField v-model="formData.jam_selesai" type="time" density="compact" variant="outlined" hide-details />
                </VCol>
              </VRow>

              <VRow class="mt-1">
                <VCol cols="6">
                  <div class="text-caption text-purple font-weight-bold mb-1">Jumlah Hari</div>
                  <VTextField v-model.number="formData.jumlah_hari" type="number" min="1" density="compact" variant="outlined" hide-details />
                </VCol>
                <VCol cols="6">
                  <div class="text-caption text-purple font-weight-bold mb-1">Durasi (Jam)</div>
                  <VTextField v-model.number="formData.durasi_jam" type="number" step="0.5" density="compact" variant="outlined" hide-details />
                </VCol>
              </VRow>
            </VCol>

            <VCol cols="12" md="6">
              <div class="text-caption text-purple font-weight-bold mb-1">Tahun Anggaran</div>
              <VTextField v-model.number="formData.tahun_anggaran" type="number" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Jenis Kelamin</div>
              <VSelect
                v-model="formData.jenis_kelamin"
                :items="['Laki-Laki', 'Perempuan']"
                density="compact"
                variant="outlined"
                hide-details
                class="mb-3"
              />

              <div class="text-caption text-purple font-weight-bold mb-1">Kehadiran</div>
              <VSelect
                v-model="formData.kehadiran"
                :items="['Hadir', 'On Going', 'Tidak Hadir']"
                density="compact"
                variant="outlined"
                hide-details
                class="mb-3"
              />

              <div class="text-caption text-purple font-weight-bold mb-1">Status Pelatihan</div>
              <VSelect
                v-model="formData.status_pelatihan"
                :items="['Done', 'On Going', 'Cancel']"
                density="compact"
                variant="outlined"
                hide-details
                class="mb-3"
              />

              <div class="text-caption text-purple font-weight-bold mb-1">Lulus / Tidak Lulus</div>
              <VSelect
                v-model="formData.lulus_tidak_lulus"
                :items="['Lulus', 'Tidak Lulus', 'On Going']"
                density="compact"
                variant="outlined"
                hide-details
                class="mb-3"
              />

              <VRow>
                <VCol cols="6">
                  <div class="text-caption text-purple font-weight-bold mb-1">Pre Test</div>
                  <VTextField v-model.number="formData.pre_test" type="number" density="compact" variant="outlined" hide-details />
                </VCol>
                <VCol cols="6">
                  <div class="text-caption text-purple font-weight-bold mb-1">Post Test</div>
                  <VTextField v-model.number="formData.post_test" type="number" density="compact" variant="outlined" hide-details />
                </VCol>
              </VRow>

              <div class="text-caption text-purple font-weight-bold mt-3 mb-1">Nilai Evaluasi Pengajar</div>
              <VTextField v-model.number="formData.nilai_evaluasi_pelaksanaan" type="number" density="compact" variant="outlined" hide-details class="mb-3" />

              <!-- Biaya section -->
              <div style="background:rgba(var(--v-theme-primary), 0.08);border-radius:8px;padding:12px;margin-top:4px;">
                <div class="text-caption text-purple font-weight-bold mb-2">Biaya (Rp)</div>
                <VRow dense>
                  <VCol cols="6">
                    <div class="text-caption mb-1">Biaya Training</div>
                    <VTextField v-model.number="formData.biaya_training" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                  <VCol cols="6">
                    <div class="text-caption mb-1">Biaya Akomodasi</div>
                    <VTextField v-model.number="formData.biaya_akomodasi" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                  <VCol cols="6">
                    <div class="text-caption mb-1">Biaya Konsumsi</div>
                    <VTextField v-model.number="formData.biaya_konsumsi" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                  <VCol cols="6">
                    <div class="text-caption mb-1">Biaya Transportasi</div>
                    <VTextField v-model.number="formData.biaya_transportasi" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                  <VCol cols="6">
                    <div class="text-caption mb-1">Uang Saku</div>
                    <VTextField v-model.number="formData.uang_saku" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                  <VCol cols="6">
                    <div class="text-caption mb-1">Biaya Lain-Lain</div>
                    <VTextField v-model.number="formData.biaya_lainlain" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                  <VCol cols="12">
                    <div class="text-caption mb-1 font-weight-bold">Total</div>
                    <VTextField v-model.number="formData.total" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                </VRow>
              </div>
            </VCol>
          </VRow>
        </VCardText>
        <VCardActions style="padding:12px 24px;border-top:1px solid #f0eaff;justify-content:flex-end;gap:8px;">
          <VBtn variant="text" @click="isModalVisible = false">Batal</VBtn>
          <VBtn color="primary" :loading="isSaving" @click="saveItem">
            {{ isEditing ? 'Simpan Perubahan' : 'Tambah Data' }}
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- ── Delete Confirmation ────────────────────────────────────────────── -->
    <VDialog v-model="deleteDialog" max-width="400">
      <VCard>
        <VCardTitle class="pt-5 pl-5" style="font-weight:700;color:#c62828;">Konfirmasi Hapus</VCardTitle>
        <VCardText>
          Apakah Anda yakin ingin menghapus data training
          <strong>{{ itemToDelete?.judul_pelatihan }}</strong>
          untuk <strong>{{ itemToDelete?.nama_karyawan }}</strong>?
          <br><span class="text-caption text-grey">Tindakan ini tidak dapat dibatalkan.</span>
        </VCardText>
        <VCardActions class="justify-end pa-4">
          <VBtn variant="text" @click="deleteDialog = false">Batal</VBtn>
          <VBtn color="error" :loading="isDeleting" @click="deleteItem">Hapus</VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- ── Snackbar ───────────────────────────────────────────────────────── -->
    <VSnackbar v-model="snackbar.show" :color="snackbar.color" :timeout="3000" location="bottom right">
      {{ snackbar.message }}
      <template #actions>
        <VBtn variant="text" @click="snackbar.show = false">Tutup</VBtn>
      </template>
    </VSnackbar>
  </div>
</template>
<!-- coded by: Hita Pradipta Heroestyo -->
