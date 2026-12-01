<script setup lang="ts">
import { computed, ref } from 'vue'
import { useMcaWorkflow } from '@/composables/useMcaWorkflow'

const { pendingCount } = useMcaWorkflow()

interface PegawaiKinerja {
  id: number
  nama: string
  jobTitle: string
  targetPoin: string
  realisasiPoin: string
  persenCapaian: string
  slaCompliance: string
  status: 'Sesuai Target' | 'Perlu Perhatian'
}

const listData = ref<PegawaiKinerja[]>([
  {
    id: 1,
    nama: 'Budi Santoso',
    jobTitle: 'Evaluator SDM',
    targetPoin: '300 Poin',
    realisasiPoin: '285 Poin',
    persenCapaian: '95%',
    slaCompliance: '98.5% (Compliant)',
    status: 'Sesuai Target',
  },
  {
    id: 2,
    nama: 'Siti Rahma',
    jobTitle: 'Officer Layanan Kepegawaian',
    targetPoin: '240 Poin',
    realisasiPoin: '230 Poin',
    persenCapaian: '95.8%',
    slaCompliance: '98.0% (Compliant)',
    status: 'Sesuai Target',
  },
])

const categoryOptions = [
  'Semua Status / Kategori',
  'Sesuai Target',
  'Perlu Perhatian',
  'Evaluator SDM',
  'Officer Layanan Kepegawaian',
]

const itemsPerPage = ref(10)
const selectedCategory = ref('Semua Status / Kategori')
const searchQuery = ref('')
const currentPage = ref(1)

const filteredList = computed(() => {
  return listData.value.filter(item => {
    if (selectedCategory.value !== 'Semua Status / Kategori') {
      if (selectedCategory.value === 'Sesuai Target' || selectedCategory.value === 'Perlu Perhatian') {
        if (item.status !== selectedCategory.value) return false
      }
      else {
        if (item.jobTitle !== selectedCategory.value) return false
      }
    }

    if (searchQuery.value) {
      const q = searchQuery.value.toLowerCase()
      const match = item.nama.toLowerCase().includes(q)
        || item.jobTitle.toLowerCase().includes(q)
        || item.slaCompliance.toLowerCase().includes(q)

      if (!match) return false
    }

    return true
  })
})

const paginatedItems = computed(() => {
  const start = (currentPage.value - 1) * itemsPerPage.value
  return filteredList.value.slice(start, start + itemsPerPage.value)
})

const totalPages = computed(() => Math.ceil(filteredList.value.length / itemsPerPage.value) || 1)

// Export modal
const isExportModalOpen = ref(false)
const exportFormat = ref('Excel (.xlsx)')
const isExporting = ref(false)
const snackbar = ref(false)

const handleExport = () => {
  isExporting.value = true
  setTimeout(() => {
    isExporting.value = false
    isExportModalOpen.value = false
    snackbar.value = true
  }, 800)
}
</script>

<template>
  <div class="djp-container">
    <!-- 👉 Banner Card -->
    <VCard class="mb-5 elevation-0 border" rounded="lg">
      <VCardText class="d-flex align-center justify-space-between py-4 px-5 flex-wrap gap-4">
        <div class="d-flex align-center gap-x-4">
          <div
            class="d-flex align-center justify-center rounded-lg"
            style="width: 44px; height: 44px; background-color: rgba(0, 86, 144, 0.08);"
          >
            <VIcon
              icon="tabler-chart-bar"
              size="24"
              style="color: #005690;"
            />
          </div>
          <div>
            <h5 class="text-h6 font-weight-bold mb-0" style="color: #005690;">
              Monitoring Kinerja & SLA Layanan
            </h5>
            <span class="text-body-2 text-medium-emphasis">
              Pemantauan persentase capaian poin dan kepatuhan durasi SLA penanganan.
            </span>
          </div>
        </div>

        <div>
          <VChip
            size="small"
            variant="outlined"
            class="font-weight-medium px-3 text-caption"
            style="border-color: rgba(var(--v-border-color), 0.3); color: #005690;"
          >
            <VIcon
              start
              size="15"
              icon="tabler-chart-dots"
            />
            Monitoring SDM
          </VChip>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 4 Metric KPI Cards (Matches Screenshot 1) -->
    <VRow class="mb-5">
      <!-- Card 1: Total Target Poin -->
      <VCol cols="12" sm="6" md="3">
        <VCard class="elevation-0 border h-100" rounded="lg">
          <VCardText class="d-flex align-center justify-space-between pa-4">
            <div>
              <span class="text-caption font-weight-semibold text-medium-emphasis text-uppercase d-block mb-1">
                TOTAL TARGET POIN
              </span>
              <h4 class="text-h5 font-weight-bold mb-0 text-high-emphasis">
                1,250 Poin
              </h4>
            </div>
            <div
              class="d-flex align-center justify-center rounded-circle flex-shrink-0"
              style="width: 42px; height: 42px; background-color: rgba(0, 86, 144, 0.08);"
            >
              <VIcon icon="tabler-target" size="22" style="color: #005690;" />
            </div>
          </VCardText>
        </VCard>
      </VCol>

      <!-- Card 2: Realisasi Approved -->
      <VCol cols="12" sm="6" md="3">
        <VCard class="elevation-0 border h-100" rounded="lg">
          <VCardText class="d-flex align-center justify-space-between pa-4">
            <div>
              <span class="text-caption font-weight-semibold text-medium-emphasis text-uppercase d-block mb-1">
                REALISASI APPROVED
              </span>
              <h4 class="text-h5 font-weight-bold mb-0" style="color: #28C76F;">
                1,180 Poin (94%)
              </h4>
            </div>
            <div
              class="d-flex align-center justify-center rounded-circle flex-shrink-0"
              style="width: 42px; height: 42px; background-color: rgba(40, 199, 111, 0.12);"
            >
              <VIcon icon="tabler-circle-check" size="22" style="color: #28C76F;" />
            </div>
          </VCardText>
        </VCard>
      </VCol>

      <!-- Card 3: SLA Compliance Rate -->
      <VCol cols="12" sm="6" md="3">
        <VCard class="elevation-0 border h-100" rounded="lg">
          <VCardText class="d-flex align-center justify-space-between pa-4">
            <div>
              <span class="text-caption font-weight-semibold text-medium-emphasis text-uppercase d-block mb-1">
                SLA COMPLIANCE RATE
              </span>
              <h4 class="text-h5 font-weight-bold mb-0" style="color: #005690;">
                96.8%
              </h4>
            </div>
            <div
              class="d-flex align-center justify-center rounded-circle flex-shrink-0"
              style="width: 42px; height: 42px; background-color: rgba(0, 86, 144, 0.08);"
            >
              <VIcon icon="tabler-clock-check" size="22" style="color: #005690;" />
            </div>
          </VCardText>
        </VCard>
      </VCol>

      <!-- Card 4: Pending Approval (Dynamic from MCA state) -->
      <VCol cols="12" sm="6" md="3">
        <VCard class="elevation-0 border h-100" rounded="lg">
          <VCardText class="d-flex align-center justify-space-between pa-4">
            <div>
              <span class="text-caption font-weight-semibold text-medium-emphasis text-uppercase d-block mb-1">
                PENDING APPROVAL
              </span>
              <h4 class="text-h5 font-weight-bold mb-0" style="color: #FF9F43;">
                {{ pendingCount }} Berkas
              </h4>
            </div>
            <div
              class="d-flex align-center justify-center rounded-circle flex-shrink-0"
              style="width: 42px; height: 42px; background-color: rgba(255, 159, 67, 0.12);"
            >
              <VIcon icon="tabler-hourglass" size="22" style="color: #FF9F43;" />
            </div>
          </VCardText>
        </VCard>
      </VCol>
    </VRow>

    <!-- 👉 Table Container Card -->
    <VCard class="elevation-0 border" rounded="lg">
      <VCardText class="pb-3 pt-4 px-5">
        <div class="d-flex align-center justify-space-between flex-wrap gap-3">
          <div class="d-flex align-center flex-wrap gap-3">
            <!-- Entries per page -->
            <div style="width: 75px;">
              <VSelect
                v-model="itemsPerPage"
                :items="[10, 25, 50]"
                density="compact"
                variant="outlined"
                hide-details
              />
            </div>

            <!-- Filter Category / Status -->
            <div style="width: 230px;">
              <VSelect
                v-model="selectedCategory"
                :items="categoryOptions"
                density="compact"
                variant="outlined"
                hide-details
              />
            </div>

            <!-- Search input -->
            <div style="width: 270px;">
              <VTextField
                v-model="searchQuery"
                placeholder="Cari data..."
                density="compact"
                variant="outlined"
                hide-details
                append-inner-icon="tabler-search"
                clearable
              />
            </div>
          </div>

          <!-- Export Button -->
          <VBtn
            prepend-icon="tabler-plus"
            class="text-capitalize font-weight-bold px-4"
            style="background-color: #005690; color: #fff;"
            @click="isExportModalOpen = true"
          >
            Export Laporan
          </VBtn>
        </div>
      </VCardText>

      <VDivider />

      <!-- Data Table -->
      <VTable density="comfortable" class="text-no-wrap djp-table">
        <thead>
          <tr>
            <th class="text-caption font-weight-bold text-medium-emphasis" style="width: 60px;">
              NO
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              NAMA PEGAWAI
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              JOB TITLE
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              TARGET POIN
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              REALISASI POIN
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              % CAPAIAN
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              SLA COMPLIANCE
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis text-center">
              STATUS
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis text-center" style="width: 80px;">
              AKSI
            </th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="(item, index) in paginatedItems"
            :key="item.id"
            class="table-row-hover"
          >
            <td class="text-body-2 text-medium-emphasis">
              {{ (currentPage - 1) * itemsPerPage + index + 1 }}.
            </td>
            <td class="text-body-2 font-weight-bold text-high-emphasis">
              {{ item.nama }}
            </td>
            <td class="text-body-2 text-medium-emphasis">
              {{ item.jobTitle }}
            </td>
            <td class="text-body-2 text-medium-emphasis">
              {{ item.targetPoin }}
            </td>
            <td class="text-body-2 font-weight-bold" style="color: #28C76F;">
              {{ item.realisasiPoin }}
            </td>
            <td class="text-body-2 font-weight-medium text-high-emphasis">
              {{ item.persenCapaian }}
            </td>
            <td class="text-body-2 font-weight-medium" style="color: #005690;">
              {{ item.slaCompliance }}
            </td>
            <td class="text-center">
              <VChip
                size="small"
                variant="flat"
                class="font-weight-medium"
                :style="item.status === 'Sesuai Target'
                  ? 'background-color: rgba(40, 199, 111, 0.14); color: #28C76F;'
                  : 'background-color: rgba(255, 159, 67, 0.14); color: #FF9F43;'"
              >
                {{ item.status }}
              </VChip>
            </td>
            <td class="text-center">
              <IconBtn
                size="small"
                variant="text"
                color="primary"
              >
                <VIcon size="18" icon="tabler-chart-bar" />
              </IconBtn>
            </td>
          </tr>

          <tr v-if="paginatedItems.length === 0">
            <td colspan="9" class="text-center py-6 text-medium-emphasis">
              Tidak ada data monitoring kinerja.
            </td>
          </tr>
        </tbody>
      </VTable>

      <VDivider />

      <!-- Footer Pagination -->
      <VCardText class="py-3 px-5 d-flex align-center justify-space-between flex-wrap gap-2">
        <span class="text-caption text-medium-emphasis">
          Showing {{ filteredList.length > 0 ? (currentPage - 1) * itemsPerPage + 1 : 0 }} to
          {{ Math.min(currentPage * itemsPerPage, filteredList.length) }} of {{ filteredList.length }} entries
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

    <!-- 👉 Export Laporan Modal -->
    <VDialog v-model="isExportModalOpen" max-width="450">
      <VCard rounded="lg" class="pa-4">
        <VCardTitle class="px-0 pt-0 pb-2 d-flex justify-space-between align-center">
          <span class="text-h6 font-weight-bold" style="color: #005690;">
            Export Laporan Kinerja & SLA
          </span>
          <IconBtn size="small" @click="isExportModalOpen = false">
            <VIcon icon="tabler-x" size="20" />
          </IconBtn>
        </VCardTitle>

        <VCardText class="px-0 py-3">
          <p class="text-body-2 text-medium-emphasis mb-3">
            Pilih format dokumen laporan rekapitulasi kinerja & kepatuhan SLA layanan SDM:
          </p>
          <VRadioGroup v-model="exportFormat">
            <VRadio label="Format Excel Spreadsheet (.xlsx)" value="Excel (.xlsx)" />
            <VRadio label="Format Portable Document Format (.pdf)" value="PDF (.pdf)" />
            <VRadio label="Format Comma Separated Values (.csv)" value="CSV (.csv)" />
          </VRadioGroup>
        </VCardText>

        <VCardActions class="px-0 pb-0 d-flex justify-end gap-2">
          <VBtn variant="tonal" color="secondary" @click="isExportModalOpen = false">
            Batal
          </VBtn>
          <VBtn
            :loading="isExporting"
            class="text-capitalize font-weight-bold px-4"
            style="background-color: #005690; color: #fff;"
            @click="handleExport"
          >
            Download Laporan
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <VSnackbar v-model="snackbar" color="success" timeout="2500" location="top end">
      Laporan Kinerja & SLA berhasil diunduh.
    </VSnackbar>
  </div>
</template>

<style scoped>
.djp-container {
  max-width: 100%;
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
