<script setup lang="ts">
import { computed, onMounted, reactive, ref, watch } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()
const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8088'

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
  return (
    roleId === 1 ||
    username === 'superadmin' ||
    username === 'admin' ||
    username === 'evaluator.sdm' ||
    role.includes('super admin') ||
    role.includes('admin') ||
    role.includes('evaluator sdm')
  )
})

interface PeopleReportItem {
  id: number
  employee_id: string
  nip?: string
  nik: string
  no_karyawan: string
  nama: string
  posisi: string
  jabatan: string
  tanggal_first_join?: string
  grade: string
  pangkat: string
  direktorat: string
  divisi: string
  email: string
  foto: string
  bsc_kategori_2022: string
  bsc_realisasi_2022: number | null
  bsc_kategori_2023: string
  bsc_realisasi_2023: number | null
  bsc_kategori_2024: string
  bsc_realisasi_2024: number | null
  hasil_asesmen_shl: string
  hasil_asesmen_ppm: string
  tahun_asesmen: string
  area_of_improvement: string
  intervensi_pelatihan: string
  persentase_pemenuhan: number | null
}

// State
const items = ref<PeopleReportItem[]>([])
const totalItems = ref(0)
const isLoading = ref(false)
const searchQuery = ref('')
const selectedDivisi = ref('Semua')
const currentPage = ref(1)
const itemsPerPage = ref(10)

// Divisi list derived or standard SMF divisions
const divisiOptions = [
  'Semua',
  'Direktorat Utama',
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

// Modal Detail / Edit State
const isDetailModalOpen = ref(false)
const selectedDetail = ref<any>(null)
const isLoadingDetail = ref(false)

// Toast
const snackbar = ref({ show: false, message: '', color: 'success' })
const showToast = (message: string, color = 'success') => {
  snackbar.value = { show: true, message, color }
}

const fetchData = async () => {
  isLoading.value = true
  try {
    let effectiveSearch = searchQuery.value
    // If not admin, restrict search to own name/username
    if (!isAdmin.value && currentUser.value) {
      effectiveSearch = currentUser.value.name || currentUser.value.full_name || currentUser.value.username || ''
    }

    const params = new URLSearchParams({
      page: String(currentPage.value),
      limit: String(itemsPerPage.value),
      search: effectiveSearch,
      divisi: !isAdmin.value ? '' : selectedDivisi.value,
    })
    const res = await fetch(`${API_BASE_URL}/api/people-report/list?${params.toString()}`)
    const json = await res.json()
    if (json.success && json.data) {
      let resultItems = json.data.items || []
      if (!isAdmin.value && currentUser.value) {
        const uNip = String(currentUser.value.nip || currentUser.value.nik || '').trim()
        const uName = String(currentUser.value.name || currentUser.value.full_name || '').toLowerCase()
        resultItems = resultItems.filter((i: any) => {
          const empNip = String(i.nip || i.nik || '').trim()
          const empNama = String(i.nama || '').toLowerCase()
          if (uNip) return empNip === uNip
          return Boolean(uName && empNama.includes(uName))
        })
      }
      items.value = resultItems
      totalItems.value = !isAdmin.value ? resultItems.length : (json.data.total || 0)
    }
  } catch (err) {
    console.error('Gagal mengambil data master people report:', err)
    showToast('Gagal memuat data dari server', 'error')
  } finally {
    isLoading.value = false
  }
}

watch([searchQuery, selectedDivisi], () => {
  currentPage.value = 1
  fetchData()
})

watch([currentPage, itemsPerPage], () => {
  fetchData()
})

const openDetailModal = async (id: number) => {
  isDetailModalOpen.value = true
  isLoadingDetail.value = true
  try {
    const res = await fetch(`${API_BASE_URL}/api/people-report/detail?id=${id}`)
    const json = await res.json()
    if (json.success && json.data) {
      selectedDetail.value = json.data
    }
  } catch (err) {
    console.error('Gagal memuat detail:', err)
  } finally {
    isLoadingDetail.value = false
  }
}

const goToDashboard = (nama: string) => {
  router.push({
    name: 'people-report-dashboard',
    query: { nama },
  })
}

onMounted(() => {
  fetchData()
})
</script>

<template>
  <div class="people-report-master">
    <!-- Header Card -->
    <VCard class="mb-6 elevation-1">
      <VCardText class="d-flex align-center justify-space-between py-4 flex-wrap gap-2">
        <div>
          <div class="d-flex align-center gap-2 mb-1">
            <VIcon icon="tabler-users" size="26" color="primary" />
            <h2 class="text-h5 font-weight-bold mb-0">Master Data People Report</h2>
          </div>
          <p class="text-body-2 text-medium-emphasis mb-0">
            Katalog basis data performa SDM, riwayat karir, sertifikasi, asesmen kompetensi (SHL/PPM), dan capaian BSC perseroan.
          </p>
        </div>
        <div class="d-flex gap-2">
          <VBtn
            color="primary"
            variant="elevated"
            prepend-icon="tabler-chart-pie"
            @click="router.push({ name: 'people-report-dashboard' })"
          >
            Buka Dashboard People Report
          </VBtn>
        </div>
      </VCardText>
    </VCard>

    <!-- Filter & Table Card -->
    <VCard class="elevation-1">
      <VCardText class="pa-4">
        <VRow class="mb-2" align="center">
          <VCol cols="12" md="4">
            <VTextField
              v-model="searchQuery"
              placeholder="Cari nama, NIP, atau posisi pegawai..."
              prepend-inner-icon="tabler-search"
              density="compact"
              variant="outlined"
              hide-details
              clearable
            />
          </VCol>
          <VCol cols="12" md="4">
            <VSelect
              v-model="selectedDivisi"
              label="Filter Divisi / Unit Kerja"
              :items="divisiOptions"
              density="compact"
              variant="outlined"
              hide-details
            />
          </VCol>
          <VCol cols="12" md="4" class="text-end">
            <span class="text-caption text-medium-emphasis">
              Total Pegawai: <strong>{{ totalItems }}</strong> data
            </span>
          </VCol>
        </VRow>

        <VDivider class="my-3" />

        <!-- Table -->
        <VTable density="comfortable" class="text-no-wrap">
          <thead>
            <tr>
              <th style="width: 50px;">NO</th>
              <th>PEGAWAI</th>
              <th>POSISI / JABATAN</th>
              <th>DIVISI</th>
              <th>BSC 2022</th>
              <th>BSC 2023</th>
              <th>BSC 2024</th>
              <th>ASESMEN PPM / SHL</th>
              <th class="text-center" style="width: 120px;">AKSI</th>
            </tr>
          </thead>
          <tbody>
            <tr v-if="isLoading">
              <td colspan="9" class="text-center py-6">
                <VProgressCircular indeterminate color="primary" />
                <div class="text-caption mt-2">Memuat data People Report...</div>
              </td>
            </tr>
            <tr v-else-if="items.length === 0">
              <td colspan="9" class="text-center py-6 text-medium-emphasis text-caption">
                Tidak ada data pegawai yang sesuai dengan pencarian
              </td>
            </tr>
            <tr v-for="(item, idx) in items" :key="item.id">
              <td class="text-caption">{{ (currentPage - 1) * itemsPerPage + idx + 1 }}</td>
              <td>
                <div class="d-flex align-center gap-3">
                  <VAvatar size="36" color="primary" variant="tonal" rounded="circle">
                    <VImg v-if="item.foto" :src="item.foto" cover />
                    <span v-else class="text-caption font-weight-bold">
                      {{ item.nama.slice(0, 2).toUpperCase() }}
                    </span>
                  </VAvatar>
                  <div>
                    <div class="font-weight-bold text-body-2 text-high-emphasis">{{ item.nama }}</div>
                    <div class="text-caption text-medium-emphasis">
                      <span class="text-primary font-weight-medium">NIP: {{ item.nip || '-' }}</span>
                    </div>
                  </div>
                </div>
              </td>
              <td>
                <div class="text-body-2">{{ item.posisi || item.jabatan || '-' }}</div>
                <div class="text-caption text-medium-emphasis" v-if="item.grade">{{ item.grade }}</div>
              </td>
              <td>
                <VChip size="x-small" color="primary" variant="tonal" v-if="item.divisi">
                  {{ item.divisi }}
                </VChip>
                <span v-else class="text-caption text-medium-emphasis">-</span>
              </td>
              <td>
                <span v-if="item.bsc_kategori_2022" class="text-caption font-weight-medium">
                  {{ item.bsc_kategori_2022 }}
                  <span class="text-medium-emphasis" v-if="item.bsc_realisasi_2022">
                    ({{ Math.round(item.bsc_realisasi_2022 * 100) }}%)
                  </span>
                </span>
                <span v-else class="text-medium-emphasis">-</span>
              </td>
              <td>
                <span v-if="item.bsc_kategori_2023" class="text-caption font-weight-medium">
                  {{ item.bsc_kategori_2023 }}
                  <span class="text-medium-emphasis" v-if="item.bsc_realisasi_2023">
                    ({{ Math.round(item.bsc_realisasi_2023 * 100) }}%)
                  </span>
                </span>
                <span v-else class="text-medium-emphasis">-</span>
              </td>
              <td>
                <span v-if="item.bsc_kategori_2024" class="text-caption font-weight-medium">
                  {{ item.bsc_kategori_2024 }}
                  <span class="text-medium-emphasis" v-if="item.bsc_realisasi_2024">
                    ({{ Math.round(item.bsc_realisasi_2024 * 100) }}%)
                  </span>
                </span>
                <span v-else class="text-medium-emphasis">-</span>
              </td>
              <td>
                <div class="text-caption">
                  <div><strong>PPM:</strong> {{ item.hasil_asesmen_ppm || '-' }}</div>
                  <div><strong>SHL:</strong> {{ item.hasil_asesmen_shl || '-' }}</div>
                </div>
              </td>
              <td class="text-center">
                <div class="d-flex justify-center gap-1">
                  <VBtn
                    icon
                    size="x-small"
                    variant="tonal"
                    color="primary"
                    title="Lihat Detail Profil & Riwayat"
                    @click="openDetailModal(item.id)"
                  >
                    <VIcon icon="tabler-eye" size="16" />
                  </VBtn>
                  <VBtn
                    icon
                    size="x-small"
                    variant="tonal"
                    color="purple"
                    title="Tampilkan di Dashboard People Report"
                    @click="goToDashboard(item.nama)"
                  >
                    <VIcon icon="tabler-chart-pie" size="16" />
                  </VBtn>
                </div>
              </td>
            </tr>
          </tbody>
        </VTable>

        <VDivider class="my-3" />

        <!-- Pagination -->
        <div class="d-flex align-center justify-space-between flex-wrap gap-2 pt-2">
          <div class="d-flex align-center gap-2">
            <span class="text-caption text-medium-emphasis">Baris per halaman:</span>
            <VSelect
              v-model="itemsPerPage"
              :items="[5, 10, 20, 50]"
              density="compact"
              variant="outlined"
              hide-details
              style="width: 85px;"
            />
          </div>
          <VPagination
            v-model="currentPage"
            :length="Math.ceil(totalItems / itemsPerPage) || 1"
            :total-visible="5"
            density="compact"
          />
        </div>
      </VCardText>
    </VCard>

    <!-- Modal Detail Profile & Histori -->
    <VDialog v-model="isDetailModalOpen" max-width="850">
      <VCard class="pa-4">
        <VCardTitle class="d-flex align-center justify-space-between pb-2">
          <span class="text-h6 font-weight-bold text-primary">Detail Profil & Record SDM</span>
          <VBtn icon variant="text" size="small" @click="isDetailModalOpen = false">
            <VIcon icon="tabler-x" size="20" />
          </VBtn>
        </VCardTitle>
        <VDivider class="mb-4" />

        <div v-if="isLoadingDetail" class="text-center py-8">
          <VProgressCircular indeterminate color="primary" />
        </div>
        <VCardText v-else-if="selectedDetail" class="pt-0">
          <div class="d-flex align-center gap-4 mb-4 pa-3 rounded-lg" style="background-color: #f8fafc; border: 1px solid #e2e8f0;">
            <VAvatar size="64" rounded="lg" color="primary" variant="tonal">
              <VImg v-if="selectedDetail.foto" :src="selectedDetail.foto" cover />
              <span v-else class="text-h6 font-weight-bold">{{ selectedDetail.nama.slice(0, 2) }}</span>
            </VAvatar>
            <div>
              <h3 class="text-h6 font-weight-bold mb-0">{{ selectedDetail.nama }}</h3>
              <p class="text-body-2 text-medium-emphasis mb-1">{{ selectedDetail.posisi || selectedDetail.jabatan }}</p>
              <div class="d-flex gap-2 flex-wrap">
                <VChip size="x-small" color="primary">{{ selectedDetail.divisi }}</VChip>
                <VChip size="x-small" color="secondary" v-if="selectedDetail.grade">{{ selectedDetail.grade }}</VChip>
                <VChip size="x-small" color="success" v-if="selectedDetail.status_kepegawaian">{{ selectedDetail.status_kepegawaian }}</VChip>
              </div>
            </div>
          </div>

          <VRow>
            <!-- Education -->
            <VCol cols="12" md="6">
              <div class="font-weight-bold text-subtitle-2 mb-2 text-primary">
                <VIcon icon="tabler-school" class="me-1" size="18" /> Riwayat Pendidikan
              </div>
              <VCard variant="outlined" class="pa-3 mb-4">
                <div v-if="selectedDetail.educations && selectedDetail.educations.length > 0">
                  <div v-for="edu in selectedDetail.educations" :key="edu.id" class="mb-2">
                    <div class="font-weight-bold text-caption">{{ edu.institusi }}</div>
                    <div class="text-caption text-medium-emphasis">Jurusan: {{ edu.jurusan || '-' }}</div>
                  </div>
                </div>
                <div v-else class="text-caption text-medium-emphasis">Belum ada rincian pendidikan</div>
              </VCard>
            </VCol>

            <!-- Career Progression -->
            <VCol cols="12" md="6">
              <div class="font-weight-bold text-subtitle-2 mb-2 text-primary">
                <VIcon icon="tabler-chart-line" class="me-1" size="18" /> Histori Karir
              </div>
              <VCard variant="outlined" class="pa-3 mb-4" style="max-height: 160px; overflow-y: auto;">
                <ol v-if="selectedDetail.careers && selectedDetail.careers.length > 0" class="ps-3 mb-0 text-caption">
                  <li v-for="c in selectedDetail.careers" :key="c.id" class="mb-1">
                    {{ c.keterangan.replace(/^\d+\.\s*/, '') }}
                  </li>
                </ol>
                <div v-else class="text-caption text-medium-emphasis">Belum ada rincian karir</div>
              </VCard>
            </VCol>

            <!-- Training Records -->
            <VCol cols="12" md="6">
              <div class="font-weight-bold text-subtitle-2 mb-2 text-primary">
                <VIcon icon="tabler-certificate-2" class="me-1" size="18" /> Catatan Pelatihan
              </div>
              <VCard variant="outlined" class="pa-3 mb-4">
                <div v-if="selectedDetail.trainings && selectedDetail.trainings.length > 0">
                  <div v-for="tr in selectedDetail.trainings.filter(t => !(t.nama_pelatihan || t.judul_pelatihan || '').toLowerCase().includes('biaya tambahan'))" :key="tr.id" class="mb-1 text-caption d-flex justify-space-between">
                    <span>{{ tr.nama_pelatihan }}</span>
                    <span class="font-weight-bold text-primary">{{ tr.tahun_anggaran }}</span>
                  </div>
                </div>
                <div v-else class="text-caption text-medium-emphasis">Belum ada catatan pelatihan</div>
              </VCard>
            </VCol>

            <!-- Certification -->
            <VCol cols="12" md="6">
              <div class="font-weight-bold text-subtitle-2 mb-2 text-primary">
                <VIcon icon="tabler-award" class="me-1" size="18" /> Sertifikasi Profesi
              </div>
              <VCard variant="outlined" class="pa-3 mb-4">
                <div v-if="selectedDetail.certifications && selectedDetail.certifications.length > 0">
                  <div v-for="cert in selectedDetail.certifications" :key="cert.id" class="mb-1 text-caption d-flex justify-space-between">
                    <span>{{ cert.nama_sertifikat }}</span>
                    <span class="font-weight-bold text-primary">{{ cert.tahun_anggaran }}</span>
                  </div>
                </div>
                <div v-else class="text-caption text-medium-emphasis">Belum ada catatan sertifikasi</div>
              </VCard>
            </VCol>
          </VRow>
        </VCardText>

        <VCardActions class="justify-end pt-2">
          <VBtn variant="tonal" color="secondary" @click="isDetailModalOpen = false">Tutup</VBtn>
          <VBtn
            color="primary"
            prepend-icon="tabler-chart-pie"
            @click="isDetailModalOpen = false; goToDashboard(selectedDetail.nama)"
          >
            Buka di Dashboard
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>
  </div>
</template>
<!-- coded by: Hita Pradipta Heroestyo -->
