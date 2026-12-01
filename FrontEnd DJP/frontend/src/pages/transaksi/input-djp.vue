<script setup lang="ts">
import { computed, onMounted, reactive, ref, watch } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()
const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8088'

const userData = useCookie<any>('userData')
const parsedUser = computed(() => {
  if (!userData.value) return null
  return typeof userData.value === 'string' ? JSON.parse(userData.value) : userData.value
})

// Active Tab State
const currentTab = ref(0)
const isSubmitting = ref(false)

// Toast / Snackbar
const snackbar = ref({
  show: false,
  message: '',
  color: 'success',
})

const showToast = (message: string, color: 'success' | 'error' | 'warning' | 'info' = 'success') => {
  snackbar.value = { show: true, message, color }
}

// Master Competencies for MCA
interface MasterKompetensi {
  id: number
  kode: string
  nama: string
  kategori: string
  urutan: number
}

const masterKompetensiList = ref<MasterKompetensi[]>([])
const isLoadingKompetensi = ref(false)
const selectedKompetensiKode = ref<string | null>(null)
const selectedKompetensiLevel = ref<number>(3)

// Form Data Model
const formData = reactive({
  year: 2026,
  job_title: '',
  divisi: 'Divisi Pembiayaan',
  bagian: '',
  jenjang: 'Staf',
  atasan_langsung: '',
  bawahan_langsung_text: '',
  misi_jabatan: '',
  penjelasan: '',
  catatan: '',
  submit_to_approval: true,

  // Tanggung Jawab Utama
  tju_list: [
    {
      no: 1,
      id_tju: '1',
      tanggung_jawab_utama: '',
      output: '',
      kpi: '',
      tingkat_kepentingan: '30%',
      kewenangan: '',
    },
  ],

  // Aktivitas Pekerjaan
  aktivitas_list: [
    {
      no: 1,
      id: 1,
      tanggung_jawab_utama: '',
      aktivitas: '',
    },
  ],

  // Matriks Kompetensi (MCA)
  kompetensi_list: [] as Array<{
    no: number
    kode: string
    nama: string
    kategori: string
    standar_level: number
  }>,

  // Kualifikasi & Persyaratan
  pendidikan_list: [
    { no: 1, tingkat_pendidikan: 'S1', jurusan: 'Jurusan yang Relevan' },
  ],
  pengalaman_list: [
    { no: 1, lama_pengalaman: '2 - 5 Tahun', bidang: 'Bidang terkait tugas dan tanggung jawab' },
  ],
  sertifikat_list: ['Sertifikasi Profesi Terkait'],
  
  // Lingkungan Kerja (Default 7 Standar SMF)
  lingkungan_kerja: [
    { no: 1, id_lingkungan: 1, lingkungan_kerja: 'Bekerja di dalam ruangan', skala: 4 },
    { no: 2, id_lingkungan: 2, lingkungan_kerja: 'Bekerja di dalam ruangan ber-AC', skala: 4 },
    { no: 3, id_lingkungan: 3, lingkungan_kerja: 'Melakukan tugas di luar kantor', skala: 2 },
    { no: 4, id_lingkungan: 4, lingkungan_kerja: 'Melakukan pekerjaan yang bersifat monoton dan rutin', skala: 2 },
    { no: 5, id_lingkungan: 5, lingkungan_kerja: 'Memungkinkan adanya tekanan mental atas pekerjaan yang dilakukan', skala: 3 },
    { no: 6, id_lingkungan: 6, lingkungan_kerja: 'Berhubungan dengan publik ketika melakukan pekerjaannya', skala: 3 },
    { no: 7, id_lingkungan: 7, lingkungan_kerja: 'Melakukan pekerjaan dengan risiko kecelakaan kerja yang serius', skala: 1 },
  ],

  // Hubungan Kerja
  hubungan_internal: [
    { no: 1, pihak: 'Atasan Langsung (Kepala Bagian / Kepala Divisi)', is_informatif: true, is_konsultatif: true, is_koordinatif: true, deskripsi: 'Koordinasi teknis pekerjaan dan pelaporan' },
    { no: 2, pihak: 'Seluruh Unit Kerja Terkait', is_informatif: true, is_konsultatif: false, is_koordinatif: true, deskripsi: 'Koordinasi operasional lintas divisi' },
  ],
  hubungan_eksternal: [
    { no: 1, pihak: 'Mitra & Stakeholder Perseroan', is_informatif: true, is_konsultatif: false, is_koordinatif: true, deskripsi: 'Komunikasi dan koordinasi kemitraan kerja' },
  ],
})

// Divisi Options
const divisiOptions = [
  'Divisi Pembiayaan',
  'Unit Usaha Syariah',
  'Divisi Manajemen Kredit',
  'Divisi Riset Ekonomi',
  'Divisi Structured Product, Program Khusus & Hukum',
  'Divisi Tresuri & Hubungan Investor',
  'Divisi Keuangan & Penyelesaian Transaksi',
  'Divisi Teknologi Informasi',
  'Divisi Pengadaan & Manajemen Aset',
  'Divisi SDM',
  'Divisi Manajemen Risiko & Kepatuhan',
  'Satuan Pengawasan Intern',
  'Sekretariat Perusahaan',
  'Divisi Strategi & Pengembangan Korporasi',
]

// Jenjang Options
const jenjangOptions = [
  'Direktur',
  'Kepala Divisi',
  'Kepala Bagian',
  'Senior Staf',
  'Staf',
  'Officer',
]

// Load Master Competencies
const fetchMasterKompetensi = async () => {
  isLoadingKompetensi.value = true
  try {
    const res = await fetch(`${API_BASE_URL}/api/competency/master`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      masterKompetensiList.value = json.data
    }
  }
  catch (err) {
    console.error('Gagal mengambil master kamus kompetensi:', err)
  }
  finally {
    isLoadingKompetensi.value = false
  }
}

const masterKompetensiOptions = computed(() => {
  return masterKompetensiList.value.map(item => ({
    title: `[${item.kode}] ${item.nama} - ${item.kategori.replace('KOMPETENSI ', '')}`,
    value: item.kode,
    category: item.kategori,
  }))
})

// Struktur Organisasi (SO) & SKD Year State
interface SOPosition {
  id: number
  name: string
  code: string
  level: string
  parent_id: number | null
  parent_name: string
  children_count: number
  year: number
  job_misi_id?: number
}

const soPositionsList = ref<SOPosition[]>([])
const isLoadingSO = ref(false)
const availableYears = ref<number[]>([2026, 2025])

const fetchAvailableYears = async () => {
  try {
    const res = await fetch(`${API_BASE_URL}/api/skd/list`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data) && json.data.length > 0) {
      const yrs = json.data.map((item: any) => item.year).filter(Boolean)
      const uniqueYears = Array.from(new Set<number>([2026, 2025, ...yrs])).sort((a, b) => b - a)
      availableYears.value = uniqueYears
    }
  } catch (err) {
    console.error('Gagal mengambil daftar tahun SKD:', err)
  }
}

const fetchSOPositions = async (year: number) => {
  isLoadingSO.value = true
  try {
    const res = await fetch(`${API_BASE_URL}/api/so/list?year=${year}`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      soPositionsList.value = json.data
    } else {
      soPositionsList.value = []
    }
  } catch (err) {
    console.error(`Gagal mengambil struktur organisasi tahun ${year}:`, err)
    soPositionsList.value = []
  } finally {
    isLoadingSO.value = false
  }
}

const soPositionOptions = computed(() => {
  return soPositionsList.value.map(pos => {
    const parentText = pos.parent_name ? `Atasan: ${pos.parent_name}` : 'Direksi / Puncak Organisasi'
    const codeText = pos.code ? `[${pos.code}] ` : ''
    const subtitle = `${codeText}${pos.level} • ${parentText}`

    return {
      title: pos.name,
      value: pos.name,
      subtitle,
      level: pos.level,
      parent_name: pos.parent_name,
      code: pos.code,
      raw: pos,
    }
  })
})

// Helper Mapping Jenjang
const mapLevelToJenjang = (level: string) => {
  const lvl = (level || '').toLowerCase()
  if (lvl.includes('direk') && !lvl.includes('deputi')) return 'Direktur'
  if (lvl.includes('divisi') || lvl.includes('deputi')) return 'Kepala Divisi'
  if (lvl.includes('bagian')) return 'Kepala Bagian'
  if (lvl.includes('senior')) return 'Senior Staf'
  if (lvl.includes('officer')) return 'Officer'
  return 'Staf'
}

// Helper Find Divisi from SO hierarchy
const findDivisiForPosition = (pos: SOPosition): string | null => {
  let curr: SOPosition | undefined = pos
  const visited = new Set<number>()
  while (curr && !visited.has(curr.id)) {
    visited.add(curr.id)
    const matched = divisiOptions.find(d => {
      const dClean = d.toLowerCase().replace(/^divisi\s+/, '').trim()
      const currClean = curr!.name.toLowerCase().replace(/^(kepala\s+)?divisi\s+/, '').trim()
      return curr!.name.toLowerCase().includes(d.toLowerCase()) ||
             d.toLowerCase().includes(curr!.name.toLowerCase()) ||
             (dClean.length > 3 && currClean.includes(dClean))
    })
    if (matched) return matched
    if (!curr.parent_id) break
    curr = soPositionsList.value.find(p => p.id === curr!.parent_id)
  }
  return null
}

// Baseline DJP check & load
const isCheckingBaseline = ref(false)
const baselineAvailable = ref(false)
const existingBaselineData = ref<any>(null)

const checkExistingDJPBaseline = async (jobTitle: string, year: number) => {
  isCheckingBaseline.value = true
  baselineAvailable.value = false
  existingBaselineData.value = null

  try {
    const res = await fetch(`${API_BASE_URL}/api/djp/detail?job_title=${encodeURIComponent(jobTitle)}&year=${year}`)
    if (res.ok) {
      const json = await res.json()
      if (json.success && json.data && (json.data.misi_jabatan || (json.data.tju_list && json.data.tju_list.length > 0))) {
        existingBaselineData.value = json.data
        baselineAvailable.value = true
      }
    }
  } catch (err) {
    console.warn('Tidak dapat memeriksa baseline DJP:', err)
  } finally {
    isCheckingBaseline.value = false
  }
}

const applyBaselineData = () => {
  if (!existingBaselineData.value) return
  const data = existingBaselineData.value

  if (data.misi_jabatan) formData.misi_jabatan = data.misi_jabatan
  if (data.penjelasan) formData.penjelasan = data.penjelasan
  if (data.divisi) formData.divisi = data.divisi
  if (data.bagian) formData.bagian = data.bagian
  if (data.jenjang) formData.jenjang = data.jenjang
  if (data.atasan_langsung) formData.atasan_langsung = data.atasan_langsung
  if (Array.isArray(data.bawahan_langsung)) {
    formData.bawahan_langsung_text = data.bawahan_langsung.join(', ')
  }

  if (Array.isArray(data.tju_list) && data.tju_list.length > 0) {
    formData.tju_list = JSON.parse(JSON.stringify(data.tju_list))
  }
  if (Array.isArray(data.aktivitas_list) && data.aktivitas_list.length > 0) {
    formData.aktivitas_list = JSON.parse(JSON.stringify(data.aktivitas_list))
  }
  if (Array.isArray(data.kompetensi_list) && data.kompetensi_list.length > 0) {
    formData.kompetensi_list = JSON.parse(JSON.stringify(data.kompetensi_list))
  }
  if (Array.isArray(data.pendidikan_list) && data.pendidikan_list.length > 0) {
    formData.pendidikan_list = JSON.parse(JSON.stringify(data.pendidikan_list))
  }
  if (Array.isArray(data.pengalaman_list) && data.pengalaman_list.length > 0) {
    formData.pengalaman_list = JSON.parse(JSON.stringify(data.pengalaman_list))
  }
  if (Array.isArray(data.sertifikat_list) && data.sertifikat_list.length > 0) {
    formData.sertifikat_list = JSON.parse(JSON.stringify(data.sertifikat_list))
  }
  if (Array.isArray(data.lingkungan_kerja) && data.lingkungan_kerja.length > 0) {
    formData.lingkungan_kerja = JSON.parse(JSON.stringify(data.lingkungan_kerja))
  }
  if (Array.isArray(data.hubungan_internal) && data.hubungan_internal.length > 0) {
    formData.hubungan_internal = JSON.parse(JSON.stringify(data.hubungan_internal))
  }
  if (Array.isArray(data.hubungan_eksternal) && data.hubungan_eksternal.length > 0) {
    formData.hubungan_eksternal = JSON.parse(JSON.stringify(data.hubungan_eksternal))
  }

  showToast(`Data acuan untuk "${formData.job_title}" berhasil dimuat ke formulir!`, 'success')
  baselineAvailable.value = false
}

const onJobTitleSelect = async (selectedTitle: string) => {
  if (!selectedTitle) {
    baselineAvailable.value = false
    existingBaselineData.value = null
    return
  }

  const pos = soPositionsList.value.find(p => p.name === selectedTitle)
  if (!pos) return

  // Auto-fill Jenjang
  if (pos.level) {
    formData.jenjang = mapLevelToJenjang(pos.level)
  }

  // Auto-fill Atasan Langsung
  if (pos.parent_name) {
    formData.atasan_langsung = pos.parent_name
  }

  // Auto-fill Bawahan Langsung (if child positions exist in SO)
  const children = soPositionsList.value.filter(p => p.parent_id === pos.id)
  if (children.length > 0) {
    formData.bawahan_langsung_text = children.map(c => c.name).join(', ')
  }

  // Auto-fill Divisi & Bagian
  const detectedDivisi = findDivisiForPosition(pos)
  if (detectedDivisi) {
    formData.divisi = detectedDivisi
  }

  if (pos.parent_name && pos.parent_name.toLowerCase().includes('bagian')) {
    formData.bagian = pos.parent_name.replace(/^(kepala\s+)?bagian\s+/i, 'Bagian ')
  } else if (pos.name.toLowerCase().includes('bagian')) {
    formData.bagian = pos.name.replace(/^(kepala\s+)?bagian\s+/i, 'Bagian ')
  }

  // Check if existing baseline DJP data exists
  await checkExistingDJPBaseline(selectedTitle, formData.year)
}

// Watch year change: update SO list dynamically
watch(() => formData.year, async (newYear) => {
  await fetchSOPositions(newYear)
  if (formData.job_title && !soPositionsList.value.some(p => p.name === formData.job_title)) {
    showToast(`Jabatan "${formData.job_title}" tidak ditemukan pada struktur organisasi tahun ${newYear}. Silakan pilih kembali.`, 'info')
    formData.job_title = ''
    baselineAvailable.value = false
    existingBaselineData.value = null
  } else if (formData.job_title) {
    await checkExistingDJPBaseline(formData.job_title, newYear)
  }
})

// Add Competency from Master
const addKompetensi = () => {
  if (!selectedKompetensiKode.value) {
    showToast('Silakan pilih kompetensi dari kamus terlebih dahulu.', 'warning')
    return
  }

  const found = masterKompetensiList.value.find(k => k.kode === selectedKompetensiKode.value)
  if (!found) return

  if (formData.kompetensi_list.some(k => k.kode === found.kode)) {
    showToast(`Kompetensi [${found.kode}] sudah ada dalam daftar.`, 'warning')
    return
  }

  formData.kompetensi_list.push({
    no: formData.kompetensi_list.length + 1,
    kode: found.kode,
    nama: found.nama,
    kategori: found.kategori,
    standar_level: selectedKompetensiLevel.value || 3,
  })

  selectedKompetensiKode.value = null
  selectedKompetensiLevel.value = 3
  showToast(`Kompetensi [${found.kode}] berhasil ditambahkan ke Matriks (MCA).`, 'success')
}

const removeKompetensi = (idx: number) => {
  formData.kompetensi_list.splice(idx, 1)
  formData.kompetensi_list.forEach((item, i) => { item.no = i + 1 })
}

// TJU Operations
const addTJURow = () => {
  const newNo = formData.tju_list.length + 1
  formData.tju_list.push({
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
  if (formData.tju_list.length === 1) {
    showToast('Minimal harus ada 1 Tanggung Jawab Utama.', 'warning')
    return
  }
  formData.tju_list.splice(idx, 1)
  formData.tju_list.forEach((item, i) => { item.no = i + 1; item.id_tju = String(i + 1) })
}

// Aktivitas Operations
const addAktivitasRow = () => {
  const newNo = formData.aktivitas_list.length + 1
  formData.aktivitas_list.push({
    no: newNo,
    id: newNo,
    tanggung_jawab_utama: formData.tju_list[0]?.tanggung_jawab_utama || '',
    aktivitas: '',
  })
}

const removeAktivitasRow = (idx: number) => {
  if (formData.aktivitas_list.length === 1) {
    showToast('Minimal harus ada 1 Aktivitas Pekerjaan.', 'warning')
    return
  }
  formData.aktivitas_list.splice(idx, 1)
  formData.aktivitas_list.forEach((item, i) => { item.no = i + 1 })
}

// Pendidikan Operations
const addPendidikanRow = () => {
  formData.pendidikan_list.push({
    no: formData.pendidikan_list.length + 1,
    tingkat_pendidikan: 'S1',
    jurusan: '',
  })
}

const removePendidikanRow = (idx: number) => {
  if (formData.pendidikan_list.length === 1) return
  formData.pendidikan_list.splice(idx, 1)
  formData.pendidikan_list.forEach((item, i) => { item.no = i + 1 })
}

// Pengalaman Operations
const addPengalamanRow = () => {
  formData.pengalaman_list.push({
    no: formData.pengalaman_list.length + 1,
    lama_pengalaman: '2 - 5 Tahun',
    bidang: '',
  })
}

const removePengalamanRow = (idx: number) => {
  if (formData.pengalaman_list.length === 1) return
  formData.pengalaman_list.splice(idx, 1)
  formData.pengalaman_list.forEach((item, i) => { item.no = i + 1 })
}

// Sertifikat Operations
const newSertifikatText = ref('')
const addSertifikat = () => {
  if (!newSertifikatText.value.trim()) return
  formData.sertifikat_list.push(newSertifikatText.value.trim())
  newSertifikatText.value = ''
}

const removeSertifikat = (idx: number) => {
  formData.sertifikat_list.splice(idx, 1)
}

// Hubungan Kerja Operations
const addHubInternal = () => {
  formData.hubungan_internal.push({
    no: formData.hubungan_internal.length + 1,
    pihak: '',
    is_informatif: true,
    is_konsultatif: false,
    is_koordinatif: true,
    deskripsi: '',
  })
}

const removeHubInternal = (idx: number) => {
  formData.hubungan_internal.splice(idx, 1)
  formData.hubungan_internal.forEach((item, i) => { item.no = i + 1 })
}

const addHubEksternal = () => {
  formData.hubungan_eksternal.push({
    no: formData.hubungan_eksternal.length + 1,
    pihak: '',
    is_informatif: true,
    is_konsultatif: false,
    is_koordinatif: true,
    deskripsi: '',
  })
}

const removeHubEksternal = (idx: number) => {
  formData.hubungan_eksternal.splice(idx, 1)
  formData.hubungan_eksternal.forEach((item, i) => { item.no = i + 1 })
}

const getLevelBadgeStyle = (lvl: number) => {
  switch (lvl) {
    case 5:
      return { backgroundColor: 'rgba(0, 43, 73, 0.85)', color: '#ffffff', border: '1px solid #005690' }
    case 4:
      return { backgroundColor: 'rgba(2, 132, 199, 0.15)', color: '#0284c7', border: '1px solid rgba(2, 132, 199, 0.4)' }
    case 3:
      return { backgroundColor: 'rgba(22, 163, 74, 0.15)', color: '#16a34a', border: '1px solid rgba(22, 163, 74, 0.4)' }
    case 2:
      return { backgroundColor: 'rgba(217, 119, 6, 0.15)', color: '#d97706', border: '1px solid rgba(217, 119, 6, 0.4)' }
    default:
      return { backgroundColor: 'rgba(var(--v-theme-on-surface), 0.08)', color: 'rgba(var(--v-theme-on-surface), 0.85)', border: '1px solid rgba(var(--v-border-color), var(--v-border-opacity))' }
  }
}

// Submit Handler
const handleSubmit = async (submitToApproval: boolean) => {
  if (!formData.job_title.trim()) {
    showToast('Nama Jabatan (Job Title) wajib diisi.', 'error')
    currentTab.value = 0
    return
  }

  if (!formData.misi_jabatan.trim()) {
    showToast('Misi Jabatan wajib diisi.', 'error')
    currentTab.value = 0
    return
  }

  if (formData.tju_list.some(t => !t.tanggung_jawab_utama.trim())) {
    showToast('Semua Tanggung Jawab Utama harus memiliki deskripsi.', 'warning')
    currentTab.value = 1
    return
  }

  isSubmitting.value = true

  const bawahanList = formData.bawahan_langsung_text
    ? formData.bawahan_langsung_text.split(',').map(s => s.trim()).filter(Boolean)
    : []

  const payload = {
    year: formData.year,
    job_title: formData.job_title.trim(),
    divisi: formData.divisi,
    bagian: formData.bagian.trim(),
    jenjang: formData.jenjang,
    atasan_langsung: formData.atasan_langsung.trim(),
    bawahan_langsung: bawahanList,
    misi_jabatan: formData.misi_jabatan.trim(),
    penjelasan: formData.penjelasan.trim(),
    tju_list: formData.tju_list,
    aktivitas_list: formData.aktivitas_list,
    kompetensi_list: formData.kompetensi_list,
    pendidikan_list: formData.pendidikan_list,
    pengalaman_list: formData.pengalaman_list,
    sertifikat_list: formData.sertifikat_list,
    lingkungan_kerja: formData.lingkungan_kerja,
    hubungan_internal: formData.hubungan_internal,
    hubungan_eksternal: formData.hubungan_eksternal,
    submit_to_approval: submitToApproval,
    catatan: formData.catatan.trim(),
    created_by: parsedUser.value?.username || parsedUser.value?.name || 'User Divisi',
  }

  try {
    const res = await fetch(`${API_BASE_URL}/api/djp/create`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    })

    if (!res.ok) {
      const errJson = await res.json()
      throw new Error(errJson.message || `HTTP error ${res.status}`)
    }

    const json = await res.json()
    const msg = submitToApproval
      ? 'Dokumen DJP Baru berhasil dibuat dan diajukan ke proses persetujuan (Kabag/Kadiv)!'
      : 'Dokumen DJP Baru berhasil disimpan sebagai Draft!'

    showToast(msg, 'success')

    setTimeout(() => {
      router.push({ name: 'monitoring-cetak-dokumen' })
    }, 1500)
  }
  catch (err: any) {
    console.error('Gagal membuat DJP baru:', err)
    showToast('Gagal membuat DJP baru: ' + err.message, 'error')
  }
  finally {
    isSubmitting.value = false
  }
}

onMounted(async () => {
  await fetchAvailableYears()
  await fetchSOPositions(formData.year)
  await fetchMasterKompetensi()
})
</script>

<template>
  <div class="input-djp-container">
    <!-- Header Section -->
    <VCard class="mb-6 elevation-1">
      <VCardText class="d-flex align-center justify-space-between py-4">
        <div>
          <div class="d-flex align-center gap-2 mb-1">
            <VIcon icon="tabler-file-plus" size="26" color="primary" />
            <h2 class="text-h5 font-weight-bold mb-0">Input & Pembuatan Dokumen DJP Baru</h2>
          </div>
          <p class="text-body-2 text-medium-emphasis mb-0">
            Formulir pendaftaran fungsi atau jabatan baru perseroan, terintegrasi dengan penetapan Matriks Kompetensi Asesmen (MCA).
          </p>
        </div>
        <div class="d-flex gap-2">
          <VBtn
            variant="tonal"
            color="secondary"
            prepend-icon="tabler-arrow-left"
            @click="router.push({ name: 'monitoring-cetak-dokumen' })"
          >
            Kembali ke Daftar
          </VBtn>
          <VBtn
            color="success"
            variant="elevated"
            prepend-icon="tabler-send"
            :loading="isSubmitting"
            @click="handleSubmit(true)"
          >
            Kirim Pengajuan Approval
          </VBtn>
        </div>
      </VCardText>
    </VCard>

    <!-- Main Tabs -->
    <VCard class="elevation-1">
      <VTabs v-model="currentTab" bg-color="surface" color="primary" grow>
        <VTab :value="0">
          <VIcon icon="tabler-briefcase" class="me-2" />
          1. Identitas & Misi
        </VTab>
        <VTab :value="1">
          <VIcon icon="tabler-list-check" class="me-2" />
          2. TJU & Aktivitas
        </VTab>
        <VTab :value="2">
          <VIcon icon="tabler-brain" class="me-2" />
          3. Matriks Kompetensi (MCA)
        </VTab>
        <VTab :value="3">
          <VIcon icon="tabler-certificate" class="me-2" />
          4. Kualifikasi & Lingkungan
        </VTab>
        <VTab :value="4">
          <VIcon icon="tabler-checkup-list" class="me-2" />
          5. Review & Submit
        </VTab>
      </VTabs>

      <VDivider />

      <VCardText class="pa-6">
        <VWindow v-model="currentTab">
          <!-- TAB 1: IDENTITAS & MISI JABATAN -->
          <VWindowItem :value="0">
            <h3 class="text-subtitle-1 font-weight-bold mb-4 text-primary">
              Informasi Umum & Identitas Jabatan Baru
            </h3>

            <VRow>
              <VCol cols="12" md="3">
                <AppSelect
                  v-model="formData.year"
                  label="Tahun Penetapan *"
                  :items="availableYears"
                  hint="Pilih tahun struktur organisasi"
                  persistent-hint
                />
              </VCol>
              <VCol cols="12" md="9">
                <AppAutocomplete
                  v-model="formData.job_title"
                  label="Nama Jabatan Baru (Job Title) *"
                  placeholder="Pilih atau cari nama jabatan dari struktur organisasi..."
                  :items="soPositionOptions"
                  item-title="title"
                  item-value="value"
                  :loading="isLoadingSO"
                  clearable
                  hint="Daftar jabatan diambil otomatis dari struktur organisasi berdasarkan tahun yang dipilih"
                  persistent-hint
                  @update:model-value="onJobTitleSelect"
                >
                  <template #item="{ props, item }">
                    <VListItem
                      v-bind="props"
                      :title="item.raw.title"
                      :subtitle="item.raw.subtitle"
                    >
                      <template #append v-if="item.raw.level">
                        <VChip
                          size="x-small"
                          color="primary"
                          variant="tonal"
                          class="ms-2"
                        >
                          {{ item.raw.level }}
                        </VChip>
                      </template>
                    </VListItem>
                  </template>
                  <template #no-data>
                    <VListItem>
                      <VListItemTitle class="text-caption text-medium-emphasis">
                        {{ isLoadingSO ? 'Memuat data struktur organisasi...' : `Tidak ada jabatan ditemukan untuk tahun ${formData.year}` }}
                      </VListItemTitle>
                    </VListItem>
                  </template>
                </AppAutocomplete>

                <VAlert
                  v-if="baselineAvailable"
                  type="info"
                  variant="tonal"
                  class="mt-3"
                  density="comfortable"
                  closable
                  @click:close="baselineAvailable = false"
                >
                  <div class="d-flex align-center justify-space-between flex-wrap gap-2">
                    <div>
                      <strong>Data Acuan / Baseline Ditemukan:</strong>
                      Tersedia draf data lengkap (Misi, TJU, Aktivitas, Kompetensi MCA, Kualifikasi) untuk jabatan ini.
                    </div>
                    <VBtn
                      color="primary"
                      size="small"
                      prepend-icon="tabler-copy"
                      @click="applyBaselineData"
                    >
                      Muat Template Data Acuan
                    </VBtn>
                  </div>
                </VAlert>
              </VCol>

              <VCol cols="12" md="6">
                <AppSelect
                  v-model="formData.divisi"
                  label="Divisi / Unit Kerja *"
                  :items="divisiOptions"
                />
              </VCol>
              <VCol cols="12" md="6">
                <AppTextField
                  v-model="formData.bagian"
                  label="Bagian / Unit"
                  placeholder="Contoh: Bagian Pengembangan & Operasional TI"
                />
              </VCol>

              <VCol cols="12" md="4">
                <AppSelect
                  v-model="formData.jenjang"
                  label="Jenjang Jabatan (Structural Grade) *"
                  :items="jenjangOptions"
                />
              </VCol>
              <VCol cols="12" md="4">
                <AppTextField
                  v-model="formData.atasan_langsung"
                  label="Atasan Langsung *"
                  placeholder="Contoh: Kepala Bagian Pengembangan TI"
                />
              </VCol>
              <VCol cols="12" md="4">
                <AppTextField
                  v-model="formData.bawahan_langsung_text"
                  label="Bawahan Langsung (Pisahkan Koma)"
                  placeholder="Jika ada, pisahkan dengan koma"
                />
              </VCol>
            </VRow>

            <VDivider class="my-6" />

            <h3 class="text-subtitle-1 font-weight-bold mb-4 text-primary">
              Misi & Tujuan Utama Jabatan (Job Mission)
            </h3>

            <VRow>
              <VCol cols="12">
                <AppTextarea
                  v-model="formData.misi_jabatan"
                  label="Misi Jabatan (Tujuan Utama) *"
                  placeholder="Deskripsikan peran sentral dan tujuan utama pembentukan jabatan ini..."
                  rows="3"
                />
              </VCol>
              <VCol cols="12">
                <AppTextarea
                  v-model="formData.penjelasan"
                  label="Penjelasan Misi Jabatan *"
                  placeholder="Uraikan alur proses strategis yang dilakukan pemegang jabatan dalam mencapai misi tersebut..."
                  rows="3"
                />
              </VCol>
            </VRow>

            <div class="d-flex justify-end mt-4">
              <VBtn color="primary" append-icon="tabler-arrow-right" @click="currentTab = 1">
                Lanjut ke TJU & Aktivitas
              </VBtn>
            </div>
          </VWindowItem>

          <!-- TAB 2: TJU & AKTIVITAS -->
          <VWindowItem :value="1">
            <div class="d-flex align-center justify-space-between mb-3">
              <div>
                <h3 class="text-subtitle-1 font-weight-bold mb-1 text-primary">
                  1. Tanggung Jawab Utama (TJU)
                </h3>
                <p class="text-caption text-medium-emphasis mb-0">
                  Uraian tanggung jawab utama, sasaran output, KPI keberhasilan, tingkat kepentingan (%), dan batas kewenangan.
                </p>
              </div>
              <VBtn size="small" color="primary" variant="tonal" prepend-icon="tabler-plus" @click="addTJURow">
                Tambah Baris TJU
              </VBtn>
            </div>

            <VTable density="compact" class="border rounded mb-6 custom-input-table">
              <thead class="input-table-head">
                <tr>
                  <th style="inline-size: 50px;">No</th>
                  <th style="inline-size: 250px;">Tanggung Jawab Utama *</th>
                  <th style="inline-size: 180px;">Output Pekerjaan</th>
                  <th style="inline-size: 180px;">Key Performance Indicator (KPI)</th>
                  <th style="inline-size: 100px;">Bobot (%)</th>
                  <th style="inline-size: 180px;">Kewenangan</th>
                  <th style="inline-size: 60px;">Aksi</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="(tju, idx) in formData.tju_list" :key="idx">
                  <td class="text-center font-weight-bold">{{ idx + 1 }}</td>
                  <td>
                    <VTextField
                      v-model="tju.tanggung_jawab_utama"
                      placeholder="Uraian TJU..."
                      density="compact"
                      variant="plain"
                      hide-details
                    />
                  </td>
                  <td>
                    <VTextField
                      v-model="tju.output"
                      placeholder="Output / Hasil..."
                      density="compact"
                      variant="plain"
                      hide-details
                    />
                  </td>
                  <td>
                    <VTextField
                      v-model="tju.kpi"
                      placeholder="Ukuran Keberhasilan (KPI)..."
                      density="compact"
                      variant="plain"
                      hide-details
                    />
                  </td>
                  <td>
                    <VTextField
                      v-model="tju.tingkat_kepentingan"
                      placeholder="20%"
                      density="compact"
                      variant="plain"
                      hide-details
                    />
                  </td>
                  <td>
                    <VTextField
                      v-model="tju.kewenangan"
                      placeholder="Wewenang..."
                      density="compact"
                      variant="plain"
                      hide-details
                    />
                  </td>
                  <td class="text-center">
                    <VBtn icon size="x-small" color="error" variant="text" @click="removeTJURow(idx)">
                      <VIcon icon="tabler-trash" size="18" />
                    </VBtn>
                  </td>
                </tr>
              </tbody>
            </VTable>

            <VDivider class="my-6" />

            <!-- AKTIVITAS PEKERJAAN -->
            <div class="d-flex align-center justify-space-between mb-3">
              <div>
                <h3 class="text-subtitle-1 font-weight-bold mb-1 text-primary">
                  2. Rincian Aktivitas Pekerjaan
                </h3>
                <p class="text-caption text-medium-emphasis mb-0">
                  Aktivitas operasional konkret yang dilaksanakan untuk menunjang pencapaian tiap TJU di atas.
                </p>
              </div>
              <VBtn size="small" color="primary" variant="tonal" prepend-icon="tabler-plus" @click="addAktivitasRow">
                Tambah Baris Aktivitas
              </VBtn>
            </div>

            <VTable density="compact" class="border rounded mb-6 custom-input-table">
              <thead class="input-table-head">
                <tr>
                  <th style="inline-size: 50px;">No</th>
                  <th style="inline-size: 300px;">Terkait Tanggung Jawab Utama</th>
                  <th>Uraian Rincian Aktivitas Pekerjaan *</th>
                  <th style="inline-size: 60px;">Aksi</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="(akt, idx) in formData.aktivitas_list" :key="idx">
                  <td class="text-center font-weight-bold">{{ idx + 1 }}</td>
                  <td>
                    <VSelect
                      v-model="akt.tanggung_jawab_utama"
                      :items="formData.tju_list.map(t => t.tanggung_jawab_utama).filter(Boolean)"
                      placeholder="Pilih TJU..."
                      density="compact"
                      variant="plain"
                      hide-details
                    />
                  </td>
                  <td>
                    <VTextField
                      v-model="akt.aktivitas"
                      placeholder="Contoh: Mengembangkan dashboard analitik dan integrasi data..."
                      density="compact"
                      variant="plain"
                      hide-details
                    />
                  </td>
                  <td class="text-center">
                    <VBtn icon size="x-small" color="error" variant="text" @click="removeAktivitasRow(idx)">
                      <VIcon icon="tabler-trash" size="18" />
                    </VBtn>
                  </td>
                </tr>
              </tbody>
            </VTable>

            <div class="d-flex justify-space-between mt-4">
              <VBtn variant="tonal" prepend-icon="tabler-arrow-left" @click="currentTab = 0">
                Kembali
              </VBtn>
              <VBtn color="primary" append-icon="tabler-arrow-right" @click="currentTab = 2">
                Lanjut ke Matriks Kompetensi (MCA)
              </VBtn>
            </div>
          </VWindowItem>

          <!-- TAB 3: MATRIKS KOMPETENSI (MCA) -->
          <VWindowItem :value="2">
            <div class="mb-4">
              <h3 class="text-subtitle-1 font-weight-bold mb-1 text-primary">
                Penetapan Matriks Standar Kompetensi (MCA)
              </h3>
              <p class="text-body-2 text-medium-emphasis">
                Setiap fungsi atau jabatan baru wajib memiliki standar kompetensi kerja yang bersumber dari Kamus Kompetensi PT SMF (Persero).
              </p>
            </div>

            <!-- Selector Toolbar -->
            <VCard variant="outlined" class="pa-4 mb-4 competency-selector-card">
              <VRow align="center">
                <VCol cols="12" md="7">
                  <AppAutocomplete
                    v-model="selectedKompetensiKode"
                    :items="masterKompetensiOptions"
                    item-title="title"
                    item-value="value"
                    placeholder="Cari dari Kamus Master Kompetensi SMF..."
                    label="Pilih Kompetensi"
                    clearable
                  />
                </VCol>
                <VCol cols="12" md="3">
                  <AppSelect
                    v-model="selectedKompetensiLevel"
                    label="Standar Level (1-5)"
                    :items="[
                      { title: 'Level 1 - Pemahaman Dasar (Awareness)', value: 1 },
                      { title: 'Level 2 - Terampil / Mampu Menerapkan', value: 2 },
                      { title: 'Level 3 - Mahir / Berpengalaman Mandiri', value: 3 },
                      { title: 'Level 4 - Ahli / Konsultan Internal', value: 4 },
                      { title: 'Level 5 - Master / Thought Leader', value: 5 },
                    ]"
                  />
                </VCol>
                <VCol cols="12" md="2">
                  <VBtn
                    color="success"
                    block
                    prepend-icon="tabler-plus"
                    @click="addKompetensi"
                  >
                    Tambah MCA
                  </VBtn>
                </VCol>
              </VRow>
            </VCard>

            <!-- Table of Chosen Competencies -->
            <VTable density="compact" class="border rounded mb-6 custom-input-table">
              <thead class="input-table-head">
                <tr>
                  <th style="inline-size: 50px;">No</th>
                  <th style="inline-size: 100px;">Kode</th>
                  <th>Nama Kompetensi</th>
                  <th style="inline-size: 260px;">Kategori Kompetensi</th>
                  <th style="inline-size: 140px;" class="text-center">Standar Level</th>
                  <th style="inline-size: 60px;">Aksi</th>
                </tr>
              </thead>
              <tbody>
                <tr v-if="formData.kompetensi_list.length === 0">
                  <td colspan="6" class="text-center py-6 text-medium-emphasis">
                    <VIcon icon="tabler-brain" size="32" class="mb-2 text-disabled" />
                    <div>Belum ada kompetensi yang ditambahkan ke Matriks Jabatan ini.</div>
                    <div class="text-caption">Gunakan formulir di atas untuk memilih kompetensi dari kamus master.</div>
                  </td>
                </tr>
                <tr v-for="(k, idx) in formData.kompetensi_list" :key="k.kode">
                  <td class="text-center font-weight-bold">{{ idx + 1 }}</td>
                  <td>
                    <VChip size="x-small" color="primary" variant="flat">{{ k.kode }}</VChip>
                  </td>
                  <td class="font-weight-medium">{{ k.nama }}</td>
                  <td>
                    <span class="text-caption text-medium-emphasis">{{ k.kategori }}</span>
                  </td>
                  <td class="text-center">
                    <span
                      class="px-3 py-1 rounded text-caption font-weight-bold"
                      :style="getLevelBadgeStyle(k.standar_level)"
                    >
                      Level {{ k.standar_level }}
                    </span>
                  </td>
                  <td class="text-center">
                    <VBtn icon size="x-small" color="error" variant="text" @click="removeKompetensi(idx)">
                      <VIcon icon="tabler-trash" size="18" />
                    </VBtn>
                  </td>
                </tr>
              </tbody>
            </VTable>

            <div class="d-flex justify-space-between mt-4">
              <VBtn variant="tonal" prepend-icon="tabler-arrow-left" @click="currentTab = 1">
                Kembali
              </VBtn>
              <VBtn color="primary" append-icon="tabler-arrow-right" @click="currentTab = 3">
                Lanjut ke Kualifikasi & Lingkungan
              </VBtn>
            </div>
          </VWindowItem>

          <!-- TAB 4: KUALIFIKASI & LINGKUNGAN -->
          <VWindowItem :value="3">
            <h3 class="text-subtitle-1 font-weight-bold mb-3 text-primary">
              Persyaratan Pendidikan & Pengalaman Kerja
            </h3>

            <!-- Pendidikan -->
            <div class="mb-4">
              <div class="d-flex align-center justify-space-between mb-2">
                <span class="text-body-2 font-weight-medium">1. Tingkat Pendidikan Minimal & Jurusan:</span>
                <VBtn size="x-small" color="primary" variant="text" prepend-icon="tabler-plus" @click="addPendidikanRow">
                  Tambah Pendidikan
                </VBtn>
              </div>
              <div v-for="(pend, idx) in formData.pendidikan_list" :key="idx" class="d-flex gap-2 align-center mb-2">
                <div style="inline-size: 140px;">
                  <VSelect
                    v-model="pend.tingkat_pendidikan"
                    :items="['D3', 'S1', 'S2', 'S3']"
                    density="compact"
                    variant="outlined"
                    hide-details
                  />
                </div>
                <div class="flex-grow-1">
                  <VTextField
                    v-model="pend.jurusan"
                    placeholder="Jurusan / Program Studi..."
                    density="compact"
                    variant="outlined"
                    hide-details
                  />
                </div>
                <VBtn icon size="x-small" color="error" variant="text" @click="removePendidikanRow(idx)">
                  <VIcon icon="tabler-trash" size="18" />
                </VBtn>
              </div>
            </div>

            <!-- Pengalaman -->
            <div class="mb-6">
              <div class="d-flex align-center justify-space-between mb-2">
                <span class="text-body-2 font-weight-medium">2. Pengalaman Kerja:</span>
                <VBtn size="x-small" color="primary" variant="text" prepend-icon="tabler-plus" @click="addPengalamanRow">
                  Tambah Pengalaman
                </VBtn>
              </div>
              <div v-for="(exp, idx) in formData.pengalaman_list" :key="idx" class="d-flex gap-2 align-center mb-2">
                <div style="inline-size: 180px;">
                  <VSelect
                    v-model="exp.lama_pengalaman"
                    :items="['1 - 3 Tahun', '2 - 5 Tahun', '5 - 8 Tahun', 'Lebih dari 8 Tahun']"
                    density="compact"
                    variant="outlined"
                    hide-details
                  />
                </div>
                <div class="flex-grow-1">
                  <VTextField
                    v-model="exp.bidang"
                    placeholder="Bidang Pengalaman Kerja yang Dibutuhkan..."
                    density="compact"
                    variant="outlined"
                    hide-details
                  />
                </div>
                <VBtn icon size="x-small" color="error" variant="text" @click="removePengalamanRow(idx)">
                  <VIcon icon="tabler-trash" size="18" />
                </VBtn>
              </div>
            </div>

            <!-- Sertifikasi -->
            <div class="mb-6">
              <span class="text-body-2 font-weight-medium d-block mb-2">3. Sertifikasi / Sertifikat Keahlian:</span>
              <div class="d-flex gap-2 mb-2">
                <VTextField
                  v-model="newSertifikatText"
                  placeholder="Ketik nama sertifikat baru..."
                  density="compact"
                  variant="outlined"
                  hide-details
                  @keyup.enter="addSertifikat"
                />
                <VBtn color="primary" variant="tonal" prepend-icon="tabler-plus" @click="addSertifikat">
                  Tambah
                </VBtn>
              </div>
              <div class="d-flex flex-wrap gap-2">
                <VChip
                  v-for="(sert, idx) in formData.sertifikat_list"
                  :key="idx"
                  closable
                  color="info"
                  variant="tonal"
                  @click:close="removeSertifikat(idx)"
                >
                  <VIcon icon="tabler-certificate" start />
                  {{ sert }}
                </VChip>
              </div>
            </div>

            <VDivider class="my-6" />

            <!-- Hubungan Kerja -->
            <h3 class="text-subtitle-1 font-weight-bold mb-3 text-primary">
              Hubungan Kerja Internal & Eksternal
            </h3>

            <!-- Internal -->
            <div class="mb-4">
              <div class="d-flex align-center justify-space-between mb-2">
                <span class="text-body-2 font-weight-medium">Hubungan Internal:</span>
                <VBtn size="x-small" color="primary" variant="text" prepend-icon="tabler-plus" @click="addHubInternal">
                  Tambah Hubungan Internal
                </VBtn>
              </div>
              <div v-for="(h, idx) in formData.hubungan_internal" :key="idx" class="d-flex gap-2 align-center mb-2">
                <div style="inline-size: 260px;">
                  <VTextField
                    v-model="h.pihak"
                    placeholder="Pihak Internal..."
                    density="compact"
                    variant="outlined"
                    hide-details
                  />
                </div>
                <div class="flex-grow-1">
                  <VTextField
                    v-model="h.deskripsi"
                    placeholder="Maksud / Tujuan Hubungan..."
                    density="compact"
                    variant="outlined"
                    hide-details
                  />
                </div>
                <VBtn icon size="x-small" color="error" variant="text" @click="removeHubInternal(idx)">
                  <VIcon icon="tabler-trash" size="18" />
                </VBtn>
              </div>
            </div>

            <!-- Eksternal -->
            <div class="mb-6">
              <div class="d-flex align-center justify-space-between mb-2">
                <span class="text-body-2 font-weight-medium">Hubungan Eksternal:</span>
                <VBtn size="x-small" color="primary" variant="text" prepend-icon="tabler-plus" @click="addHubEksternal">
                  Tambah Hubungan Eksternal
                </VBtn>
              </div>
              <div v-for="(h, idx) in formData.hubungan_eksternal" :key="idx" class="d-flex gap-2 align-center mb-2">
                <div style="inline-size: 260px;">
                  <VTextField
                    v-model="h.pihak"
                    placeholder="Pihak Eksternal..."
                    density="compact"
                    variant="outlined"
                    hide-details
                  />
                </div>
                <div class="flex-grow-1">
                  <VTextField
                    v-model="h.deskripsi"
                    placeholder="Maksud / Tujuan Hubungan..."
                    density="compact"
                    variant="outlined"
                    hide-details
                  />
                </div>
                <VBtn icon size="x-small" color="error" variant="text" @click="removeHubEksternal(idx)">
                  <VIcon icon="tabler-trash" size="18" />
                </VBtn>
              </div>
            </div>

            <div class="d-flex justify-space-between mt-4">
              <VBtn variant="tonal" prepend-icon="tabler-arrow-left" @click="currentTab = 2">
                Kembali
              </VBtn>
              <VBtn color="primary" append-icon="tabler-arrow-right" @click="currentTab = 4">
                Lanjut ke Review & Submit
              </VBtn>
            </div>
          </VWindowItem>

          <!-- TAB 5: REVIEW & SUBMIT -->
          <VWindowItem :value="4">
            <VAlert
              type="info"
              variant="tonal"
              border="start"
              class="mb-6"
            >
              <div class="font-weight-bold mb-1">Alur Persetujuan Dokumen DJP Baru:</div>
              <div>
                Dokumen yang diajukan akan masuk ke <strong>Inbox MCA (Approval)</strong> untuk ditinjau oleh Kepala Bagian (Kabag), lalu diteruskan untuk persetujuan akhir Kepala Divisi (Kadiv). Setelah disetujui Kadiv, DJP akan berstatus <strong>FIRM</strong> sebagai data acuan resmi perseroan.
              </div>
            </VAlert>

            <VCard variant="outlined" class="pa-4 mb-6 summary-card">
              <h4 class="text-subtitle-2 font-weight-bold text-primary mb-3">Ringkasan Dokumen DJP Baru:</h4>
              <VRow density="compact">
                <VCol cols="12" md="6">
                  <div><strong>Nama Jabatan:</strong> {{ formData.job_title || '-' }}</div>
                  <div><strong>Divisi / Bagian:</strong> {{ formData.divisi }} {{ formData.bagian ? ' / ' + formData.bagian : '' }}</div>
                  <div><strong>Jenjang:</strong> {{ formData.jenjang }}</div>
                  <div><strong>Tahun:</strong> {{ formData.year }}</div>
                </VCol>
                <VCol cols="12" md="6">
                  <div><strong>Atasan Langsung:</strong> {{ formData.atasan_langsung || '-' }}</div>
                  <div><strong>Jumlah TJU:</strong> {{ formData.tju_list.length }} item</div>
                  <div><strong>Jumlah Aktivitas:</strong> {{ formData.aktivitas_list.length }} item</div>
                  <div><strong>Jumlah Kompetensi MCA:</strong> {{ formData.kompetensi_list.length }} kompetensi</div>
                </VCol>
              </VRow>
            </VCard>

            <AppTextarea
              v-model="formData.catatan"
              label="Catatan Pengajuan / Justifikasi Pembentukan Jabatan"
              placeholder="Jelaskan latar belakang, urgensi, atau memo persetujuan pembentukan jabatan baru ini..."
              rows="3"
              class="mb-6"
            />

            <div class="d-flex justify-space-between align-center">
              <VBtn variant="tonal" prepend-icon="tabler-arrow-left" @click="currentTab = 3">
                Kembali
              </VBtn>
              <div class="d-flex gap-3">
                <VBtn
                  variant="outlined"
                  color="secondary"
                  prepend-icon="tabler-device-floppy"
                  :loading="isSubmitting"
                  @click="handleSubmit(false)"
                >
                  Simpan sebagai Draft
                </VBtn>
                <VBtn
                  color="success"
                  variant="elevated"
                  prepend-icon="tabler-send"
                  :loading="isSubmitting"
                  @click="handleSubmit(true)"
                >
                  Kirim Pengajuan Approval
                </VBtn>
              </div>
            </div>
          </VWindowItem>
        </VWindow>
      </VCardText>
    </VCard>

    <!-- Feedback Toast -->
    <VSnackbar
      v-model="snackbar.show"
      :color="snackbar.color"
      location="top right"
      :timeout="4000"
    >
      {{ snackbar.message }}
    </VSnackbar>
  </div>
</template>

<style scoped>
.input-djp-container {
  padding-block: 8px;
}

.input-table-head {
  background-color: rgba(var(--v-theme-on-surface), 0.04) !important;
}

.input-table-head th {
  color: rgba(var(--v-theme-on-surface), 0.8) !important;
  font-weight: 600 !important;
}

.custom-input-table {
  background-color: rgb(var(--v-theme-surface)) !important;
  border-color: rgba(var(--v-border-color), var(--v-border-opacity)) !important;
}

.competency-selector-card {
  background-color: rgba(var(--v-theme-success), 0.06) !important;
  border-color: rgba(var(--v-theme-success), 0.3) !important;
}

.summary-card {
  background-color: rgba(var(--v-theme-on-surface), 0.03) !important;
  border-color: rgba(var(--v-border-color), var(--v-border-opacity)) !important;
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
