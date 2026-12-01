<script setup lang="ts">
import { computed, reactive, ref } from 'vue'

interface AssignmentItem {
  id: number
  nip: string
  nama: string
  jabatan: string
  tjuCount: number
  daftarTju: string[]
  totalPoin: number
  statusDokumen: 'Approved' | 'In Review' | 'Draft'
  tahun: string
}

const listData = ref<AssignmentItem[]>([
  {
    id: 1,
    nip: '2021001',
    nama: 'Budi Santoso',
    jabatan: 'Evaluator SDM Madya',
    tjuCount: 4,
    daftarTju: ['Pengelolaan Administrasi Pegawai', 'Time Study', 'Monitoring Kinerja', 'Penyusunan Laporan'],
    totalPoin: 1500,
    statusDokumen: 'Approved',
    tahun: '2026',
  },
  {
    id: 2,
    nip: '2021002',
    nama: 'Siti Rahmawati',
    jabatan: 'Evaluator SDM Pratama',
    tjuCount: 3,
    daftarTju: ['Pelayanan Administrasi Operasional', 'Pengelolaan Administrasi Pegawai'],
    totalPoin: 1200,
    statusDokumen: 'Draft',
    tahun: '2026',
  },
  {
    id: 3,
    nip: '2022015',
    nama: 'Ahmad Fauzi',
    jabatan: 'Specialist HC Operations',
    tjuCount: 5,
    daftarTju: ['Monitoring Kinerja', 'Time Study', 'Analisis Beban Kerja', 'Penyusunan Laporan'],
    totalPoin: 1800,
    statusDokumen: 'In Review',
    tahun: '2026',
  },
])

const itemsPerPage = ref(10)
const searchQuery = ref('')
const currentPage = ref(1)

const isModalVisible = ref(false)
const formData = reactive({
  nip: '',
  nama: '',
  jabatan: 'Evaluator SDM Madya',
  tjuSelected: [] as string[],
  tahun: '2026',
})

const tjuOptions = [
  'Pengelolaan Administrasi Pegawai',
  'Monitoring Kinerja',
  'Time Study',
  'Penyusunan Laporan',
  'Pelayanan Administrasi Operasional',
]

const filteredList = computed(() => {
  return listData.value.filter(item => {
    if (searchQuery.value) {
      const q = searchQuery.value.toLowerCase()
      return item.nip.toLowerCase().includes(q)
        || item.nama.toLowerCase().includes(q)
        || item.jabatan.toLowerCase().includes(q)
        || item.statusDokumen.toLowerCase().includes(q)
    }
    return true
  })
})

const totalEntries = computed(() => filteredList.value.length)
const totalPages = computed(() => Math.ceil(totalEntries.value / itemsPerPage.value) || 1)

const paginatedItems = computed(() => {
  const start = (currentPage.value - 1) * itemsPerPage.value
  return filteredList.value.slice(start, start + itemsPerPage.value)
})

const getStatusBadge = (status: string) => {
  if (status === 'Approved') return { bg: '#E8F8ED', color: '#28C76F' }
  if (status === 'In Review') return { bg: '#FFF7E6', color: '#FA8C16' }
  return { bg: '#F5F5F5', color: '#8C8C8C' }
}

const openAddModal = () => {
  formData.nip = `2024${Math.floor(100 + Math.random() * 900)}`
  formData.nama = ''
  formData.jabatan = 'Evaluator SDM Madya'
  formData.tjuSelected = ['Pengelolaan Administrasi Pegawai', 'Monitoring Kinerja']
  formData.tahun = '2026'
  isModalVisible.value = true
}

const saveItem = () => {
  if (!formData.nama) return

  listData.value.unshift({
    id: Date.now(),
    nip: formData.nip,
    nama: formData.nama,
    jabatan: formData.jabatan,
    tjuCount: formData.tjuSelected.length,
    daftarTju: [...formData.tjuSelected],
    totalPoin: formData.tjuSelected.length * 350,
    statusDokumen: 'Draft',
    tahun: formData.tahun,
  })

  isModalVisible.value = false
}
</script>

<template>
  <div class="djp-container">
    <VCard class="mb-5 elevation-0 border" rounded="lg">
      <VCardText class="d-flex align-center justify-space-between py-4 px-5 flex-wrap gap-4">
        <div class="d-flex align-center gap-x-4">
          <div class="d-flex align-center justify-center rounded-lg" style="width: 44px; height: 44px; background-color: #E8F1F8;">
            <VIcon icon="tabler-user-check" size="24" style="color: #005690;" />
          </div>
          <div>
            <h5 class="text-h6 font-weight-bold mb-0" style="color: #005690;">
              Assignment TJU Pegawai
            </h5>
            <span class="text-body-2 text-medium-emphasis">
              Penetapan dan pembagian Tanggung Jawab Utama kepada pegawai unit SDM.
            </span>
          </div>
        </div>

        <div>
          <VChip size="small" variant="outlined" class="font-weight-medium px-3 text-caption" style="border-color: #CBD5E1; color: #005690;">
            <VIcon start size="15" icon="tabler-file-invoice" />
            Transaksi DJP
          </VChip>
        </div>
      </VCardText>
    </VCard>

    <VCard class="elevation-0 border" rounded="lg">
      <VCardText class="pb-3 pt-4 px-5">
        <div class="d-flex align-center justify-space-between flex-wrap gap-3">
          <div class="d-flex align-center flex-wrap gap-3">
            <div style="width: 75px;">
              <VSelect v-model="itemsPerPage" :items="[10, 25, 50]" density="compact" variant="outlined" hide-details />
            </div>
            <div style="width: 260px;">
              <VTextField v-model="searchQuery" placeholder="Cari nama / NIP..." density="compact" variant="outlined" hide-details append-inner-icon="tabler-search" clearable />
            </div>
          </div>

          <VBtn prepend-icon="tabler-plus" class="text-capitalize font-weight-bold px-4" style="background-color: #005690; color: #fff;" @click="openAddModal">
            Assign TJU Baru
          </VBtn>
        </div>
      </VCardText>

      <VDivider />

      <VTable density="comfortable" class="text-no-wrap djp-table">
        <thead>
          <tr>
            <th class="text-caption font-weight-bold text-medium-emphasis" style="width: 60px;">NO</th>
            <th class="text-caption font-weight-bold text-medium-emphasis">NIP</th>
            <th class="text-caption font-weight-bold text-medium-emphasis">NAMA PEGAWAI</th>
            <th class="text-caption font-weight-bold text-medium-emphasis">JABATAN</th>
            <th class="text-caption font-weight-bold text-medium-emphasis">TJU DIASSIGN</th>
            <th class="text-caption font-weight-bold text-medium-emphasis">TARGET POIN</th>
            <th class="text-caption font-weight-bold text-medium-emphasis text-center">STATUS DOKUMEN</th>
            <th class="text-caption font-weight-bold text-medium-emphasis text-center" style="width: 80px;">AKSI</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="(item, index) in paginatedItems" :key="item.id" class="table-row-hover">
            <td class="text-body-2 text-medium-emphasis">{{ index + 1 }}.</td>
            <td class="text-body-2 font-weight-bold" style="color: #005690;">{{ item.nip }}</td>
            <td class="text-body-2 font-weight-medium text-high-emphasis">{{ item.nama }}</td>
            <td class="text-body-2 text-medium-emphasis">{{ item.jabatan }}</td>
            <td>
              <VChip size="small" variant="flat" class="font-weight-medium" style="background-color: #E8F4FD; color: #007BB5;">
                {{ item.tjuCount }} TJU Ditetapkan
              </VChip>
            </td>
            <td class="text-body-2 font-weight-bold">{{ item.totalPoin.toLocaleString() }} Poin</td>
            <td class="text-center">
              <VChip size="small" variant="flat" class="font-weight-medium" :style="{ backgroundColor: getStatusBadge(item.statusDokumen).bg, color: getStatusBadge(item.statusDokumen).color }">
                {{ item.statusDokumen }}
              </VChip>
            </td>
            <td class="text-center">
              <IconBtn size="small" variant="text" color="info">
                <VIcon size="18" icon="tabler-eye" />
              </IconBtn>
            </td>
          </tr>
        </tbody>
      </VTable>

      <VDivider />

      <VCardText class="d-flex align-center justify-space-between pt-4 pb-4 px-5">
        <span class="text-body-2 text-medium-emphasis">Showing {{ totalEntries }} entries</span>
        <div class="d-flex gap-1">
          <VBtn size="small" variant="outlined" :disabled="currentPage === 1" @click="currentPage--">Previous</VBtn>
          <VBtn size="small" variant="flat" style="background-color: #005690; color: #fff;">1</VBtn>
          <VBtn size="small" variant="outlined" :disabled="currentPage >= totalPages" @click="currentPage++">Next</VBtn>
        </div>
      </VCardText>
    </VCard>

    <VDialog v-model="isModalVisible" max-width="540" persistent>
      <VCard rounded="lg" class="pa-2">
        <VCardTitle class="d-flex align-center justify-space-between pt-4 px-5">
          <span class="text-h6 font-weight-bold" style="color: #005690; font-size: 16px;">
            Penetapan Assignment TJU Pegawai
          </span>
          <IconBtn size="small" @click="isModalVisible = false"><VIcon icon="tabler-x" size="20" /></IconBtn>
        </VCardTitle>
        <VCardText class="px-5 pt-3">
          <VRow>
            <VCol cols="12">
              <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">NIP Pegawai *</label>
              <VTextField v-model="formData.nip" density="compact" variant="outlined" />
            </VCol>
            <VCol cols="12">
              <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">Nama Pegawai *</label>
              <VTextField v-model="formData.nama" placeholder="Nama Lengkap Pegawai" density="compact" variant="outlined" />
            </VCol>
            <VCol cols="12">
              <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">Jabatan *</label>
              <VSelect v-model="formData.jabatan" :items="['Evaluator SDM Pratama', 'Evaluator SDM Madya', 'Specialist HC Operations']" density="compact" variant="outlined" />
            </VCol>
            <VCol cols="12">
              <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">Pilih TJU Yang Di-assign *</label>
              <VSelect v-model="formData.tjuSelected" :items="tjuOptions" multiple chips closable-chips density="compact" variant="outlined" />
            </VCol>
          </VRow>
        </VCardText>
        <VCardActions class="px-5 pb-4 pt-2 d-flex justify-end gap-3">
          <VBtn variant="tonal" color="secondary" @click="isModalVisible = false">Batal</VBtn>
          <VBtn variant="flat" style="background-color: #005690; color: #fff;" @click="saveItem">Simpan Assignment</VBtn>
        </VCardActions>
      </VCard>
    </VDialog>
  </div>
</template>

<style scoped>
.djp-container { max-width: 100%; }
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
