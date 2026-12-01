<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'

interface PendingDJP {
  id: number
  job_title: string
  year: number
  version: number
  status: string
  is_firm: boolean
  parent_djp_id?: number
  kode_dokumen: string
  direktorat: string
  divisi: string
  bagian: string
  jenjang: string
  atasan_langsung: string
  misi_jabatan: string
  penjelasan: string
  catatan_penyesuaian: string
  created_by: string
  created_at: string
  reviewed_by_kabag?: string
  reviewed_kabag_at?: string
  approved_by_kadiv?: string
  approved_kadiv_at?: string
  data_json?: string
}

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8088'

const userData = useCookie<any>('userData')
const parsedUser = computed(() => {
  if (!userData.value) return null
  return typeof userData.value === 'string' ? JSON.parse(userData.value) : userData.value
})

const userJabatan = computed(() => {
  const jab = parsedUser.value?.jabatan || parsedUser.value?.job_title || parsedUser.value?.fungsi_kerja || parsedUser.value?.name || 'Evaluator'
  const div = parsedUser.value?.divisi ? ` (${parsedUser.value.divisi})` : ''
  return jab + div
})

// Pending DJP Approvals State
const pendingDJPList = ref<PendingDJP[]>([])
const isLoadingDJP = ref(false)
const selectedDJPFilterStatus = ref('Semua Status')
const searchDJPQuery = ref('')

// DJP Review Modal State
const isDJPReviewModalOpen = ref(false)
const selectedPendingDJP = ref<PendingDJP | null>(null)
const djpReviewNotes = ref('')
const djpReviewActor = ref('')
const isSubmittingDJPApproval = ref(false)
const isPreviewSnapshotOpen = ref(false)
const parsedDJPDetail = ref<any>(null)

// Snackbar
const snackbar = ref(false)
const snackbarText = ref('')
const snackbarColor = ref('success')

// Fetch pending DJP approvals from backend (filtered by logged-in user credentials)
const fetchPendingDJPs = async () => {
  isLoadingDJP.value = true
  try {
    const params = new URLSearchParams()
    if (parsedUser.value?.divisi) params.set('divisi', parsedUser.value.divisi)
    if (parsedUser.value?.role) params.set('role', parsedUser.value.role)
    if (parsedUser.value?.jenjang) params.set('jenjang', parsedUser.value.jenjang)
    if (parsedUser.value?.username) params.set('username', parsedUser.value.username)

    const res = await fetch(`${API_BASE_URL}/api/djp/pending-approvals?${params.toString()}`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      pendingDJPList.value = json.data
    } else {
      pendingDJPList.value = []
    }
  }
  catch (err) {
    console.error('Gagal mengambil antrean persetujuan DJP:', err)
  }
  finally {
    isLoadingDJP.value = false
  }
}

onMounted(() => {
  fetchPendingDJPs()
})

// Filtered pending DJPs
const filteredPendingDJPs = computed(() => {
  return pendingDJPList.value.filter(item => {
    if (selectedDJPFilterStatus.value !== 'Semua Status' && item.status !== selectedDJPFilterStatus.value)
      return false

    if (searchDJPQuery.value) {
      const q = searchDJPQuery.value.toLowerCase().trim()
      const match = item.job_title.toLowerCase().includes(q)
        || (item.divisi && item.divisi.toLowerCase().includes(q))
        || (item.catatan_penyesuaian && item.catatan_penyesuaian.toLowerCase().includes(q))
        || (item.kode_dokumen && item.kode_dokumen.toLowerCase().includes(q))
      if (!match) return false
    }
    return true
  })
})

const openDJPReview = (djp: PendingDJP) => {
  selectedPendingDJP.value = djp
  djpReviewNotes.value = ''
  // Locked to logged in user's position
  djpReviewActor.value = userJabatan.value

  if (djp.data_json) {
    try {
      parsedDJPDetail.value = JSON.parse(djp.data_json)
    } catch {
      parsedDJPDetail.value = null
    }
  } else {
    parsedDJPDetail.value = null
  }
  isDJPReviewModalOpen.value = true
}

const handleDJPAction = async (action: 'approve_kabag' | 'approve_kadiv' | 'revision' | 'reject') => {
  if (!selectedPendingDJP.value) return
  if ((action === 'revision' || action === 'reject') && !djpReviewNotes.value.trim()) {
    snackbarText.value = 'Mohon masukkan catatan atau alasan evaluasi untuk tindakan ini.'
    snackbarColor.value = 'error'
    snackbar.value = true
    return
  }

  isSubmittingDJPApproval.value = true
  try {
    const res = await fetch(`${API_BASE_URL}/api/djp/approve`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        djp_id: selectedPendingDJP.value.id,
        action: action,
        actor: djpReviewActor.value,
        catatan: djpReviewNotes.value,
      }),
    })
    const json = await res.json()
    if (json.success) {
      snackbarText.value = json.message || 'Persetujuan dokumen DJP berhasil diproses.'
      snackbarColor.value = 'success'
      snackbar.value = true
      isDJPReviewModalOpen.value = false
      fetchPendingDJPs()
    } else {
      snackbarText.value = 'Gagal memproses: ' + (json.message || 'Terjadi kesalahan')
      snackbarColor.value = 'error'
      snackbar.value = true
    }
  }
  catch (err: any) {
    snackbarText.value = 'Gagal menghubungi server: ' + err.message
    snackbarColor.value = 'error'
    snackbar.value = true
  }
  finally {
    isSubmittingDJPApproval.value = false
  }
}
</script>

<template>
  <div class="djp-container">
    <!-- Header Banner -->
    <VCard class="mb-4 elevation-0 border" rounded="lg">
      <VCardText class="d-flex align-center justify-space-between py-4 px-5 flex-wrap gap-4">
        <div class="d-flex align-center gap-x-4">
          <div
            class="d-flex align-center justify-center rounded-lg"
            style="inline-size: 44px; block-size: 44px; background-color: rgba(0, 86, 144, 0.08);"
          >
            <VIcon
              icon="tabler-inbox"
              size="24"
              style="color: #005690;"
            />
          </div>
          <div>
            <h5 class="text-h6 font-weight-bold mb-0" style="color: #005690;">
              Inbox Persetujuan Dokumen DJP
            </h5>
            <span class="text-body-2 text-medium-emphasis">
              Verifikasi dan persetujuan berjenjang atas usulan dokumen DJP baru dan penyesuaian Distinct Job Profile.
            </span>
          </div>
        </div>

        <div class="d-flex align-center gap-2">
          <VChip
            size="small"
            color="primary"
            variant="tonal"
            class="font-weight-semibold px-3"
          >
            <VIcon start size="15" icon="tabler-shield-check" />
            {{ userJabatan }}
          </VChip>
        </div>
      </VCardText>
    </VCard>

    <!-- Table of Pending DJP Approvals -->
    <VCard class="elevation-0 border" rounded="lg">
      <VCardText class="pb-3 pt-4 px-5">
        <div class="d-flex align-center justify-space-between flex-wrap gap-3">
          <div class="d-flex align-center flex-wrap gap-3">
            <!-- Filter Status -->
            <div style="inline-size: 260px;">
              <AppSelect
                v-model="selectedDJPFilterStatus"
                :items="['Semua Status', 'Menunggu Persetujuan Kabag', 'Menunggu Persetujuan Kadiv']"
                label="Filter Status Approval"
              />
            </div>

            <!-- Search input -->
            <div style="inline-size: 300px;">
              <AppTextField
                v-model="searchDJPQuery"
                label="Pencarian"
                placeholder="Cari nama jabatan atau catatan..."
                prepend-inner-icon="tabler-search"
                clearable
              />
            </div>
          </div>

          <div class="d-flex align-center gap-2">
            <VBtn
              size="small"
              variant="tonal"
              color="primary"
              prepend-icon="tabler-refresh"
              :loading="isLoadingDJP"
              @click="fetchPendingDJPs"
            >
              Refresh Data
            </VBtn>
          </div>
        </div>
      </VCardText>

      <VDivider />

      <VTable density="comfortable" class="text-no-wrap djp-table">
        <thead>
          <tr style="background-color: rgba(var(--v-theme-on-surface), 0.04);">
            <th class="text-center font-weight-bold" style="inline-size: 60px;">NO</th>
            <th class="font-weight-bold">JABATAN (JOB TITLE)</th>
            <th class="font-weight-bold">DIVISI / BAGIAN</th>
            <th class="text-center font-weight-bold" style="inline-size: 90px;">VERSI</th>
            <th class="font-weight-bold">STATUS PERSETUJUAN</th>
            <th class="font-weight-bold">JUSTIFIKASI PENYESUAIAN</th>
            <th class="font-weight-bold">TGL PENGAJUAN</th>
            <th class="text-center font-weight-bold" style="inline-size: 140px;">AKSI</th>
          </tr>
        </thead>
        <tbody>
          <tr v-if="isLoadingDJP">
            <td colspan="8" class="text-center py-6 text-medium-emphasis">
              <VProgressCircular indeterminate color="primary" size="24" class="me-2" />
              Memuat antrean persetujuan dokumen DJP...
            </td>
          </tr>
          <tr
            v-for="(item, idx) in filteredPendingDJPs"
            :key="item.id"
            class="table-row-hover"
          >
            <td class="text-center font-weight-medium text-medium-emphasis">
              {{ idx + 1 }}
            </td>
            <td>
              <div class="font-weight-bold text-high-emphasis">
                {{ item.job_title }}
              </div>
              <div class="text-caption text-medium-emphasis">
                {{ item.kode_dokumen || '-' }} &bull; {{ item.jenjang || '-' }}
              </div>
            </td>
            <td>
              <div class="font-weight-medium">{{ item.divisi || '-' }}</div>
              <div class="text-caption text-medium-emphasis">{{ item.bagian || '-' }}</div>
            </td>
            <td class="text-center">
              <VChip size="x-small" color="info" variant="tonal" class="font-weight-bold">
                v{{ item.version }}.0 ({{ item.year }})
              </VChip>
            </td>
            <td>
              <VChip
                size="small"
                :color="item.status === 'Menunggu Persetujuan Kadiv' ? 'warning' : 'info'"
                variant="flat"
                class="font-weight-semibold"
              >
                <VIcon
                  start
                  size="14"
                  :icon="item.status === 'Menunggu Persetujuan Kadiv' ? 'tabler-user-check' : 'tabler-clock'"
                />
                {{ item.status }}
              </VChip>
            </td>
            <td style="max-inline-size: 260px; white-space: normal;">
              <span class="text-body-2 text-high-emphasis">
                {{ item.catatan_penyesuaian || 'Penyesuaian indikator tugas dan kompetensi jabatan' }}
              </span>
            </td>
            <td>
              <div class="text-body-2">
                {{ item.created_at ? new Date(item.created_at).toLocaleDateString('id-ID', { day: '2-digit', month: 'short', year: 'numeric' }) : '-' }}
              </div>
              <div class="text-caption text-medium-emphasis">
                Oleh: {{ item.created_by || 'Pemohon Divisi' }}
              </div>
            </td>
            <td class="text-center">
              <VBtn
                size="small"
                color="primary"
                variant="flat"
                class="text-capitalize px-3 font-weight-bold"
                prepend-icon="tabler-eye-check"
                @click="openDJPReview(item)"
              >
                Review DJP
              </VBtn>
            </td>
          </tr>

          <tr v-if="!isLoadingDJP && filteredPendingDJPs.length === 0">
            <td colspan="8" class="text-center py-8 text-medium-emphasis">
              <VIcon icon="tabler-clipboard-check" size="36" class="mb-2 text-disabled" />
              <div class="font-weight-medium">Tidak ada dokumen DJP yang menunggu persetujuan saat ini.</div>
              <div class="text-caption">Semua pengajuan telah diproses atau belum ada usulan baru dari unit kerja Anda.</div>
            </td>
          </tr>
        </tbody>
      </VTable>
    </VCard>

    <!-- MODAL PERSETUJUAN DOKUMEN DJP (KABAG & KADIV) -->
    <VDialog
      v-model="isDJPReviewModalOpen"
      max-width="680"
      persistent
    >
      <VCard rounded="lg" class="pa-0">
        <VCardTitle class="d-flex align-center justify-space-between pt-4 px-5 pb-2 border-b" style="background-color: rgba(var(--v-theme-on-surface), 0.04);">
          <div class="d-flex align-center gap-2">
            <VIcon icon="tabler-clipboard-check" color="primary" size="24" />
            <div>
              <span class="text-h6 font-weight-bold" style="color: #005690;">
                Persetujuan Dokumen DJP
              </span>
              <div class="text-caption text-medium-emphasis">
                {{ selectedPendingDJP?.job_title }} (Tahun {{ selectedPendingDJP?.year }})
              </div>
            </div>
          </div>
          <IconBtn size="small" @click="isDJPReviewModalOpen = false">
            <VIcon icon="tabler-x" size="20" />
          </IconBtn>
        </VCardTitle>

        <VCardText class="px-5 pt-4 pb-4">
          <!-- Information Summary Box -->
          <div
            class="rounded-lg p-3 pa-4 mb-4"
            style="background-color: rgba(var(--v-theme-primary), 0.04); border: 1px solid rgba(var(--v-theme-primary), 0.12);"
          >
            <div class="d-flex justify-space-between mb-2">
              <span class="text-body-2 font-weight-medium text-medium-emphasis">Jabatan (Job Title):</span>
              <span class="text-body-2 font-weight-bold text-high-emphasis">
                {{ selectedPendingDJP?.job_title }}
              </span>
            </div>
            <div class="d-flex justify-space-between mb-2">
              <span class="text-body-2 font-weight-medium text-medium-emphasis">Divisi / Bagian:</span>
              <span class="text-body-2 font-weight-semibold text-high-emphasis">
                {{ selectedPendingDJP?.divisi }} / {{ selectedPendingDJP?.bagian || '-' }}
              </span>
            </div>
            <div class="d-flex justify-space-between mb-2">
              <span class="text-body-2 font-weight-medium text-medium-emphasis">Versi Usulan:</span>
              <span class="text-body-2 font-weight-bold text-primary">
                Versi {{ selectedPendingDJP?.version }}.0 (Revisi Berjenjang)
              </span>
            </div>
            <div class="d-flex justify-space-between mb-2">
              <span class="text-body-2 font-weight-medium text-medium-emphasis">Justifikasi Penyesuaian:</span>
              <span class="text-body-2 font-weight-semibold text-high-emphasis text-end" style="max-inline-size: 65%;">
                {{ selectedPendingDJP?.catatan_penyesuaian }}
              </span>
            </div>
            <div v-if="selectedPendingDJP?.reviewed_by_kabag" class="d-flex justify-space-between">
              <span class="text-body-2 font-weight-medium text-medium-emphasis">Persetujuan Kabag:</span>
              <span class="text-body-2 font-weight-bold text-success">
                Disetujui oleh {{ selectedPendingDJP?.reviewed_by_kabag }}
              </span>
            </div>
          </div>

          <!-- Button to inspect full changes -->
          <div class="d-flex justify-end mb-4">
            <VBtn
              size="small"
              variant="outlined"
              color="primary"
              class="text-capitalize font-weight-bold"
              @click="isPreviewSnapshotOpen = true"
            >
              <VIcon start size="16" icon="tabler-eye" />
              Lihat Detail Lengkap Dokumen Hasil Penyesuaian
            </VBtn>
          </div>

          <!-- Reviewer Role & Notes (Locked to user's title) -->
          <VRow class="mb-2">
            <VCol cols="12">
              <AppTextField
                v-model="djpReviewActor"
                label="Identitas & Jabatan Pejabat Penilai"
                readonly
                disabled
                hint="Otomatis terkunci sesuai jabatan dan divisi akun yang sedang login"
                persistent-hint
              />
            </VCol>
            <VCol cols="12">
              <AppTextarea
                v-model="djpReviewNotes"
                label="Catatan Evaluasi / Rekomendasi *"
                placeholder="Masukkan catatan pertimbangan, rekomendasi persetujuan, atau instruksi perbaikan..."
                rows="3"
              />
            </VCol>
          </VRow>

          <!-- Alert Context depending on stage -->
          <VAlert
            v-if="selectedPendingDJP?.status === 'Menunggu Persetujuan Kabag'"
            type="info"
            variant="tonal"
            density="compact"
          >
            Persetujuan Kepala Bagian (Kabag) akan meneruskan dokumen DJP ini ke Kepala Divisi (Kadiv) untuk pengesahan final sebagai FIRM.
          </VAlert>

          <VAlert
            v-else-if="selectedPendingDJP?.status === 'Menunggu Persetujuan Kadiv'"
            type="success"
            variant="tonal"
            density="compact"
          >
            <strong>Pengesahan Kadiv:</strong> Menyetujui dokumen ini akan mengesahkannya menjadi dokumen acuan resmi (<strong>FIRM</strong>) aktif dan secara otomatis mengarsipkan dokumen acuan sebelumnya sebagai <strong>Histori</strong>.
          </VAlert>
        </VCardText>

        <VCardActions class="px-5 pb-5 pt-0 d-flex justify-end gap-2 flex-wrap border-t pt-3">
          <VBtn
            color="error"
            variant="tonal"
            class="text-capitalize px-4 font-weight-medium"
            :disabled="isSubmittingDJPApproval"
            @click="handleDJPAction('reject')"
          >
            Tolak
          </VBtn>
          <VBtn
            color="warning"
            variant="tonal"
            class="text-capitalize px-4 font-weight-medium"
            :disabled="isSubmittingDJPApproval"
            @click="handleDJPAction('revision')"
          >
            Minta Perbaikan
          </VBtn>

          <!-- Kabag Approval Button -->
          <VBtn
            v-if="selectedPendingDJP?.status === 'Menunggu Persetujuan Kabag'"
            color="primary"
            variant="flat"
            class="text-capitalize px-4 font-weight-bold"
            :loading="isSubmittingDJPApproval"
            @click="handleDJPAction('approve_kabag')"
          >
            <VIcon start size="16" icon="tabler-check" />
            Setujui (Teruskan ke Kadiv)
          </VBtn>

          <!-- Kadiv Final Approval Button -->
          <VBtn
            v-if="selectedPendingDJP?.status === 'Menunggu Persetujuan Kadiv'"
            color="success"
            variant="flat"
            class="text-capitalize px-4 font-weight-bold"
            :loading="isSubmittingDJPApproval"
            @click="handleDJPAction('approve_kadiv')"
          >
            <VIcon start size="16" icon="tabler-circle-check" />
            Setujui & Sahkan Jadi Firm
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- SUB-MODAL INSPEKSI DETAIL SNAPSHOT DJP -->
    <VDialog
      v-model="isPreviewSnapshotOpen"
      max-width="850"
      scrollable
    >
      <VCard rounded="lg">
        <VCardTitle class="d-flex align-center justify-space-between py-3 px-5 border-b" style="background-color: rgba(var(--v-theme-on-surface), 0.04);">
          <span class="text-subtitle-1 font-weight-bold" style="color: #005690;">
            Detail Snapshot Penyesuaian DJP - {{ selectedPendingDJP?.job_title }}
          </span>
          <IconBtn size="small" @click="isPreviewSnapshotOpen = false">
            <VIcon icon="tabler-x" size="20" />
          </IconBtn>
        </VCardTitle>

        <VCardText class="pa-5" v-if="parsedDJPDetail">
          <div class="mb-4">
            <h6 class="text-subtitle-2 font-weight-bold text-primary mb-1">Misi Jabatan:</h6>
            <div class="p-3 pa-3 rounded border text-body-2 bg-light mb-2">
              {{ parsedDJPDetail.misi_jabatan || '-' }}
            </div>
            <h6 class="text-subtitle-2 font-weight-bold text-primary mb-1">Penjelasan Misi:</h6>
            <div class="p-3 pa-3 rounded border text-body-2 bg-light">
              {{ parsedDJPDetail.penjelasan || '-' }}
            </div>
          </div>

          <div class="mb-4" v-if="parsedDJPDetail.tju_list && parsedDJPDetail.tju_list.length > 0">
            <h6 class="text-subtitle-2 font-weight-bold text-primary mb-2">Tanggung Jawab Utama (TJU) - {{ parsedDJPDetail.tju_list.length }} Butir:</h6>
            <VTable density="compact" class="border rounded">
              <thead>
                <tr style="background-color: rgba(var(--v-theme-on-surface), 0.04);">
                  <th>NO</th>
                  <th>TANGGUNG JAWAB UTAMA</th>
                  <th>OUTPUT</th>
                  <th>KPI</th>
                  <th>BOBOT</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="(tju, idx) in parsedDJPDetail.tju_list" :key="idx">
                  <td>{{ idx + 1 }}</td>
                  <td class="font-weight-medium">{{ tju.tanggung_jawab_utama }}</td>
                  <td>{{ tju.output }}</td>
                  <td>{{ tju.kpi }}</td>
                  <td>{{ tju.tingkat_kepentingan }}</td>
                </tr>
              </tbody>
            </VTable>
          </div>

          <div class="mb-4" v-if="parsedDJPDetail.kompetensi_list && parsedDJPDetail.kompetensi_list.length > 0">
            <h6 class="text-subtitle-2 font-weight-bold text-primary mb-2">Matriks Kompetensi (MCA) - {{ parsedDJPDetail.kompetensi_list.length }} Kompetensi:</h6>
            <VTable density="compact" class="border rounded">
              <thead>
                <tr style="background-color: rgba(var(--v-theme-on-surface), 0.04);">
                  <th>KODE</th>
                  <th>NAMA KOMPETENSI</th>
                  <th>KATEGORI</th>
                  <th class="text-center">STANDAR LEVEL</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="(c, idx) in parsedDJPDetail.kompetensi_list" :key="idx">
                  <td class="font-monospace text-primary font-weight-bold">{{ c.kode }}</td>
                  <td>{{ c.nama }}</td>
                  <td class="text-caption text-medium-emphasis">{{ c.kategori }}</td>
                  <td class="text-center font-weight-bold">Level {{ c.standar_level }}</td>
                </tr>
              </tbody>
            </VTable>
          </div>
        </VCardText>
      </VCard>
    </VDialog>

    <!-- Feedback Snackbar -->
    <VSnackbar
      v-model="snackbar"
      :color="snackbarColor"
      timeout="3000"
      location="top end"
    >
      {{ snackbarText }}
    </VSnackbar>
  </div>
</template>

<style scoped>
.djp-container {
  max-width: 100%;
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
