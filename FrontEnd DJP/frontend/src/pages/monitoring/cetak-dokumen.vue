<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import {
  batchDownloadDJPPdfs,
  downloadSingleDJPPdf,
  sanitizeJobTitleFilename,
} from '@/utils/djp-pdf'
import smfLogo from '@images/logo-smf-orig.svg'

const userData = useCookie<any>('userData')

const parsedUser = computed(() => {
  if (!userData.value)
    return null

  return typeof userData.value === 'string' ? JSON.parse(userData.value) : userData.value
})

const canDeleteDJP = computed(() => {
  const role = (parsedUser.value?.role || '').toLowerCase()
  const divisi = (parsedUser.value?.divisi || '').toLowerCase()
  const roleId = Number(parsedUser.value?.role_id)

  return roleId === 1 || role === 'super admin' || divisi.includes('sdm') || divisi.includes('sumber daya manusia')
})

const isDeleteDialogOpen = ref(false)
const deletingDJPItem = ref<JobTitleListItem | null>(null)
const isDeletingDJP = ref(false)
const deleteNotification = ref({ show: false, message: '', color: 'success' })

const handleDeleteDJP = async () => {
  if (!deletingDJPItem.value)
    return
  isDeletingDJP.value = true
  try {
    const res = await fetch(`${API_BASE_URL}/api/djp/delete`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        id: deletingDJPItem.value.id,
        user_role: parsedUser.value?.role || '',
        user_divisi: parsedUser.value?.divisi || '',
      }),
    })

    const json = await res.json()
    if (json.success) {
      deleteNotification.value = {
        show: true,
        message: json.message || 'Dokumen DJP berhasil dihapus.',
        color: 'success',
      }
      isDeleteDialogOpen.value = false
      deletingDJPItem.value = null
      await fetchJobTitles()
    }
    else {
      deleteNotification.value = {
        show: true,
        message: `Gagal menghapus: ${json.message || 'Terjadi kesalahan'}`,
        color: 'error',
      }
    }
  }
  catch (err: any) {
    console.error('Gagal menghapus DJP:', err)
    deleteNotification.value = {
      show: true,
      message: `Gagal menghubungi server: ${err.message}`,
      color: 'error',
    }
  }
  finally {
    isDeletingDJP.value = false
  }
}

interface JobTitleListItem {
  id: number
  job_title: string
  divisi: string
  jenjang: string
  code: string
  status_verifikasi: string
  tgl_approved: string
  year?: number
  version?: number
  is_firm?: boolean
  parent_djp_id?: number
  status?: string
}

interface TJUItem {
  no: number
  id_tju: string
  tanggung_jawab_utama: string
  output: string
  kpi: string
  tingkat_kepentingan: string
  kewenangan: string
}

interface AktivitasItem {
  no: number
  id: number
  tanggung_jawab_utama: string
  aktivitas: string
}

interface LingkunganItem {
  no: number
  id_lingkungan: number
  lingkungan_kerja: string
  skala: number
}

interface HubunganKerjaItem {
  no: number
  pihak: string
  is_informatif: boolean
  is_konsultatif: boolean
  is_koordinatif: boolean
  deskripsi: string
}

interface PendidikanItem {
  no: number
  tingkat_pendidikan: string
  jurusan: string
}

interface PengalamanItem {
  no: number
  lama_pengalaman: string
  bidang: string
}

interface KompetensiItem {
  no?: number
  id?: number
  kode: string
  nama: string
  kategori: string
  standar_level: number
}

interface MasterKompetensi {
  id: number
  kode: string
  nama: string
  kategori: string
  urutan: number
}

interface DJPDetail {
  id: number
  job_title: string
  kode_dokumen: string
  direktorat: string
  divisi: string
  jenjang: string
  atasan_langsung: string
  bawahan_langsung: string[]
  created_reviewed_date: string
  created_reviewed_by: string
  last_updated_date: string
  last_updated_by: string
  approved_date: string
  approved_by: string
  status_verifikasi: string
  misi_jabatan: string
  penjelasan: string
  tju_list: TJUItem[]
  aktivitas_list: AktivitasItem[]
  lingkungan_kerja: LingkunganItem[]
  hubungan_internal: HubunganKerjaItem[]
  hubungan_eksternal: HubunganKerjaItem[]
  pendidikan_list: PendidikanItem[]
  sertifikat_list: string[]
  pengalaman_list: PengalamanItem[]
  kompetensi: string
  kompetensi_list?: KompetensiItem[]
  year?: number
  version?: number
  is_firm?: boolean
  parent_djp_id?: number
  catatan_penyesuaian?: string
  reviewed_by_kabag?: string
  reviewed_kabag_at?: string
  approved_by_kadiv?: string
  approved_kadiv_at?: string
}

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8088'

const listData = ref<JobTitleListItem[]>([])
const isLoadingList = ref(false)
const isLoadingDetail = ref(false)
const errorMessage = ref('')

const itemsPerPage = ref(10)
const selectedDivisi = ref('Semua Divisi')
const selectedYear = ref('Semua Tahun')
const selectedStatus = ref('Semua Status')
const sortBy = ref('year_desc')
const searchQuery = ref('')
const currentPage = ref(1)

const yearOptions = computed(() => {
  const set = new Set<number>()

  listData.value.forEach(item => {
    if (item.year)
      set.add(item.year)
  })
  set.add(2026)
  set.add(2025)

  const sorted = Array.from(set).sort((a, b) => b - a)

  return ['Semua Tahun', ...sorted.map(String)]
})

const statusOptions = [
  'Semua Status',
  'Firm (Acuan)',
  'Histori',
  'Menunggu Persetujuan Kabag',
  'Menunggu Persetujuan Kadiv',
  'Draft',
]

const sortOptions = [
  { title: 'Tahun: Terbaru ke Terlama (2026 -> 2025)', value: 'year_desc' },
  { title: 'Tahun: Terlama ke Terbaru (2025 -> 2026)', value: 'year_asc' },
  { title: 'Nama Jabatan (A - Z)', value: 'title_asc' },
  { title: 'Nama Jabatan (Z - A)', value: 'title_desc' },
  { title: 'Versi Dokumen (v2 -> v1)', value: 'version_desc' },
]

// Preview & Edit modal
const isPreviewModalOpen = ref(false)
const isEditMode = ref(false)
const isSavingEdit = ref(false)
const selectedDJP = ref<DJPDetail | null>(null)
const editNotification = ref({ show: false, message: '', color: 'success' })

// History modal state
const isHistoryModalOpen = ref(false)
const historyList = ref<any[]>([])
const isLoadingHistory = ref(false)
const selectedHistoryJobTitle = ref('')

const openHistoryModal = async (item: JobTitleListItem) => {
  selectedHistoryJobTitle.value = item.job_title
  isHistoryModalOpen.value = true
  isLoadingHistory.value = true
  historyList.value = []
  try {
    const res = await fetch(`${API_BASE_URL}/api/djp/history?job_title=${encodeURIComponent(item.job_title)}`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data))
      historyList.value = json.data
  }
  catch (err) {
    console.error('Gagal mengambil histori DJP:', err)
  }
  finally {
    isLoadingHistory.value = false
  }
}

const previewHistoryItem = (historyItem: any) => {
  isHistoryModalOpen.value = false
  fetchDJPDetail(historyItem.id)
}

// Penyesuaian / Revisi DJP Modal State
const isAdjustModalOpen = ref(false)
const isSubmittingAdjust = ref(false)
const adjustActiveTab = ref(0)

const adjustForm = ref({
  parent_djp_id: 0,
  parent_job_title: '',
  parent_version: 1,
  parent_year: 2026,
  year: 2026,
  job_title: '',
  divisi: '',
  bagian: '',
  jenjang: '',
  atasan_langsung: '',
  bawahan_langsung: [] as string[],
  misi_jabatan: '',
  penjelasan: '',
  catatan_penyesuaian: '',
  tju_list: [] as TJUItem[],
  aktivitas_list: [] as AktivitasItem[],
  kompetensi_list: [] as KompetensiItem[],
  pendidikan_list: [] as PendidikanItem[],
  pengalaman_list: [] as PengalamanItem[],
  sertifikat_list: [] as string[],
  lingkungan_kerja: [] as LingkunganItem[],
  hubungan_internal: [] as HubunganKerjaItem[],
  hubungan_eksternal: [] as HubunganKerjaItem[],
})

const openAdjustModal = (djp: DJPDetail) => {
  adjustForm.value = {
    parent_djp_id: djp.id,
    parent_job_title: djp.job_title,
    parent_version: djp.version || 1,
    parent_year: djp.year || 2026,
    year: djp.year || 2026,
    job_title: djp.job_title,
    divisi: djp.divisi || '',
    bagian: '',
    jenjang: djp.jenjang || '',
    atasan_langsung: djp.atasan_langsung || '',
    bawahan_langsung: djp.bawahan_langsung ? [...djp.bawahan_langsung] : [],
    misi_jabatan: djp.misi_jabatan || '',
    penjelasan: djp.penjelasan || '',
    catatan_penyesuaian: '',
    tju_list: djp.tju_list ? JSON.parse(JSON.stringify(djp.tju_list)) : [],
    aktivitas_list: djp.aktivitas_list ? JSON.parse(JSON.stringify(djp.aktivitas_list)) : [],
    kompetensi_list: djp.kompetensi_list ? JSON.parse(JSON.stringify(djp.kompetensi_list)) : [],
    pendidikan_list: djp.pendidikan_list ? JSON.parse(JSON.stringify(djp.pendidikan_list)) : [],
    pengalaman_list: djp.pengalaman_list ? JSON.parse(JSON.stringify(djp.pengalaman_list)) : [],
    sertifikat_list: djp.sertifikat_list ? [...djp.sertifikat_list] : [],
    lingkungan_kerja: djp.lingkungan_kerja ? JSON.parse(JSON.stringify(djp.lingkungan_kerja)) : [],
    hubungan_internal: djp.hubungan_internal ? JSON.parse(JSON.stringify(djp.hubungan_internal)) : [],
    hubungan_eksternal: djp.hubungan_eksternal ? JSON.parse(JSON.stringify(djp.hubungan_eksternal)) : [],
  }
  adjustActiveTab.value = 0
  isAdjustModalOpen.value = true
}

const submitAdjustment = async () => {
  if (!adjustForm.value.catatan_penyesuaian.trim()) {
    alert('Mohon isi Catatan / Justifikasi Penyesuaian terlebih dahulu.')

    return
  }
  isSubmittingAdjust.value = true
  try {
    const res = await fetch(`${API_BASE_URL}/api/djp/adjust`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        ...adjustForm.value,
        created_by: 'Staf / Maker Divisi',
      }),
    })

    const json = await res.json()
    if (json.success) {
      editNotification.value = {
        show: true,
        message: `Pengajuan penyesuaian DJP untuk "${adjustForm.value.job_title}" berhasil diajukan ke Kepala Bagian. Dokumen acuan sebelumnya tersimpan sebagai histori.`,
        color: 'success',
      }
      isAdjustModalOpen.value = false
      isPreviewModalOpen.value = false
      fetchJobTitles()
    }
    else {
      alert(`Gagal mengajukan penyesuaian: ${json.message || 'Terjadi kesalahan'}`)
    }
  }
  catch (err: any) {
    alert(`Gagal menghubungi backend: ${err.message}`)
  }
  finally {
    isSubmittingAdjust.value = false
  }
}

const addAdjustTJU = () => {
  const newNo = adjustForm.value.tju_list.length + 1

  adjustForm.value.tju_list.push({
    no: newNo,
    id_tju: String(newNo),
    tanggung_jawab_utama: '',
    output: '',
    kpi: '',
    tingkat_kepentingan: '20%',
    kewenangan: '',
  })
}

const removeAdjustTJU = (idx: number) => {
  adjustForm.value.tju_list.splice(idx, 1)
  adjustForm.value.tju_list.forEach((item, i) => { item.no = i + 1 })
}

const addAdjustAktivitas = () => {
  adjustForm.value.aktivitas_list.push({
    no: adjustForm.value.aktivitas_list.length + 1,
    id: 0,
    tanggung_jawab_utama: adjustForm.value.tju_list[0]?.tanggung_jawab_utama || '',
    aktivitas: '',
  })
}

const removeAdjustAktivitas = (idx: number) => {
  adjustForm.value.aktivitas_list.splice(idx, 1)
  adjustForm.value.aktivitas_list.forEach((item, i) => { item.no = i + 1 })
}

const addAdjustKompetensi = () => {
  if (!selectedNewKompetensiKode.value) {
    alert('Pilih kompetensi dari master kamus')

    return
  }
  const found = masterKompetensiList.value.find(m => m.kode === selectedNewKompetensiKode.value)
  if (!found)
    return
  if (adjustForm.value.kompetensi_list.some(k => k.kode === found.kode)) {
    alert(`Kompetensi [${found.kode}] sudah ada dalam profil jabatan ini.`)

    return
  }
  adjustForm.value.kompetensi_list.push({
    no: adjustForm.value.kompetensi_list.length + 1,
    kode: found.kode,
    nama: found.nama,
    kategori: found.kategori,
    standar_level: selectedNewKompetensiLevel.value || 3,
  })
  selectedNewKompetensiKode.value = null
  selectedNewKompetensiLevel.value = 3
}

const removeAdjustKompetensi = (idx: number) => {
  adjustForm.value.kompetensi_list.splice(idx, 1)
  adjustForm.value.kompetensi_list.forEach((item, i) => { item.no = i + 1 })
}

const addAdjustPendidikan = () => {
  adjustForm.value.pendidikan_list.push({
    no: adjustForm.value.pendidikan_list.length + 1,
    tingkat_pendidikan: 'S1',
    jurusan: '',
  })
}

const removeAdjustPendidikan = (idx: number) => {
  adjustForm.value.pendidikan_list.splice(idx, 1)
  adjustForm.value.pendidikan_list.forEach((item, i) => { item.no = i + 1 })
}

const addAdjustPengalaman = () => {
  adjustForm.value.pengalaman_list.push({
    no: adjustForm.value.pengalaman_list.length + 1,
    lama_pengalaman: '1 - 3 Tahun',
    bidang: '',
  })
}

const removeAdjustPengalaman = (idx: number) => {
  adjustForm.value.pengalaman_list.splice(idx, 1)
  adjustForm.value.pengalaman_list.forEach((item, i) => { item.no = i + 1 })
}

const addAdjustSertifikat = () => {
  adjustForm.value.sertifikat_list.push('')
}

const removeAdjustSertifikat = (idx: number) => {
  adjustForm.value.sertifikat_list.splice(idx, 1)
}

// Fetch all Job Titles from Backend API (djp_db & mst_so)
const fetchJobTitles = async () => {
  isLoadingList.value = true
  errorMessage.value = ''
  try {
    const res = await fetch(`${API_BASE_URL}/api/pegawai/list`)
    if (!res.ok)
      throw new Error(`HTTP error ${res.status}`)
    const json = await res.json()
    if (json.success && json.data)
      listData.value = json.data
  }
  catch (err: any) {
    console.error('Gagal mengambil daftar dokumen DJP:', err)
    errorMessage.value = 'Gagal terhubung ke backend DJP. Pastikan server backend sedang berjalan.'
  }
  finally {
    isLoadingList.value = false
  }
}

// Fetch complete DJP document by ID
const fetchDJPDetail = async (id: number) => {
  isLoadingDetail.value = true
  errorMessage.value = ''
  isEditMode.value = false
  try {
    const res = await fetch(`${API_BASE_URL}/api/pegawai/${id}`)
    if (!res.ok)
      throw new Error(`HTTP error ${res.status}`)
    const json = await res.json()
    if (json.success && json.data) {
      selectedDJP.value = json.data
      isPreviewModalOpen.value = true
    }
  }
  catch (err: any) {
    console.error(`Gagal mengambil detail DJP ID ${id}:`, err)
    alert(`Gagal mengambil dokumen DJP ID ${id}. Silakan periksa koneksi backend.`)
  }
  finally {
    isLoadingDetail.value = false
  }
}

// Save modified DJP document back to backend
const handleSaveEdit = async () => {
  if (!selectedDJP.value)
    return
  isSavingEdit.value = true
  try {
    const res = await fetch(`${API_BASE_URL}/api/pegawai/update`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(selectedDJP.value),
    })

    if (!res.ok)
      throw new Error(`HTTP error ${res.status}`)
    const json = await res.json()
    if (json.success) {
      editNotification.value = {
        show: true,
        message: 'Perubahan dokumen Distinct Job Profile berhasil disimpan ke database!',
        color: 'success',
      }
      isEditMode.value = false
      fetchJobTitles()
    }
  }
  catch (err: any) {
    console.error('Gagal menyimpan perubahan DJP:', err)
    editNotification.value = {
      show: true,
      message: `Gagal menyimpan perubahan: ${err.message}`,
      color: 'error',
    }
  }
  finally {
    isSavingEdit.value = false
  }
}

// Helper methods for dynamic row management during preview editing
const addTJURow = () => {
  if (!selectedDJP.value)
    return
  const newNo = selectedDJP.value.tju_list.length + 1

  selectedDJP.value.tju_list.push({
    no: newNo,
    id_tju: String(newNo),
    tanggung_jawab_utama: '',
    output: '',
    kpi: '',
    tingkat_kepentingan: '20%',
    kewenangan: '',
  })
}

const removeTJURow = (idx: number) => {
  if (!selectedDJP.value)
    return
  selectedDJP.value.tju_list.splice(idx, 1)
  selectedDJP.value.tju_list.forEach((item, i) => { item.no = i + 1 })
}

const addPendidikanRow = () => {
  if (!selectedDJP.value)
    return
  selectedDJP.value.pendidikan_list.push({
    no: selectedDJP.value.pendidikan_list.length + 1,
    tingkat_pendidikan: 'S1',
    jurusan: '',
  })
}

const removePendidikanRow = (idx: number) => {
  if (!selectedDJP.value)
    return
  selectedDJP.value.pendidikan_list.splice(idx, 1)
  selectedDJP.value.pendidikan_list.forEach((item, i) => { item.no = i + 1 })
}

const addSertifikatRow = () => {
  if (!selectedDJP.value)
    return
  selectedDJP.value.sertifikat_list.push('')
}

const removeSertifikatRow = (idx: number) => {
  if (!selectedDJP.value)
    return
  selectedDJP.value.sertifikat_list.splice(idx, 1)
}

const addPengalamanRow = () => {
  if (!selectedDJP.value)
    return
  selectedDJP.value.pengalaman_list.push({
    no: selectedDJP.value.pengalaman_list.length + 1,
    lama_pengalaman: '1 - 3 Tahun',
    bidang: '',
  })
}

const removePengalamanRow = (idx: number) => {
  if (!selectedDJP.value)
    return
  selectedDJP.value.pengalaman_list.splice(idx, 1)
  selectedDJP.value.pengalaman_list.forEach((item, i) => { item.no = i + 1 })
}

const addBawahanRow = () => {
  if (!selectedDJP.value)
    return
  selectedDJP.value.bawahan_langsung.push('')
}

const removeBawahanRow = (idx: number) => {
  if (!selectedDJP.value)
    return
  selectedDJP.value.bawahan_langsung.splice(idx, 1)
}

// ==========================================
// KOMPETENSI (MATRIKS & KAMUS MASTER)
// ==========================================
const masterKompetensiList = ref<MasterKompetensi[]>([])
const selectedNewKompetensiKode = ref<string | null>(null)
const selectedNewKompetensiLevel = ref<number>(3)
const isResettingKompetensi = ref(false)

const masterKompetensiOptions = computed(() => {
  return masterKompetensiList.value.map(item => ({
    title: `[${item.kode}] ${item.nama} - ${item.kategori.replace('KOMPETENSI ', '')}`,
    value: item.kode,
    category: item.kategori,
  }))
})

const fetchMasterKompetensi = async () => {
  try {
    const res = await fetch(`${API_BASE_URL}/api/competency/master`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data))
      masterKompetensiList.value = json.data
  }
  catch (err) {
    console.error('Gagal mengambil master kompetensi:', err)
  }
}

const addKompetensiFromMaster = () => {
  if (!selectedDJP.value)
    return
  if (!selectedDJP.value.kompetensi_list)
    selectedDJP.value.kompetensi_list = []

  if (!selectedNewKompetensiKode.value) {
    alert('Silakan pilih kompetensi yang ingin ditambahkan.')

    return
  }

  const found = masterKompetensiList.value.find(m => m.kode === selectedNewKompetensiKode.value)
  if (!found)
    return

  // Check if already in list
  const exists = selectedDJP.value.kompetensi_list.some(k => k.kode === found.kode)
  if (exists) {
    alert(`Kompetensi [${found.kode}] ${found.nama} sudah ada di dalam profil jabatan ini.`)

    return
  }

  selectedDJP.value.kompetensi_list.push({
    no: selectedDJP.value.kompetensi_list.length + 1,
    kode: found.kode,
    nama: found.nama,
    kategori: found.kategori,
    standar_level: selectedNewKompetensiLevel.value || 3,
  })

  // Reset selector
  selectedNewKompetensiKode.value = null
  selectedNewKompetensiLevel.value = 3
}

const removeKompetensiRow = (idx: number) => {
  if (!selectedDJP.value || !selectedDJP.value.kompetensi_list)
    return
  selectedDJP.value.kompetensi_list.splice(idx, 1)
  selectedDJP.value.kompetensi_list.forEach((item, i) => { item.no = i + 1 })
}

const loadStandardKompetensi = async () => {
  if (!selectedDJP.value || !selectedDJP.value.job_title)
    return
  isResettingKompetensi.value = true
  try {
    const res = await fetch(`${API_BASE_URL}/api/competency/by-job?job_title=${encodeURIComponent(selectedDJP.value.job_title)}`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      selectedDJP.value.kompetensi_list = json.data
      editNotification.value = {
        show: true,
        message: `Standar matriks kompetensi untuk "${selectedDJP.value.job_title}" berhasil dimuat dari database (${json.data.length} kompetensi)!`,
        color: 'info',
      }
    }
  }
  catch (err) {
    console.error('Gagal memuat standar kompetensi:', err)
    alert('Gagal memuat standar matriks kompetensi dari database.')
  }
  finally {
    isResettingKompetensi.value = false
  }
}

const getLevelBadgeStyle = (lvl: number) => {
  switch (lvl) {
    case 5:
      return { backgroundColor: '#002b49', color: '#ffffff', border: '1px solid #002b49' }
    case 4:
      return { backgroundColor: '#e0f2fe', color: '#0369a1', border: '1px solid #7dd3fc' }
    case 3:
      return { backgroundColor: '#f0fdf4', color: '#15803d', border: '1px solid #86efac' }
    case 2:
      return { backgroundColor: '#fefce8', color: '#a16207', border: '1px solid #fde047' }
    default:
      return { backgroundColor: '#f8fafc', color: '#475569', border: '1px solid #cbd5e1' }
  }
}

// Filter Options
const divisiOptions = computed(() => {
  const set = new Set<string>()

  listData.value.forEach(item => {
    if (item.divisi)
      set.add(item.divisi)
  })

  return ['Semua Divisi', ...Array.from(set).sort()]
})

// Filtered data table - mendukung filter tahun, status, divisi, pencarian, dan pengurutan
const filteredList = computed(() => {
  const result = listData.value.filter(item => {
    if (selectedDivisi.value !== 'Semua Divisi' && item.divisi !== selectedDivisi.value)
      return false

    if (selectedYear.value !== 'Semua Tahun' && String(item.year || 2026) !== selectedYear.value)
      return false

    if (selectedStatus.value !== 'Semua Status') {
      const st = item.status_verifikasi || item.status || ''
      if (selectedStatus.value === 'Firm (Acuan)') {
        if (!item.is_firm && st !== 'Firm')
          return false
      }
      else if (selectedStatus.value === 'Histori') {
        if (item.is_firm || (st !== 'Histori' && !st.includes('Histori')))
          return false
      }
      else if (st !== selectedStatus.value) {
        return false
      }
    }

    if (searchQuery.value) {
      const q = searchQuery.value.toLowerCase().trim()

      const match = item.job_title.toLowerCase().includes(q)
        || (item.divisi && item.divisi.toLowerCase().includes(q))
        || (item.code && item.code.toLowerCase().includes(q))

      if (!match)
        return false
    }

    return true
  })

  // Sort according to sortBy
  return result.sort((a, b) => {
    const yA = a.year || 2026
    const yB = b.year || 2026
    const tA = a.job_title || ''
    const tB = b.job_title || ''
    const vA = a.version || 1
    const vB = b.version || 1

    if (sortBy.value === 'year_desc') {
      if (yB !== yA)
        return yB - yA

      return tA.localeCompare(tB)
    }
    if (sortBy.value === 'year_asc') {
      if (yA !== yB)
        return yA - yB

      return tA.localeCompare(tB)
    }
    if (sortBy.value === 'title_asc')
      return tA.localeCompare(tB)

    if (sortBy.value === 'title_desc')
      return tB.localeCompare(tA)

    if (sortBy.value === 'version_desc') {
      if (vB !== vA)
        return vB - vA

      return tA.localeCompare(tB)
    }

    return 0
  })
})

const paginatedItems = computed(() => {
  const start = (currentPage.value - 1) * itemsPerPage.value

  return filteredList.value.slice(start, start + itemsPerPage.value)
})

const totalPages = computed(() => Math.ceil(filteredList.value.length / itemsPerPage.value) || 1)

const openPreview = (item: JobTitleListItem) => {
  fetchDJPDetail(item.id)
}

// ══════════════════════════════════════════════════════════════════
// BATCH SELECTION & PDF DOWNLOAD CAPABILITIES
// ══════════════════════════════════════════════════════════════════
const selectedItemIds = ref<Set<number>>(new Set())
const isBatchDialogOpen = ref(false)
const isBatchDownloading = ref(false)
const isSingleDownloadingId = ref<number | null>(null)

const batchProgress = ref({
  current: 0,
  total: 0,
  currentTitle: '',
  percent: 0,
})

const isAllSelected = computed(() => {
  if (paginatedItems.value.length === 0)
    return false

  return paginatedItems.value.every(item => selectedItemIds.value.has(item.id))
})

const isIndeterminate = computed(() => {
  const selectedCountOnPage = paginatedItems.value.filter(item => selectedItemIds.value.has(item.id)).length

  return selectedCountOnPage > 0 && selectedCountOnPage < paginatedItems.value.length
})

const toggleSelectAll = () => {
  if (isAllSelected.value)
    paginatedItems.value.forEach(item => selectedItemIds.value.delete(item.id))
  else
    paginatedItems.value.forEach(item => selectedItemIds.value.add(item.id))
}

const selectAllFiltered = () => {
  filteredList.value.forEach(item => selectedItemIds.value.add(item.id))
}

const clearSelection = () => {
  selectedItemIds.value.clear()
}

const toggleSelectItem = (item: JobTitleListItem) => {
  if (selectedItemIds.value.has(item.id))
    selectedItemIds.value.delete(item.id)
  else
    selectedItemIds.value.add(item.id)
}

// Download single PDF directly from table row
const handleDownloadSingleRow = async (item: JobTitleListItem) => {
  isSingleDownloadingId.value = item.id
  try {
    const res = await fetch(`${API_BASE_URL}/api/pegawai/${item.id}`)
    const json = await res.json()
    if (json.success && json.data)
      await downloadSingleDJPPdf(json.data)
    else
      alert(`Gagal mengambil dokumen: ${json.message || 'Data tidak ditemukan'}`)
  }
  catch (err: any) {
    console.error('Download single PDF error:', err)
    alert(`Gagal mengunduh PDF: ${err.message}`)
  }
  finally {
    isSingleDownloadingId.value = null
  }
}

// Download single PDF from modal preview
const handleDownloadCurrentModal = async () => {
  if (!selectedDJP.value)
    return
  isPrinting.value = true
  try {
    await downloadSingleDJPPdf(selectedDJP.value)
  }
  catch (err: any) {
    console.error('Download current PDF error:', err)
    alert(`Gagal mengunduh PDF: ${err.message}`)
  }
  finally {
    isPrinting.value = false
  }
}

// Execute batch download
const startBatchDownload = async (mode: 'individual' | 'zip') => {
  const selectedItems = listData.value.filter(item => selectedItemIds.value.has(item.id))
  if (selectedItems.length === 0) {
    alert('Pilih setidaknya satu dokumen DJP untuk diunduh.')

    return
  }

  isBatchDialogOpen.value = true
  isBatchDownloading.value = true
  batchProgress.value = {
    current: 0,
    total: selectedItems.length,
    currentTitle: '',
    percent: 0,
  }

  try {
    await batchDownloadDJPPdfs(selectedItems, API_BASE_URL, {
      mode,
      onProgress: (current, total, jobTitle) => {
        batchProgress.value = {
          current,
          total,
          currentTitle: jobTitle,
          percent: Math.round((current / total) * 100),
        }
      },
    })
  }
  catch (err: any) {
    console.error('Batch download error:', err)
    alert(`Terjadi kesalahan saat batch download: ${err.message}`)
  }
  finally {
    isBatchDownloading.value = false
  }
}

const isPrinting = ref(false)

const handlePrint = () => {
  if (!selectedDJP.value)
    return

  const printArea = document.getElementById('djp-printable-document')
  if (!printArea) {
    window.print()

    return
  }

  isPrinting.value = true

  // Hapus iframe print lama jika ada
  const existingIframe = document.getElementById('djp-print-iframe')
  if (existingIframe)
    existingIframe.remove()

  // Buat invisible iframe untuk isolasi cetak dokumen resmi DJP
  const iframe = document.createElement('iframe')

  iframe.id = 'djp-print-iframe'
  iframe.style.position = 'fixed'
  iframe.style.right = '0'
  iframe.style.bottom = '0'
  iframe.style.width = '0'
  iframe.style.height = '0'
  iframe.style.border = '0'
  document.body.appendChild(iframe)

  const iframeDoc = iframe.contentWindow?.document
  if (!iframeDoc) {
    isPrinting.value = false
    window.print()

    return
  }

  // Salin semua stylesheet yang ada di halaman utama
  const headStyles = Array.from(document.querySelectorAll('style, link[rel="stylesheet"]'))
    .map(el => el.outerHTML)
    .join('\n')

  // Styling khusus dokumen DJP cetak A4
  const customStyles = `
    @page {
      size: A4 portrait;
      margin: 10mm 12mm 12mm 12mm;
    }
    *, *::before, *::after {
      box-sizing: border-box !important;
      -webkit-print-color-adjust: exact !important;
      print-color-adjust: exact !important;
      color-adjust: exact !important;
    }
    html, body {
      margin: 0 !important;
      padding: 0 !important;
      background: #ffffff !important;
      font-family: 'Public Sans', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif !important;
      font-size: 9.5pt !important;
      color: #1a202c !important;
      line-height: 1.4 !important;
    }
    .djp-container, .djp-sheet {
      width: 100% !important;
      max-width: 100% !important;
      margin: 0 !important;
      padding: 0 !important;
    }
    .djp-approval-table {
      border-collapse: collapse !important;
      font-size: 9px !important;
      width: 320px !important;
      text-align: center !important;
      margin-left: auto !important;
    }
    .djp-approval-table th, .djp-approval-table td {
      border: 1px solid #718096 !important;
      padding: 3px 5px !important;
    }
    .djp-approval-table th {
      background-color: #e2e8f0 !important;
      font-weight: 700 !important;
    }
    .djp-doc-title {
      background-color: #002b49 !important;
      color: #ffffff !important;
      font-size: 13pt !important;
      font-weight: 800 !important;
      text-align: center !important;
      padding: 6px !important;
      letter-spacing: 0.8px !important;
      margin-bottom: 10px !important;
    }
    .djp-section-header {
      background-color: #002b49 !important;
      color: #ffffff !important;
      font-weight: 700 !important;
      font-size: 10pt !important;
      padding: 4px 8px !important;
      margin-top: 12px !important;
      margin-bottom: 2px !important;
      display: flex !important;
      align-items: center !important;
      gap: 6px !important;
    }
    .djp-section-desc {
      font-size: 8.5pt !important;
      color: #718096 !important;
      font-style: italic !important;
      margin-bottom: 6px !important;
    }
    .djp-content-box {
      border: 1px solid #718096 !important;
      padding: 8px 10px !important;
      min-height: 36px !important;
      font-size: 9pt !important;
      line-height: 1.5 !important;
      background-color: #ffffff !important;
    }
    .djp-table {
      border-collapse: collapse !important;
      font-size: 9pt !important;
      width: 100% !important;
      margin-bottom: 10px !important;
    }
    .djp-table th, .djp-table td {
      border: 1px solid #718096 !important;
      padding: 3px 6px !important;
      vertical-align: middle !important;
    }
    .djp-th-row th {
      background-color: #e2e8f0 !important;
      color: #1a202c !important;
      font-size: 8.5pt !important;
      font-weight: 700 !important;
    }
    .djp-page-break {
      height: 0 !important;
      break-before: page !important;
      page-break-before: always !important;
    }
    .text-center { text-align: center !important; }
    .text-right { text-align: right !important; }
    .font-weight-bold { font-weight: 700 !important; }
    .font-weight-medium { font-weight: 500 !important; }
    .font-weight-semibold { font-weight: 600 !important; }
    .text-caption { font-size: 8pt !important; }
    .text-body-2 { font-size: 8.5pt !important; }
    .text-uppercase { text-transform: uppercase !important; }
    .font-italic { font-style: italic !important; }
    .text-medium-emphasis { color: #64748b !important; }
    .d-flex { display: flex !important; }
    .align-center { align-items: center !important; }
    .align-start { align-items: flex-start !important; }
    .justify-space-between { justify-content: space-between !important; }
    .gap-1 { gap: 4px !important; }
    .gap-2 { gap: 8px !important; }
    .gap-3 { gap: 12px !important; }
    .mb-1 { margin-bottom: 4px !important; }
    .mb-2 { margin-bottom: 8px !important; }
    .mb-3 { margin-bottom: 10px !important; }
    .mb-4 { margin-bottom: 14px !important; }
    .mb-6 { margin-bottom: 18px !important; }
    .mt-2 { margin-top: 8px !important; }
    .w-100 { width: 100% !important; }
    .v-row { display: flex !important; flex-wrap: wrap !important; margin: -4px !important; }
    .v-col-12 { flex: 0 0 100% !important; max-width: 100% !important; padding: 4px !important; }
    .v-col-md-6 { flex: 0 0 50% !important; max-width: 50% !important; padding: 4px !important; }
    img { max-height: 50px !important; width: auto !important; }
    .no-print { display: none !important; }
  `

  iframeDoc.open()
  iframeDoc.write(`
    <!DOCTYPE html>
    <html>
      <head>
        <meta charset="utf-8">
        <title>Distinct Job Profile - ${selectedDJP.value.job_title}</title>
        ${headStyles}
        <style>${customStyles}</style>
      </head>
      <body>
        <div class="djp-sheet">
          ${printArea.innerHTML}
        </div>
      </body>
    </html>
  `)
  iframeDoc.close()

  const originalTitle = document.title
  const printTitle = `Distinct Job Profile - ${sanitizeJobTitleFilename(selectedDJP.value.job_title)}`
  const restoreTitle = () => {
    document.title = originalTitle
  }

  // Berikan waktu sejenak agar logo dan rendering dokumen selesai sebelum trigger print
  setTimeout(() => {
    isPrinting.value = false
    document.title = printTitle
    window.addEventListener('afterprint', restoreTitle, { once: true })
    iframe.contentWindow?.addEventListener('afterprint', restoreTitle, { once: true })
    try {
      iframe.contentWindow?.focus()
      iframe.contentWindow?.print()
    }
    catch (e) {
      console.error('Iframe print failed, falling back to window.print():', e)
      window.print()
    }
    setTimeout(restoreTitle, 5000)
  }, 400)
}

// Group activities by Tanggung Jawab Utama for clean rendering
const groupedAktivitas = computed(() => {
  if (!selectedDJP.value || !selectedDJP.value.aktivitas_list)
    return []

  const groups: { tju: string; items: AktivitasItem[] }[] = []
  const map = new Map<string, AktivitasItem[]>()

  selectedDJP.value.aktivitas_list.forEach(akt => {
    const tjuKey = akt.tanggung_jawab_utama || 'Aktivitas Umum'
    if (!map.has(tjuKey)) {
      map.set(tjuKey, [])
      groups.push({ tju: tjuKey, items: map.get(tjuKey)! })
    }
    map.get(tjuKey)!.push(akt)
  })

  return groups
})

onMounted(() => {
  fetchJobTitles()
  fetchMasterKompetensi()
})
</script>

<template>
  <div class="djp-container">
    <!-- 👉 Banner Card -->
    <VCard
      class="mb-5 elevation-0 border no-print"
      rounded="lg"
    >
      <VCardText class="d-flex align-center justify-space-between py-4 px-5 flex-wrap gap-4">
        <div class="d-flex align-center gap-x-4">
          <div
            class="d-flex align-center justify-center rounded-lg"
            style="background-color: rgba(0, 86, 144, 10%); block-size: 46px; inline-size: 46px;"
          >
            <VIcon
              icon="tabler-file-certificate"
              size="26"
              style="color: #005690;"
            />
          </div>
          <div>
            <h5
              class="text-h6 font-weight-bold mb-0"
              style="color: #005690;"
            >
              Cetak Dokumen DJP (Distinct Job Profile)
            </h5>
            <span class="text-body-2 text-medium-emphasis">
              Terhubung ke database <strong>djp_db</strong> dan Master Struktur Organisasi <strong>mst_so</strong>. Format resmi PT SMF (Persero).
            </span>
          </div>
        </div>

        <div class="d-flex align-center gap-2">
          <VChip
            color="primary"
            variant="tonal"
            class="font-weight-bold px-3"
          >
            <VIcon
              start
              icon="tabler-briefcase"
              size="18"
            />
            Total {{ listData.length }} Jabatan
          </VChip>
        </div>
      </VCardText>
    </VCard>

    <!-- Error Alert if Backend offline -->
    <VAlert
      v-if="errorMessage"
      type="error"
      variant="tonal"
      class="mb-4 no-print"
      closable
    >
      {{ errorMessage }}
    </VAlert>

    <!-- 👉 Table Container Card -->
    <VCard
      class="elevation-0 border no-print"
      rounded="lg"
    >
      <VCardText class="pb-3 pt-4 px-5">
        <div class="d-flex align-center justify-space-between flex-wrap gap-3">
          <div class="d-flex align-center flex-wrap gap-3">
            <!-- Entries per page -->
            <div style="inline-size: 85px;">
              <VSelect
                v-model="itemsPerPage"
                :items="[10, 25, 50, 80]"
                density="compact"
                variant="outlined"
                hide-details
              />
            </div>

            <!-- Filter Tahun -->
            <div style="inline-size: 135px;">
              <VSelect
                v-model="selectedYear"
                :items="yearOptions"
                label="Tahun"
                density="compact"
                variant="outlined"
                hide-details
                prepend-inner-icon="tabler-calendar"
              />
            </div>

            <!-- Filter Divisi -->
            <div style="inline-size: 220px;">
              <VSelect
                v-model="selectedDivisi"
                :items="divisiOptions"
                label="Divisi"
                density="compact"
                variant="outlined"
                hide-details
              />
            </div>

            <!-- Filter Status -->
            <div style="inline-size: 180px;">
              <VSelect
                v-model="selectedStatus"
                :items="statusOptions"
                label="Status Dokumen"
                density="compact"
                variant="outlined"
                hide-details
              />
            </div>

            <!-- Sort dropdown (Tahun / Nama) -->
            <div style="inline-size: 245px;">
              <VSelect
                v-model="sortBy"
                :items="sortOptions"
                item-title="title"
                item-value="value"
                label="Urutkan Dokumen"
                density="compact"
                variant="outlined"
                hide-details
                prepend-inner-icon="tabler-arrows-sort"
              />
            </div>

            <!-- Search input -->
            <div style="inline-size: 250px;">
              <VTextField
                v-model="searchQuery"
                placeholder="Cari jabatan, divisi, kode..."
                density="compact"
                variant="outlined"
                hide-details
                prepend-inner-icon="tabler-search"
                clearable
              />
            </div>
          </div>

          <div class="d-flex align-center gap-2">
            <VBtn
              variant="outlined"
              density="comfortable"
              prepend-icon="tabler-refresh"
              :loading="isLoadingList"
              @click="fetchJobTitles"
            >
              Refresh Data
            </VBtn>
            <VChip
              color="primary"
              variant="tonal"
              class="font-weight-bold"
            >
              Total: {{ filteredList.length }} Jabatan
            </VChip>
          </div>
        </div>
      </VCardText>

      <VDivider />

      <!-- 👉 BATCH ACTION TOOLBAR (Visible when 1 or more documents are selected) -->
      <VExpandTransition>
        <div
          v-if="selectedItemIds.size > 0"
          class="d-flex align-center justify-space-between px-5 py-3 flex-wrap gap-3"
          style="background: linear-gradient(135deg, #e0f2fe 0%, #f0fdf4 100%); border-block-end: 2px solid #005690;"
        >
          <div class="d-flex align-center flex-wrap gap-2">
            <VIcon
              icon="tabler-checkbox"
              color="primary"
              size="22"
            />
            <span
              class="font-weight-bold text-body-1"
              style="color: #002b49;"
            >
              {{ selectedItemIds.size }} Dokumen Terpilih
            </span>
            <span
              v-if="selectedItemIds.size < filteredList.length"
              class="text-caption text-medium-emphasis"
            >
              (dari total {{ filteredList.length }} jabatan)
            </span>
            <VBtn
              v-if="selectedItemIds.size < filteredList.length"
              size="x-small"
              variant="tonal"
              color="primary"
              class="text-capitalize ms-1 font-weight-bold"
              @click="selectAllFiltered"
            >
              Pilih Semua ({{ filteredList.length }})
            </VBtn>
          </div>

          <div class="d-flex align-center flex-wrap gap-2">
            <VBtn
              size="small"
              variant="flat"
              style="background-color: #005690; color: #fff;"
              class="text-capitalize font-weight-bold px-3"
              prepend-icon="tabler-download"
              :loading="isBatchDownloading"
              @click="startBatchDownload('individual')"
            >
              Batch Download PDF ({{ selectedItemIds.size }})
            </VBtn>

            <VBtn
              size="small"
              variant="outlined"
              color="primary"
              class="text-capitalize font-weight-bold px-3"
              prepend-icon="tabler-file-zip"
              :loading="isBatchDownloading"
              @click="startBatchDownload('zip')"
            >
              Unduh Sekaligus (.ZIP)
            </VBtn>

            <VBtn
              size="small"
              variant="text"
              color="secondary"
              class="text-capitalize"
              @click="clearSelection"
            >
              Batal
            </VBtn>
          </div>
        </div>
      </VExpandTransition>

      <!-- Data Table -->
      <VTable
        density="comfortable"
        class="text-no-wrap djp-table"
      >
        <thead>
          <tr>
            <th
              class="text-caption font-weight-bold text-medium-emphasis text-center"
              style="inline-size: 44px;"
            >
              <VCheckbox
                :model-value="isAllSelected"
                :indeterminate="isIndeterminate"
                density="compact"
                hide-details
                @update:model-value="toggleSelectAll"
              />
            </th>
            <th
              class="text-caption font-weight-bold text-medium-emphasis"
              style="inline-size: 40px;"
            >
              NO
            </th>
            <th
              class="text-caption font-weight-bold text-medium-emphasis text-center"
              style="inline-size: 90px;"
            >
              TAHUN
            </th>
            <th
              class="text-caption font-weight-bold text-medium-emphasis"
              style="inline-size: 140px;"
            >
              KODE (mst_so)
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              JOB TITLE (JABATAN)
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              DIVISI
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              JENJANG
            </th>
            <th
              class="text-caption font-weight-bold text-medium-emphasis text-center"
              style="inline-size: 65px;"
            >
              VERSI
            </th>
            <th
              class="text-caption font-weight-bold text-medium-emphasis text-center"
              style="inline-size: 130px;"
            >
              STATUS
            </th>
            <th
              class="text-caption font-weight-bold text-medium-emphasis text-center"
              style="inline-size: 180px;"
            >
              AKSI DOKUMEN
            </th>
          </tr>
        </thead>
        <tbody>
          <tr v-if="isLoadingList">
            <td
              colspan="10"
              class="text-center py-6"
            >
              <VProgressCircular
                indeterminate
                color="primary"
                class="me-2"
              />
              Memuat data jabatan dari database...
            </td>
          </tr>

          <tr
            v-for="(item, index) in paginatedItems"
            v-else
            :key="item.id"
            class="table-row-hover"
            :style="selectedItemIds.has(item.id) ? 'background-color: rgba(0, 86, 144, 0.05);' : ''"
          >
            <td
              class="text-center"
              style="inline-size: 44px;"
            >
              <VCheckbox
                :model-value="selectedItemIds.has(item.id)"
                density="compact"
                hide-details
                @update:model-value="toggleSelectItem(item)"
              />
            </td>
            <td class="text-body-2 text-medium-emphasis">
              {{ (currentPage - 1) * itemsPerPage + index + 1 }}.
            </td>
            <td class="text-center">
              <VChip
                size="small"
                :color="item.year === 2026 ? 'primary' : item.year === 2025 ? 'secondary' : 'info'"
                variant="flat"
                class="font-weight-bold"
              >
                <VIcon
                  start
                  size="13"
                  icon="tabler-calendar"
                />
                {{ item.year || 2026 }}
              </VChip>
            </td>
            <td>
              <VChip
                size="small"
                variant="outlined"
                color="primary"
                class="font-weight-medium font-monospace"
              >
                {{ item.code || '-' }}
              </VChip>
            </td>
            <td class="text-body-2 font-weight-bold text-high-emphasis">
              <div>{{ item.job_title }}</div>
              <span
                v-if="item.is_firm"
                class="text-caption font-weight-semibold"
                style="color: #28C76F;"
              >
                (Dokumen Acuan Resmi)
              </span>
            </td>
            <td class="text-body-2 text-medium-emphasis">
              {{ item.divisi }}
            </td>
            <td class="text-body-2 text-medium-emphasis">
              {{ item.jenjang }}
            </td>
            <td class="text-center">
              <VChip
                size="small"
                variant="tonal"
                color="primary"
                class="font-weight-bold"
              >
                v{{ item.version || 1 }}
              </VChip>
            </td>
            <td class="text-center">
              <VChip
                size="small"
                variant="flat"
                class="font-weight-medium"
                :style="item.is_firm || item.status_verifikasi === 'Firm'
                  ? 'background-color: rgba(40, 199, 111, 0.14); color: #28C76F;'
                  : item.status_verifikasi === 'Histori' || (!item.is_firm && item.status_verifikasi?.includes('Histori'))
                    ? 'background-color: rgba(108, 117, 125, 0.14); color: #6c757d;'
                    : item.status_verifikasi?.startsWith('Menunggu Persetujuan')
                      ? 'background-color: rgba(255, 159, 67, 0.14); color: #FF9F43;'
                      : 'background-color: rgba(0, 86, 144, 0.14); color: #005690;'"
              >
                <VIcon
                  start
                  size="13"
                  :icon="item.is_firm || item.status_verifikasi === 'Firm' ? 'tabler-circle-check' : item.status_verifikasi === 'Histori' ? 'tabler-history' : 'tabler-clock'"
                />
                {{ item.is_firm || item.status_verifikasi === 'Firm' ? 'Firm (Acuan)' : item.status_verifikasi }}
              </VChip>
            </td>
            <td class="text-center">
              <div class="d-flex align-center justify-center gap-1">
                <VBtn
                  size="small"
                  variant="tonal"
                  style="background-color: #005690; color: #fff;"
                  class="text-capitalize px-2 font-weight-medium"
                  @click="openPreview(item)"
                >
                  <VIcon
                    start
                    size="15"
                    icon="tabler-printer"
                  />
                  Preview
                </VBtn>
                <VBtn
                  size="small"
                  variant="tonal"
                  color="primary"
                  class="text-capitalize px-2 font-weight-medium"
                  :loading="isSingleDownloadingId === item.id"
                  title="Unduh file PDF dengan nama sesuai jabatan"
                  @click="handleDownloadSingleRow(item)"
                >
                  <VIcon
                    start
                    size="15"
                    icon="tabler-download"
                  />
                  Unduh PDF
                </VBtn>
                <VBtn
                  size="small"
                  variant="outlined"
                  color="secondary"
                  class="text-capitalize px-2 font-weight-medium"
                  @click="openHistoryModal(item)"
                >
                  <VIcon
                    start
                    size="15"
                    icon="tabler-history"
                  />
                  Histori
                </VBtn>
                <VBtn
                  v-if="canDeleteDJP"
                  size="small"
                  variant="outlined"
                  color="error"
                  class="text-capitalize px-2 font-weight-medium"
                  @click="() => { deletingDJPItem = item; isDeleteDialogOpen = true }"
                >
                  <VIcon
                    start
                    size="15"
                    icon="tabler-trash"
                  />
                  Hapus
                </VBtn>
              </div>
            </td>
          </tr>

          <tr v-if="!isLoadingList && paginatedItems.length === 0">
            <td
              colspan="10"
              class="text-center py-6 text-medium-emphasis"
            >
              Tidak ditemukan data dokumen DJP yang sesuai kriteria pencarian.
            </td>
          </tr>
        </tbody>
      </VTable>

      <VDivider />

      <!-- Footer Pagination -->
      <VCardText class="py-3 px-5 d-flex align-center justify-space-between flex-wrap gap-2">
        <span class="text-caption text-medium-emphasis">
          Menampilkan {{ filteredList.length > 0 ? (currentPage - 1) * itemsPerPage + 1 : 0 }} sampai
          {{ Math.min(currentPage * itemsPerPage, filteredList.length) }} dari {{ filteredList.length }} jabatan
        </span>
        <VPagination
          v-model="currentPage"
          :length="totalPages"
          :total-visible="5"
          density="compact"
          size="small"
        />
      </VCardText>
    </VCard>

    <!-- 👉 OFFICIAL DISTINCT JOB PROFILE (DJP) MODAL & PRINT VIEW -->
    <VDialog
      v-model="isPreviewModalOpen"
      max-width="1050"
      scrollable
    >
      <VCard
        rounded="lg"
        class="pa-0"
      >
        <!-- Dialog Header Toolbar (Hidden when Printing) -->
        <VCardTitle
          class="d-flex align-center justify-space-between py-3 px-5 border-b no-print flex-wrap gap-2"
          style="background-color: rgba(var(--v-theme-on-surface), 0.04);"
        >
          <div class="d-flex align-center gap-2">
            <VIcon
              icon="tabler-file-type-pdf"
              color="error"
              size="24"
            />
            <span
              class="text-subtitle-1 font-weight-bold"
              style="color: #005690;"
            >
              {{ isEditMode ? 'Edit Formulir DJP' : 'Preview Distinct Job Profile' }} (ID: #{{ selectedDJP?.id }} - {{ selectedDJP?.job_title }})
            </span>
          </div>

          <div class="d-flex align-center gap-2">
            <!-- Edit Form Toggle (hanya saat preview form saja) -->
            <VBtn
              size="small"
              :variant="isEditMode ? 'flat' : 'outlined'"
              :color="isEditMode ? 'secondary' : 'primary'"
              class="text-capitalize font-weight-bold"
              @click="isEditMode = !isEditMode"
            >
              <VIcon
                start
                size="16"
                :icon="isEditMode ? 'tabler-eye' : 'tabler-edit'"
              />
              {{ isEditMode ? 'Kembali ke Preview' : 'Edit Formulir' }}
            </VBtn>

            <!-- Save Button in Edit Mode -->
            <VBtn
              v-if="isEditMode"
              size="small"
              color="success"
              class="text-capitalize font-weight-bold"
              :loading="isSavingEdit"
              @click="handleSaveEdit"
            >
              <VIcon
                start
                size="16"
                icon="tabler-device-floppy"
              />
              Simpan Perubahan
            </VBtn>

            <!-- Ajukan Penyesuaian DJP Button (hanya tampil jika dokumen berstatus Firm) -->
            <VBtn
              v-if="selectedDJP?.is_firm || selectedDJP?.status_verifikasi === 'Firm'"
              size="small"
              color="primary"
              variant="flat"
              class="text-capitalize font-weight-bold"
              @click="openAdjustModal(selectedDJP)"
            >
              <VIcon
                start
                size="16"
                icon="tabler-git-branch"
              />
              Ajukan Penyesuaian DJP
            </VBtn>

            <!-- Unduh PDF Button in View Mode -->
            <VBtn
              v-if="!isEditMode"
              size="small"
              variant="outlined"
              color="primary"
              class="text-capitalize font-weight-bold px-3"
              :loading="isPrinting"
              :disabled="isPrinting"
              @click="handleDownloadCurrentModal"
            >
              <VIcon
                start
                size="16"
                icon="tabler-download"
              />
              Unduh PDF
            </VBtn>

            <!-- Print Button in View Mode -->
            <VBtn
              v-if="!isEditMode"
              size="small"
              class="text-capitalize font-weight-bold px-4"
              style="background-color: #005690; color: #fff;"
              :loading="isPrinting"
              :disabled="isPrinting"
              @click="handlePrint"
            >
              <VIcon
                start
                size="16"
                icon="tabler-printer"
              />
              Cetak / Print PDF
            </VBtn>

            <IconBtn
              size="small"
              @click="isPreviewModalOpen = false"
            >
              <VIcon
                icon="tabler-x"
                size="20"
              />
            </IconBtn>
          </div>
        </VCardTitle>

        <!-- Notification snackbar / alert for edit actions -->
        <VAlert
          v-if="editNotification.show"
          :type="editNotification.color as any"
          variant="tonal"
          class="ma-4 mb-0 no-print"
          closable
          @click:close="editNotification.show = false"
        >
          {{ editNotification.message }}
        </VAlert>

        <!-- Printable Document Body -->
        <VCardText
          class="pa-4 pa-md-8 print-document-container"
          style="background-color: #fff;"
        >
          <!-- Status Banner Dokumen DJP (Firm Acuan / Histori / Draft) -->
          <div
            v-if="selectedDJP && !isLoadingDetail"
            class="mb-4 no-print"
          >
            <VAlert
              v-if="selectedDJP.is_firm || selectedDJP.status_verifikasi === 'Firm'"
              type="success"
              variant="tonal"
              density="compact"
            >
              <div class="d-flex align-center justify-space-between flex-wrap gap-2">
                <div>
                  <div class="font-weight-bold">
                    Dokumen DJP Acuan Resmi (FIRM) - Tahun {{ selectedDJP.year || 2026 }} (Versi {{ selectedDJP.version || 1 }})
                  </div>
                  <div class="text-caption">
                    Dokumen ini adalah data acuan baku yang berlaku di PT Sarana Multigriya Finansial (Persero). Perubahan atau penyesuaian profil jabatan di masa depan akan mengacu pada dokumen ini dan memerlukan persetujuan berjenjang Kabag dan Kadiv.
                  </div>
                </div>
                <VBtn
                  size="small"
                  color="success"
                  variant="flat"
                  class="text-capitalize font-weight-bold"
                  @click="openAdjustModal(selectedDJP)"
                >
                  <VIcon
                    start
                    size="15"
                    icon="tabler-git-branch"
                  />
                  Ajukan Penyesuaian
                </VBtn>
              </div>
            </VAlert>

            <VAlert
              v-else-if="selectedDJP.status_verifikasi === 'Histori' || (!selectedDJP.is_firm && selectedDJP.status_verifikasi?.includes('Histori'))"
              color="secondary"
              variant="tonal"
              density="compact"
            >
              <div class="d-flex align-center gap-2">
                <VIcon
                  icon="tabler-history"
                  size="20"
                />
                <div>
                  <div class="font-weight-bold">
                    Arsip Histori Dokumen DJP - Tahun {{ selectedDJP.year }} (Versi {{ selectedDJP.version }})
                  </div>
                  <div class="text-caption">
                    Dokumen ini berstatus Histori sebagai rekam jejak versi terdahulu. Dokumen ini telah digantikan oleh penyesuaian yang lebih baru yang telah disetujui.
                  </div>
                </div>
              </div>
            </VAlert>

            <VAlert
              v-else-if="selectedDJP.status_verifikasi?.startsWith('Menunggu Persetujuan')"
              type="warning"
              variant="tonal"
              density="compact"
            >
              <div class="d-flex align-center gap-2">
                <VIcon
                  icon="tabler-clock"
                  size="20"
                />
                <div>
                  <div class="font-weight-bold">
                    {{ selectedDJP.status_verifikasi }} - Versi {{ selectedDJP.version }} (Tahun {{ selectedDJP.year }})
                  </div>
                  <div
                    v-if="selectedDJP.catatan_penyesuaian"
                    class="text-caption"
                  >
                    Justifikasi: {{ selectedDJP.catatan_penyesuaian }}
                  </div>
                </div>
              </div>
            </VAlert>
          </div>
          <div
            v-if="isLoadingDetail"
            class="text-center py-12"
          >
            <VProgressCircular
              indeterminate
              color="primary"
              size="48"
              class="mb-3"
            />
            <div class="text-body-1 font-weight-medium">
              Memuat data lengkap Distinct Job Profile...
            </div>
          </div>

          <div
            v-else-if="selectedDJP"
            class="djp-sheet"
          >
            <!--
              ══════════════════════════════════════════════════════════════
              MODE 1: INTERACTIVE EDIT FORM (HANYA SAAT PREVIEW)
              ══════════════════════════════════════════════════════════════
            -->
            <div
              v-if="isEditMode"
              class="djp-edit-form no-print"
            >
              <VAlert
                type="info"
                variant="tonal"
                class="mb-5"
              >
                Anda sedang dalam <strong>Mode Edit Formulir</strong>. Perubahan yang Anda lakukan pada data ini akan langsung disimpan ke database.
              </VAlert>

              <!-- Edit Bagian 1: Header & Struktur -->
              <VCard
                variant="outlined"
                class="mb-5 pa-4"
                rounded="lg"
              >
                <div class="text-subtitle-1 font-weight-bold mb-3 text-primary d-flex align-center gap-2">
                  <VIcon
                    icon="tabler-info-circle"
                    size="20"
                  />
                  Informasi Dokumen & Struktur Organisasi (mst_so)
                </div>
                <VRow>
                  <VCol
                    cols="12"
                    md="4"
                  >
                    <VTextField
                      v-model="selectedDJP.kode_dokumen"
                      label="Kode Dokumen (mst_so code)"
                      density="compact"
                      variant="outlined"
                    />
                  </VCol>
                  <VCol
                    cols="12"
                    md="4"
                  >
                    <VTextField
                      v-model="selectedDJP.direktorat"
                      label="Direktorat"
                      density="compact"
                      variant="outlined"
                    />
                  </VCol>
                  <VCol
                    cols="12"
                    md="4"
                  >
                    <VTextField
                      v-model="selectedDJP.divisi"
                      label="Divisi"
                      density="compact"
                      variant="outlined"
                    />
                  </VCol>
                  <VCol
                    cols="12"
                    md="6"
                  >
                    <VTextField
                      v-model="selectedDJP.atasan_langsung"
                      label="Atasan Langsung (mst_so)"
                      density="compact"
                      variant="outlined"
                    />
                  </VCol>
                  <VCol
                    cols="12"
                    md="6"
                  >
                    <VTextField
                      v-model="selectedDJP.jenjang"
                      label="Jenjang / Struktural"
                      density="compact"
                      variant="outlined"
                    />
                  </VCol>
                </VRow>

                <!-- Bawahan Langsung Editor -->
                <div class="mt-3">
                  <div class="d-flex align-center justify-space-between mb-2">
                    <span class="text-caption font-weight-bold text-uppercase text-medium-emphasis">
                      Bawahan Langsung (mst_so)
                    </span>
                    <VBtn
                      size="x-small"
                      variant="tonal"
                      color="primary"
                      @click="addBawahanRow"
                    >
                      <VIcon
                        start
                        size="14"
                        icon="tabler-plus"
                      /> Tambah Bawahan
                    </VBtn>
                  </div>
                  <div
                    v-if="selectedDJP.bawahan_langsung.length === 0"
                    class="text-caption font-italic text-medium-emphasis"
                  >
                    - Tidak ada bawahan langsung -
                  </div>
                  <div
                    v-for="(bwh, bIdx) in selectedDJP.bawahan_langsung"
                    :key="bIdx"
                    class="d-flex align-center gap-2 mb-2"
                  >
                    <VTextField
                      v-model="selectedDJP.bawahan_langsung[bIdx]"
                      density="compact"
                      variant="outlined"
                      placeholder="Nama Jabatan Bawahan"
                      hide-details
                    />
                    <IconBtn
                      size="small"
                      color="error"
                      @click="removeBawahanRow(bIdx)"
                    >
                      <VIcon
                        icon="tabler-trash"
                        size="18"
                      />
                    </IconBtn>
                  </div>
                </div>
              </VCard>

              <!-- Edit Bagian 2: Misi & Penjelasan -->
              <VCard
                variant="outlined"
                class="mb-5 pa-4"
                rounded="lg"
              >
                <div class="text-subtitle-1 font-weight-bold mb-3 text-primary d-flex align-center gap-2">
                  <VIcon
                    icon="tabler-target-arrow"
                    size="20"
                  />
                  Misi Jabatan & Penjelasan Pekerjaan
                </div>
                <VRow>
                  <VCol cols="12">
                    <VTextarea
                      v-model="selectedDJP.misi_jabatan"
                      label="Misi atau Tujuan Jabatan (Job Mission)"
                      rows="3"
                      density="compact"
                      variant="outlined"
                    />
                  </VCol>
                  <VCol cols="12">
                    <VTextarea
                      v-model="selectedDJP.penjelasan"
                      label="Penjelasan Pekerjaan (Job Illustration)"
                      rows="4"
                      density="compact"
                      variant="outlined"
                    />
                  </VCol>
                </VRow>
              </VCard>

              <!-- Edit Bagian 3: Tanggung Jawab Utama (TJU) -->
              <VCard
                variant="outlined"
                class="mb-5 pa-4"
                rounded="lg"
              >
                <div class="d-flex align-center justify-space-between mb-3">
                  <div class="text-subtitle-1 font-weight-bold text-primary d-flex align-center gap-2">
                    <VIcon
                      icon="tabler-award"
                      size="20"
                    />
                    Tanggung Jawab Utama (TJU)
                  </div>
                  <VBtn
                    size="small"
                    color="primary"
                    variant="tonal"
                    @click="addTJURow"
                  >
                    <VIcon
                      start
                      size="16"
                      icon="tabler-plus"
                    /> Tambah TJU
                  </VBtn>
                </div>

                <div
                  v-for="(tju, tIdx) in selectedDJP.tju_list"
                  :key="tIdx"
                  class="border pa-3 rounded-lg mb-3"
                  style="background-color: #fafbfc;"
                >
                  <div class="d-flex align-center justify-space-between mb-2">
                    <span class="font-weight-bold text-caption text-primary">
                      TJU #{{ tIdx + 1 }}
                    </span>
                    <VBtn
                      size="x-small"
                      color="error"
                      variant="text"
                      @click="removeTJURow(tIdx)"
                    >
                      <VIcon
                        start
                        size="14"
                        icon="tabler-trash"
                      /> Hapus
                    </VBtn>
                  </div>
                  <VRow>
                    <VCol
                      cols="12"
                      md="6"
                    >
                      <VTextField
                        v-model="tju.tanggung_jawab_utama"
                        label="Tanggung Jawab Utama"
                        density="compact"
                        variant="outlined"
                      />
                    </VCol>
                    <VCol
                      cols="12"
                      md="4"
                    >
                      <VTextField
                        v-model="tju.output"
                        label="Output"
                        density="compact"
                        variant="outlined"
                      />
                    </VCol>
                    <VCol
                      cols="12"
                      md="2"
                    >
                      <VTextField
                        v-model="tju.tingkat_kepentingan"
                        label="Tingkat Kepentingan (%)"
                        density="compact"
                        variant="outlined"
                      />
                    </VCol>
                    <VCol
                      cols="12"
                      md="6"
                    >
                      <VTextarea
                        v-model="tju.kpi"
                        label="KPI (Indikator Kinerja)"
                        rows="2"
                        density="compact"
                        variant="outlined"
                      />
                    </VCol>
                    <VCol
                      cols="12"
                      md="6"
                    >
                      <VTextarea
                        v-model="tju.kewenangan"
                        label="Kewenangan"
                        rows="2"
                        density="compact"
                        variant="outlined"
                      />
                    </VCol>
                  </VRow>
                </div>
              </VCard>

              <!-- Edit Bagian 4: Persyaratan Kerja (Pendidikan, Sertifikasi, Pengalaman, Kompetensi) -->
              <VCard
                variant="outlined"
                class="mb-5 pa-4"
                rounded="lg"
              >
                <div class="text-subtitle-1 font-weight-bold mb-3 text-primary d-flex align-center gap-2">
                  <VIcon
                    icon="tabler-school"
                    size="20"
                  />
                  Persyaratan Kerja & Kompetensi
                </div>

                <!-- Pendidikan -->
                <div class="mb-4">
                  <div class="d-flex align-center justify-space-between mb-2">
                    <span class="font-weight-bold text-caption text-uppercase text-medium-emphasis">
                      1. Pendidikan Kualifikasi
                    </span>
                    <VBtn
                      size="x-small"
                      variant="tonal"
                      color="primary"
                      @click="addPendidikanRow"
                    >
                      <VIcon
                        start
                        size="14"
                        icon="tabler-plus"
                      /> Tambah Pendidikan
                    </VBtn>
                  </div>
                  <div
                    v-for="(pend, pIdx) in selectedDJP.pendidikan_list"
                    :key="pIdx"
                    class="d-flex align-center gap-2 mb-2"
                  >
                    <div style="inline-size: 110px;">
                      <VSelect
                        v-model="pend.tingkat_pendidikan"
                        :items="['D3', 'S1', 'S2', 'S3']"
                        density="compact"
                        variant="outlined"
                        hide-details
                      />
                    </div>
                    <VTextField
                      v-model="pend.jurusan"
                      placeholder="Jurusan / Bidang Pendidikan"
                      density="compact"
                      variant="outlined"
                      hide-details
                    />
                    <IconBtn
                      size="small"
                      color="error"
                      @click="removePendidikanRow(pIdx)"
                    >
                      <VIcon
                        icon="tabler-trash"
                        size="18"
                      />
                    </IconBtn>
                  </div>
                </div>

                <!-- Sertifikasi -->
                <div class="mb-4">
                  <div class="d-flex align-center justify-space-between mb-2">
                    <span class="font-weight-bold text-caption text-uppercase text-medium-emphasis">
                      2. Sertifikasi
                    </span>
                    <VBtn
                      size="x-small"
                      variant="tonal"
                      color="primary"
                      @click="addSertifikatRow"
                    >
                      <VIcon
                        start
                        size="14"
                        icon="tabler-plus"
                      /> Tambah Sertifikat
                    </VBtn>
                  </div>
                  <div
                    v-for="(cert, cIdx) in selectedDJP.sertifikat_list"
                    :key="cIdx"
                    class="d-flex align-center gap-2 mb-2"
                  >
                    <VTextField
                      v-model="selectedDJP.sertifikat_list[cIdx]"
                      placeholder="Nama Sertifikasi"
                      density="compact"
                      variant="outlined"
                      hide-details
                    />
                    <IconBtn
                      size="small"
                      color="error"
                      @click="removeSertifikatRow(cIdx)"
                    >
                      <VIcon
                        icon="tabler-trash"
                        size="18"
                      />
                    </IconBtn>
                  </div>
                </div>

                <!-- Pengalaman -->
                <div class="mb-4">
                  <div class="d-flex align-center justify-space-between mb-2">
                    <span class="font-weight-bold text-caption text-uppercase text-medium-emphasis">
                      3. Pengalaman Kerja
                    </span>
                    <VBtn
                      size="x-small"
                      variant="tonal"
                      color="primary"
                      @click="addPengalamanRow"
                    >
                      <VIcon
                        start
                        size="14"
                        icon="tabler-plus"
                      /> Tambah Pengalaman
                    </VBtn>
                  </div>
                  <div
                    v-for="(exp, eIdx) in selectedDJP.pengalaman_list"
                    :key="eIdx"
                    class="d-flex align-center gap-2 mb-2"
                  >
                    <div style="inline-size: 150px;">
                      <VTextField
                        v-model="exp.lama_pengalaman"
                        placeholder="Lama (cth: 2 - 5 Tahun)"
                        density="compact"
                        variant="outlined"
                        hide-details
                      />
                    </div>
                    <VTextField
                      v-model="exp.bidang"
                      placeholder="Bidang Pengalaman"
                      density="compact"
                      variant="outlined"
                      hide-details
                    />
                    <IconBtn
                      size="small"
                      color="error"
                      @click="removePengalamanRow(eIdx)"
                    >
                      <VIcon
                        icon="tabler-trash"
                        size="18"
                      />
                    </IconBtn>
                  </div>
                </div>

                <!-- Bagian Kompetensi (Database Matriks & Kamus Kompetensi) -->
                <div class="mt-4 pt-3 border-t">
                  <div class="d-flex align-center justify-space-between mb-2 flex-wrap gap-2">
                    <div>
                      <div
                        class="font-weight-bold text-subtitle-2"
                        style="color: #002b49;"
                      >
                        <VIcon
                          icon="tabler-award"
                          size="18"
                          class="me-1 text-primary"
                        />
                        Persyaratan Standar Kompetensi Jabatan
                      </div>
                      <div class="text-caption text-medium-emphasis">
                        Daftar kompetensi yang dibutuhkan dan standar level kemahiran (1 - 5) dari Kamus Kompetensi SMF
                      </div>
                    </div>
                    <div class="d-flex align-center gap-2">
                      <VChip
                        size="small"
                        color="primary"
                        variant="tonal"
                        class="font-weight-bold"
                      >
                        {{ selectedDJP.kompetensi_list?.length || 0 }} Kompetensi
                      </VChip>
                      <VBtn
                        size="small"
                        variant="tonal"
                        color="info"
                        class="text-none"
                        :loading="isResettingKompetensi"
                        @click="loadStandardKompetensi"
                      >
                        <VIcon
                          start
                          size="14"
                          icon="tabler-database-import"
                        /> Muat Standar Database
                      </VBtn>
                    </div>
                  </div>

                  <!-- Card Input Tambah Kompetensi Baru ke Profil -->
                  <VCard
                    variant="flat"
                    class="border mb-3 pa-3"
                    rounded="lg"
                    style="background-color: rgba(var(--v-theme-on-surface), 0.04);"
                  >
                    <div
                      class="text-caption font-weight-bold mb-2 text-uppercase"
                      style="color: #002b49;"
                    >
                      <VIcon
                        icon="tabler-plus"
                        size="14"
                        class="me-1"
                      /> Tambah Kompetensi dari Kamus Master
                    </div>
                    <VRow
                      dense
                      align="center"
                    >
                      <VCol
                        cols="12"
                        md="7"
                      >
                        <VAutocomplete
                          v-model="selectedNewKompetensiKode"
                          :items="masterKompetensiOptions"
                          item-title="title"
                          item-value="value"
                          label="Pilih Kompetensi dari Kamus Master..."
                          placeholder="Ketik nama atau kode kompetensi (contoh: Integrity, Digital Literacy, dsb)"
                          density="compact"
                          variant="outlined"
                          hide-details
                          clearable
                        />
                      </VCol>
                      <VCol
                        cols="12"
                        sm="6"
                        md="3"
                      >
                        <VSelect
                          v-model="selectedNewKompetensiLevel"
                          :items="[
                            { title: 'Level 1 - Pemula / Dasar', value: 1 },
                            { title: 'Level 2 - Mampu Terbimbing', value: 2 },
                            { title: 'Level 3 - Mandiri / Mahir', value: 3 },
                            { title: 'Level 4 - Ahli / Berpengalaman', value: 4 },
                            { title: 'Level 5 - Pakar / Strategis', value: 5 },
                          ]"
                          label="Standar Level"
                          density="compact"
                          variant="outlined"
                          hide-details
                        />
                      </VCol>
                      <VCol
                        cols="12"
                        sm="6"
                        md="2"
                      >
                        <VBtn
                          block
                          color="primary"
                          class="font-weight-bold"
                          :disabled="!selectedNewKompetensiKode"
                          @click="addKompetensiFromMaster"
                        >
                          <VIcon
                            start
                            size="16"
                            icon="tabler-plus"
                          /> Tambah
                        </VBtn>
                      </VCol>
                    </VRow>
                  </VCard>

                  <!-- Tabel Daftar Kompetensi Jabatan -->
                  <div
                    v-if="selectedDJP.kompetensi_list && selectedDJP.kompetensi_list.length > 0"
                    class="border rounded-lg overflow-hidden mb-3"
                  >
                    <VTable
                      density="compact"
                      class="text-caption"
                    >
                      <thead>
                        <tr style="background-color: rgba(var(--v-theme-on-surface), 0.04);">
                          <th style="inline-size: 40px; text-align: center;">
                            No
                          </th>
                          <th style="inline-size: 80px; text-align: center;">
                            Kode
                          </th>
                          <th>Nama Kompetensi</th>
                          <th style="inline-size: 260px;">
                            Kelompok / Kategori
                          </th>
                          <th style="inline-size: 140px; text-align: center;">
                            Standar Level
                          </th>
                          <th style="inline-size: 50px; text-align: center;">
                            Aksi
                          </th>
                        </tr>
                      </thead>
                      <tbody>
                        <tr
                          v-for="(comp, cIdx) in selectedDJP.kompetensi_list"
                          :key="comp.kode || cIdx"
                        >
                          <td class="text-center font-weight-medium">
                            {{ cIdx + 1 }}
                          </td>
                          <td
                            class="text-center font-weight-bold"
                            style="color: #002b49;"
                          >
                            {{ comp.kode }}
                          </td>
                          <td>
                            <span class="font-weight-semibold">{{ comp.nama }}</span>
                          </td>
                          <td class="text-caption text-medium-emphasis">
                            {{ comp.kategori }}
                          </td>
                          <td class="text-center py-1">
                            <VSelect
                              v-model="comp.standar_level"
                              :items="[
                                { title: 'Level 1', value: 1 },
                                { title: 'Level 2', value: 2 },
                                { title: 'Level 3', value: 3 },
                                { title: 'Level 4', value: 4 },
                                { title: 'Level 5', value: 5 },
                              ]"
                              density="compact"
                              variant="outlined"
                              hide-details
                              style=" margin-inline: auto;max-inline-size: 110px;"
                            />
                          </td>
                          <td class="text-center">
                            <IconBtn
                              size="small"
                              color="error"
                              @click="removeKompetensiRow(cIdx)"
                            >
                              <VIcon
                                icon="tabler-trash"
                                size="16"
                              />
                            </IconBtn>
                          </td>
                        </tr>
                      </tbody>
                    </VTable>
                  </div>
                  <div
                    v-else
                    class="text-center py-5 text-medium-emphasis border rounded-lg mb-3"
                    style="background-color: #fafafa;"
                  >
                    <VIcon
                      icon="tabler-database-off"
                      size="28"
                      class="mb-1 text-disabled"
                    /><br>
                    Belum ada kompetensi yang terhubung dengan jabatan ini.<br>
                    <VBtn
                      size="small"
                      color="primary"
                      variant="outlined"
                      class="mt-2 text-none"
                      @click="loadStandardKompetensi"
                    >
                      <VIcon
                        start
                        size="14"
                        icon="tabler-database-import"
                      /> Muat Standar dari Database Matriks
                    </VBtn>
                  </div>

                  <!-- Catatan / Keterangan Kamus & Matriks -->
                  <div class="mt-2">
                    <VTextField
                      v-model="selectedDJP.kompetensi"
                      label="Catatan Tambahan Kamus & Matriks Kompetensi"
                      density="compact"
                      variant="outlined"
                      placeholder="Catatan regulasi, acuan kamus kompetensi, dsb..."
                      hide-details
                    />
                  </div>
                </div>
              </VCard>

              <!-- Bottom Action Bar inside Edit Form -->
              <div class="d-flex align-center justify-end gap-3 py-3 border-t">
                <VBtn
                  variant="outlined"
                  color="secondary"
                  @click="isEditMode = false"
                >
                  Batal
                </VBtn>
                <VBtn
                  color="success"
                  class="font-weight-bold"
                  :loading="isSavingEdit"
                  @click="handleSaveEdit"
                >
                  <VIcon
                    start
                    icon="tabler-device-floppy"
                  /> Simpan Perubahan ke Database
                </VBtn>
              </div>
            </div>

            <!--
              ══════════════════════════════════════════════════════════════
              MODE 2: OFFICIAL DISTINCT JOB PROFILE (DJP) DOCUMENT PREVIEW
              ══════════════════════════════════════════════════════════════
            -->
            <div
              v-else
              id="djp-printable-document"
              class="djp-print-area"
            >
              <!-- 1. KOP SURAT & APPROVAL TABLE -->
              <div class="d-flex align-start justify-space-between mb-3">
                <div class="d-flex align-center gap-3">
                  <img
                    :src="smfLogo"
                    alt="SMF Logo"
                    style="block-size: 55px; inline-size: auto;"
                  >
                </div>
                <div>
                  <table class="djp-approval-table">
                    <thead>
                      <tr>
                        <th>Created & Reviewed by</th>
                        <th>Last Updated by</th>
                        <th>Approved by</th>
                      </tr>
                    </thead>
                    <tbody>
                      <tr>
                        <td>{{ selectedDJP.created_reviewed_date }}</td>
                        <td>{{ selectedDJP.last_updated_date }}</td>
                        <td>{{ selectedDJP.approved_date }}</td>
                      </tr>
                      <tr>
                        <td class="font-weight-medium">
                          {{ selectedDJP.created_reviewed_by }}
                        </td>
                        <td class="font-weight-medium">
                          {{ selectedDJP.last_updated_by }}
                        </td>
                        <td class="font-weight-medium">
                          {{ selectedDJP.approved_by }}
                        </td>
                      </tr>
                    </tbody>
                  </table>
                </div>
              </div>

              <!-- 2. DISTINCT JOB PROFILE BANNER -->
              <div class="djp-main-banner text-center py-2 mb-0">
                DISTINCT JOB PROFILE
              </div>
              <div class="djp-sub-banner text-center py-1">
                {{ selectedDJP.kode_dokumen }} &nbsp;|&nbsp; {{ selectedDJP.direktorat }} &nbsp;|&nbsp; {{ selectedDJP.divisi }}
              </div>
              <div class="djp-title-banner text-center py-2 mb-3">
                {{ selectedDJP.job_title }}
              </div>

              <!-- 3. STRUKTUR ATASAN & BAWAHAN LANGSUNG (mst_so) -->
              <table class="djp-table mb-4 w-100">
                <tr>
                  <td style="inline-size: 50%; vertical-align: top;">
                    <div
                      class="font-weight-bold text-caption text-uppercase mb-1"
                      style="color: #002b49;"
                    >
                      Atasan Langsung
                    </div>
                    <div class="text-body-2 font-weight-semibold">
                      {{ selectedDJP.atasan_langsung }}
                    </div>
                  </td>
                  <td style="inline-size: 50%; vertical-align: top;">
                    <div
                      class="font-weight-bold text-caption text-uppercase mb-1"
                      style="color: #002b49;"
                    >
                      Bawahan Langsung
                    </div>
                    <div v-if="selectedDJP.bawahan_langsung && selectedDJP.bawahan_langsung.length > 0">
                      <div
                        v-for="(bawahan, bIdx) in selectedDJP.bawahan_langsung"
                        :key="bIdx"
                        class="text-body-2"
                      >
                        {{ bawahan }}
                      </div>
                    </div>
                    <div
                      v-else
                      class="text-caption text-medium-emphasis font-italic"
                    >
                      - Tidak ada bawahan langsung -
                    </div>
                  </td>
                </tr>
              </table>

              <!-- 4. SECTION: MISI ATAU TUJUAN JABATAN -->
              <div class="djp-section-header">
                MISI ATAU TUJUAN JABATAN <span class="font-italic font-weight-regular text-lowercase">Job Mission</span>
              </div>
              <div class="djp-section-desc">
                Pernyataan singkat mengenai alasan keberadaan job title ini di dalam organisasi
              </div>
              <div class="djp-content-box mb-4">
                {{ selectedDJP.misi_jabatan || '-' }}
              </div>

              <!-- 5. SECTION: PENJELASAN PEKERJAAN -->
              <div class="djp-section-header">
                PENJELASAN PEKERJAAN <span class="font-italic font-weight-regular text-lowercase">Job Illustration</span>
              </div>
              <div class="djp-section-desc">
                Gambaran atau ilustrasi pekerjaan secara umum yang dilakukan oleh pemangku jabatan
              </div>
              <div class="djp-content-box mb-4">
                {{ selectedDJP.penjelasan || '-' }}
              </div>

              <!-- 6. SECTION: TANGGUNG JAWAB UTAMA -->
              <div class="djp-section-header">
                TANGGUNG JAWAB UTAMA <span class="font-italic font-weight-regular text-lowercase">Main Responsibility</span>
              </div>
              <div class="djp-section-desc">
                Tanggung jawab utama yang memberikan kontribusi terhadap pencapaian misi jabatan, keluaran/output yang dikelola atau dihasilkan oleh pemangku jabatan yang terkait dengan tanggung jawab utamanya, standar indikator yang digunakan untuk mengukur kinerja keberhasilan pemangku jabatan dalam menjalankan setiap tanggung jawab utamanya, tingkat kepentingan relatif dari masing-masing tanggung jawab utama, dan kewenangan yang dimiliki oleh pemangku jabatan.
              </div>

              <table class="djp-table mb-6 w-100">
                <thead>
                  <tr class="djp-th-row">
                    <th style="inline-size: 35px; text-align: center;">
                      No
                    </th>
                    <th style="inline-size: 26%;">
                      Tanggung Jawab Utama
                    </th>
                    <th style="inline-size: 24%;">
                      Output
                    </th>
                    <th style="inline-size: 24%;">
                      KPI
                    </th>
                    <th style="inline-size: 9%; text-align: center;">
                      Tingkat Kepentingan
                    </th>
                    <th style="inline-size: 17%;">
                      Kewenangan
                    </th>
                  </tr>
                </thead>
                <tbody>
                  <tr
                    v-for="tju in selectedDJP.tju_list"
                    :key="tju.no"
                  >
                    <td class="text-center font-weight-medium">
                      {{ tju.no }}
                    </td>
                    <td class="font-weight-medium">
                      {{ tju.tanggung_jawab_utama }}
                    </td>
                    <td>{{ tju.output }}</td>
                    <td style="white-space: pre-line;">
                      {{ tju.kpi }}
                    </td>
                    <td class="text-center font-weight-bold">
                      {{ tju.tingkat_kepentingan || '-' }}
                    </td>
                    <td>{{ tju.kewenangan }}</td>
                  </tr>
                  <tr v-if="selectedDJP.tju_list.length === 0">
                    <td
                      colspan="6"
                      class="text-center py-3 text-medium-emphasis"
                    >
                      Belum ada data Tanggung Jawab Utama yang dicatat.
                    </td>
                  </tr>
                </tbody>
              </table>

              <!-- Page Break for Printing -->
              <div class="djp-page-break" />

              <!-- 7. SECTION AKTIVITAS -->
              <div class="djp-section-header">
                AKTIVITAS <span class="font-italic font-weight-regular text-lowercase">Activities</span>
              </div>
              <div class="djp-section-desc">
                Daftar kegiatan atau aktivitas yang dilakukan oleh pemangku jabatan yang terkait dengan tanggung jawab utama dan tanggung jawab lain dalam pekerjaannya
              </div>

              <table class="djp-table mb-6 w-100">
                <thead>
                  <tr class="djp-th-row">
                    <th style="inline-size: 35%;">
                      Tanggung Jawab Utama & Tanggung Jawab Lainnya
                    </th>
                    <th style="inline-size: 45px; text-align: center;">
                      No
                    </th>
                    <th>Aktivitas</th>
                  </tr>
                </thead>
                <tbody>
                  <template
                    v-for="group in groupedAktivitas"
                    :key="group.tju"
                  >
                    <tr
                      v-for="(item, itemIdx) in group.items"
                      :key="item.id"
                    >
                      <td
                        v-if="itemIdx === 0"
                        :rowspan="group.items.length"
                        class="font-weight-bold text-high-emphasis"
                        style="background-color: #fafbfc; vertical-align: top;"
                      >
                        {{ group.tju }}
                      </td>
                      <td
                        class="text-center font-weight-medium"
                        style="vertical-align: top;"
                      >
                        {{ item.no }}
                      </td>
                      <td>
                        {{ item.aktivitas }}
                      </td>
                    </tr>
                  </template>
                  <tr v-if="selectedDJP.aktivitas_list.length === 0">
                    <td
                      colspan="3"
                      class="text-center py-3 text-medium-emphasis"
                    >
                      Belum ada rincian aktivitas yang dicatat.
                    </td>
                  </tr>
                </tbody>
              </table>

              <!-- Page Break for Printing -->
              <div class="djp-page-break" />

              <!-- 8. KONDISI LINGKUNGAN KERJA -->
              <div class="djp-section-header">
                KONDISI LINGKUNGAN KERJA <span class="font-italic font-weight-regular text-lowercase">Working Environment</span>
              </div>
              <div class="djp-section-desc">
                Kondisi lingkungan kerja yang dihadapi oleh pemangku jabatan
              </div>

              <table class="djp-table mb-6 w-100 text-center">
                <thead>
                  <tr class="djp-th-row">
                    <th style="inline-size: 40px;">
                      No
                    </th>
                    <th style="text-align: start;">
                      Kondisi Lingkungan Kerja
                    </th>
                    <th style="inline-size: 100px;">
                      Tidak Pernah
                    </th>
                    <th style="inline-size: 100px;">
                      Jarang
                    </th>
                    <th style="inline-size: 100px;">
                      Sering
                    </th>
                    <th style="inline-size: 100px;">
                      Selalu
                    </th>
                  </tr>
                </thead>
                <tbody>
                  <tr
                    v-for="env in selectedDJP.lingkungan_kerja"
                    :key="env.no"
                  >
                    <td>{{ env.no }}</td>
                    <td style="text-align: start;">
                      {{ env.lingkungan_kerja }}
                    </td>
                    <td>
                      <span
                        v-if="env.skala === 1"
                        class="font-weight-bold text-h6"
                      >✓</span>
                    </td>
                    <td>
                      <span
                        v-if="env.skala === 2"
                        class="font-weight-bold text-h6"
                      >✓</span>
                    </td>
                    <td>
                      <span
                        v-if="env.skala === 3"
                        class="font-weight-bold text-h6"
                      >✓</span>
                    </td>
                    <td>
                      <span
                        v-if="env.skala === 4"
                        class="font-weight-bold text-h6"
                      >✓</span>
                    </td>
                  </tr>
                  <tr v-if="selectedDJP.lingkungan_kerja.length === 0">
                    <td
                      colspan="6"
                      class="text-center py-3 text-medium-emphasis font-italic"
                    >
                      Standar lingkungan perkantoran internal (Normal Indoor).
                    </td>
                  </tr>
                </tbody>
              </table>

              <!-- 9. SECTION: HUBUNGAN KERJA -->
              <div class="djp-section-header">
                HUBUNGAN KERJA <span class="font-italic font-weight-regular text-lowercase">Working Relationship</span>
              </div>
              <div class="djp-section-desc">
                Hubungan kerja yang dilakukan oleh pemangku jabatan dalam melaksanakan tanggung jawabnya, baik internal perusahaan maupun dengan pihak eksternal.
              </div>

              <!-- SUB-TABLE INTERNAL -->
              <div
                class="font-weight-bold text-caption text-uppercase mb-1"
                style="color: #002b49;"
              >
                INTERNAL
              </div>
              <table class="djp-table mb-4 w-100">
                <thead>
                  <tr class="djp-th-row">
                    <th style="inline-size: 35px; text-align: center;">
                      No
                    </th>
                    <th style="inline-size: 30%;">
                      Pihak
                    </th>
                    <th style="inline-size: 85px; text-align: center;">
                      Informatif
                    </th>
                    <th style="inline-size: 85px; text-align: center;">
                      Konsultatif
                    </th>
                    <th style="inline-size: 85px; text-align: center;">
                      Koordinatif
                    </th>
                    <th>Deskripsi Hubungan</th>
                  </tr>
                </thead>
                <tbody>
                  <tr
                    v-for="hub in selectedDJP.hubungan_internal"
                    :key="hub.no"
                  >
                    <td class="text-center font-weight-medium">
                      {{ hub.no }}
                    </td>
                    <td class="font-weight-medium">
                      {{ hub.pihak }}
                    </td>
                    <td class="text-center font-weight-bold">
                      {{ hub.is_informatif ? 'X' : '' }}
                    </td>
                    <td class="text-center font-weight-bold">
                      {{ hub.is_konsultatif ? 'X' : '' }}
                    </td>
                    <td class="text-center font-weight-bold">
                      {{ hub.is_koordinatif ? 'X' : '' }}
                    </td>
                    <td>{{ hub.deskripsi || '-' }}</td>
                  </tr>
                  <tr v-if="selectedDJP.hubungan_internal.length === 0">
                    <td
                      colspan="6"
                      class="text-center py-2 text-medium-emphasis"
                    >
                      -
                    </td>
                  </tr>
                </tbody>
              </table>

              <!-- SUB-TABLE EKSTERNAL -->
              <div
                class="font-weight-bold text-caption text-uppercase mb-1"
                style="color: #002b49;"
              >
                EKSTERNAL
              </div>
              <table class="djp-table mb-6 w-100">
                <thead>
                  <tr class="djp-th-row">
                    <th style="inline-size: 35px; text-align: center;">
                      No
                    </th>
                    <th style="inline-size: 30%;">
                      Pihak
                    </th>
                    <th style="inline-size: 85px; text-align: center;">
                      Informatif
                    </th>
                    <th style="inline-size: 85px; text-align: center;">
                      Konsultatif
                    </th>
                    <th style="inline-size: 85px; text-align: center;">
                      Koordinatif
                    </th>
                    <th>Deskripsi Hubungan</th>
                  </tr>
                </thead>
                <tbody>
                  <tr
                    v-for="hub in selectedDJP.hubungan_eksternal"
                    :key="hub.no"
                  >
                    <td class="text-center font-weight-medium">
                      {{ hub.no }}
                    </td>
                    <td class="font-weight-medium">
                      {{ hub.pihak }}
                    </td>
                    <td class="text-center font-weight-bold">
                      {{ hub.is_informatif ? 'X' : '' }}
                    </td>
                    <td class="text-center font-weight-bold">
                      {{ hub.is_konsultatif ? 'X' : '' }}
                    </td>
                    <td class="text-center font-weight-bold">
                      {{ hub.is_koordinatif ? 'X' : '' }}
                    </td>
                    <td>{{ hub.deskripsi || '-' }}</td>
                  </tr>
                  <tr v-if="selectedDJP.hubungan_eksternal.length === 0">
                    <td
                      colspan="6"
                      class="text-center py-2 text-medium-emphasis"
                    >
                      -
                    </td>
                  </tr>
                </tbody>
              </table>

              <!-- 10. PERSYARATAN & KOMPETENSI -->
              <div class="djp-section-header">
                PERSYARATAN <span class="font-italic font-weight-regular text-lowercase">Requirement</span>
              </div>
              <div class="djp-section-desc">
                Persyaratan pendidikan dan pengalaman untuk mengisi posisi jabatan ini
              </div>

              <!-- PENDIDIKAN -->
              <div
                class="font-weight-bold text-caption text-uppercase mb-1"
                style="color: #002b49;"
              >
                PENDIDIKAN
              </div>
              <table class="djp-table mb-4 w-100">
                <thead>
                  <tr class="djp-th-row">
                    <th style="inline-size: 35px; text-align: center;">
                      No
                    </th>
                    <th>Jurusan / Bidang Pendidikan</th>
                    <th style="inline-size: 150px; text-align: center;">
                      Tingkat
                    </th>
                  </tr>
                </thead>
                <tbody>
                  <tr
                    v-for="pend in selectedDJP.pendidikan_list"
                    :key="pend.no"
                  >
                    <td class="text-center">
                      {{ pend.no }}
                    </td>
                    <td>{{ pend.jurusan || '-- Semua Jurusan Terkait --' }}</td>
                    <td class="text-center font-weight-medium">
                      {{ pend.tingkat_pendidikan }}
                    </td>
                  </tr>
                  <tr v-if="selectedDJP.pendidikan_list.length === 0">
                    <td
                      colspan="3"
                      class="text-center py-2 text-medium-emphasis font-italic"
                    >
                      Minimal Sarjana (S1) pada bidang yang relevan.
                    </td>
                  </tr>
                </tbody>
              </table>

              <!-- SERTIFIKASI & PENGALAMAN -->
              <VRow class="mb-4">
                <VCol
                  cols="12"
                  md="6"
                >
                  <div
                    class="font-weight-bold text-caption text-uppercase mb-1"
                    style="color: #002b49;"
                  >
                    SERTIFIKASI
                  </div>
                  <table class="djp-table w-100">
                    <thead>
                      <tr class="djp-th-row">
                        <th style="inline-size: 35px; text-align: center;">
                          No
                        </th>
                        <th>Nama Sertifikasi</th>
                      </tr>
                    </thead>
                    <tbody>
                      <tr
                        v-for="(sert, sIdx) in selectedDJP.sertifikat_list"
                        :key="sIdx"
                      >
                        <td class="text-center">
                          {{ sIdx + 1 }}
                        </td>
                        <td class="font-weight-medium">
                          {{ sert }}
                        </td>
                      </tr>
                      <tr v-if="selectedDJP.sertifikat_list.length === 0">
                        <td
                          colspan="2"
                          class="text-center py-2 text-medium-emphasis"
                        >
                          -
                        </td>
                      </tr>
                    </tbody>
                  </table>
                </VCol>

                <VCol
                  cols="12"
                  md="6"
                >
                  <div
                    class="font-weight-bold text-caption text-uppercase mb-1"
                    style="color: #002b49;"
                  >
                    PENGALAMAN KERJA
                  </div>
                  <table class="djp-table w-100">
                    <thead>
                      <tr class="djp-th-row">
                        <th style="inline-size: 35px; text-align: center;">
                          No
                        </th>
                        <th>Lama Pengalaman & Bidang</th>
                      </tr>
                    </thead>
                    <tbody>
                      <tr
                        v-for="exp in selectedDJP.pengalaman_list"
                        :key="exp.no"
                      >
                        <td class="text-center">
                          {{ exp.no }}
                        </td>
                        <td>
                          <strong>{{ exp.lama_pengalaman }}</strong>
                          <span v-if="exp.bidang"> - {{ exp.bidang }}</span>
                        </td>
                      </tr>
                      <tr v-if="selectedDJP.pengalaman_list.length === 0">
                        <td
                          colspan="2"
                          class="text-center py-2 text-medium-emphasis font-italic"
                        >
                          Sesuai kualifikasi dan pengalaman operasional SMF.
                        </td>
                      </tr>
                    </tbody>
                  </table>
                </VCol>
              </VRow>

              <!-- SECTION: KOMPETENSI -->
              <div class="djp-section-header">
                KOMPETENSI <span class="font-italic font-weight-regular text-lowercase">Competency</span>
              </div>
              <div class="djp-section-desc">
                Kompetensi yang dibutuhkan untuk menjalankan tanggung jawab dan aktivitas pekerjaan
              </div>

              <!-- Tabel Matriks Kompetensi Resmi -->
              <div
                v-if="selectedDJP.kompetensi_list && selectedDJP.kompetensi_list.length > 0"
                class="mb-6"
              >
                <table class="djp-table w-100">
                  <thead>
                    <tr class="djp-th-row">
                      <th style="inline-size: 35px; text-align: center;">
                        No
                      </th>
                      <th style="inline-size: 70px; text-align: center;">
                        Kode
                      </th>
                      <th>Nama Kompetensi</th>
                      <th style="inline-size: 260px;">
                        Kelompok / Kategori
                      </th>
                      <th style="inline-size: 110px; text-align: center;">
                        Standar Level
                      </th>
                    </tr>
                  </thead>
                  <tbody>
                    <tr
                      v-for="(comp, cIdx) in selectedDJP.kompetensi_list"
                      :key="comp.kode || cIdx"
                    >
                      <td class="text-center font-weight-medium">
                        {{ cIdx + 1 }}
                      </td>
                      <td
                        class="text-center font-weight-bold"
                        style="color: #002b49;"
                      >
                        {{ comp.kode }}
                      </td>
                      <td>
                        <span class="font-weight-medium">{{ comp.nama }}</span>
                      </td>
                      <td class="text-caption text-medium-emphasis">
                        {{ comp.kategori }}
                      </td>
                      <td class="text-center py-1">
                        <span
                          class="d-inline-flex align-center justify-center font-weight-bold px-2 py-0 rounded text-caption"
                          :style="getLevelBadgeStyle(comp.standar_level)"
                        >
                          Level {{ comp.standar_level }}
                        </span>
                      </td>
                    </tr>
                  </tbody>
                </table>

                <div
                  v-if="selectedDJP.kompetensi && selectedDJP.kompetensi !== 'Kompetensi yang dibutuhkan untuk jabatan ini dapat dilihat pada Kamus Kompetensi dan Matriks Kompetensi SMF'"
                  class="text-caption text-medium-emphasis font-italic mt-2"
                >
                  Catatan: {{ selectedDJP.kompetensi }}
                </div>
              </div>
              <div
                v-else
                class="djp-content-box mb-6"
              >
                {{ selectedDJP.kompetensi || 'Kompetensi yang dibutuhkan untuk jabatan ini dapat dilihat pada Kamus Kompetensi dan Matriks Kompetensi SMF' }}
              </div>
            </div>
          </div>
        </VCardText>
      </VCard>
    </VDialog>

    <!-- 👉 MODAL HISTORI REVISI DOKUMEN DJP -->
    <VDialog
      v-model="isHistoryModalOpen"
      max-width="900"
      scrollable
    >
      <VCard rounded="lg">
        <VCardTitle
          class="d-flex align-center justify-space-between py-3 px-5 border-b"
          style="background-color: rgba(var(--v-theme-on-surface), 0.04);"
        >
          <div class="d-flex align-center gap-2">
            <VIcon
              icon="tabler-history"
              color="primary"
              size="22"
            />
            <span
              class="text-subtitle-1 font-weight-bold"
              style="color: #005690;"
            >
              Histori Dokumen DJP - {{ selectedHistoryJobTitle }}
            </span>
          </div>
          <IconBtn
            size="small"
            @click="isHistoryModalOpen = false"
          >
            <VIcon
              icon="tabler-x"
              size="20"
            />
          </IconBtn>
        </VCardTitle>

        <VCardText class="pa-5">
          <div
            v-if="isLoadingHistory"
            class="text-center py-8"
          >
            <VProgressCircular
              indeterminate
              color="primary"
              class="me-2"
            />
            Memuat rekam jejak histori dokumen...
          </div>

          <div
            v-else-if="historyList.length === 0"
            class="text-center py-8 text-medium-emphasis"
          >
            Belum ada catatan histori revisi untuk jabatan ini.
          </div>

          <div v-else>
            <div class="text-body-2 text-medium-emphasis mb-4">
              Berikut adalah riwayat seluruh versi dokumen Distinct Job Profile (DJP) untuk jabatan ini, mulai dari versi acuan aktif (Firm), draft pengajuan, hingga arsip histori:
            </div>

            <VTable
              density="comfortable"
              class="border rounded"
            >
              <thead>
                <tr style="background-color: #f1f5f9;">
                  <th class="text-caption font-weight-bold">
                    VERSI
                  </th>
                  <th class="text-caption font-weight-bold">
                    TAHUN
                  </th>
                  <th class="text-caption font-weight-bold">
                    STATUS
                  </th>
                  <th class="text-caption font-weight-bold">
                    KODE DOKUMEN
                  </th>
                  <th class="text-caption font-weight-bold">
                    CATATAN PENYESUAIAN
                  </th>
                  <th class="text-caption font-weight-bold">
                    PERSETUJUAN
                  </th>
                  <th class="text-caption font-weight-bold text-center">
                    AKSI
                  </th>
                </tr>
              </thead>
              <tbody>
                <tr
                  v-for="h in historyList"
                  :key="h.id"
                  class="table-row-hover"
                >
                  <td>
                    <VChip
                      size="small"
                      color="primary"
                      variant="tonal"
                      class="font-weight-bold"
                    >
                      v{{ h.version }}
                    </VChip>
                  </td>
                  <td>
                    <VChip
                      size="small"
                      :color="h.year === 2026 ? 'primary' : 'secondary'"
                      variant="flat"
                    >
                      {{ h.year }}
                    </VChip>
                  </td>
                  <td>
                    <VChip
                      size="small"
                      variant="flat"
                      class="font-weight-medium"
                      :style="h.is_firm || h.status === 'Firm'
                        ? 'background-color: rgba(40, 199, 111, 0.14); color: #28C76F;'
                        : h.status === 'Histori' || (!h.is_firm && h.status?.includes('Histori'))
                          ? 'background-color: rgba(108, 117, 125, 0.14); color: #6c757d;'
                          : 'background-color: rgba(255, 159, 67, 0.14); color: #FF9F43;'"
                    >
                      {{ h.is_firm || h.status === 'Firm' ? 'Firm (Acuan)' : h.status }}
                    </VChip>
                  </td>
                  <td>
                    <span class="font-monospace text-caption">{{ h.kode_dokumen || '-' }}</span>
                  </td>
                  <td
                    class="text-body-2"
                    style="max-inline-size: 220px; white-space: normal;"
                  >
                    {{ h.catatan_penyesuaian || 'Baseline awal profil jabatan' }}
                  </td>
                  <td class="text-caption">
                    <div v-if="h.reviewed_by_kabag">
                      <VIcon
                        size="12"
                        icon="tabler-check"
                        color="success"
                      /> Kabag: {{ h.reviewed_by_kabag }}
                    </div>
                    <div v-if="h.approved_by_kadiv">
                      <VIcon
                        size="12"
                        icon="tabler-check-check"
                        color="success"
                      /> Kadiv: {{ h.approved_by_kadiv }}
                    </div>
                    <div
                      v-if="!h.reviewed_by_kabag && !h.approved_by_kadiv"
                      class="text-medium-emphasis"
                    >
                      Otomatis sistem
                    </div>
                  </td>
                  <td class="text-center">
                    <VBtn
                      size="x-small"
                      variant="tonal"
                      color="primary"
                      class="text-capitalize font-weight-bold"
                      @click="previewHistoryItem(h)"
                    >
                      <VIcon
                        start
                        size="14"
                        icon="tabler-eye"
                      />
                      Lihat DJP
                    </VBtn>
                  </td>
                </tr>
              </tbody>
            </VTable>
          </div>
        </VCardText>
      </VCard>
    </VDialog>

    <!-- 👉 MODAL PENYESUAIAN / REVISI DJP BERDASARKAN ACUAN FIRM -->
    <VDialog
      v-model="isAdjustModalOpen"
      max-width="1050"
      scrollable
      persistent
    >
      <VCard rounded="lg">
        <VCardTitle
          class="d-flex align-center justify-space-between py-3 px-5 border-b"
          style="background-color: rgba(var(--v-theme-on-surface), 0.04);"
        >
          <div class="d-flex align-center gap-2">
            <VIcon
              icon="tabler-git-branch"
              color="primary"
              size="22"
            />
            <div>
              <span
                class="text-subtitle-1 font-weight-bold"
                style="color: #005690;"
              >
                Penyesuaian Dokumen DJP (Berdasarkan Acuan Firm)
              </span>
              <div class="text-caption text-medium-emphasis">
                Jabatan: {{ adjustForm.job_title }} | Acuan: v{{ adjustForm.parent_version }} (Tahun {{ adjustForm.parent_year }})
              </div>
            </div>
          </div>
          <IconBtn
            size="small"
            @click="isAdjustModalOpen = false"
          >
            <VIcon
              icon="tabler-x"
              size="20"
            />
          </IconBtn>
        </VCardTitle>

        <VCardText class="pa-5">
          <!-- Petunjuk Penyesuaian Acuan -->
          <VAlert
            type="info"
            variant="tonal"
            density="compact"
            class="mb-4"
          >
            <div class="d-flex align-center gap-2">
              <VIcon
                icon="tabler-info-circle"
                size="20"
              />
              <div class="text-caption">
                <strong>Ketentuan Penyesuaian:</strong> Data di bawah telah disalin dari dokumen acuan (Firm). Dokumen lama tetap tersimpan sebagai <strong>Histori</strong>. Penyesuaian ini akan membentuk dokumen baru yang memerlukan persetujuan berjenjang dari <strong>Kepala Bagian (Kabag)</strong> dan <strong>Kepala Divisi (Kadiv)</strong> sebelum disahkan menjadi Firm yang baru.
              </div>
            </div>
          </VAlert>

          <!-- Navigation Tabs -->
          <VTabs
            v-model="adjustActiveTab"
            color="primary"
            density="compact"
            class="border-b mb-4"
          >
            <VTab :value="0">
              <VIcon
                start
                size="16"
                icon="tabler-id"
              />
              1. Identitas & Alasan Penyesuaian
            </VTab>
            <VTab :value="1">
              <VIcon
                start
                size="16"
                icon="tabler-list-check"
              />
              2. TJU & Aktivitas
            </VTab>
            <VTab :value="2">
              <VIcon
                start
                size="16"
                icon="tabler-award"
              />
              3. Matriks Kompetensi (MCA)
            </VTab>
            <VTab :value="3">
              <VIcon
                start
                size="16"
                icon="tabler-certificate"
              />
              4. Kualifikasi & Lingkungan
            </VTab>
          </VTabs>

          <VWindow v-model="adjustActiveTab">
            <!-- TAB 0: Identitas & Catatan Penyesuaian -->
            <VWindowItem :value="0">
              <VRow class="mb-3">
                <VCol
                  cols="12"
                  md="4"
                >
                  <VTextField
                    v-model.number="adjustForm.year"
                    type="number"
                    label="Tahun Dokumen Baru *"
                    density="compact"
                    variant="outlined"
                    hint="Tahun berlakunya profil jabatan hasil penyesuaian"
                    persistent-hint
                  />
                </VCol>
                <VCol
                  cols="12"
                  md="8"
                >
                  <VTextField
                    v-model="adjustForm.job_title"
                    label="Nama Jabatan / Job Title *"
                    density="compact"
                    variant="outlined"
                    disabled
                  />
                </VCol>

                <VCol
                  cols="12"
                  md="6"
                >
                  <VTextField
                    v-model="adjustForm.divisi"
                    label="Divisi *"
                    density="compact"
                    variant="outlined"
                  />
                </VCol>
                <VCol
                  cols="12"
                  md="6"
                >
                  <VTextField
                    v-model="adjustForm.jenjang"
                    label="Jenjang Jabatan *"
                    density="compact"
                    variant="outlined"
                  />
                </VCol>

                <VCol cols="12">
                  <VTextarea
                    v-model="adjustForm.catatan_penyesuaian"
                    label="Catatan / Justifikasi Penyesuaian *"
                    placeholder="Jelaskan alasan atau latar belakang dilakukannya penyesuaian/revisi terhadap dokumen acuan DJP ini (misal: restrukturisasi organisasi, penambahan KPI, perubahan standar kompetensi)..."
                    rows="3"
                    density="compact"
                    variant="outlined"
                    hint="Wajib diisi sebagai bahan pertimbangan persetujuan Kabag & Kadiv"
                    persistent-hint
                  />
                </VCol>

                <VCol cols="12">
                  <VTextarea
                    v-model="adjustForm.misi_jabatan"
                    label="Misi Jabatan"
                    rows="3"
                    density="compact"
                    variant="outlined"
                  />
                </VCol>

                <VCol cols="12">
                  <VTextarea
                    v-model="adjustForm.penjelasan"
                    label="Penjelasan Misi Jabatan"
                    rows="2"
                    density="compact"
                    variant="outlined"
                  />
                </VCol>
              </VRow>
            </VWindowItem>

            <!-- TAB 1: TJU & Aktivitas -->
            <VWindowItem :value="1">
              <div class="d-flex align-center justify-space-between mb-2">
                <span
                  class="text-subtitle-2 font-weight-bold"
                  style="color: #005690;"
                >
                  Daftar Tanggung Jawab Utama (TJU)
                </span>
                <VBtn
                  size="small"
                  variant="tonal"
                  color="primary"
                  @click="addAdjustTJU"
                >
                  <VIcon
                    start
                    size="15"
                    icon="tabler-plus"
                  />
                  Tambah TJU
                </VBtn>
              </div>

              <div
                v-for="(tju, idx) in adjustForm.tju_list"
                :key="idx"
                class="p-3 pa-3 mb-3 border rounded"
              >
                <div class="d-flex align-center justify-space-between mb-2">
                  <VChip
                    size="x-small"
                    color="primary"
                  >
                    TJU #{{ idx + 1 }}
                  </VChip>
                  <IconBtn
                    size="x-small"
                    color="error"
                    @click="removeAdjustTJU(idx)"
                  >
                    <VIcon
                      icon="tabler-trash"
                      size="16"
                    />
                  </IconBtn>
                </div>
                <VRow density="compact">
                  <VCol cols="12">
                    <VTextField
                      v-model="tju.tanggung_jawab_utama"
                      label="Tanggung Jawab Utama"
                      density="compact"
                      variant="outlined"
                    />
                  </VCol>
                  <VCol
                    cols="12"
                    md="4"
                  >
                    <VTextField
                      v-model="tju.output"
                      label="Output Kerja"
                      density="compact"
                      variant="outlined"
                    />
                  </VCol>
                  <VCol
                    cols="12"
                    md="4"
                  >
                    <VTextField
                      v-model="tju.kpi"
                      label="KPI / Indikator Kinerja"
                      density="compact"
                      variant="outlined"
                    />
                  </VCol>
                  <VCol
                    cols="12"
                    md="2"
                  >
                    <VTextField
                      v-model="tju.tingkat_kepentingan"
                      label="Bobot %"
                      density="compact"
                      variant="outlined"
                    />
                  </VCol>
                  <VCol
                    cols="12"
                    md="2"
                  >
                    <VTextField
                      v-model="tju.kewenangan"
                      label="Kewenangan"
                      density="compact"
                      variant="outlined"
                    />
                  </VCol>
                </VRow>
              </div>

              <VDivider class="my-4" />

              <div class="d-flex align-center justify-space-between mb-2">
                <span
                  class="text-subtitle-2 font-weight-bold"
                  style="color: #005690;"
                >
                  Aktivitas Pekerjaan
                </span>
                <VBtn
                  size="small"
                  variant="tonal"
                  color="primary"
                  @click="addAdjustAktivitas"
                >
                  <VIcon
                    start
                    size="15"
                    icon="tabler-plus"
                  />
                  Tambah Aktivitas
                </VBtn>
              </div>

              <div
                v-for="(akt, idx) in adjustForm.aktivitas_list"
                :key="idx"
                class="d-flex align-center gap-2 mb-2"
              >
                <span
                  class="text-caption font-weight-bold"
                  style="inline-size: 25px;"
                >{{ idx + 1 }}.</span>
                <VTextField
                  v-model="akt.aktivitas"
                  label="Uraian Aktivitas"
                  density="compact"
                  variant="outlined"
                  hide-details
                />
                <IconBtn
                  size="x-small"
                  color="error"
                  @click="removeAdjustAktivitas(idx)"
                >
                  <VIcon
                    icon="tabler-trash"
                    size="16"
                  />
                </IconBtn>
              </div>
            </VWindowItem>

            <!-- TAB 2: Matriks Kompetensi (MCA) -->
            <VWindowItem :value="2">
              <div class="d-flex align-center justify-space-between mb-3 flex-wrap gap-2">
                <div>
                  <span
                    class="text-subtitle-2 font-weight-bold"
                    style="color: #005690;"
                  >
                    Standar Matriks Kompetensi Jabatan (MCA)
                  </span>
                  <div class="text-caption text-medium-emphasis">
                    Tentukan tingkat kemahiran kompetensi (Level 1 sampai 5) yang dipersyaratkan
                  </div>
                </div>
              </div>

              <!-- Selector Tambah Kompetensi dari Kamus Master -->
              <div class="pa-3 mb-4 rounded border bg-light">
                <span class="text-caption font-weight-bold d-block mb-2">Tambah Kompetensi dari Kamus SMF:</span>
                <div class="d-flex align-center gap-2 flex-wrap">
                  <div style="flex: 1; min-inline-size: 260px;">
                    <VAutocomplete
                      v-model="selectedNewKompetensiKode"
                      :items="masterKompetensiOptions"
                      item-title="title"
                      item-value="value"
                      label="Cari Kamus Kompetensi..."
                      density="compact"
                      variant="outlined"
                      hide-details
                      clearable
                    />
                  </div>
                  <div style="inline-size: 130px;">
                    <VSelect
                      v-model="selectedNewKompetensiLevel"
                      :items="[1, 2, 3, 4, 5]"
                      label="Level Target"
                      density="compact"
                      variant="outlined"
                      hide-details
                    />
                  </div>
                  <VBtn
                    size="small"
                    color="primary"
                    class="font-weight-bold"
                    @click="addAdjustKompetensi"
                  >
                    <VIcon
                      start
                      size="15"
                      icon="tabler-plus"
                    />
                    Tambahkan
                  </VBtn>
                </div>
              </div>

              <!-- Table Kompetensi -->
              <VTable
                density="compact"
                class="border rounded"
              >
                <thead>
                  <tr style="background-color: #f1f5f9;">
                    <th style="inline-size: 40px;">
                      NO
                    </th>
                    <th style="inline-size: 80px;">
                      KODE
                    </th>
                    <th>NAMA KOMPETENSI</th>
                    <th>KATEGORI</th>
                    <th
                      style="inline-size: 140px;"
                      class="text-center"
                    >
                      STANDAR LEVEL
                    </th>
                    <th
                      style="inline-size: 50px;"
                      class="text-center"
                    >
                      HAPUS
                    </th>
                  </tr>
                </thead>
                <tbody>
                  <tr
                    v-for="(comp, idx) in adjustForm.kompetensi_list"
                    :key="idx"
                  >
                    <td>{{ idx + 1 }}</td>
                    <td class="font-monospace font-weight-bold text-primary">
                      {{ comp.kode }}
                    </td>
                    <td class="font-weight-medium">
                      {{ comp.nama }}
                    </td>
                    <td class="text-caption text-medium-emphasis">
                      {{ comp.kategori }}
                    </td>
                    <td class="text-center">
                      <VSelect
                        v-model="comp.standar_level"
                        :items="[1, 2, 3, 4, 5]"
                        density="compact"
                        variant="outlined"
                        hide-details
                        style="inline-size: 90px; margin-block: 0; margin-inline: auto;"
                      />
                    </td>
                    <td class="text-center">
                      <IconBtn
                        size="x-small"
                        color="error"
                        @click="removeAdjustKompetensi(idx)"
                      >
                        <VIcon
                          icon="tabler-trash"
                          size="16"
                        />
                      </IconBtn>
                    </td>
                  </tr>
                  <tr v-if="adjustForm.kompetensi_list.length === 0">
                    <td
                      colspan="6"
                      class="text-center py-4 text-medium-emphasis"
                    >
                      Belum ada kompetensi terdaftar. Silakan tambahkan dari form di atas.
                    </td>
                  </tr>
                </tbody>
              </VTable>
            </VWindowItem>

            <!-- TAB 3: Kualifikasi & Lingkungan -->
            <VWindowItem :value="3">
              <div class="d-flex align-center justify-space-between mb-2">
                <span
                  class="text-subtitle-2 font-weight-bold"
                  style="color: #005690;"
                >
                  Persyaratan Pendidikan
                </span>
                <VBtn
                  size="small"
                  variant="tonal"
                  color="primary"
                  @click="addAdjustPendidikan"
                >
                  <VIcon
                    start
                    size="15"
                    icon="tabler-plus"
                  />
                  Tambah Pendidikan
                </VBtn>
              </div>

              <div
                v-for="(pend, idx) in adjustForm.pendidikan_list"
                :key="idx"
                class="d-flex align-center gap-2 mb-2"
              >
                <div style="inline-size: 120px;">
                  <VSelect
                    v-model="pend.tingkat_pendidikan"
                    :items="['D3', 'S1', 'S2', 'S3']"
                    label="Jenjang"
                    density="compact"
                    variant="outlined"
                    hide-details
                  />
                </div>
                <div style="flex: 1;">
                  <VTextField
                    v-model="pend.jurusan"
                    label="Jurusan / Program Studi"
                    density="compact"
                    variant="outlined"
                    hide-details
                  />
                </div>
                <IconBtn
                  size="x-small"
                  color="error"
                  @click="removeAdjustPendidikan(idx)"
                >
                  <VIcon
                    icon="tabler-trash"
                    size="16"
                  />
                </IconBtn>
              </div>

              <VDivider class="my-4" />

              <div class="d-flex align-center justify-space-between mb-2">
                <span
                  class="text-subtitle-2 font-weight-bold"
                  style="color: #005690;"
                >
                  Persyaratan Pengalaman Kerja
                </span>
                <VBtn
                  size="small"
                  variant="tonal"
                  color="primary"
                  @click="addAdjustPengalaman"
                >
                  <VIcon
                    start
                    size="15"
                    icon="tabler-plus"
                  />
                  Tambah Pengalaman
                </VBtn>
              </div>

              <div
                v-for="(peng, idx) in adjustForm.pengalaman_list"
                :key="idx"
                class="d-flex align-center gap-2 mb-2"
              >
                <div style="inline-size: 160px;">
                  <VTextField
                    v-model="peng.lama_pengalaman"
                    label="Durasi / Lama"
                    density="compact"
                    variant="outlined"
                    hide-details
                  />
                </div>
                <div style="flex: 1;">
                  <VTextField
                    v-model="peng.bidang"
                    label="Bidang Pengalaman"
                    density="compact"
                    variant="outlined"
                    hide-details
                  />
                </div>
                <IconBtn
                  size="x-small"
                  color="error"
                  @click="removeAdjustPengalaman(idx)"
                >
                  <VIcon
                    icon="tabler-trash"
                    size="16"
                  />
                </IconBtn>
              </div>

              <VDivider class="my-4" />

              <div class="d-flex align-center justify-space-between mb-2">
                <span
                  class="text-subtitle-2 font-weight-bold"
                  style="color: #005690;"
                >
                  Sertifikasi / Pelatihan
                </span>
                <VBtn
                  size="small"
                  variant="tonal"
                  color="primary"
                  @click="addAdjustSertifikat"
                >
                  <VIcon
                    start
                    size="15"
                    icon="tabler-plus"
                  />
                  Tambah Sertifikasi
                </VBtn>
              </div>

              <div
                v-for="(sert, idx) in adjustForm.sertifikat_list"
                :key="idx"
                class="d-flex align-center gap-2 mb-2"
              >
                <VTextField
                  v-model="adjustForm.sertifikat_list[idx]"
                  label="Nama Sertifikat / Pelatihan"
                  density="compact"
                  variant="outlined"
                  hide-details
                />
                <IconBtn
                  size="x-small"
                  color="error"
                  @click="removeAdjustSertifikat(idx)"
                >
                  <VIcon
                    icon="tabler-trash"
                    size="16"
                  />
                </IconBtn>
              </div>
            </VWindowItem>
          </VWindow>
        </VCardText>

        <VCardActions class="px-5 pb-4 pt-2 border-t d-flex justify-space-between">
          <VBtn
            variant="outlined"
            color="secondary"
            @click="isAdjustModalOpen = false"
          >
            Batal
          </VBtn>

          <div class="d-flex align-center gap-2">
            <VBtn
              color="primary"
              variant="flat"
              class="font-weight-bold px-4"
              :loading="isSubmittingAdjust"
              @click="submitAdjustment"
            >
              <VIcon
                start
                size="16"
                icon="tabler-send"
              />
              Ajukan Penyesuaian ke Kepala Bagian
            </VBtn>
          </div>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- Modal Konfirmasi Hapus Dokumen DJP -->
    <VDialog
      v-model="isDeleteDialogOpen"
      max-width="440"
      persistent
    >
      <VCard rounded="lg">
        <VCardTitle class="d-flex align-center gap-2 pt-4 px-5">
          <VIcon
            icon="tabler-alert-triangle"
            color="error"
            size="24"
          />
          <span class="text-h6 font-weight-bold">Konfirmasi Hapus Dokumen DJP</span>
        </VCardTitle>
        <VCardText class="px-5 pt-2">
          Apakah Anda yakin ingin menghapus dokumen DJP untuk jabatan:
          <div class="mt-2 pa-3 rounded bg-light border">
            <strong class="text-high-emphasis">{{ deletingDJPItem?.job_title }}</strong>
            <div class="text-caption text-medium-emphasis mt-1">
              {{ deletingDJPItem?.divisi }} &bull; Versi {{ deletingDJPItem?.version || 1 }}.0 ({{ deletingDJPItem?.year || 2026 }})
            </div>
          </div>
          <div class="text-caption text-error mt-2">
            Perhatian: Dokumen DJP ini akan dihapus dari sistem. Tindakan ini hanya dapat dilakukan oleh Divisi SDM dan Super Admin.
          </div>
        </VCardText>
        <VCardActions class="px-5 pb-4 d-flex justify-end gap-2">
          <VBtn
            variant="tonal"
            color="secondary"
            :disabled="isDeletingDJP"
            @click="isDeleteDialogOpen = false"
          >
            Batal
          </VBtn>
          <VBtn
            color="error"
            variant="flat"
            :loading="isDeletingDJP"
            @click="handleDeleteDJP"
          >
            <VIcon
              start
              size="16"
              icon="tabler-trash"
            />
            Ya, Hapus Dokumen
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- 👉 DIALOG PROGRESS BATCH DOWNLOAD PDF -->
    <VDialog
      v-model="isBatchDialogOpen"
      persistent
      max-width="520"
    >
      <VCard
        rounded="lg"
        class="pa-2"
      >
        <VCardTitle class="d-flex align-center gap-2 pt-3 px-4">
          <VIcon
            :icon="isBatchDownloading ? 'tabler-loader-2' : 'tabler-circle-check'"
            :color="isBatchDownloading ? 'primary' : 'success'"
            :class="{ 'rotate-spinner': isBatchDownloading }"
            size="26"
          />
          <span
            class="text-h6 font-weight-bold"
            style="color: #002b49;"
          >
            {{ isBatchDownloading ? 'Memproses Batch Download PDF' : 'Download PDF Selesai' }}
          </span>
        </VCardTitle>

        <VCardText class="px-4 py-3">
          <div v-if="isBatchDownloading">
            <p class="text-body-2 mb-2 text-medium-emphasis">
              Sedang membuat dan mengunduh file PDF dengan nama sesuai jabatan:
            </p>
            <div
              class="font-weight-bold text-body-1 mb-3 pa-3 rounded text-truncate"
              style="background-color: #f1f5f9; border-inline-start: 3px solid #005690; color: #002b49;"
            >
              <VIcon
                start
                size="16"
                icon="tabler-file-type-pdf"
                color="error"
              />
              {{ batchProgress.currentTitle ? `${sanitizeJobTitleFilename(batchProgress.currentTitle)}.pdf` : 'Menyiapkan dokumen...' }}
            </div>

            <VProgressLinear
              :model-value="batchProgress.percent"
              color="primary"
              height="10"
              rounded
              striped
              class="mb-2"
            />

            <div class="d-flex justify-space-between text-caption text-medium-emphasis font-weight-medium">
              <span>Dokumen: {{ batchProgress.current }} dari {{ batchProgress.total }} jabatan</span>
              <span>{{ batchProgress.percent }}%</span>
            </div>
          </div>

          <div
            v-else
            class="text-center py-4"
          >
            <div
              class="d-inline-flex align-center justify-center rounded-circle mb-3"
              style="background-color: #ecfdf5; block-size: 64px; inline-size: 64px;"
            >
              <VIcon
                icon="tabler-circle-check"
                color="success"
                size="40"
              />
            </div>
            <div
              class="text-h6 font-weight-bold"
              style="color: #002b49;"
            >
              {{ batchProgress.total }} Dokumen Berhasil Diunduh!
            </div>
            <p class="text-body-2 text-medium-emphasis mt-2 mb-0">
              Semua file PDF Distinct Job Profile telah selesai diunduh dengan penamaan file sesuai nama masing-masing jabatan.
            </p>
          </div>
        </VCardText>

        <VCardActions class="px-4 pb-3 d-flex justify-end">
          <VBtn
            v-if="!isBatchDownloading"
            variant="flat"
            style="background-color: #005690; color: #fff;"
            class="text-capitalize font-weight-bold px-5"
            @click="isBatchDialogOpen = false"
          >
            Selesai
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- Feedback Snackbar Hapus -->
    <VSnackbar
      v-model="deleteNotification.show"
      :color="deleteNotification.color"
      timeout="3500"
      location="top end"
    >
      {{ deleteNotification.message }}
    </VSnackbar>
  </div>
</template>

<style scoped>
@keyframes spin {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}

.rotate-spinner {
  animation: spin 1s linear infinite;
}

/* Container & Table Layout */
.djp-container {
  max-inline-size: 100%;
}

.djp-approval-table {
  border-collapse: collapse;
  font-size: 10px;
  inline-size: 340px;
  text-align: center;
}

.djp-approval-table th,
.djp-approval-table td {
  border: 1px solid #718096;
  padding-block: 3px;
  padding-inline: 6px;
}

.djp-approval-table th {
  background-color: #f1f5f9;
  color: #334155;
  font-weight: 600;
}

/* Official Header Banners */
.djp-main-banner {
  background-color: #005690;
  color: #fff;
  font-size: 14px;
  font-weight: 700;
  letter-spacing: 0.8px;
}

.djp-sub-banner {
  background-color: #4ba3e3;
  color: #fff;
  font-size: 10.5px;
  font-weight: 600;
}

.djp-title-banner {
  background-color: #002b49;
  color: #fff;
  font-size: 16px;
  font-weight: 700;
  letter-spacing: 0.5px;
}

/* Section Header & Subtitle */
.djp-section-header {
  background-color: #005690;
  color: #fff;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.3px;
  padding-block: 4px;
  padding-inline: 8px;
}

.djp-section-desc {
  background-color: #f8fafc;
  border-inline-start: 3px solid #005690;
  color: #4a5568;
  font-size: 9.5px;
  font-style: italic;
  margin-block-end: 6px;
  padding-block: 3px;
  padding-inline: 8px;
}

/* Content Text Box */
.djp-content-box {
  border: 1px solid #cbd5e1;
  background-color: #fff;
  color: #1a202c;
  font-size: 11px;
  line-height: 1.5;
  padding-block: 8px;
  padding-inline: 10px;
}

/* Data Tables */
.djp-table {
  border-collapse: collapse;
  font-size: 10.5px;
}

.djp-table th,
.djp-table td {
  border: 1px solid #718096;
  padding-block: 4px;
  padding-inline: 7px;
  vertical-align: middle;
}

.djp-th-row th {
  background-color: #e2e8f0;
  color: #1a202c;
  font-size: 10px;
  font-weight: 700;
}

.table-row-hover:hover {
  background-color: rgba(0, 86, 144, 4%);
}

/* Page Break for clean multi-page printing */
.djp-page-break {
  block-size: 15px;
}

/* ══════════════════════════════════════════════════════════════
   PRINT MEDIA RULES
══════════════════════════════════════════════════════════════ */
@media print {
  .no-print,
  .v-overlay__scrim,
  .layout-vertical-nav,
  .layout-navbar,
  .layout-footer {
    display: none !important;
  }

  body, html {
    padding: 0 !important;
    margin: 0 !important;
    background: #fff !important;
  }

  .v-dialog,
  .v-overlay {
    position: static !important;
    display: block !important;
  }

  .v-card {
    border: none !important;
    box-shadow: none !important;
  }

  .print-document-container {
    padding: 0 !important;
    max-inline-size: 100% !important;
  }

  .djp-sheet {
    font-size: 9.5pt;
    -webkit-print-color-adjust: exact !important;
    print-color-adjust: exact !important;
  }

  .djp-page-break {
    block-size: 0;
    break-before: page;
    page-break-before: always;
  }

  .djp-table th,
  .djp-table td {
    border-color: #718096 !important;
  }
}
</style>

<style>
/* ══════════════════════════════════════════════════════════════
   GLOBAL PRINT STYLES FOR VUETIFY OVERLAYS & LAYOUT
   ══════════════════════════════════════════════════════════════ */
@media print {
  /* Sembunyikan elemen layout webapp yang tidak diperlukan */
  .layout-wrapper,
  .layout-navbar,
  .layout-vertical-nav,
  .layout-footer,
  .no-print,
  .v-overlay__scrim,
  .v-navigation-drawer,
  header {
    display: none !important;
  }

  /* Reset body dan container untuk pencetakan dokumen */
  html, body {
    overflow: visible !important;
    padding: 0 !important;
    margin: 0 !important;
    background: #fff !important;
    block-size: auto !important;
    min-block-size: auto !important;
  }

  /* Buat modal overlay agar mengalir sesuai dokumen cetak */
  .v-overlay,
  .v-overlay__content,
  .v-dialog {
    position: static !important;
    display: block !important;
    overflow: visible !important;
    padding: 0 !important;
    margin: 0 !important;
    box-shadow: none !important;
    inline-size: 100% !important;
    max-block-size: none !important;
    max-inline-size: 100% !important;
  }

  .v-card {
    border: none !important;
    box-shadow: none !important;
  }

  .v-card-text {
    padding: 0 !important;
  }
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
