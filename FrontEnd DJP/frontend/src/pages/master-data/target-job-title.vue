<script setup lang="ts">
import { computed, reactive, ref } from 'vue'

interface JobTitleItem {
  id: number
  kode: string
  nama: string
  divisi: string
  level: string
  targetPoin: number
  status: 'Aktif' | 'Nonaktif'
}

const listData = ref<JobTitleItem[]>([
  {
    id: 1,
    kode: 'JT-01',
    nama: 'Evaluator SDM Pratama',
    divisi: 'Divisi SDM',
    level: 'Staff / Pelaksana',
    targetPoin: 1200,
    status: 'Aktif',
  },
  {
    id: 2,
    kode: 'JT-02',
    nama: 'Evaluator SDM Madya',
    divisi: 'Divisi SDM',
    level: 'Senior Staff',
    targetPoin: 1500,
    status: 'Aktif',
  },
  {
    id: 3,
    kode: 'JT-03',
    nama: 'Specialist HC Operations',
    divisi: 'Divisi SDM',
    level: 'Officer',
    targetPoin: 1800,
    status: 'Aktif',
  },
  {
    id: 4,
    kode: 'JT-04',
    nama: 'HC Business Partner',
    divisi: 'Divisi SDM',
    level: 'Supervisor',
    targetPoin: 2000,
    status: 'Aktif',
  },
])

const itemsPerPage = ref(10)
const searchQuery = ref('')
const currentPage = ref(1)

const isModalVisible = ref(false)
const isEditing = ref(false)
const editingId = ref<number | null>(null)
const deleteDialog = ref(false)
const itemToDelete = ref<JobTitleItem | null>(null)

const formData = reactive({
  kode: 'JT-05',
  nama: '',
  divisi: 'Divisi SDM',
  level: 'Staff / Pelaksana',
  targetPoin: 1200,
  status: 'Aktif' as 'Aktif' | 'Nonaktif',
})

const filteredList = computed(() => {
  return listData.value.filter(item => {
    if (searchQuery.value) {
      const q = searchQuery.value.toLowerCase()
      return item.kode.toLowerCase().includes(q)
        || item.nama.toLowerCase().includes(q)
        || item.divisi.toLowerCase().includes(q)
        || item.level.toLowerCase().includes(q)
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

const openAddModal = () => {
  isEditing.value = false
  editingId.value = null
  const nextNum = listData.value.length + 1
  formData.kode = nextNum < 10 ? `JT-0${nextNum}` : `JT-${nextNum}`
  formData.nama = ''
  formData.divisi = 'Divisi SDM'
  formData.level = 'Staff / Pelaksana'
  formData.targetPoin = 1200
  formData.status = 'Aktif'
  isModalVisible.value = true
}

const openEditModal = (item: JobTitleItem) => {
  isEditing.value = true
  editingId.value = item.id
  formData.kode = item.kode
  formData.nama = item.nama
  formData.divisi = item.divisi
  formData.level = item.level
  formData.targetPoin = item.targetPoin
  formData.status = item.status
  isModalVisible.value = true
}

const saveItem = () => {
  if (!formData.nama) return

  if (isEditing.value && editingId.value !== null) {
    const idx = listData.value.findIndex(i => i.id === editingId.value)
    if (idx !== -1) {
      listData.value[idx] = {
        ...listData.value[idx],
        kode: formData.kode,
        nama: formData.nama,
        divisi: formData.divisi,
        level: formData.level,
        targetPoin: Number(formData.targetPoin) || 0,
        status: formData.status,
      }
    }
  }
  else {
    const newId = listData.value.length > 0 ? Math.max(...listData.value.map(i => i.id)) + 1 : 1
    listData.value.push({
      id: newId,
      kode: formData.kode,
      nama: formData.nama,
      divisi: formData.divisi,
      level: formData.level,
      targetPoin: Number(formData.targetPoin) || 0,
      status: formData.status,
    })
  }

  isModalVisible.value = false
}

const openDeleteDialog = (item: JobTitleItem) => {
  itemToDelete.value = item
  deleteDialog.value = true
}

const confirmDelete = () => {
  if (itemToDelete.value) {
    listData.value = listData.value.filter(i => i.id !== itemToDelete.value?.id)
  }
  deleteDialog.value = false
  itemToDelete.value = null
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
            style="width: 44px; height: 44px; background-color: #E8F1F8;"
          >
            <VIcon
              icon="tabler-target"
              size="24"
              style="color: #005690;"
            />
          </div>
          <div>
            <h5 class="text-h6 font-weight-bold mb-0" style="color: #005690;">
              Master Target & Job Title
            </h5>
            <span class="text-body-2 text-medium-emphasis">
              Manajemen standar target tahunan, kelompok jabatan, dan kualifikasi DJP.
            </span>
          </div>
        </div>

        <div>
          <VChip
            size="small"
            variant="outlined"
            class="font-weight-medium px-3 text-caption"
            style="border-color: #CBD5E1; color: #005690;"
          >
            <VIcon
              start
              size="15"
              icon="tabler-database"
            />
            Master Data DJP
          </VChip>
        </div>
      </VCardText>
    </VCard>

    <!-- 👉 Table Container Card -->
    <VCard class="elevation-0 border" rounded="lg">
      <VCardText class="pb-3 pt-4 px-5">
        <div class="d-flex align-center justify-space-between flex-wrap gap-3">
          <div class="d-flex align-center flex-wrap gap-3">
            <div style="width: 75px;">
              <VSelect
                v-model="itemsPerPage"
                :items="[10, 25, 50, 100]"
                density="compact"
                variant="outlined"
                hide-details
              />
            </div>

            <div style="width: 260px;">
              <VTextField
                v-model="searchQuery"
                placeholder="Cari job title..."
                density="compact"
                variant="outlined"
                hide-details
                append-inner-icon="tabler-search"
                clearable
              />
            </div>
          </div>

          <VBtn
            prepend-icon="tabler-plus"
            class="text-capitalize font-weight-bold px-4"
            style="background-color: #005690; color: #fff;"
            @click="openAddModal"
          >
            Tambah Job Title
          </VBtn>
        </div>
      </VCardText>

      <VDivider />

      <VTable density="comfortable" class="text-no-wrap djp-table">
        <thead>
          <tr>
            <th class="text-caption font-weight-bold text-medium-emphasis" style="width: 60px;">NO</th>
            <th class="text-caption font-weight-bold text-medium-emphasis">KODE JABATAN</th>
            <th class="text-caption font-weight-bold text-medium-emphasis">NAMA JOB TITLE</th>
            <th class="text-caption font-weight-bold text-medium-emphasis">DIVISI</th>
            <th class="text-caption font-weight-bold text-medium-emphasis">LEVEL</th>
            <th class="text-caption font-weight-bold text-medium-emphasis">TARGET POIN TAHUNAN</th>
            <th class="text-caption font-weight-bold text-medium-emphasis text-center">STATUS</th>
            <th class="text-caption font-weight-bold text-medium-emphasis text-center" style="width: 100px;">AKSI</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="(item, index) in paginatedItems" :key="item.id" class="table-row-hover">
            <td class="text-body-2 text-medium-emphasis">
              {{ (currentPage - 1) * itemsPerPage + index + 1 }}.
            </td>
            <td class="text-body-2 font-weight-bold" style="color: #005690;">
              {{ item.kode }}
            </td>
            <td class="text-body-2 font-weight-medium text-high-emphasis">
              {{ item.nama }}
            </td>
            <td class="text-body-2 text-medium-emphasis">
              {{ item.divisi }}
            </td>
            <td>
              <VChip
                size="small"
                variant="flat"
                class="font-weight-medium"
                style="background-color: #E8F4FD; color: #007BB5;"
              >
                {{ item.level }}
              </VChip>
            </td>
            <td class="text-body-2 font-weight-bold">
              {{ item.targetPoin.toLocaleString() }} Poin
            </td>
            <td class="text-center">
              <VChip
                size="small"
                variant="flat"
                class="font-weight-medium"
                style="background-color: #E8F8ED; color: #28C76F;"
              >
                {{ item.status }}
              </VChip>
            </td>
            <td class="text-center">
              <div class="d-flex align-center justify-center gap-1">
                <IconBtn size="small" variant="text" color="info" @click="openEditModal(item)">
                  <VIcon size="18" icon="tabler-eye" />
                </IconBtn>
                <IconBtn size="small" variant="text" color="error" @click="openDeleteDialog(item)">
                  <VIcon size="18" icon="tabler-trash" />
                </IconBtn>
              </div>
            </td>
          </tr>
        </tbody>
      </VTable>

      <VDivider />

      <VCardText class="d-flex align-center justify-space-between pt-4 pb-4 px-5 flex-wrap gap-2">
        <span class="text-body-2 text-medium-emphasis">
          Showing {{ totalEntries === 0 ? 0 : (currentPage - 1) * itemsPerPage + 1 }} to {{ Math.min(currentPage * itemsPerPage, totalEntries) }} of {{ totalEntries }} entries
        </span>

        <div class="d-flex align-center gap-1">
          <VBtn size="small" variant="outlined" :disabled="currentPage === 1" @click="currentPage--">
            Previous
          </VBtn>
          <VBtn
            v-for="p in totalPages"
            :key="p"
            size="small"
            :variant="currentPage === p ? 'flat' : 'outlined'"
            :style="currentPage === p ? 'background-color: #005690; color: #fff;' : ''"
            @click="currentPage = p"
          >
            {{ p }}
          </VBtn>
          <VBtn size="small" variant="outlined" :disabled="currentPage >= totalPages" @click="currentPage++">
            Next
          </VBtn>
        </div>
      </VCardText>
    </VCard>

    <!-- Modal Form -->
    <VDialog v-model="isModalVisible" max-width="520" persistent>
      <VCard rounded="lg" class="pa-2">
        <VCardTitle class="d-flex align-center justify-space-between pt-4 px-5">
          <span class="text-h6 font-weight-bold" style="color: #005690; font-size: 16px;">
            {{ isEditing ? 'Ubah Data - Master Target & Job Title' : 'Tambah Data - Master Target & Job Title' }}
          </span>
          <IconBtn size="small" @click="isModalVisible = false">
            <VIcon icon="tabler-x" size="20" />
          </IconBtn>
        </VCardTitle>

        <VCardText class="px-5 pt-3">
          <VForm @submit.prevent="saveItem">
            <VRow>
              <VCol cols="12">
                <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">
                  Kode Jabatan *
                </label>
                <VTextField v-model="formData.kode" density="compact" variant="outlined" />
              </VCol>
              <VCol cols="12">
                <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">
                  Nama Job Title *
                </label>
                <VTextField v-model="formData.nama" density="compact" variant="outlined" placeholder="Contoh: Evaluator SDM Madya" />
              </VCol>
              <VCol cols="12">
                <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">
                  Divisi *
                </label>
                <VTextField v-model="formData.divisi" density="compact" variant="outlined" />
              </VCol>
              <VCol cols="6">
                <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">
                  Level *
                </label>
                <VSelect
                  v-model="formData.level"
                  :items="['Staff / Pelaksana', 'Senior Staff', 'Officer', 'Supervisor', 'Manager']"
                  density="compact"
                  variant="outlined"
                />
              </VCol>
              <VCol cols="6">
                <label class="text-body-2 font-weight-bold text-high-emphasis d-block mb-1">
                  Target Poin *
                </label>
                <VTextField v-model.number="formData.targetPoin" type="number" density="compact" variant="outlined" />
              </VCol>
            </VRow>
          </VForm>
        </VCardText>

        <VCardActions class="px-5 pb-4 pt-2 d-flex justify-end gap-3">
          <VBtn variant="tonal" color="secondary" class="px-5 rounded-lg text-capitalize" @click="isModalVisible = false">
            Batal
          </VBtn>
          <VBtn variant="flat" class="px-5 rounded-lg text-capitalize font-weight-bold" style="background-color: #005690; color: #fff;" @click="saveItem">
            Simpan Job Title
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- Confirm Delete -->
    <VDialog v-model="deleteDialog" max-width="400">
      <VCard rounded="lg" class="pa-4 text-center">
        <VIcon icon="tabler-alert-triangle" size="48" color="warning" class="mb-3 mx-auto" />
        <h4 class="text-h6 font-weight-bold mb-2">Hapus Job Title?</h4>
        <p class="text-body-2 text-medium-emphasis mb-4">
          Apakah Anda yakin ingin menghapus <strong>{{ itemToDelete?.kode }} - {{ itemToDelete?.nama }}</strong>?
        </p>
        <div class="d-flex justify-center gap-3">
          <VBtn variant="tonal" color="secondary" @click="deleteDialog = false">Batal</VBtn>
          <VBtn color="error" variant="flat" @click="confirmDelete">Ya, Hapus</VBtn>
        </div>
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
