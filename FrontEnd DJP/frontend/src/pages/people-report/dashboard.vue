<script setup lang="ts">
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import smfLogo from '@/assets/images/logo-smf-orig.svg'

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8088'

interface EducationItem {
  id: number
  urutan: number
  jenjang: string
  institusi: string
  jurusan: string
  tahun: string
}

interface CareerItem {
  id: number
  urutan: number
  keterangan: string
  posisi: string
  perusahaan: string
  periode: string
}

interface TrainingItem {
  id: number
  urutan: number
  nama_pelatihan: string
  tahun_anggaran: string
  judul_pelatihan?: string
  mulai?: string
  selesai?: string
  metode?: string
  penyelenggara?: string
  jenis_pelatihan?: string
  kompetensi_utama?: string
  kehadiran?: string
  unit_kerja?: string
}

interface CertificationItem {
  id: number
  urutan: number
  nama_sertifikat: string
  tahun_anggaran: string
  jenis_sertifikasi?: string
  penyelenggara?: string
  kompetensi_utama?: string
  mulai?: string
  selesai?: string
  metode?: string
  kehadiran?: string
  status?: string
}

interface ImprovementItem {
  id: number
  urutan: number
  area_of_improvement: string
  nama_kompetensi?: string
  level_standar?: number
  level_aktual?: number
  gap?: number
  intervensi_pelatihan: string
  persentase_pemenuhan: number
  status?: string
}

interface TargetCompetencyItem {
  id: number
  id_jabatan: string
  tahun: number
  nama_jabatan: string
  kode_kompetensi: string
  kolom_kompetensi: string
  nama_kompetensi: string
  kelompok_kompetensi: string
  definisi_kompetensi: string
  level_target: number
}

interface PeopleReportDetail {
  id: number
  employee_id: string
  nip?: string
  id_user?: number
  id_tempat_tinggal?: number
  nik: string
  no_karyawan: string
  nama: string
  posisi: string
  jabatan: string
  grade: string
  pangkat: string
  direktorat: string
  divisi: string
  fungsi_kerja: string
  email: string
  provinsi?: string
  kota_kabupaten?: string
  kecamatan?: string
  kelurahan_desa?: string
  alamat?: string
  kode_pos?: string
  no_telepon?: string
  no_ponsel?: string
  latitude?: number | null
  longitude?: number | null
  jenis_kelamin: string
  tempat_lahir: string
  tanggal_lahir: string
  tanggal_first_join: string
  status_kepegawaian: string
  foto: string
  pendidikan_summary: string
  histori_career_summary: string
  bsc_kategori_2022: string
  bsc_realisasi_2022: number | null
  bsc_kategori_2023: string
  bsc_realisasi_2023: number | null
  bsc_kategori_2024: string
  bsc_realisasi_2024: number | null
  capaian_iku: number | null
  jml_handle_karyawan: number | null
  hasil_asesmen_shl: string
  hasil_asesmen_ppm: string
  tahun_asesmen: string
  area_of_improvement: string
  intervensi_pelatihan: string
  persentase_pemenuhan: number | null
  training_summary: string
  sertifikasi_summary: string
  educations?: EducationItem[]
  careers?: CareerItem[]
  trainings?: TrainingItem[]
  certifications?: CertificationItem[]
  improvements?: ImprovementItem[]
}

// User Session & Role Access Control
const rawUserCookie = useCookie<any>('userData').value
const currentUser = computed(() => {
  if (!rawUserCookie) return null
  if (typeof rawUserCookie === 'string') {
    try {
      return JSON.parse(rawUserCookie)
    } catch {
      return null
    }
  }
  return rawUserCookie
})

const isAdmin = computed(() => {
  if (!currentUser.value) return false
  const role = String(currentUser.value.role || '').toLowerCase()
  const username = String(currentUser.value.username || '').toLowerCase()
  const roleId = Number(currentUser.value.role_id || currentUser.value.roles_id || 0)
  const divisi = String(currentUser.value.divisi || '').toLowerCase()

  return (
    roleId === 1 ||
    username === 'superadmin' ||
    username === 'admin' ||
    username === 'evaluator.sdm' ||
    role.includes('super admin') ||
    role.includes('admin') ||
    role.includes('evaluator sdm') ||
    divisi.includes('sumber daya manusia') ||
    divisi.includes('sdm')
  )
})

// SHL Detail Modal for Dashboard
const isShlDetailModalOpen = ref(false)
const selectedShlDetail = ref<any>(null)
const isLoadingShlDetail = ref(false)
const activeShlTab = ref<'competency' | 'cognitive' | 'opq'>('competency')
const selectedOpqCategory = ref<'ALL' | 'relationship' | 'thinking' | 'feelings'>('ALL')

const openShlDetailModal = async () => {
  if (!currentReport.value) return
  isLoadingShlDetail.value = true
  isShlDetailModalOpen.value = true
  activeShlTab.value = 'competency'
  selectedOpqCategory.value = 'ALL'

  try {
    const res = await fetch(`${API_BASE_URL}/api/shl/by-employee?name=${encodeURIComponent(currentReport.value.nama)}`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data) && json.data.length > 0) {
      selectedShlDetail.value = json.data[0]
    } else {
      selectedShlDetail.value = null
    }
  } catch (err) {
    console.error('Gagal mengambil detail SHL pegawai:', err)
    selectedShlDetail.value = null
  } finally {
    isLoadingShlDetail.value = false
  }
}

// Helper OPQ categories
const getOpqCategories = (item: any) => {
  if (!item) return []

  const allCategories = [
    {
      id: 'relationship',
      title: 'Relationship with People',
      subtitle: 'Gaya interaksi sosial, mempengaruhi, empati, dan relasi kerja',
      themeColor: '#4f46e5',
      icon: 'tabler-users',
      dimCount: '10 Dimensi',
      subgroups: [
        {
          name: 'Influence',
          color: '#4f46e5',
          labelIndo: 'Kemampuan mempengaruhi dan memimpin orang lain',
          items: [
            { label: 'Persuasive (Mempengaruhi)', val: item.opq_persuasive },
            { label: 'Controlling (Mengendalikan)', val: item.opq_controlling },
            { label: 'Outspoken (Terbuka/Tegas)', val: item.opq_outspoken },
            { label: 'Independent Minded (Mandiri Berpikir)', val: item.opq_independent_minded },
          ],
        },
        {
          name: 'Sociability',
          color: '#0284c7',
          labelIndo: 'Kemudahan bergaul dan kepercayaan diri sosial',
          items: [
            { label: 'Outgoing (Ramah/Supel)', val: item.opq_outgoing },
            { label: 'Affiliative (Mudah Bergabung)', val: item.opq_affiliative },
            { label: 'Socially Confident (Percaya Diri)', val: item.opq_socially_confident },
          ],
        },
        {
          name: 'Empathy',
          color: '#0d9488',
          labelIndo: 'Kepekaan dan perhatian terhadap sesama',
          items: [
            { label: 'Modest (Rendah Hati)', val: item.opq_modest },
            { label: 'Democratic (Demokratis)', val: item.opq_democratic },
            { label: 'Caring (Peduli/Penuh Perhatian)', val: item.opq_caring },
          ],
        },
      ],
    },
    {
      id: 'thinking',
      title: 'Thinking Style',
      subtitle: 'Pola analisa data, kreativitas, keteraturan, dan pemecahan masalah',
      themeColor: '#9333ea',
      icon: 'tabler-bulb',
      dimCount: '12 Dimensi',
      subgroups: [
        {
          name: 'Analysis',
          color: '#9333ea',
          labelIndo: 'Analisis data, evaluasi kritis, dan pemahaman motif',
          items: [
            { label: 'Data Rational (Rasional Berbasis Data)', val: item.opq_data_rational },
            { label: 'Evaluative (Kritis/Mengevaluasi)', val: item.opq_evaluative },
            { label: 'Behavioural (Memahami Perilaku)', val: item.opq_behavioural },
          ],
        },
        {
          name: 'Creativity and Change',
          color: '#d97706',
          labelIndo: 'Inovasi, keterbukaan ide baru, dan adaptasi perubahan',
          items: [
            { label: 'Conventional (Konvensional/Tradisional)', val: item.opq_conventional },
            { label: 'Conceptual (Konseptual)', val: item.opq_conceptual },
            { label: 'Innovative (Inovatif)', val: item.opq_innovative },
            { label: 'Variety Seeking (Mencari Variasi)', val: item.opq_variety_seeking },
            { label: 'Adaptable (Mudah Beradaptasi)', val: item.opq_adaptable },
          ],
        },
        {
          name: 'Structure',
          color: '#16a34a',
          labelIndo: 'Orientasi ke depan, ketelitian, dan kepatuhan aturan',
          items: [
            { label: 'Forward Thinking (Berpikir Jauh ke Depan)', val: item.opq_forward_thinking },
            { label: 'Detail Conscious (Sadar Detail)', val: item.opq_detail_conscious },
            { label: 'Conscientious (Bersungguh-sungguh)', val: item.opq_conscientious },
            { label: 'Rule Following (Patuh Prosedur)', val: item.opq_rule_following },
          ],
        },
      ],
    },
    {
      id: 'feelings',
      title: 'Feelings and Emotions',
      subtitle: 'Ketahanan emosi, optimisme, energi kerja, dan daya saing',
      themeColor: '#e11d48',
      icon: 'tabler-heart-rate-monitor',
      dimCount: '10 Dimensi',
      subgroups: [
        {
          name: 'Emotions',
          color: '#e11d48',
          labelIndo: 'Pengendalian kecemasan, ketenangan, dan kepercayaan',
          items: [
            { label: 'Relaxed (Tenang/Rileks)', val: item.opq_relaxed },
            { label: 'Worrying (Kecenderungan Cemas)', val: item.opq_worrying },
            { label: 'Tough Minded (Berdarah Dingin/Tegar)', val: item.opq_tough_minded },
            { label: 'Optimistic (Optimis)', val: item.opq_optimistic },
            { label: 'Trusting (Menaruh Percaya)', val: item.opq_trusting },
            { label: 'Emotionally Controlled (Terkontrol Emosi)', val: item.opq_emotionally_controlled },
          ],
        },
        {
          name: 'Dynamism',
          color: '#ea580c',
          labelIndo: 'Energi, ambisi berprestasi, dan ketegasan',
          items: [
            { label: 'Vigorous (Penuh Energi)', val: item.opq_vigorous },
            { label: 'Competitive (Kompetitif)', val: item.opq_competitive },
            { label: 'Achieving (Berorientasi Prestasi)', val: item.opq_achieving },
            { label: 'Decisive (Cepat Mengambil Keputusan)', val: item.opq_decisive },
          ],
        },
      ],
    },
  ]

  if (selectedOpqCategory.value === 'ALL') {
    return allCategories
  }
  return allCategories.filter(cat => cat.id === selectedOpqCategory.value)
}

// Competency items for SHL detail modal
const getShlCompetencies = (item: any) => {
  if (!item) return []
  const hasNew =
    item.integrity_rating != null ||
    item.achievement_orientation_rating != null ||
    item.customer_focus_rating != null

  if (hasNew) {
    return [
      { name: 'Integrity', rating: item.integrity_rating, standard: item.integrity_standar },
      { name: 'Achievement Orientation', rating: item.achievement_orientation_rating, standard: item.achievement_orientation_standar },
      { name: 'Customer Focus', rating: item.customer_focus_rating, standard: item.customer_focus_standar },
      { name: 'Digital Literacy', rating: item.digital_literacy_rating, standard: item.digital_literacy_standar },
      { name: 'Innovation', rating: item.innovation_rating, standard: item.innovation_standar },
      { name: 'Teamwork', rating: item.teamwork_rating, standard: item.teamwork_standar },
      { name: 'Building Strategic Partnership', rating: item.building_strategic_partnership_rating, standard: item.building_strategic_partnership_standar },
      { name: 'Global Business Savvy', rating: item.global_business_savvy_rating, standard: item.global_business_savvy_standar },
      { name: 'Leadership', rating: item.leadership_rating, standard: item.leadership_standar },
      { name: 'Managing Work', rating: item.managing_work_rating, standard: item.managing_work_standar },
      { name: 'Problem Solving & Decision Making', rating: item.problem_solving_decision_making_rating, standard: item.problem_solving_decision_making_standar },
    ]
  }

  return [
    { name: 'Orientasi Pelanggan', rating: item.orientasi_pelanggan_rating, standard: item.orientasi_pelanggan_standar },
    { name: 'Kepemimpinan', rating: item.kepemimpinan_rating, standard: item.kepemimpinan_standar },
    { name: 'Penyelesaian Masalah Secara Kreatif', rating: item.penyelesaian_masalah_secara_kreatif_rating, standard: item.penyelesaian_masalah_secara_kreatif_standar },
    { name: 'Kolaborasi', rating: item.kolaborasi_rating, standard: item.kolaborasi_standar },
    { name: 'Literasi Digital', rating: item.literasi_digital_rating, standard: item.literasi_digital_standar },
  ]
}

// Routing & State
const route = useRoute()
const router = useRouter()
const searchQuery = ref('')
const employeeList = ref<Array<{ id: number; nama: string; posisi: string; divisi: string; foto: string; nik?: string }>>([])
const isLoadingList = ref(false)
const selectedEmployeeId = ref<number | null>(null)
const currentReport = ref<PeopleReportDetail | null>(null)
const isLoadingDetail = ref(false)

// Active Tab in Modular Section
const activeTab = ref('target_kompetensi')
const selectedTrainingYear = ref('ALL')
const searchTraining = ref('')

// Standardized Competency Mapping Helper
const getStandardTargetForImprovement = (imp: ImprovementItem) => {
  if (!targetCompetencies.value || targetCompetencies.value.length === 0) {
    return {
      level_target: imp.level_standar || 3,
      nama_kompetensi: imp.nama_kompetensi || imp.area_of_improvement,
      kode_kompetensi: '',
    }
  }

  const aoi = (imp.area_of_improvement || '').toLowerCase().trim()
  const refCode = (imp.nama_kompetensi || '').toLowerCase().trim()

  const matched = targetCompetencies.value.find(tc => {
    const tcNama = tc.nama_kompetensi.toLowerCase().trim()
    const tcKode = tc.kode_kompetensi.toLowerCase().trim()

    if (refCode && (tcKode === refCode || tcNama === refCode)) return true
    if (tcNama === aoi) return true
    if (aoi.includes('orientasi pelanggan') && tcNama === 'customer focus') return true
    if (aoi.includes('customer focus') && tcNama === 'customer focus') return true
    if (aoi.includes('digital literas') && tcNama === 'digital literacy') return true
    if (aoi.includes('creative problem') && tcNama === 'problem solving decision making') return true
    if (aoi.includes('penyelesaian masalah') && tcNama === 'problem solving decision making') return true
    if (aoi.includes('building strategic') && tcNama === 'building strategic partnership') return true
    if (aoi.includes('team work') && tcNama === 'teamwork') return true
    if (aoi.includes('kepemimpinan') && tcNama === 'leadership') return true
    if (aoi.includes('inovasi') && tcNama === 'innovation') return true
    if (aoi.includes('analytical') && tcNama === 'analytical thinking') return true
    return false
  })

  if (matched) {
    return {
      level_target: Number(matched.level_target) || 3,
      nama_kompetensi: matched.nama_kompetensi,
      kode_kompetensi: matched.kode_kompetensi,
    }
  }

  return {
    level_target: imp.level_standar || 3,
    nama_kompetensi: imp.nama_kompetensi || imp.area_of_improvement,
    kode_kompetensi: '',
  }
}

// Dynamically calculated improvements with mst_jabatan_kompetensi_target and calculated gaps
const asesmenActualMap = ref<Record<string, number>>({})

watch(() => currentReport.value?.nama, async (nama) => {
  asesmenActualMap.value = {}
  if (!nama) return
  try {
    const res = await fetch(`${API_BASE}/api/asesmen-kompetensi/by-employee?nama=${encodeURIComponent(nama)}`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      const map: Record<string, number> = {}
      for (const item of json.data) {
        if (item.level_aktual !== null && item.level_aktual !== undefined) {
          const k1 = item.kode_kompetensi ? String(item.kode_kompetensi).trim().toUpperCase() : ''
          const k2 = item.nama_kompetensi ? String(item.nama_kompetensi).trim().toUpperCase() : ''
          if (k1 && map[k1] === undefined) map[k1] = Number(item.level_aktual)
          if (k2 && map[k2] === undefined) map[k2] = Number(item.level_aktual)
        }
      }
      asesmenActualMap.value = map
    }
  }
  catch (err) {
    console.error('Gagal mengambil asesmen kompetensi:', err)
  }
}, { immediate: true })

const calculatedImprovements = computed(() => {
  if (!currentReport.value || !currentReport.value.improvements) return []
  return currentReport.value.improvements.map((imp, idx) => {
    const std = getStandardTargetForImprovement(imp)
    const targetLevel = std.level_target
    const kodeKey = (std.kode_kompetensi || '').trim().toUpperCase()
    const namaKey = (std.nama_kompetensi || imp.area_of_improvement || '').trim().toUpperCase()
    const dbActual = asesmenActualMap.value[kodeKey] ?? asesmenActualMap.value[namaKey]
    const actualLevel = dbActual ?? imp.level_aktual ?? (targetLevel > 1 ? targetLevel - 1 : 1)
    const rawGap = Math.max(0, targetLevel - actualLevel)
    const gap = Number(rawGap.toFixed(1))

    return {
      ...imp,
      level_standar: targetLevel,
      level_aktual: actualLevel,
      gap: gap,
      standard_nama_kompetensi: std.nama_kompetensi,
      standard_kode_kompetensi: std.kode_kompetensi,
    }
  })
})

// Standar Target Kompetensi State
const targetCompetencies = ref<TargetCompetencyItem[]>([])
const isLoadingTargets = ref(false)
const searchTargetKomp = ref('')
const selectedKompGroup = ref('ALL')

const filteredTargetCompetencies = computed(() => {
  let list = targetCompetencies.value
  if (selectedKompGroup.value !== 'ALL') {
    list = list.filter(k => k.kelompok_kompetensi === selectedKompGroup.value)
  }
  if (searchTargetKomp.value.trim()) {
    const q = searchTargetKomp.value.toLowerCase().trim()
    list = list.filter(k => 
      k.nama_kompetensi.toLowerCase().includes(q) ||
      k.kode_kompetensi.toLowerCase().includes(q) ||
      k.definisi_kompetensi.toLowerCase().includes(q)
    )
  }
  return list
})

const competencyGroups = computed(() => {
  const grps = new Set<string>()
  targetCompetencies.value.forEach(k => {
    if (k.kelompok_kompetensi) grps.add(k.kelompok_kompetensi)
  })
  return Array.from(grps)
})

// Cache for target competencies by cleaned position name to avoid duplicate fetches
const targetCompetenciesCache = new Map<string, TargetCompetencyItem[]>()

const fetchTargetCompetencies = async (jabatan: string) => {
  if (!jabatan) return
  const cleanJab = jabatan.replace(/\s+(I|II|III|IV|V|\d+)$/i, '').trim()
  if (targetCompetenciesCache.has(cleanJab)) {
    targetCompetencies.value = targetCompetenciesCache.get(cleanJab)!
    return
  }
  isLoadingTargets.value = true
  try {
    const res = await fetch(`${API_BASE_URL}/api/people-report/kompetensi-target?jabatan=${encodeURIComponent(cleanJab)}`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      targetCompetencies.value = json.data
      targetCompetenciesCache.set(cleanJab, json.data)
    }
  } catch (err) {
    console.error('Gagal mengambil target kompetensi jabatan:', err)
  } finally {
    isLoadingTargets.value = false
  }
}

// Computed Filtered Trainings
const filteredTrainings = computed(() => {
  if (!currentReport.value || !currentReport.value.trainings) return []
  let list = currentReport.value.trainings.filter(
    t => !(t.judul_pelatihan || t.nama_pelatihan || '').toLowerCase().includes('biaya tambahan'),
  )

  if (selectedTrainingYear.value !== 'ALL') {
    list = list.filter(t => t.tahun_anggaran === selectedTrainingYear.value)
  }

  if (searchTraining.value.trim()) {
    const q = searchTraining.value.toLowerCase().trim()
    list = list.filter(t => 
      (t.judul_pelatihan && t.judul_pelatihan.toLowerCase().includes(q)) ||
      (t.nama_pelatihan && t.nama_pelatihan.toLowerCase().includes(q)) ||
      (t.kompetensi_utama && t.kompetensi_utama.toLowerCase().includes(q)) ||
      (t.penyelenggara && t.penyelenggara.toLowerCase().includes(q))
    )
  }
  return list
})

// Unique training years for filter pills
const trainingYears = computed(() => {
  if (!currentReport.value || !currentReport.value.trainings) return []
  const yrs = new Set<string>()
  currentReport.value.trainings.forEach(t => {
    if (t.tahun_anggaran && t.tahun_anggaran.trim()) {
      yrs.add(t.tahun_anggaran.trim())
    }
  })
  return Array.from(yrs).sort().reverse()
})

// Calculated Tenure (Masa Kerja)
const tenureText = computed(() => {
  if (!currentReport.value || !currentReport.value.tanggal_first_join) return '-'
  try {
    const joinDate = new Date(currentReport.value.tanggal_first_join)
    const now = new Date()
    const diffYears = now.getFullYear() - joinDate.getFullYear()
    if (diffYears <= 0) return '< 1 Tahun'
    return `${diffYears} Tahun`
  } catch {
    return currentReport.value.tanggal_first_join
  }
})

// Fetch Employee List
const fetchEmployeeList = async () => {
  isLoadingList.value = true
  try {
    const res = await fetch(`${API_BASE_URL}/api/people-report/list?limit=150`)
    const json = await res.json()
    if (json.success && json.data && Array.isArray(json.data.items)) {
      const allItems = json.data.items.map((i: any) => ({
        id: i.id,
        nama: i.nama,
        posisi: i.posisi,
        divisi: i.divisi,
        foto: i.foto,
        nik: i.nik,
        nip: i.nip,
      }))

      // Access control: if not admin, restrict to logged-in user profile only
      if (!isAdmin.value && currentUser.value) {
        const userFullName = String(currentUser.value.name || currentUser.value.full_name || '').toLowerCase().trim()
        const userNip = String(currentUser.value.nip || currentUser.value.nik || '').trim()
        const userUsername = String(currentUser.value.username || '').toLowerCase().trim()

        const ownProfile = allItems.find((e: any) => {
          const empNip = String(e.nip || e.nik || '').trim()
          if (userNip && empNip) return empNip === userNip
          const empNama = String(e.nama || '').toLowerCase().trim()
          return (
            (userFullName && (empNama.includes(userFullName) || userFullName.includes(empNama))) ||
            (userUsername && empNama.includes(userUsername))
          )
        })

        if (ownProfile) {
          employeeList.value = [ownProfile]
          selectedEmployeeId.value = ownProfile.id
        } else {
          // Never fall back to another employee's profile
          employeeList.value = []
          selectedEmployeeId.value = null
        }
      } else {
        // Admin: can see all employees
        employeeList.value = allItems

        // Handle route query if provided
        const queryId = Number(route.query.id)
        const queryNama = String(route.query.nama || '').toLowerCase().trim()

        if (queryId && employeeList.value.some(e => e.id === queryId)) {
          selectedEmployeeId.value = queryId
        } else if (queryNama) {
          const found = employeeList.value.find(e => e.nama.toLowerCase().includes(queryNama))
          if (found) {
            selectedEmployeeId.value = found.id
          } else if (employeeList.value.length > 0) {
            selectedEmployeeId.value = employeeList.value[0].id
          }
        } else if (employeeList.value.length > 0) {
          selectedEmployeeId.value = employeeList.value[0].id
        }
      }
    }
  } catch (err) {
    console.error('Gagal mengambil daftar pegawai:', err)
  } finally {
    isLoadingList.value = false
  }
}

// In-memory cache for employee detail to enable instant tab switching
const employeeDetailCache = new Map<number, any>()

// Fetch Detail of selected employee
const fetchEmployeeDetail = async (id: number) => {
  if (!id) return
  if (employeeDetailCache.has(id)) {
    const cachedData = employeeDetailCache.get(id)
    currentReport.value = cachedData
    selectedTrainingYear.value = 'ALL'
    searchTraining.value = ''
    fetchTargetCompetencies(cachedData.posisi || cachedData.jabatan)
    return
  }
  isLoadingDetail.value = true
  try {
    const res = await fetch(`${API_BASE_URL}/api/people-report/detail?id=${id}`)
    const json = await res.json()
    if (json.success && json.data) {
      employeeDetailCache.set(id, json.data)
      currentReport.value = json.data
      selectedTrainingYear.value = 'ALL'
      searchTraining.value = ''
      fetchTargetCompetencies(json.data.posisi || json.data.jabatan)
    }
  } catch (err) {
    console.error('Gagal memuat detail people report:', err)
  } finally {
    isLoadingDetail.value = false
  }
}

watch(selectedEmployeeId, (newId) => {
  if (newId) {
    fetchEmployeeDetail(newId)
  }
})

// Reset Filters
const resetFilters = () => {
  searchQuery.value = ''
  if (employeeList.value.length > 0) {
    selectedEmployeeId.value = employeeList.value[0].id
  }
}

// Format percent helper
const formatPct = (val: number | null | undefined) => {
  if (val === null || val === undefined || isNaN(val)) return '-'
  if (val <= 2.5 && val > 0) {
    return (val * 100).toFixed(1).replace('.0', '') + '%'
  }
  return Math.round(val) + '%'
}

// Format Asesmen helper (misal SHL dengan 1 angka di belakang koma)
const formatAssessmentScore = (val: string | number | null | undefined) => {
  if (val === null || val === undefined) return '-'
  const str = String(val).trim()
  if (!str) return '-'
  const num = parseFloat(str.replace(',', '.'))
  if (isNaN(num)) return str
  // Jika ada koma / desimal, tampilkan 1 digit di belakang koma (misal 2.92 -> 2.9)
  return Number.isInteger(num) ? String(num) : num.toFixed(1)
}

// Helper deteksi ketersediaan asesmen PPM dan SHL
const hasPpmAssessment = computed(() => {
  const val = currentReport.value?.hasil_asesmen_ppm
  if (val === null || val === undefined) return false
  const str = String(val).trim()
  return str !== '' && str !== '-' && str.toLowerCase() !== 'null'
})

const hasShlAssessment = computed(() => {
  const val = currentReport.value?.hasil_asesmen_shl
  if (val === null || val === undefined) return false
  const str = String(val).trim()
  return str !== '' && str !== '-' && str.toLowerCase() !== 'null'
})

// Color coding for BSC & status
const getScoreColor = (val: number | null | undefined) => {
  if (!val) return 'secondary'
  const normalized = val > 2.5 ? val : val * 100
  if (normalized >= 110) return 'success'
  if (normalized >= 100) return 'primary'
  if (normalized >= 90) return 'info'
  if (normalized >= 75) return 'warning'
  return 'error'
}

// ─── BSC HISTORY STATE & COMPUTED ─────────────────────────────────────────
const selectedBscYear = ref<string>('2024')
const isBscHistoryModalOpen = ref(false)

const bscHistoryList = computed(() => {
  if (!currentReport.value) return []
  const r = currentReport.value
  return [
    {
      tahun: '2024',
      label: '2024 (Terbaru)',
      realisasi: r.capaian_iku || r.bsc_realisasi_2024,
      kategori: r.bsc_kategori_2024 || 'Baik',
      color: 'primary',
      isLatest: true,
      deskripsi: 'Evaluasi kinerja tahunan terbaru / Capaian IKU',
    },
    {
      tahun: '2023',
      label: '2023',
      realisasi: r.bsc_realisasi_2023,
      kategori: r.bsc_kategori_2023 || '-',
      color: 'indigo',
      isLatest: false,
      deskripsi: 'Evaluasi kinerja tahun 2023',
    },
    {
      tahun: '2022',
      label: '2022',
      realisasi: r.bsc_realisasi_2022,
      kategori: r.bsc_kategori_2022 || '-',
      color: 'purple',
      isLatest: false,
      deskripsi: 'Evaluasi kinerja tahun 2022',
    },
  ]
})

const activeBscData = computed(() => {
  const list = bscHistoryList.value
  return list.find(item => item.tahun === selectedBscYear.value) || list[0] || {
    tahun: '2024',
    label: '2024 (Terbaru)',
    realisasi: null,
    kategori: '-',
    color: 'primary',
    isLatest: true,
    deskripsi: '',
  }
})

// Auto reset ke tahun terbaru (2024) saat pegawai berganti
watch(selectedEmployeeId, () => {
  selectedBscYear.value = '2024'
})

onMounted(() => {
  fetchEmployeeList()
})
</script>

<template>
  <div class="people-report-dashboard pb-8">
    <!-- Top Modern Navigation Bar -->
    <VCard class="mb-5 elevation-1 modern-topbar rounded-xl overflow-hidden">
      <div class="px-5 py-4 d-flex align-center justify-space-between flex-wrap gap-4">
        <!-- Brand & Title -->
        <div class="d-flex align-center gap-3">
          <div class="logo-wrapper pa-1 rounded-lg">
            <img
              :src="smfLogo"
              alt="SMF Logo"
              style="height: 38px; object-fit: contain;"
            />
          </div>
          <div>
            <div class="d-flex align-center gap-2">
              <h1 class="text-h5 font-weight-bold text-slate-900 mb-0">
                People Report
              </h1>
              <VChip size="x-small" color="primary" variant="flat" class="font-weight-bold">
                Talent Analytics
              </VChip>
            </div>
            <p class="text-caption text-medium-emphasis mb-0">
              Analisis Terintegrasi Kinerja BSC, Pemenuhan Gap Kompetensi & Rekam Jejak Karyawan
            </p>
          </div>
        </div>

        <!-- Quick Employee Switcher & Actions -->
        <div class="d-flex align-center flex-wrap gap-3">
          <!-- Autocomplete Employee Switcher (Only visible to Admin / HR) -->
          <div v-if="isAdmin" style="min-width: 280px; max-width: 380px;">
            <VAutocomplete
              v-model="selectedEmployeeId"
              :items="employeeList"
              item-title="nama"
              item-value="id"
              density="compact"
              variant="outlined"
              placeholder="Pilih / Cari Karyawan..."
              prepend-inner-icon="tabler-user-search"
              hide-details
              clearable
              class="modern-search-select"
            >
              <template #item="{ props, item }">
                <VListItem v-bind="props" :title="item.raw.nama">
                  <template #subtitle>
                    <span class="text-caption text-medium-emphasis">
                      {{ item.raw.posisi }} &bull; {{ item.raw.divisi }}
                    </span>
                  </template>
                </VListItem>
              </template>
            </VAutocomplete>
          </div>

          <!-- Employee Identity Chip (Shown for regular users) -->
          <div v-else class="d-flex align-center gap-2 px-3 py-1 bg-slate-100 rounded-lg border">
            <VIcon icon="tabler-user" size="18" color="primary" />
            <span class="text-body-2 font-weight-bold text-slate-800">
              {{ currentReport?.nama || currentUser?.name || 'Profil Karyawan' }}
            </span>
            <VChip size="x-small" color="success" variant="tonal">Profil Saya</VChip>
          </div>

          <!-- Action Buttons -->
          <VBtn
            v-if="isAdmin"
            variant="tonal"
            color="secondary"
            size="small"
            prepend-icon="tabler-rotate-clockwise"
            title="Reset Filter"
            @click="resetFilters"
          >
            Reset
          </VBtn>
        </div>
      </div>
    </VCard>

    <!-- Main Loading State -->
    <div v-if="isLoadingDetail" class="text-center py-16">
      <VProgressCircular indeterminate size="54" width="4" color="primary" />
      <div class="mt-3 text-body-1 font-weight-medium text-medium-emphasis">
        Memuat profil analitik karyawan...
      </div>
    </div>

    <!-- Active Employee Content -->
    <div v-else-if="currentReport">
      <!-- 1. HERO PROFILE BANNER CARD -->
      <VCard class="mb-5 elevation-1 profile-hero-card rounded-xl overflow-hidden border">
        <div class="hero-top-gradient" />
        <div class="px-6 pb-6 pt-4">
          <VRow align="center">
            <!-- Avatar & Main Identification -->
            <VCol cols="12" md="7" lg="8">
              <div class="d-flex align-center flex-wrap flex-sm-nowrap gap-5">
                <div class="avatar-container position-relative">
                  <VAvatar size="96" rounded="xl" class="elevation-2 border avatar-glow">
                    <VImg v-if="currentReport.foto" :src="currentReport.foto" cover />
                    <span v-else class="text-h4 font-weight-bold text-primary">
                      {{ currentReport.nama.slice(0, 2).toUpperCase() }}
                    </span>
                  </VAvatar>
                  <VBadge
                    dot
                    color="success"
                    location="bottom right"
                    offset-x="6"
                    offset-y="6"
                  />
                </div>

                <div class="profile-meta">
                  <div class="d-flex align-center gap-2 flex-wrap mb-1">
                    <h2 class="text-h5 font-weight-bold text-slate-900 mb-0">
                      {{ currentReport.nama }}
                    </h2>
                    <VChip size="small" color="primary" variant="tonal" class="font-weight-medium">
                      {{ currentReport.grade || currentReport.pangkat || 'Staff' }}
                    </VChip>
                    <VChip size="small" color="secondary" variant="outlined">
                      {{ currentReport.status_kepegawaian || 'Karyawan Tetap' }}
                    </VChip>
                  </div>

                  <p class="text-body-1 font-weight-medium text-slate-700 mb-2">
                    {{ currentReport.posisi || currentReport.jabatan }}
                  </p>

                  <!-- Pills Row -->
                  <div class="d-flex align-center flex-wrap gap-x-4 gap-y-2 text-caption text-medium-emphasis">
                    <div class="d-flex align-center gap-1">
                      <VIcon icon="tabler-id" size="16" color="primary" />
                      <span><strong>NIP:</strong> {{ currentReport.nip || '-' }}</span>
                    </div>
                    <div class="d-flex align-center gap-1">
                      <VIcon icon="tabler-calendar" size="16" color="primary" />
                      <span><strong>Tanggal Join:</strong> {{ currentReport.tanggal_first_join || '-' }}</span>
                    </div>
                    <div class="d-flex align-center gap-1">
                      <VIcon icon="tabler-building-estate" size="16" color="primary" />
                      <span><strong>Divisi:</strong> {{ currentReport.divisi || '-' }}</span>
                    </div>
                    <div class="d-flex align-center gap-1">
                      <VIcon icon="tabler-mail" size="16" color="primary" />
                      <span>{{ currentReport.email || '-' }}</span>
                    </div>
                    <div class="d-flex align-center gap-1" v-if="currentReport.no_ponsel || currentReport.no_telepon">
                      <VIcon icon="tabler-phone" size="16" color="primary" />
                      <span>{{ currentReport.no_ponsel || currentReport.no_telepon }}</span>
                    </div>
                    <div class="d-flex align-center gap-1">
                      <VIcon icon="tabler-calendar-time" size="16" color="primary" />
                      <span><strong>Masa Kerja:</strong> {{ tenureText }}</span>
                    </div>
                  </div>

                  <!-- Residential Address Bar -->
                  <div v-if="currentReport.alamat || currentReport.kota_kabupaten" class="mt-3 pt-2 border-t d-flex align-start gap-2 text-caption text-slate-700 bg-slate-50 pa-2 rounded-lg">
                    <VIcon icon="tabler-map-pin" size="18" color="primary" class="mt-0 flex-shrink-0" />
                    <div>
                      <div class="font-weight-medium">
                        {{ currentReport.alamat }}
                      </div>
                      <div class="text-medium-emphasis" v-if="currentReport.kelurahan_desa || currentReport.kecamatan || currentReport.kota_kabupaten || currentReport.provinsi">
                        <span v-if="currentReport.kelurahan_desa">Kel. {{ currentReport.kelurahan_desa }}, </span>
                        <span v-if="currentReport.kecamatan">Kec. {{ currentReport.kecamatan }}, </span>
                        <span>{{ currentReport.kota_kabupaten || '' }} {{ currentReport.provinsi ? '- ' + currentReport.provinsi : '' }}</span>
                        <span v-if="currentReport.kode_pos"> (Kode Pos: {{ currentReport.kode_pos }})</span>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </VCol>

            <!-- Quick Stats Summary Pill Box -->
            <VCol cols="12" md="5" lg="4">
              <div class="quick-stats-grid pa-3 rounded-lg bg-slate-50 border">
                <div class="d-flex justify-space-between align-center py-1 border-b">
                  <span class="text-caption text-medium-emphasis">Realisasi BSC 2024 / IKU</span>
                  <div class="d-flex align-center gap-1">
                    <VChip size="x-small" :color="getScoreColor(currentReport.capaian_iku || currentReport.bsc_realisasi_2024)" variant="flat" class="font-weight-bold">
                      {{ formatPct(currentReport.capaian_iku || currentReport.bsc_realisasi_2024) }}
                    </VChip>
                    <span class="text-caption font-weight-bold">({{ currentReport.bsc_kategori_2024 || 'Baik' }})</span>
                  </div>
                </div>
                <div class="d-flex justify-space-between align-center py-1 border-b">
                  <span class="text-caption text-medium-emphasis">Hasil Asesmen Kompetensi</span>
                  <span class="text-caption font-weight-bold text-primary">
                    <template v-if="hasPpmAssessment && hasShlAssessment">
                      PPM: {{ currentReport.hasil_asesmen_ppm }} | SHL: {{ formatAssessmentScore(currentReport.hasil_asesmen_shl) }}
                    </template>
                    <template v-else-if="hasPpmAssessment">
                      PPM: {{ currentReport.hasil_asesmen_ppm }}
                    </template>
                    <template v-else-if="hasShlAssessment">
                      SHL: {{ formatAssessmentScore(currentReport.hasil_asesmen_shl) }}
                    </template>
                    <template v-else>
                      -
                    </template>
                  </span>
                </div>
                <div class="d-flex justify-space-between align-center py-1">
                  <span class="text-caption text-medium-emphasis">Total Riwayat Pelatihan</span>
                  <VChip size="x-small" color="info" variant="tonal" class="font-weight-bold">
                    {{ currentReport.trainings?.length || 0 }} Sesi Pelatihan
                  </VChip>
                </div>
              </div>
            </VCol>
          </VRow>
        </div>
      </VCard>

      <!-- 2. PERFORMANCE & ASSESSMENT ROW (DENGAN BSC SEBAGAI HISTORI) -->
      <VRow class="mb-5">
        <!-- 1. Capaian BSC (Terbaru & Histori Switcher) -->
        <VCol cols="12" sm="6" md="3">
          <VCard class="pa-4 h-100 rounded-xl elevation-1 metric-card border-l-4" :class="`border-l-${activeBscData.color}`">
            <div class="d-flex align-center justify-space-between mb-2">
              <span class="text-caption font-weight-bold text-uppercase text-medium-emphasis">
                Capaian BSC Karyawan
              </span>
              <div class="d-flex align-center gap-1">
                <!-- Dropdown Pilih Tahun -->
                <VMenu location="bottom end">
                  <template #activator="{ props }">
                    <VBtn
                      v-bind="props"
                      size="x-small"
                      variant="tonal"
                      :color="activeBscData.color"
                      append-icon="tabler-chevron-down"
                      class="text-caption font-weight-bold"
                    >
                      {{ selectedBscYear === '2024' ? '2024 (Terbaru)' : selectedBscYear }}
                    </VBtn>
                  </template>
                  <VList density="compact" elevation="2" class="rounded-lg">
                    <VListItem
                      v-for="h in bscHistoryList"
                      :key="h.tahun"
                      :value="h.tahun"
                      :active="selectedBscYear === h.tahun"
                      @click="selectedBscYear = h.tahun"
                    >
                      <template #prepend>
                        <VIcon :icon="h.isLatest ? 'tabler-sparkles' : 'tabler-history'" size="16" :color="h.color" class="mr-2" />
                      </template>
                      <VListItemTitle class="text-caption font-weight-medium">
                        Tahun {{ h.label }}
                      </VListItemTitle>
                    </VListItem>
                  </VList>
                </VMenu>

                <!-- Tombol Dialog Histori -->
                <VTooltip text="Lihat Rekam Jejak Seluruh Tahun" location="top">
                  <template #activator="{ props }">
                    <VBtn
                      v-bind="props"
                      icon="tabler-history"
                      size="x-small"
                      variant="text"
                      color="primary"
                      @click="isBscHistoryModalOpen = true"
                    />
                  </template>
                </VTooltip>
              </div>
            </div>

            <!-- Skor Realisasi & Kategori Aktif -->
            <div class="d-flex align-baseline gap-2 mb-2">
              <span class="text-h4 font-weight-bold" :class="`text-${activeBscData.color}`">
                {{ formatPct(activeBscData.realisasi) }}
              </span>
              <VChip size="x-small" :color="activeBscData.color" variant="flat" class="font-weight-bold">
                {{ activeBscData.kategori }}
              </VChip>
            </div>

            <!-- Progress Bar -->
            <VProgressLinear
              :model-value="(activeBscData.realisasi || 0) > 2.5 ? (activeBscData.realisasi || 0) : (activeBscData.realisasi || 0) * 100"
              :color="activeBscData.color"
              height="6"
              rounded
              class="mb-2"
            />

            <!-- Footer mini link histori -->
            <div class="d-flex justify-space-between align-center text-caption text-medium-emphasis">
              <span>{{ activeBscData.isLatest ? 'Tahun Evaluasi Terbaru' : 'Histori Tahun Lalu' }}</span>
              <a href="javascript:void(0)" class="text-primary font-weight-bold" @click="isBscHistoryModalOpen = true">
                Lihat Histori &rarr;
              </a>
            </div>
          </VCard>
        </VCol>

        <!-- 2. Assessment Competency SHL & PPM -->
        <VCol cols="12" sm="6" md="3">
          <VCard
            class="pa-4 h-100 rounded-xl elevation-1 metric-card border-l-4"
            :class="!hasPpmAssessment && hasShlAssessment ? 'border-l-indigo' : hasPpmAssessment && !hasShlAssessment ? 'border-l-teal' : 'border-l-teal'"
          >
            <div class="d-flex align-center justify-space-between mb-2">
              <span class="text-caption font-weight-bold text-uppercase text-medium-emphasis">
                {{ !hasPpmAssessment && hasShlAssessment ? 'Asesmen SHL' : hasPpmAssessment && !hasShlAssessment ? 'Asesmen PPM' : 'Asesmen Kompetensi' }}
              </span>
              <VIcon
                :icon="!hasPpmAssessment && hasShlAssessment ? 'tabler-certificate' : 'tabler-clipboard-check'"
                size="20"
                :color="!hasPpmAssessment && hasShlAssessment ? 'indigo' : 'teal'"
              />
            </div>

            <!-- KONDISI 1: JIKA TIDAK ADA PPM (KADIV / KABAG), HILANGKAN PPM DAN BESARKAN SHL -->
            <template v-if="!hasPpmAssessment && hasShlAssessment">
              <div class="d-flex align-baseline gap-2 mb-2">
                <span class="text-h4 font-weight-bold text-indigo">
                  {{ formatAssessmentScore(currentReport.hasil_asesmen_shl) }}
                </span>
                <VChip size="x-small" color="indigo" variant="flat" class="font-weight-bold">
                  Skor SHL
                </VChip>
              </div>
              <VProgressLinear
                :model-value="(parseFloat(String(currentReport.hasil_asesmen_shl).replace(',', '.')) || 0) * 20"
                color="indigo"
                height="6"
                rounded
                class="mb-2"
              />
            </template>

            <!-- KONDISI 2: JIKA ADA PPM DAN JUGA ADA SHL (TAMPILKAN KEDUANYA) -->
            <template v-else-if="hasPpmAssessment && hasShlAssessment">
              <div class="d-flex justify-space-between align-center mb-1">
                <div>
                  <div class="text-caption text-medium-emphasis">Asesmen PPM</div>
                  <div class="text-h6 font-weight-bold text-teal">
                    {{ currentReport.hasil_asesmen_ppm }}
                  </div>
                </div>
                <div class="text-right">
                  <div class="text-caption text-medium-emphasis">Asesmen SHL</div>
                  <div class="text-h6 font-weight-bold text-indigo">
                    {{ formatAssessmentScore(currentReport.hasil_asesmen_shl) }}
                  </div>
                </div>
              </div>
              <VProgressLinear
                :model-value="(parseFloat(String(currentReport.hasil_asesmen_ppm).replace(',', '.')) || 0) * 100"
                color="teal"
                height="6"
                rounded
                class="mb-2"
              />
            </template>

            <!-- KONDISI 3: JIKA HANYA ADA PPM (STAF / LAINNYA) -->
            <template v-else-if="hasPpmAssessment">
              <div class="d-flex align-baseline gap-2 mb-2">
                <span class="text-h4 font-weight-bold text-teal">
                  {{ currentReport.hasil_asesmen_ppm }}
                </span>
                <VChip size="x-small" color="teal" variant="flat" class="font-weight-bold">
                  Skor PPM
                </VChip>
              </div>
              <VProgressLinear
                :model-value="(parseFloat(String(currentReport.hasil_asesmen_ppm).replace(',', '.')) || 0) * 100"
                color="teal"
                height="6"
                rounded
                class="mb-2"
              />
            </template>

            <!-- KONDISI 4: TIDAK ADA KEDUANYA -->
            <template v-else>
              <div class="text-h6 font-weight-bold text-medium-emphasis my-1">-</div>
              <div class="text-caption text-medium-emphasis mb-2">Belum ada data asesmen</div>
            </template>

            <div class="d-flex justify-space-between align-center mt-2">
              <span class="text-caption text-medium-emphasis">
                Tahun Asesmen: <strong>{{ currentReport.tahun_asesmen || '2022/2023' }}</strong>
              </span>
              <VBtn
                v-if="hasShlAssessment"
                size="x-small"
                variant="tonal"
                color="indigo"
                prepend-icon="tabler-report"
                @click="openShlDetailModal"
              >
                Detail SHL
              </VBtn>
            </div>
          </VCard>
        </VCol>

        <!-- 3. Pemenuhan Gap Kompetensi -->
        <VCol cols="12" sm="6" md="3">
          <VCard class="pa-4 h-100 rounded-xl elevation-1 metric-card border-l-4 border-l-info">
            <div class="d-flex align-center justify-space-between mb-2">
              <span class="text-caption font-weight-bold text-uppercase text-medium-emphasis">
                Pemenuhan Kompetensi
              </span>
              <VIcon icon="tabler-chart-pie" size="20" color="info" />
            </div>
            <div class="d-flex align-baseline gap-2 mb-2">
              <span class="text-h4 font-weight-bold text-info">
                {{ formatPct(currentReport.persentase_pemenuhan || 100) }}
              </span>
              <VChip size="x-small" color="info" variant="tonal" class="font-weight-bold">
                {{ calculatedImprovements.length }} Area Improvement
              </VChip>
            </div>
            <VProgressLinear
              :model-value="(currentReport.persentase_pemenuhan || 100) > 2.5 ? (currentReport.persentase_pemenuhan || 100) : (currentReport.persentase_pemenuhan || 1) * 100"
              color="info"
              height="6"
              rounded
              class="mb-2"
            />
            <div class="text-caption text-medium-emphasis">
              Tingkat kesesuaian kompetensi dengan standar jabatan
            </div>
          </VCard>
        </VCol>

        <!-- 4. Riwayat Pelatihan & Sertifikasi -->
        <VCol cols="12" sm="6" md="3">
          <VCard class="pa-4 h-100 rounded-xl elevation-1 metric-card border-l-4 border-l-success">
            <div class="d-flex align-center justify-space-between mb-2">
              <span class="text-caption font-weight-bold text-uppercase text-medium-emphasis">
                Pelatihan & Sertifikasi
              </span>
              <VIcon icon="tabler-certificate" size="20" color="success" />
            </div>
            <div class="d-flex justify-space-between align-center mb-1">
              <div>
                <div class="text-caption text-medium-emphasis">Total Pelatihan</div>
                <div class="text-h6 font-weight-bold text-success">
                  {{ currentReport.trainings?.length || 0 }} Sesi
                </div>
              </div>
              <div class="text-right">
                <div class="text-caption text-medium-emphasis">Sertifikasi</div>
                <div class="text-h6 font-weight-bold text-primary">
                  {{ currentReport.certifications?.length || 0 }} Sertifikat
                </div>
              </div>
            </div>
            <div class="text-caption text-medium-emphasis mt-2">
              Rekam jejak program pengembangan talenta karyawan
            </div>
          </VCard>
        </VCol>
      </VRow>

      <!-- 3. AREA OF IMPROVEMENT & GAP ANALYSIS SECTION -->
      <VCard class="mb-5 rounded-xl elevation-1 overflow-hidden border">
        <VCardItem class="py-4 px-6 bg-slate-50 border-b">
          <div class="d-flex align-center justify-space-between flex-wrap gap-2">
            <div class="d-flex align-center gap-2">
              <div class="icon-chip pa-2 rounded-lg bg-purple-light">
                <VIcon icon="tabler-trending-up" size="20" color="primary" />
              </div>
              <div>
                <h3 class="text-h6 font-weight-bold text-slate-900 mb-0">
                  Area of Improvement & Analisis Kesenjangan Kompetensi
                </h3>
                <p class="text-caption text-medium-emphasis mb-0">
                  Evaluasi Gap Kompetensi Jabatan (Standar Jabatan vs Level Karyawan) dan Rencana Intervensi Pengembangan
                </p>
              </div>
            </div>

            <VChip size="small" color="purple" variant="tonal" class="font-weight-medium">
              {{ calculatedImprovements.length }} Area Teridentifikasi
            </VChip>
          </div>
        </VCardItem>

        <VCardText class="pa-0">
          <VTable class="modern-table">
            <thead>
              <tr class="bg-slate-100">
                <th class="text-uppercase text-caption font-weight-bold py-3" style="width: 50px;">No</th>
                <th class="text-uppercase text-caption font-weight-bold py-3" style="min-width: 220px;">
                  Area of Improvement (Kompetensi)
                </th>
                <th class="text-uppercase text-caption font-weight-bold text-center py-3" style="width: 140px;">
                  Standar Target
                </th>
                <th class="text-uppercase text-caption font-weight-bold text-center py-3" style="width: 130px;">
                  Level Aktual
                </th>
                <th class="text-uppercase text-caption font-weight-bold text-center py-3" style="width: 110px;">
                  Gap
                </th>
                <th class="text-uppercase text-caption font-weight-bold py-3" style="min-width: 320px;">
                  Intervensi Pelatihan & Rekomendasi
                </th>
                <th class="text-uppercase text-caption font-weight-bold text-center py-3" style="width: 160px;">
                  Status Pemenuhan
                </th>
              </tr>
            </thead>
            <tbody>
              <tr
                v-for="(imp, idx) in calculatedImprovements"
                :key="imp.id || idx"
                class="hover-row"
              >
                <!-- Number -->
                <td class="text-caption font-weight-medium text-medium-emphasis">
                  {{ idx + 1 }}
                </td>

                <!-- Competency Area -->
                <td>
                  <div class="font-weight-bold text-slate-900 text-body-2">
                    {{ imp.area_of_improvement }}
                  </div>
                  <div class="text-caption text-medium-emphasis" v-if="imp.standard_nama_kompetensi">
                    Target Posisi: {{ imp.standard_nama_kompetensi }} ({{ imp.standard_kode_kompetensi || 'Komp' }})
                  </div>
                </td>

                <!-- Target Standard -->
                <td class="text-center">
                  <VChip size="small" color="primary" variant="flat" class="font-weight-bold">
                    Level {{ imp.level_standar }}
                  </VChip>
                </td>

                <!-- Actual Level -->
                <td class="text-center">
                  <VChip size="small" color="secondary" variant="tonal" class="font-weight-medium">
                    Level {{ imp.level_aktual }}
                  </VChip>
                </td>

                <!-- Gap -->
                <td class="text-center">
                  <VChip
                    size="small"
                    :color="imp.gap > 0 ? 'warning' : 'success'"
                    variant="tonal"
                    class="font-weight-bold"
                  >
                    <VIcon icon="tabler-alert-circle" size="14" class="me-1" v-if="imp.gap > 0" />
                    Gap {{ imp.gap > 0 ? '-' + imp.gap : '0 (Sesuai)' }}
                  </VChip>
                </td>

                <!-- Training Intervention -->
                <td>
                  <div class="text-body-2 text-slate-800 py-1" v-if="imp.intervensi_pelatihan && imp.intervensi_pelatihan !== 'N/A'">
                    <div class="d-flex align-start gap-1">
                      <VIcon icon="tabler-circle-check" size="16" color="success" class="mt-1 flex-shrink-0" />
                      <span>{{ imp.intervensi_pelatihan }}</span>
                    </div>
                  </div>
                  <span v-else class="text-caption text-disabled italic">
                    Belum ada riwayat intervensi pelatihan tercatat
                  </span>
                </td>

                <!-- Status & Progress -->
                <td class="text-center">
                  <div class="d-flex flex-column align-center gap-1">
                    <VChip
                      size="x-small"
                      :color="imp.status === 'Terpenuhi' || imp.gap === 0 ? 'success' : imp.status === 'Dalam Pengembangan' ? 'info' : 'secondary'"
                      variant="flat"
                      class="font-weight-bold"
                    >
                      {{ imp.gap === 0 ? 'Terpenuhi' : imp.status || (imp.persentase_pemenuhan === 100 ? 'Terpenuhi' : 'Dalam Pengembangan') }}
                    </VChip>
                    <div class="w-100" style="max-width: 100px;">
                      <VProgressLinear
                        :model-value="imp.gap === 0 ? 100 : imp.persentase_pemenuhan || 50"
                        :color="imp.gap === 0 ? 'success' : 'info'"
                        height="4"
                        rounded
                      />
                    </div>
                  </div>
                </td>
              </tr>

              <tr v-if="calculatedImprovements.length === 0">
                <td colspan="7" class="text-center py-6 text-medium-emphasis">
                  Tidak ada gap atau area of improvement yang terdaftar
                </td>
              </tr>
            </tbody>
          </VTable>
        </VCardText>
      </VCard>

      <!-- 4. MODULAR DETAILS SECTION (TRAININGS, CAREER, EDUCATION, CERTS) -->
      <VCard class="rounded-xl elevation-1 border overflow-hidden">
        <VTabs
          v-model="activeTab"
          color="primary"
          class="border-b px-4 bg-slate-50"
        >
          <VTab value="target_kompetensi" class="font-weight-bold text-capitalize">
            <VIcon icon="tabler-target-arrow" class="me-2" />
            Standar Target Kompetensi ({{ targetCompetencies.length }})
          </VTab>
          <VTab value="training" class="font-weight-bold text-capitalize">
            <VIcon icon="tabler-school" class="me-2" />
            Training Records ({{ currentReport.trainings?.length || 0 }})
          </VTab>
          <VTab value="career" class="font-weight-bold text-capitalize">
            <VIcon icon="tabler-timeline" class="me-2" />
            Career Progression ({{ currentReport.careers?.length || 0 }})
          </VTab>
          <VTab value="education" class="font-weight-bold text-capitalize">
            <VIcon icon="tabler-certificate" class="me-2" />
            Education History ({{ currentReport.educations?.length || 0 }})
          </VTab>
          <VTab value="cert" class="font-weight-bold text-capitalize">
            <VIcon icon="tabler-badge-check" class="me-2" />
            Sertifikasi & Lisensi ({{ currentReport.certifications?.length || 0 }})
          </VTab>
        </VTabs>

        <VCardText class="pa-6">
          <VWindow v-model="activeTab" :touch="false">
            <!-- TAB 1: STANDAR TARGET KOMPETENSI JABATAN -->
            <VWindowItem value="target_kompetensi">
              <div class="d-flex align-center justify-space-between flex-wrap gap-3 mb-4">
                <!-- Group Filter Pills -->
                <div class="d-flex align-center gap-2 flex-wrap">
                  <span class="text-caption font-weight-bold text-medium-emphasis">Kelompok:</span>
                  <VBtn
                    size="small"
                    :variant="selectedKompGroup === 'ALL' ? 'flat' : 'outlined'"
                    :color="selectedKompGroup === 'ALL' ? 'primary' : 'secondary'"
                    @click="selectedKompGroup = 'ALL'"
                  >
                    Semua ({{ targetCompetencies.length }})
                  </VBtn>
                  <VBtn
                    v-for="grp in competencyGroups"
                    :key="grp"
                    size="small"
                    :variant="selectedKompGroup === grp ? 'flat' : 'outlined'"
                    :color="selectedKompGroup === grp ? 'primary' : 'secondary'"
                    @click="selectedKompGroup = grp"
                  >
                    {{ grp }}
                  </VBtn>
                </div>

                <!-- Search In Target Competencies -->
                <div style="min-width: 260px;">
                  <VTextField
                    v-model="searchTargetKomp"
                    placeholder="Cari kode/nama kompetensi..."
                    density="compact"
                    variant="outlined"
                    prepend-inner-icon="tabler-search"
                    hide-details
                    clearable
                  />
                </div>
              </div>

              <!-- Competencies Target Table -->
              <div v-if="isLoadingTargets" class="text-center py-8">
                <VProgressCircular indeterminate size="32" color="primary" />
              </div>
              <VTable v-else class="modern-table border rounded-lg">
                <thead>
                  <tr class="bg-slate-100">
                    <th class="text-caption font-weight-bold py-3" style="width: 50px;">No</th>
                    <th class="text-caption font-weight-bold py-3" style="width: 90px;">Kode</th>
                    <th class="text-caption font-weight-bold py-3" style="min-width: 200px;">Nama Kompetensi</th>
                    <th class="text-caption font-weight-bold py-3" style="min-width: 180px;">Kelompok</th>
                    <th class="text-caption font-weight-bold text-center py-3" style="width: 120px;">Level Target</th>
                    <th class="text-caption font-weight-bold py-3">Definisi Kompetensi</th>
                  </tr>
                </thead>
                <tbody>
                  <tr
                    v-for="(k, kIdx) in filteredTargetCompetencies"
                    :key="k.id || kIdx"
                    class="hover-row"
                  >
                    <td class="text-caption text-medium-emphasis">{{ kIdx + 1 }}</td>
                    <td>
                      <VChip size="x-small" color="primary" variant="tonal" class="font-weight-bold">
                        {{ k.kode_kompetensi }}
                      </VChip>
                    </td>
                    <td>
                      <div class="font-weight-bold text-body-2 text-slate-900">
                        {{ k.nama_kompetensi }}
                      </div>
                    </td>
                    <td>
                      <VChip size="x-small" color="secondary" variant="outlined">
                        {{ k.kelompok_kompetensi }}
                      </VChip>
                    </td>
                    <td class="text-center">
                      <div class="d-flex align-center justify-center gap-1">
                        <VChip size="small" color="primary" variant="flat" class="font-weight-bold">
                          Level {{ k.level_target }}
                        </VChip>
                      </div>
                    </td>
                    <td class="text-caption text-slate-700 py-2">
                      {{ k.definisi_kompetensi }}
                    </td>
                  </tr>

                  <tr v-if="filteredTargetCompetencies.length === 0">
                    <td colspan="6" class="text-center py-8 text-medium-emphasis">
                      Tidak ada standar kompetensi yang cocok dengan kriteria
                    </td>
                  </tr>
                </tbody>
              </VTable>
            </VWindowItem>

            <!-- TAB 2: TRAININGS -->
            <VWindowItem value="training">
              <div class="d-flex align-center justify-space-between flex-wrap gap-3 mb-4">
                <!-- Year Filter Pills -->
                <div class="d-flex align-center gap-2 flex-wrap">
                  <span class="text-caption font-weight-bold text-medium-emphasis">Tahun:</span>
                  <VBtn
                    size="small"
                    :variant="selectedTrainingYear === 'ALL' ? 'flat' : 'outlined'"
                    :color="selectedTrainingYear === 'ALL' ? 'primary' : 'secondary'"
                    @click="selectedTrainingYear = 'ALL'"
                  >
                    Semua ({{ currentReport.trainings?.length || 0 }})
                  </VBtn>
                  <VBtn
                    v-for="yr in trainingYears"
                    :key="yr"
                    size="small"
                    :variant="selectedTrainingYear === yr ? 'flat' : 'outlined'"
                    :color="selectedTrainingYear === yr ? 'primary' : 'secondary'"
                    @click="selectedTrainingYear = yr"
                  >
                    {{ yr }}
                  </VBtn>
                </div>

                <!-- Search In Trainings -->
                <div style="min-width: 240px;">
                  <VTextField
                    v-model="searchTraining"
                    placeholder="Filter nama pelatihan..."
                    density="compact"
                    variant="outlined"
                    prepend-inner-icon="tabler-search"
                    hide-details
                    clearable
                  />
                </div>
              </div>

              <!-- Training List Table -->
              <VTable class="modern-table border rounded-lg">
                <thead>
                  <tr class="bg-slate-100">
                    <th class="text-caption font-weight-bold py-3" style="width: 50px;">No</th>
                    <th class="text-caption font-weight-bold py-3">Nama Pelatihan</th>
                    <th class="text-caption font-weight-bold py-3">Kompetensi Utama</th>
                    <th class="text-caption font-weight-bold py-3">Penyelenggara</th>
                    <th class="text-caption font-weight-bold text-center py-3" style="width: 100px;">Metode</th>
                    <th class="text-caption font-weight-bold text-center py-3" style="width: 90px;">Tahun</th>
                    <th class="text-caption font-weight-bold text-center py-3" style="width: 100px;">Kehadiran</th>
                  </tr>
                </thead>
                <tbody>
                  <tr
                    v-for="(t, idx) in filteredTrainings"
                    :key="t.id || idx"
                    class="hover-row"
                  >
                    <td class="text-caption text-medium-emphasis">{{ idx + 1 }}</td>
                    <td>
                      <div class="font-weight-bold text-body-2 text-slate-900">
                        {{ t.judul_pelatihan || t.nama_pelatihan }}
                      </div>
                      <div class="text-caption text-medium-emphasis" v-if="t.jenis_pelatihan">
                        Kategori: {{ t.jenis_pelatihan }}
                      </div>
                    </td>
                    <td>
                      <VChip size="x-small" color="purple" variant="tonal" class="font-weight-medium" v-if="t.kompetensi_utama">
                        {{ t.kompetensi_utama }}
                      </VChip>
                      <span v-else class="text-caption text-medium-emphasis">-</span>
                    </td>
                    <td class="text-caption text-slate-700">{{ t.penyelenggara || '-' }}</td>
                    <td class="text-center">
                      <VChip
                        size="x-small"
                        :color="t.metode === 'Offline' ? 'primary' : t.metode === 'Online' ? 'info' : 'secondary'"
                        variant="outlined"
                      >
                        {{ t.metode || 'Offline' }}
                      </VChip>
                    </td>
                    <td class="text-center font-weight-bold text-caption">
                      {{ t.tahun_anggaran || '-' }}
                    </td>
                    <td class="text-center">
                      <VChip
                        size="x-small"
                        :color="t.kehadiran === 'Hadir' ? 'success' : t.kehadiran === 'On Going' ? 'warning' : 'secondary'"
                        variant="flat"
                      >
                        {{ t.kehadiran || 'Hadir' }}
                      </VChip>
                    </td>
                  </tr>

                  <tr v-if="filteredTrainings.length === 0">
                    <td colspan="7" class="text-center py-8 text-medium-emphasis">
                      Tidak ada riwayat pelatihan yang sesuai kriteria pencarian
                    </td>
                  </tr>
                </tbody>
              </VTable>
            </VWindowItem>
            <VWindowItem value="career">
              <div v-if="currentReport.careers && currentReport.careers.length > 0" class="career-timeline pa-4">
                <div
                  v-for="(c, cIdx) in currentReport.careers"
                  :key="c.id || cIdx"
                  class="timeline-item d-flex gap-4 pb-6 position-relative"
                >
                  <div class="timeline-indicator d-flex flex-column align-center">
                    <div class="circle-badge elevation-1 bg-primary text-white d-flex align-center justify-center">
                      <VIcon icon="tabler-briefcase" size="16" />
                    </div>
                    <div class="timeline-line flex-grow-1" v-if="cIdx < (currentReport.careers.length - 1)" />
                  </div>
                  <div class="timeline-content pa-3 rounded-lg bg-slate-50 border flex-grow-1">
                    <div class="font-weight-bold text-body-1 text-slate-900 mb-1">
                      {{ c.keterangan || c.posisi }}
                    </div>
                    <div class="text-caption text-medium-emphasis d-flex align-center gap-3">
                      <span v-if="c.perusahaan"><VIcon icon="tabler-building" size="14" class="me-1" />{{ c.perusahaan }}</span>
                      <span v-if="c.periode"><VIcon icon="tabler-calendar" size="14" class="me-1" />{{ c.periode }}</span>
                    </div>
                  </div>
                </div>
              </div>
              <div v-else class="text-center py-8 text-medium-emphasis">
                Belum ada data riwayat karir
              </div>
            </VWindowItem>

            <!-- TAB 3: EDUCATION HISTORY -->
            <VWindowItem value="education">
              <VRow v-if="currentReport.educations && currentReport.educations.length > 0">
                <VCol
                  v-for="(edu, eIdx) in currentReport.educations"
                  :key="edu.id || eIdx"
                  cols="12"
                  md="6"
                >
                  <VCard class="pa-4 rounded-xl border elevation-0 bg-slate-50 d-flex gap-4 align-start">
                    <div class="pa-3 rounded-xl bg-primary text-white">
                      <VIcon icon="tabler-school" size="28" />
                    </div>
                    <div>
                      <div class="d-flex align-center gap-2 mb-1">
                        <VChip size="x-small" color="primary" variant="flat" class="font-weight-bold">
                          {{ edu.jenjang || 'Pendidikan' }}
                        </VChip>
                        <span class="text-caption text-medium-emphasis" v-if="edu.tahun">{{ edu.tahun }}</span>
                      </div>
                      <h4 class="text-body-1 font-weight-bold text-slate-900 mb-1">
                        {{ edu.institusi }}
                      </h4>
                      <p class="text-body-2 text-medium-emphasis mb-0" v-if="edu.jurusan">
                        Jurusan: {{ edu.jurusan }}
                      </p>
                    </div>
                  </VCard>
                </VCol>
              </VRow>
              <div v-else class="text-center py-8 text-medium-emphasis">
                Belum ada data riwayat pendidikan
              </div>
            </VWindowItem>

            <!-- TAB 4: CERTIFICATIONS & LICENSES -->
            <VWindowItem value="cert">
              <div v-if="currentReport.certifications && currentReport.certifications.length > 0">
                <VRow>
                  <VCol
                    v-for="(cert, crtIdx) in currentReport.certifications"
                    :key="cert.id || crtIdx"
                    cols="12"
                    sm="6"
                    md="6"
                    lg="4"
                  >
                    <VCard class="pa-4 rounded-xl border elevation-0 bg-slate-50 h-100 d-flex flex-column justify-space-between">
                      <div>
                        <!-- Badge Row -->
                        <div class="d-flex align-center justify-space-between gap-2 mb-2 flex-wrap">
                          <VChip
                            size="x-small"
                            :color="cert.jenis_sertifikasi === 'Sertifikasi Mandatory' ? 'error' : cert.jenis_sertifikasi === 'Lisensi' ? 'info' : 'purple'"
                            variant="flat"
                            class="font-weight-bold"
                          >
                            {{ cert.jenis_sertifikasi || 'Sertifikasi' }}
                          </VChip>
                          <VChip size="x-small" color="success" variant="tonal" class="font-weight-medium">
                            {{ cert.status || 'Valid' }}
                          </VChip>
                        </div>

                        <!-- Certificate Title -->
                        <div class="d-flex align-start gap-2 mb-2">
                          <VAvatar color="warning" variant="tonal" size="36" rounded="lg" class="flex-shrink-0 mt-1">
                            <VIcon icon="tabler-certificate" size="20" />
                          </VAvatar>
                          <div class="font-weight-bold text-body-2 text-slate-900 leading-tight">
                            {{ cert.nama_sertifikat }}
                          </div>
                        </div>

                        <!-- Provider & Competence -->
                        <div class="text-caption text-slate-700 mb-1" v-if="cert.penyelenggara">
                          <VIcon icon="tabler-building" size="14" class="me-1 text-medium-emphasis" />
                          <span>{{ cert.penyelenggara }}</span>
                        </div>
                        <div class="mb-2" v-if="cert.kompetensi_utama">
                          <VChip size="x-small" color="secondary" variant="outlined">
                            {{ cert.kompetensi_utama }}
                          </VChip>
                        </div>
                      </div>

                      <!-- Footer Year & Mode -->
                      <div class="pt-2 border-t d-flex align-center justify-space-between text-caption text-medium-emphasis">
                        <div>
                          <VIcon icon="tabler-calendar" size="14" class="me-1" />
                          Tahun Anggaran: <strong>{{ cert.tahun_anggaran || '-' }}</strong>
                        </div>
                        <div v-if="cert.metode">
                          <VChip size="x-small" variant="text">
                            {{ cert.metode }}
                          </VChip>
                        </div>
                      </div>
                    </VCard>
                  </VCol>
                </VRow>
              </div>
              <div v-else class="text-center py-8 text-medium-emphasis">
                Belum ada data sertifikasi atau lisensi tercatat
              </div>
            </VWindowItem>
          </VWindow>
        </VCardText>
      </VCard>

      <!-- MODAL DIALOG: HISTORI CAPAIAN BSC LENGKAP -->
      <VDialog v-model="isBscHistoryModalOpen" max-width="720px" :eager="false">
        <VCard class="rounded-xl overflow-hidden" v-if="currentReport">
          <VCardTitle class="pa-5 bg-primary text-white d-flex align-center justify-space-between">
            <div class="d-flex align-center gap-3">
              <VAvatar color="white" variant="tonal" size="38" class="rounded-lg">
                <VIcon icon="tabler-history" color="white" size="22" />
              </VAvatar>
              <div>
                <div class="text-h6 font-weight-bold text-white mb-0">
                  Histori Capaian Kinerja BSC
                </div>
                <div class="text-caption text-white opacity-80">
                  {{ currentReport.nama }} ({{ currentReport.nip || currentReport.no_karyawan }})
                </div>
              </div>
            </div>
            <VBtn icon="tabler-x" variant="text" color="white" @click="isBscHistoryModalOpen = false" />
          </VCardTitle>

          <VCardText class="pa-6">
            <div class="mb-4">
              <h4 class="font-weight-bold text-slate-900 mb-1">Rekam Jejak Kinerja Tahunan (2022 - 2024)</h4>
              <p class="text-caption text-medium-emphasis mb-0">
                Riwayat evaluasi capaian Balanced Scorecard (BSC) & Key Performance Indicators (IKU) dari tahun ke tahun.
              </p>
            </div>

            <!-- Cards Summary per Tahun -->
            <VRow class="mb-5">
              <VCol v-for="h in bscHistoryList" :key="h.tahun" cols="12" sm="4">
                <VCard
                  class="pa-4 rounded-xl border elevation-0 h-100 cursor-pointer transition-all"
                  :class="selectedBscYear === h.tahun ? 'border-primary bg-primary-lighten-5' : 'bg-grey-lighten-5'"
                  @click="selectedBscYear = h.tahun"
                >
                  <div class="d-flex justify-space-between align-center mb-1">
                    <span class="font-weight-bold text-caption text-uppercase">Tahun {{ h.tahun }}</span>
                    <VChip v-if="h.isLatest" size="x-small" color="primary" variant="flat" class="font-weight-bold">
                      Terbaru
                    </VChip>
                  </div>
                  <div class="text-h4 font-weight-bold my-1" :class="`text-${h.color}`">
                    {{ formatPct(h.realisasi) }}
                  </div>
                  <VChip size="x-small" :color="h.color" variant="tonal" class="font-weight-medium">
                    {{ h.kategori }}
                  </VChip>
                  <VProgressLinear
                    :model-value="(h.realisasi || 0) > 2.5 ? (h.realisasi || 0) : (h.realisasi || 0) * 100"
                    :color="h.color"
                    height="6"
                    rounded
                    class="mt-3"
                  />
                </VCard>
              </VCol>
            </VRow>

            <!-- Tabel Rincian Histori -->
            <VTable density="compact" class="border rounded-lg">
              <thead class="bg-grey-lighten-4">
                <tr>
                  <th class="font-weight-bold text-caption">Tahun Evaluasi</th>
                  <th class="font-weight-bold text-caption text-center">Realisasi BSC</th>
                  <th class="font-weight-bold text-caption text-center">Kategori Evaluasi</th>
                  <th class="font-weight-bold text-caption">Keterangan</th>
                  <th class="font-weight-bold text-caption text-center">Aksi</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="h in bscHistoryList" :key="h.tahun">
                  <td class="font-weight-bold">
                    Tahun {{ h.label }}
                  </td>
                  <td class="text-center font-weight-bold" :class="`text-${h.color}`">
                    {{ formatPct(h.realisasi) }}
                  </td>
                  <td class="text-center">
                    <VChip size="x-small" :color="h.color" variant="flat" class="font-weight-bold">
                      {{ h.kategori }}
                    </VChip>
                  </td>
                  <td class="text-caption text-medium-emphasis">
                    {{ h.deskripsi }}
                  </td>
                  <td class="text-center">
                    <VBtn
                      size="x-small"
                      :variant="selectedBscYear === h.tahun ? 'flat' : 'outlined'"
                      :color="h.color"
                      @click="selectedBscYear = h.tahun; isBscHistoryModalOpen = false"
                    >
                      {{ selectedBscYear === h.tahun ? 'Aktif di Dashboard' : 'Tampilkan' }}
                    </VBtn>
                  </td>
                </tr>
              </tbody>
            </VTable>
          </VCardText>

          <VCardActions class="pa-4 bg-grey-lighten-4 border-t d-flex justify-end">
            <VBtn variant="tonal" color="default" @click="isBscHistoryModalOpen = false">Tutup</VBtn>
          </VCardActions>
        </VCard>
      </VDialog>

      <!-- ─── MODAL DETAIL LAPORAN SHL ────────────────────────────────────────── -->
      <VDialog v-model="isShlDetailModalOpen" max-width="1150px" scrollable :eager="false">
        <VCard class="rounded-xl overflow-hidden shl-modal-card">
          <!-- Header -->
          <VCardTitle class="pa-5 border-b d-flex align-center justify-space-between flex-wrap gap-2">
            <div>
              <div class="d-flex align-center gap-2">
                <VIcon icon="tabler-report" color="primary" size="24" />
                <span class="text-h6 font-weight-bold">
                  Laporan Hasil Asesmen SHL
                </span>
                <VChip v-if="selectedShlDetail" size="x-small" color="primary" variant="flat" class="font-weight-bold">
                  Tahun {{ selectedShlDetail.tahun }}
                </VChip>
              </div>
              <p class="text-caption text-medium-emphasis mb-0 mt-1" v-if="selectedShlDetail">
                Pegawai: <strong>{{ selectedShlDetail.nama_pegawai }}</strong> &bull; NIP: {{ selectedShlDetail.nip || '-' }}
              </p>
            </div>
            <VBtn icon="tabler-x" variant="text" size="small" @click="isShlDetailModalOpen = false" />
          </VCardTitle>

          <!-- Loading State -->
          <div v-if="isLoadingShlDetail" class="text-center py-12">
            <VProgressCircular indeterminate size="40" color="primary" />
            <div class="text-caption text-medium-emphasis mt-2">Memuat hasil asesmen SHL...</div>
          </div>

          <!-- Empty State -->
          <div v-else-if="!selectedShlDetail" class="text-center py-12">
            <VIcon icon="tabler-file-off" size="48" color="medium-emphasis" class="mb-2" />
            <div class="text-subtitle-1 font-weight-bold">Data Asesmen SHL Belum Tersedia</div>
            <div class="text-caption text-medium-emphasis">Belum ada catatan hasil tes SHL untuk pegawai ini.</div>
          </div>

          <!-- Body with Tabs -->
          <VCardText v-else class="pa-5" style="max-height: 75vh;">
            <!-- Tab Controls -->
            <div class="d-flex border-b mb-5 gap-2">
              <VBtn
                variant="text"
                :color="activeShlTab === 'competency' ? 'primary' : 'default'"
                :class="{ 'border-b-2 font-weight-bold': activeShlTab === 'competency' }"
                prepend-icon="tabler-target-arrow"
                @click="activeShlTab = 'competency'"
              >
                Kompetensi
              </VBtn>
              <VBtn
                variant="text"
                :color="activeShlTab === 'cognitive' ? 'primary' : 'default'"
                :class="{ 'border-b-2 font-weight-bold': activeShlTab === 'cognitive' }"
                prepend-icon="tabler-brain"
                @click="activeShlTab = 'cognitive'"
              >
                Kemampuan Kognitif
              </VBtn>
              <VBtn
                variant="text"
                :color="activeShlTab === 'opq' ? 'primary' : 'default'"
                :class="{ 'border-b-2 font-weight-bold': activeShlTab === 'opq' }"
                prepend-icon="tabler-id"
                @click="activeShlTab = 'opq'"
              >
                Profil Kepribadian (OPQ)
              </VBtn>
            </div>

            <!-- Tab 1: Kompetensi -->
            <div v-if="activeShlTab === 'competency'">
              <VTable density="compact" class="border rounded-lg overflow-hidden">
                <thead>
                  <tr class="bg-surface">
                    <th class="font-weight-bold">Nama Kompetensi</th>
                    <th class="text-center font-weight-bold">Standar</th>
                    <th class="text-center font-weight-bold">Rating</th>
                    <th class="text-center font-weight-bold">Gap</th>
                    <th class="text-center font-weight-bold">Status</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="c in getShlCompetencies(selectedShlDetail)" :key="c.name">
                    <td class="font-weight-medium">{{ c.name }}</td>
                    <td class="text-center font-weight-bold">{{ c.standard ?? '-' }}</td>
                    <td class="text-center font-weight-bold text-primary">{{ c.rating ?? '-' }}</td>
                    <td class="text-center">
                      <span
                        v-if="c.rating != null && c.standard != null"
                        :class="(c.rating - c.standard) >= 0 ? 'text-success font-weight-bold' : 'text-error font-weight-bold'"
                      >
                        {{ (c.rating - c.standard) > 0 ? '+' + (c.rating - c.standard) : (c.rating - c.standard) }}
                      </span>
                      <span v-else>-</span>
                    </td>
                    <td class="text-center">
                      <VChip
                        v-if="c.rating != null && c.standard != null"
                        size="x-small"
                        :color="c.rating >= c.standard ? 'success' : 'warning'"
                        variant="tonal"
                        class="font-weight-bold"
                      >
                        {{ c.rating >= c.standard ? 'Memenuhi' : 'Perlu Pengembangan' }}
                      </VChip>
                      <span v-else>-</span>
                    </td>
                  </tr>
                </tbody>
              </VTable>
            </div>

            <!-- Tab 2: Kemampuan Kognitif -->
            <div v-if="activeShlTab === 'cognitive'">
              <VRow>
                <!-- Verbal -->
                <VCol cols="12" md="6">
                  <VCard class="pa-5 rounded-xl border elevation-0 cognitive-card">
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
                      <div class="font-weight-bold text-info" style="font-size: 3.5rem; line-height: 1;">
                        {{ selectedShlDetail.kemampuan_verbal_percentile ?? '-' }}
                        <span class="text-h5 text-medium-emphasis font-weight-medium ml-1">%ile</span>
                      </div>
                    </div>

                    <VDivider class="my-3" />

                    <div class="d-flex justify-space-between py-1">
                      <span class="text-caption text-medium-emphasis">Raw Score (Jawaban Benar):</span>
                      <span class="font-weight-bold">{{ selectedShlDetail.kemampuan_verbal_raw_score ?? '-' }}</span>
                    </div>
                    <div class="d-flex justify-space-between py-1">
                      <span class="text-caption text-medium-emphasis">Tingkat Akurasi:</span>
                      <span class="font-weight-bold">{{ selectedShlDetail.kemampuan_verbal_akurasi ?? '-' }}%</span>
                    </div>
                  </VCard>
                </VCol>

                <!-- Numerikal -->
                <VCol cols="12" md="6">
                  <VCard class="pa-5 rounded-xl border elevation-0 cognitive-card">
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
                      <div class="font-weight-bold text-success" style="font-size: 3.5rem; line-height: 1;">
                        {{ selectedShlDetail.kemampuan_numerikal_percentile ?? '-' }}
                        <span class="text-h5 text-medium-emphasis font-weight-medium ml-1">%ile</span>
                      </div>
                    </div>

                    <VDivider class="my-3" />

                    <div class="d-flex justify-space-between py-1">
                      <span class="text-caption text-medium-emphasis">Raw Score (Jawaban Benar):</span>
                      <span class="font-weight-bold">{{ selectedShlDetail.kemampuan_numerikal_raw_score ?? '-' }}</span>
                    </div>
                    <div class="d-flex justify-space-between py-1">
                      <span class="text-caption text-medium-emphasis">Tingkat Akurasi:</span>
                      <span class="font-weight-bold">{{ selectedShlDetail.kemampuan_numerikal_akurasi ?? '-' }}%</span>
                    </div>
                  </VCard>
                </VCol>
              </VRow>
            </div>

            <!-- Tab 3: OPQ Profil Kepribadian -->
            <div v-if="activeShlTab === 'opq'">
              <!-- Header OPQ & Konsistensi -->
              <div class="mb-4 d-flex flex-wrap justify-space-between align-center gap-3">
                <div>
                  <h3 class="text-subtitle-1 font-weight-bold mb-0">OPQ32r - Profil Gaya Kerja & Kepribadian</h3>
                  <p class="text-caption text-medium-emphasis mb-0">
                    Sten Score 1 - 10 (Norma Manajerial / Profesional)
                  </p>
                </div>
                <VChip color="purple" variant="flat" class="font-weight-bold" prepend-icon="tabler-shield-check">
                  Indeks Konsistensi: {{ selectedShlDetail.opq_consistency ?? '-' }} / 10
                </VChip>
              </div>

              <!-- Category Filter Pills -->
              <div class="d-flex flex-wrap gap-2 mb-4">
                <VBtn
                  size="small"
                  :variant="selectedOpqCategory === 'ALL' ? 'elevated' : 'outlined'"
                  :color="selectedOpqCategory === 'ALL' ? 'primary' : 'default'"
                  prepend-icon="tabler-layout-grid"
                  @click="selectedOpqCategory = 'ALL'"
                >
                  Semua Kategori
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
              <div class="d-flex flex-column gap-5">
                <VCard
                  v-for="cat in getOpqCategories(selectedShlDetail)"
                  :key="cat.id"
                  class="rounded-xl border pa-4 elevation-0 bg-surface"
                  :style="{ borderTop: `4px solid ${cat.themeColor} !important` }"
                >
                  <div class="d-flex align-center justify-space-between mb-3 pb-2 border-b">
                    <div class="d-flex align-center gap-3">
                      <VAvatar :color="cat.themeColor" variant="tonal" size="38" class="rounded-lg">
                        <VIcon :icon="cat.icon" :color="cat.themeColor" size="20" />
                      </VAvatar>
                      <div>
                        <h4 class="text-subtitle-1 font-weight-bold mb-0" :style="{ color: cat.themeColor }">
                          {{ cat.title }}
                        </h4>
                        <p class="text-caption text-medium-emphasis mb-0">{{ cat.subtitle }}</p>
                      </div>
                    </div>
                    <VChip size="x-small" variant="tonal" :style="{ color: cat.themeColor }" class="font-weight-bold">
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
                      <VCard class="pa-3 rounded-lg border elevation-0 subcategory-card h-100">
                        <div class="text-subtitle-2 font-weight-bold mb-1" :style="{ color: sub.color }">
                          {{ sub.name }}
                        </div>
                        <div class="text-caption text-medium-emphasis mb-3" style="font-size: 0.72rem;">
                          {{ sub.labelIndo }}
                        </div>

                        <!-- Dimension Items -->
                        <div v-for="dim in sub.items" :key="dim.label" class="mb-2">
                          <div class="d-flex justify-space-between align-center mb-1">
                            <span class="text-caption font-weight-medium" style="font-size: 0.75rem;">{{ dim.label }}</span>
                            <span class="text-caption font-weight-bold" :style="{ color: sub.color }">
                              {{ dim.val ?? '-' }} / 10
                            </span>
                          </div>
                          <VProgressLinear
                            :model-value="(dim.val ?? 0) * 10"
                            :color="sub.color"
                            height="6"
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

          <VCardActions class="pa-4 border-t d-flex justify-end bg-surface">
            <VBtn variant="tonal" color="default" @click="isShlDetailModalOpen = false">Tutup</VBtn>
          </VCardActions>
        </VCard>
      </VDialog>
    </div>
  </div>
</template>

<style scoped>
.people-report-dashboard {
  font-family: inherit;
  color: inherit;
}

/* Modern Topbar */
.modern-topbar {
  background: rgb(var(--v-theme-surface));
  border: 1px solid rgba(var(--v-border-color), var(--v-border-opacity));
}

.logo-wrapper {
  background: rgba(var(--v-theme-on-surface), 0.04);
  border: 1px solid rgba(var(--v-border-color), var(--v-border-opacity));
}

/* Hero Profile Card */
.profile-hero-card {
  position: relative;
  background: rgb(var(--v-theme-surface));
  border: 1px solid rgba(var(--v-border-color), var(--v-border-opacity));
}

.hero-top-gradient {
  height: 6px;
  background: linear-gradient(90deg, #6366f1 0%, #8b5cf6 50%, #ec4899 100%);
}

.avatar-glow {
  box-shadow: 0 4px 14px rgba(99, 102, 241, 0.2);
}

.bg-slate-50 {
  background-color: rgba(var(--v-theme-on-surface), 0.03);
}

.bg-slate-100 {
  background-color: rgba(var(--v-theme-on-surface), 0.06);
}

.text-slate-700 {
  color: rgba(var(--v-theme-on-surface), 0.85);
}

.text-slate-900 {
  color: rgba(var(--v-theme-on-surface), 0.95);
}

.bg-purple-light {
  background-color: rgba(168, 85, 247, 0.12);
}

/* Metric Cards */
.metric-card {
  background: rgb(var(--v-theme-surface));
  border: 1px solid rgba(var(--v-border-color), var(--v-border-opacity));
  transition: transform 0.2s ease, box-shadow 0.2s ease;
}

.metric-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.12) !important;
}

.cognitive-card,
.subcategory-card {
  background-color: rgba(var(--v-theme-on-surface), 0.03) !important;
  border-color: rgba(var(--v-border-color), var(--v-border-opacity)) !important;
}

.shl-modal-card {
  background: rgb(var(--v-theme-surface));
}

.border-l-4 {
  border-left-width: 4px !important;
  border-left-style: solid !important;
}

.border-l-purple {
  border-left-color: #a855f7 !important;
}

.border-l-indigo {
  border-left-color: #6366f1 !important;
}

.border-l-primary {
  border-left-color: rgb(var(--v-theme-primary)) !important;
}

.border-l-teal {
  border-left-color: #0d9488 !important;
}

.border-l-info {
  border-left-color: rgb(var(--v-theme-info)) !important;
}

.border-l-success {
  border-left-color: rgb(var(--v-theme-success)) !important;
}

.bg-primary-lighten {
  background: rgba(var(--v-theme-primary), 0.05);
}

/* Modern Table */
.modern-table {
  width: 100%;
  border-collapse: separate;
  border-spacing: 0;
}

.modern-table th {
  color: rgba(var(--v-theme-on-surface), 0.7) !important;
  letter-spacing: 0.05em;
  font-size: 0.75rem;
}

.modern-table td {
  padding: 12px 16px;
  border-bottom: 1px solid rgba(var(--v-border-color), var(--v-border-opacity));
}

.hover-row:hover {
  background-color: rgba(var(--v-theme-on-surface), 0.04);
}

/* Timeline */
.timeline-indicator {
  width: 32px;
}

.circle-badge {
  width: 30px;
  height: 30px;
  border-radius: 50%;
}

.timeline-line {
  width: 2px;
  background-color: rgba(var(--v-border-color), var(--v-border-opacity));
  margin-top: 4px;
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
