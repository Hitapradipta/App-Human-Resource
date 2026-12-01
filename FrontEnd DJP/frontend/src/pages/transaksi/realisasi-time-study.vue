<script setup lang="ts">
import { computed, reactive, ref } from 'vue'
import { useMcaWorkflow, type McaItem } from '@/composables/useMcaWorkflow'

const { mcaList, addRequest } = useMcaWorkflow()

const categoryOptions = [
  'Semua Status / Kategori',
  'Approved',
  'Pending Checker (SME)',
  'Pending Approver (Kadiv)',
  'On-Time',
  'Overdue',
]

const itemsPerPage = ref(10)
const selectedCategory = ref('Semua Status / Kategori')
const searchQuery = ref('')
const currentPage = ref(1)

// Modals
const isDetailModalOpen = ref(false)
const selectedDetail = ref<McaItem | null>(null)

const isInputModalOpen = ref(false)
const inputForm = reactive({
  pemohonNama: 'Andi Pratama',
  pemohonNip: '199302',
  subAktivitas: 'Penyusunan Surat Keterangan Kerja',
  vol: '3 Surat',
  durasi: '2.5 Jam',
  poin: 3.0,
})

const filteredList = computed(() => {
  return mcaList.value.filter(item => {
    if (selectedCategory.value !== 'Semua Status / Kategori') {
      if (selectedCategory.value === 'On-Time' || selectedCategory.value === 'Overdue') {
        if (item.statusSla !== selectedCategory.value) return false
      }
      else if (item.workflowStatus !== selectedCategory.value) {
        return false
      }
    }

    if (searchQuery.value) {
      const q = searchQuery.value.toLowerCase()
      const match = item.nomorRegistrasi.toLowerCase().includes(q)
        || item.pemohonNama.toLowerCase().includes(q)
        || item.pemohonNip.toLowerCase().includes(q)
        || item.subAktivitas.toLowerCase().includes(q)
        || item.workflowStatus.toLowerCase().includes(q)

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

const openDetailModal = (item: McaItem) => {
  selectedDetail.value = item
  isDetailModalOpen.value = true
}

const openInputModal = () => {
  inputForm.pemohonNama = 'Budi Santoso'
  inputForm.pemohonNip = '198812'
  inputForm.subAktivitas = 'Verifikasi Berkas Kenaikan Pangkat'
  inputForm.vol = '2 Berkas'
  inputForm.durasi = '3.0 Jam'
  inputForm.poin = 3.5
  isInputModalOpen.value = true
}

const handleSaveInput = () => {
  const newReg = `REQ-202608-0${mcaList.value.length + 1}`
  const now = new Date()
  const dateStr = `${now.getDate()} Aug ${now.getFullYear()}`

  addRequest({
    nomorRegistrasi: newReg,
    pemohonNama: inputForm.pemohonNama,
    pemohonNip: inputForm.pemohonNip,
    subAktivitas: inputForm.subAktivitas,
    tglPengajuan: dateStr,
    durasi: inputForm.durasi,
    poin: Number(inputForm.poin) || 1.0,
    vol: inputForm.vol,
    statusSla: 'On-Time',
    workflowStatus: 'Pending Checker (SME)',
    statusSelesai: 'Dalam Proses',
  })

  isInputModalOpen.value = false
}
</script>

<template>
  <div class="djp-container">
    <!-- 👉 Banner / Header Card -->
    <VCard class="mb-5 elevation-0 border" rounded="lg">
      <VCardText class="d-flex align-center justify-space-between py-4 px-5 flex-wrap gap-4">
        <div class="d-flex align-center gap-x-4">
          <div
            class="d-flex align-center justify-center rounded-lg"
            style="width: 44px; height: 44px; background-color: rgba(0, 86, 144, 0.08);"
          >
            <VIcon
              icon="tabler-edit"
              size="24"
              style="color: #005690;"
            />
          </div>
          <div>
            <h5 class="text-h6 font-weight-bold mb-0" style="color: #005690;">
              Input Nilai Realisasi & Time Study
            </h5>
            <span class="text-body-2 text-medium-emphasis">
              Pencatatan realisasi transaksi layanan harian, volume output, dan durasi kerja.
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
              icon="tabler-check"
            />
            Transaksi DJP
          </VChip>
        </div>
      </VCardText>
    </VCard>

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

          <!-- Add Button -->
          <VBtn
            prepend-icon="tabler-plus"
            class="text-capitalize font-weight-bold px-4"
            style="background-color: #005690; color: #fff;"
            @click="openInputModal"
          >
            Input Realisasi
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
              NO. REGISTRASI
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              PEMOHON (NIP)
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              SUB-AKTIVITAS
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              DURASI TIME STUDY
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis">
              POIN REALISASI
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis text-center">
              STATUS SLA
            </th>
            <th class="text-caption font-weight-bold text-medium-emphasis text-center">
              STATUS MCA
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
            <td class="text-body-2 font-weight-bold" style="color: #005690;">
              {{ item.nomorRegistrasi }}
            </td>
            <td class="text-body-2 font-weight-medium text-high-emphasis">
              {{ item.pemohonNama }} <span class="text-medium-emphasis">(NIP: {{ item.pemohonNip }})</span>
            </td>
            <td class="text-body-2 text-high-emphasis">
              {{ item.subAktivitas }}
            </td>
            <td class="text-body-2 text-medium-emphasis">
              <VIcon icon="tabler-clock" size="16" class="me-1 text-medium-emphasis" />
              {{ item.durasi }}
            </td>
            <td class="text-body-2 font-weight-bold" style="color: #005690;">
              {{ item.poin.toFixed(1) }} Poin
            </td>
            <td class="text-center">
              <VChip
                size="small"
                variant="flat"
                class="font-weight-medium"
                :style="item.statusSla === 'On-Time'
                  ? 'background-color: rgba(40, 199, 111, 0.14); color: #28C76F;'
                  : 'background-color: rgba(234, 84, 85, 0.14); color: #EA5455;'"
              >
                {{ item.statusSla }}
              </VChip>
            </td>
            <td class="text-center">
              <VChip
                size="small"
                variant="flat"
                class="font-weight-medium"
                :style="item.workflowStatus === 'Approved'
                  ? 'background-color: rgba(40, 199, 111, 0.14); color: #28C76F;'
                  : item.workflowStatus.startsWith('Pending')
                    ? 'background-color: rgba(255, 159, 67, 0.14); color: #FF9F43;'
                    : item.workflowStatus === 'Rejected'
                      ? 'background-color: rgba(234, 84, 85, 0.14); color: #EA5455;'
                      : 'background-color: rgba(0, 86, 144, 0.14); color: #005690;'"
              >
                {{ item.workflowStatus }}
              </VChip>
            </td>
            <td class="text-center">
              <IconBtn
                size="small"
                variant="text"
                color="primary"
                @click="openDetailModal(item)"
              >
                <VIcon size="18" icon="tabler-eye" />
              </IconBtn>
            </td>
          </tr>

          <tr v-if="paginatedItems.length === 0">
            <td colspan="9" class="text-center py-6 text-medium-emphasis">
              Tidak ada data realisasi time study.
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

    <!-- 👉 Modal Rincian Detail Data (Matches Reference Image 5) -->
    <VDialog
      v-model="isDetailModalOpen"
      max-width="480"
      persistent
    >
      <VCard rounded="lg" class="pa-0">
        <!-- Header -->
        <VCardTitle class="d-flex align-center justify-space-between pt-4 px-5 pb-2">
          <span class="text-h6 font-weight-bold text-high-emphasis">
            Rincian Detail Data
          </span>
          <IconBtn size="small" @click="isDetailModalOpen = false">
            <VIcon icon="tabler-x" size="20" />
          </IconBtn>
        </VCardTitle>

        <VCardText class="px-5 pt-3 pb-3">
          <div class="d-flex flex-column gap-3">
            <div class="d-flex justify-space-between border-b pb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis text-uppercase">ID</span>
              <span class="text-body-2 font-weight-medium text-high-emphasis">{{ selectedDetail?.id }}</span>
            </div>
            <div class="d-flex justify-space-between border-b pb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis text-uppercase">NOREG</span>
              <span class="text-body-2 font-weight-bold" style="color: #005690;">{{ selectedDetail?.nomorRegistrasi }}</span>
            </div>
            <div class="d-flex justify-space-between border-b pb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis text-uppercase">PEMOHON:</span>
              <span class="text-body-2 font-weight-medium text-high-emphasis">{{ selectedDetail?.pemohonNama }} (NIP: {{ selectedDetail?.pemohonNip }})</span>
            </div>
            <div class="d-flex justify-space-between border-b pb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis text-uppercase">SUBAKTIVITAS:</span>
              <span class="text-body-2 font-weight-medium text-high-emphasis text-end" style="max-width: 65%;">{{ selectedDetail?.subAktivitas }}</span>
            </div>
            <div class="d-flex justify-space-between border-b pb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis text-uppercase">VOL:</span>
              <span class="text-body-2 font-weight-medium text-high-emphasis">{{ selectedDetail?.vol }}</span>
            </div>
            <div class="d-flex justify-space-between border-b pb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis text-uppercase">DURASI:</span>
              <span class="text-body-2 font-weight-medium text-high-emphasis">{{ selectedDetail?.durasi }}</span>
            </div>
            <div class="d-flex justify-space-between border-b pb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis text-uppercase">TOTALPOIN:</span>
              <span class="text-body-2 font-weight-bold" style="color: #005690;">{{ selectedDetail?.poin.toFixed(1) }} Poin</span>
            </div>
            <div class="d-flex justify-space-between border-b pb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis text-uppercase">STATUSSLA:</span>
              <span class="text-body-2 font-weight-medium text-success">{{ selectedDetail?.statusSla }}</span>
            </div>
            <div class="d-flex justify-space-between border-b pb-2">
              <span class="text-caption font-weight-bold text-medium-emphasis text-uppercase">STATUSMCA:</span>
              <span class="text-body-2 font-weight-medium text-high-emphasis">{{ selectedDetail?.workflowStatus }}</span>
            </div>
            <div class="d-flex justify-space-between pb-1">
              <span class="text-caption font-weight-bold text-medium-emphasis text-uppercase">STATUS:</span>
              <span class="text-body-2 font-weight-medium text-high-emphasis">{{ selectedDetail?.statusSelesai }}</span>
            </div>
          </div>
        </VCardText>

        <!-- Footer Button -->
        <VCardActions class="px-5 pb-5 pt-2 d-flex justify-end">
          <VBtn
            variant="tonal"
            color="secondary"
            class="text-capitalize px-6"
            @click="isDetailModalOpen = false"
          >
            Tutup
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- 👉 Modal Form Input Realisasi Baru -->
    <VDialog
      v-model="isInputModalOpen"
      max-width="520"
      persistent
    >
      <VCard rounded="lg" class="pa-0">
        <VCardTitle class="d-flex align-center justify-space-between pt-4 px-5 pb-2">
          <span class="text-h6 font-weight-bold" style="color: #005690;">
            Input Realisasi Transaksi DJP
          </span>
          <IconBtn size="small" @click="isInputModalOpen = false">
            <VIcon icon="tabler-x" size="20" />
          </IconBtn>
        </VCardTitle>

        <VCardText class="px-5 pt-3 pb-3">
          <VRow>
            <VCol cols="12">
              <label class="text-caption font-weight-semibold d-block mb-1">Nama Pemohon (Pegawai) *</label>
              <VTextField
                v-model="inputForm.pemohonNama"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>
            <VCol cols="12">
              <label class="text-caption font-weight-semibold d-block mb-1">NIP Pegawai *</label>
              <VTextField
                v-model="inputForm.pemohonNip"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>
            <VCol cols="12">
              <label class="text-caption font-weight-semibold d-block mb-1">Sub-Aktivitas Layanan *</label>
              <VTextField
                v-model="inputForm.subAktivitas"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>
            <VCol cols="6">
              <label class="text-caption font-weight-semibold d-block mb-1">Volume Output *</label>
              <VTextField
                v-model="inputForm.vol"
                placeholder="misal: 3 Dokumen"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>
            <VCol cols="6">
              <label class="text-caption font-weight-semibold d-block mb-1">Durasi Time Study *</label>
              <VTextField
                v-model="inputForm.durasi"
                placeholder="misal: 2.5 Jam"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>
            <VCol cols="12">
              <label class="text-caption font-weight-semibold d-block mb-1">Poin Realisasi *</label>
              <VTextField
                v-model.number="inputForm.poin"
                type="number"
                step="0.5"
                density="compact"
                variant="outlined"
                hide-details
              />
            </VCol>
          </VRow>
        </VCardText>

        <VCardActions class="px-5 pb-5 pt-2 d-flex justify-end gap-2">
          <VBtn
            variant="tonal"
            color="secondary"
            class="text-capitalize px-4"
            @click="isInputModalOpen = false"
          >
            Batal
          </VBtn>
          <VBtn
            class="text-capitalize px-4 font-weight-bold"
            style="background-color: #005690; color: #fff;"
            @click="handleSaveInput"
          >
            Kirim Pengajuan (Maker)
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>
  </div>
</template>

<style scoped>
.djp-container {
  max-width: 100%;
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
