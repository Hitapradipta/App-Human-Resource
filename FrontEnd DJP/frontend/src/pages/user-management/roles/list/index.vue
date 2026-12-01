<!-- <script setup lang="ts">
import AddNewRoleDrawer from '@/views/user-management/roles/AddNewData.vue'
import type { DataProperties } from '@/views/user-management/roles/types'
import { paginationMeta } from '@api-utils/paginationMeta'
import { VDataTableServer } from 'vuetify/labs/VDataTable'


const searchQuery = ref('')
const resData = ref<any>([])
const totalData = ref(0)
const idDelete = ref(0)
const detailData = ref<DataProperties>()

const itemsPerPage = ref(10)
const page = ref(1)
const sortBy = ref('id')
const orderBy = ref('ASC')

const isSnackbarVisible = ref(false)
const snackBarText = ref('')
const snackBarColour = ref('')

const updateOptions = (options: any) => {
  page.value = options.page

  if (options.sortBy[0]?.key)
    sortBy.value = options.sortBy[0]?.key
  else
    sortBy.value = 'id'

  if (options.sortBy[0]?.order)
    orderBy.value = options.sortBy[0]?.order.toUpperCase()
  else
    orderBy.value = 'ASC'
}

const headers = [
  { title: 'No', key: 'index', sortable: false },
  { title: 'Nama Role', key: 'role_name' },
  { title: 'Actions', key: 'actions', sortable: false },
]

const fetchRole = async () => {
  await $api(`/admin/master/alluserroles?limit=${itemsPerPage.value}&page=${page.value}&sortBy=${sortBy.value}&orderBy=${orderBy.value}&term=${searchQuery.value}`, {
    method: 'GET',
    headers: {
      Authorization: `Bearer ${localStorage.getItem('token')}`,
    },
    onResponse({ response }: any) {
      if (response._data.statusCode === 200) {
        resData.value = response._data.data.data.map(
          (items: any, index: number) => ({
            ...items,
            index: (page.value - 1) * itemsPerPage.value + index + 1,
          }))
      }
      totalData.value = response._data.data.totalItems
    },

    onResponseError({ response }) {
      console.log(response)
    },
  })
}

const isAddNewRoleDrawerVisible = ref(false)
const isConfirtableralogOpen = ref(false)

const addData = () => {
  detailData.value = {
    id_roles: '',
    role_name: '',
    description: '',
    status: '',
  }
  isAddNewRoleDrawerVisible.value = true
}

const submitProcess = async (dataDetail: any) => {
  const formData = new FormData() // Create a new FormData object

  for (const key in dataDetail) {
    if (Object.hasOwnProperty.call(dataDetail, key))
      formData.append(key, dataDetail[key])
  }

  const idRoles = (dataDetail.id_roles !== null && dataDetail.id_roles !== undefined) ? dataDetail.id_roles : ''

  console.log(idRoles)
  if (idRoles === '' || Number(idRoles) === 0) {
    try {
      await $api('admin/master/createuserroles', {
        method: 'POST',
        body: formData,
        onResponse(response) {
          console.log(response)
          snackBarText.value = 'Success, Add new data!'
          snackBarColour.value = 'primary'
          isSnackbarVisible.value = true
        },
        onResponseError({ response }) {
          console.log(response)
          snackBarText.value = 'Error, Please check your input & connection!'
          snackBarColour.value = 'error'
          isSnackbarVisible.value = true
        },
      })
    }
    catch (err) {
      console.error(err)
      snackBarText.value = 'Error, Please check your connection!'
      snackBarColour.value = 'error'
      isSnackbarVisible.value = true

      return false
    }
  }
  else {
    try {
      await $api(`admin/master/updateuserroles/${idRoles}`, {
        method: 'POST',
        body: formData,
        onResponse(response) {
          console.log(response)
          snackBarText.value = 'Success, Update your data!'
          snackBarColour.value = 'primary'
          isSnackbarVisible.value = true
        },
        onResponseError({ response }) {
          console.log(response)
          snackBarText.value = 'Error, Please check your connection!'
          snackBarColour.value = 'error'
          isSnackbarVisible.value = true
        },
      })
    }
    catch (err) {
      console.error(err)
      snackBarText.value = 'Error, Please check your connection'
      snackBarColour.value = 'error'
      isSnackbarVisible.value = true

      return false
    }
  }

  fetchRole()
}

const selectData = async (id: number) => {
  const res = await $api(`admin/master/getdetailuserroles/${id}`, {
    method: 'GET',
    onResponseError({ response }) {
      console.log(response)
    },
  })

  detailData.value = res.data
}

const updateDeleteData = (id: number) => {
  idDelete.value = id
}

const deleteData = async (confirm: boolean) => {
  const id = idDelete.value

  if (confirm) {
    const formData = new FormData() 

    formData.append('status', '0') 

    try {
      await $api(`admin/master/deleteuserroles/${id}`, {
        method: 'POST',
        body: formData, // Use formData as the body
        onResponseError({ response }) {
          console.log(response)
        },
      })
    }
    catch (error) {
      console.error(error)
    }
  }

  fetchRole()
  idDelete.value = 0
}

watch(itemsPerPage, () => {
  fetchRole()
})
watch(page, () => {
  fetchRole()
})
watch(searchQuery, () => {
  fetchRole()
})

onMounted(() => {
  fetchRole()
})
</script>

<template>
  <section>
    <VCard>
      <VCardText class="d-flex flex-wrap py-4 gap-4">
        <div class="me-3 d-flex gap-3">
          <AppSelect
            :model-value="itemsPerPage"
            :items="[
              { value: 10, title: '10' },
              { value: 25, title: '25' },
              { value: 50, title: '50' },
              { value: 100, title: '100' },
              { value: -1, title: 'All' },
            ]"
            style="inline-size: 6.25rem;"
            @update:model-value="itemsPerPage = parseInt($event, 10)"
          />
        </div>
        <VSpacer />

        <div class="app-user-search-filter d-flex align-center flex-wrap gap-4">
          <div style="inline-size: 10rem;">
            <AppTextField
              v-model="searchQuery"
              placeholder="Search"
              density="compact"
            />
          </div>


          <VBtn
            prepend-icon="tabler-plus"
            @click="addData"
          >
            Add
          </VBtn>
        </div>
      </VCardText>

      <VDivider />

      <VDataTableServer
        v-model:items-per-page="itemsPerPage"
        v-model:page="page"
        :items="resData"
        :items-length="totalData"
        :headers="headers"
        class="text-no-wrap"
        @update:options="updateOptions"
      >
        <template #item.actions="{ item }">
          <IconBtn @click="selectData(item.id_roles);isAddNewRoleDrawerVisible = !isAddNewRoleDrawerVisible">
            <VIcon icon="tabler-edit" />
          </IconBtn>

          <IconBtn @click="updateDeleteData(item.id_roles); isConfirtableralogOpen = true">
            <VIcon icon="tabler-trash" />
          </IconBtn>
        </template>

        <template #bottom>
          <VDivider />
          <div class="d-flex align-center justify-sm-space-between justify-center flex-wrap gap-3 pa-5 pt-3">
            <p class="text-sm text-disabled mb-0">
              {{ paginationMeta({ page, itemsPerPage }, totalData) }}
            </p>

            <VPagination
              v-model="page"
              :length="Math.ceil(totalData / itemsPerPage)"
              :total-visible="6"
            >
              <template #prev="slotProps">
                <VBtn
                  variant="tonal"
                  color="default"
                  v-bind="slotProps"
                  :icon="false"
                >
                  Previous
                </VBtn>
              </template>

              <template #next="slotProps">
                <VBtn
                  variant="tonal"
                  color="default"
                  v-bind="slotProps"
                  :icon="false"
                >
                  Next
                </VBtn>
              </template>
            </VPagination>
          </div>
        </template>
      </VDataTableServer>
    </VCard>

    <AddNewRoleDrawer
      v-model:isDrawerOpen="isAddNewRoleDrawerVisible"
      v-model:roles-data="detailData"
      @submit="submitProcess"
    />

    <Confirtableralog
      v-model:isDialogVisible="isConfirtableralogOpen"
      confirmation-question="Are you sure you want to delete this data?"
      confirm-title="Deleted!"
      confirm-msg="Your data has been deleted successfully."
      cancel-title="Cancelled"
      cancel-msg="Data Deletion Cancelled!"
      @confirm="deleteData"
    />
  </section>

  <VSnackbar
    v-model="isSnackbarVisible"
    transition="scroll-y-reverse-transition"
    location="top end"
    :timeout="2000"
    :color="snackBarColour"
  >
    {{ snackBarText }}
  </VSnackbar>
</template> -->


//testing

<script setup lang="ts">
import AddNewRoleDrawer from '@/views/user-management/roles/AddNewData.vue'
import type { DataProperties } from '@/views/user-management/roles/types'
import { paginationMeta } from '@api-utils/paginationMeta'
import { onMounted, ref, watch } from 'vue'
import { VDataTableServer } from 'vuetify/labs/VDataTable'

// 👉 Mock roles (perbaiki duplikat id_roles)
const mockRoles = ref<DataProperties[]>([
  { id_roles: 1, role_name: 'Admin TI', description: 'Full system access', status: '1' },
  { id_roles: 2, role_name: 'Maker Co', description: 'Can edit content', status: '1' },
  { id_roles: 3, role_name: 'Checker Co', description: 'Can edit content', status: '1' },
  { id_roles: 4, role_name: 'Approver Co', description: 'Can approve content', status: '1' },
  { id_roles: 5, role_name: 'Divisi Pembiayaan', description: 'Read-only access', status: '1' },
  { id_roles: 6, role_name: 'Unit Usaha Syariah', description: 'Read-only access', status: '1' },
  { id_roles: 7, role_name: 'Mitra', description: 'Read-only access', status: '1' },
])

// 👉 Reactive state
const searchQuery = ref('')
const resData = ref<DataProperties[]>([])
const totalData = ref(0)
const idDelete = ref<number | null>(null)
const detailData = ref<DataProperties>()

// Data table options
const itemsPerPage = ref(10)
const page = ref(1)
const sortBy = ref('id_roles') // sesuaikan dengan key di data
const orderBy = ref('ASC')

const isSnackbarVisible = ref(false)
const snackBarText = ref('')
const snackBarColour = ref('')

// State UI
const isAddNewRoleDrawerVisible = ref(false)
const isConfirmDialogOpen = ref(false) // Perbaiki typo

// Update options dari tabel
const updateOptions = (options: any) => {
  page.value = options.page

  if (options.sortBy[0]?.key)
    sortBy.value = options.sortBy[0]?.key
  else
    sortBy.value = 'id_roles'

  if (options.sortBy[0]?.order)
    orderBy.value = options.sortBy[0]?.order.toUpperCase()
  else
    orderBy.value = 'ASC'
}

// Headers tabel
const headers = [
  { title: 'No', key: 'index', sortable: false },
  { title: 'Nama Role', key: 'role_name' },
  { title: 'Actions', key: 'actions', sortable: false },
]

// 👉 Fetch role dari mock data (bukan API)
const fetchRole = () => {
  setTimeout(() => {
    let filtered = [...mockRoles.value]

    // Terapkan pencarian
    if (searchQuery.value) {
      const term = searchQuery.value.toLowerCase()
      filtered = filtered.filter(
        role =>
          role.role_name.toLowerCase().includes(term) ||
          role.description.toLowerCase().includes(term)
      )
    }

    // Sorting
    const sorted = [...filtered].sort((a, b) => {
      const aVal = a[sortBy.value as keyof DataProperties]
      const bVal = b[sortBy.value as keyof DataProperties]

      if (typeof aVal === 'string' && typeof bVal === 'string') {
        return orderBy.value === 'ASC'
          ? aVal.localeCompare(bVal)
          : bVal.localeCompare(aVal)
      }
      return orderBy.value === 'ASC' ? Number(aVal) - Number(bVal) : Number(bVal) - Number(aVal)
    })

    // Pagination
    const start = (page.value - 1) * itemsPerPage.value
    const end = itemsPerPage.value === -1 ? sorted.length : start + itemsPerPage.value
    const paginated = itemsPerPage.value === -1 ? sorted : sorted.slice(start, end)

    // Tambahkan nomor urut
    resData.value = paginated.map((item, idx) => ({
      ...item,
      index: itemsPerPage.value === -1 ? idx + 1 : start + idx + 1,
    }))

    totalData.value = filtered.length
  }, 300)
}

// Buka drawer untuk tambah role baru
const addData = () => {
  detailData.value = {
    id_roles: 0, // gunakan number, bukan string
    role_name: '',
    description: '',
    status: '1',
  }
  isAddNewRoleDrawerVisible.value = true
}

// Submit (Add/Edit) — simpan ke mock data
const submitProcess = (dataDetail: DataProperties) => {
  // // JIKA PAKAI API: ganti dengan panggilan API POST/PUT

  setTimeout(() => {
    const isNew = !dataDetail.id_roles || dataDetail.id_roles === 0

    if (isNew) {
      // Tambah role baru
      const newId = Math.max(0, ...mockRoles.value.map(r => r.id_roles)) + 1
      mockRoles.value.push({
        ...dataDetail,
        id_roles: newId,
      })
      snackBarText.value = 'Success, Add new role!'
    } else {
      // Update role yang ada
      const index = mockRoles.value.findIndex(r => r.id_roles === dataDetail.id_roles)
      if (index !== -1) {
        mockRoles.value[index] = { ...dataDetail }
      }
      snackBarText.value = 'Success, Update role!'
    }

    snackBarColour.value = 'primary'
    isSnackbarVisible.value = true
    isAddNewRoleDrawerVisible.value = false
    fetchRole()
  }, 400)
}

// Edit role
const selectData = (id: number) => {
  const role = mockRoles.value.find(r => r.id_roles === id)
  if (role) {
    detailData.value = { ...role }
    isAddNewRoleDrawerVisible.value = true
  }
}

// Set ID untuk dihapus
const updateDeleteData = (id: number) => {
  idDelete.value = id
}

// Hapus role dari mock data
const deleteData = (confirm: boolean) => {
  // // JIKA PAKAI API: ganti dengan api.delete()

  if (confirm && idDelete.value !== null) {
    mockRoles.value = mockRoles.value.filter(r => r.id_roles !== idDelete.value)
    snackBarText.value = 'Success, role deleted!'
    snackBarColour.value = 'primary'
    isSnackbarVisible.value = true
  }

  isConfirmDialogOpen.value = false
  idDelete.value = null
  fetchRole()
}

// Watchers
watch(itemsPerPage, fetchRole)
watch(page, fetchRole)
watch(searchQuery, fetchRole)

onMounted(() => {
  fetchRole()
})
</script>

<template>
  <section>
    <VCard>
      <VCardText class="d-flex flex-wrap py-4 gap-4">
        <div class="me-3 d-flex gap-3">
          <AppSelect
            :model-value="itemsPerPage"
            :items="[
              { value: 10, title: '10' },
              { value: 25, title: '25' },
              { value: 50, title: '50' },
              { value: 100, title: '100' },
              { value: -1, title: 'All' },
            ]"
            style="inline-size: 6.25rem;"
            @update:model-value="itemsPerPage = parseInt($event, 10)"
          />
        </div>
        <VSpacer />

        <div class="app-user-search-filter d-flex align-center flex-wrap gap-4">
          <div style="inline-size: 10rem;">
            <AppTextField
              v-model="searchQuery"
              placeholder="Search"
              density="compact"
            />
          </div>

          <VBtn prepend-icon="tabler-plus" @click="addData">
            Add
          </VBtn>
        </div>
      </VCardText>

      <VDivider />

      <VDataTableServer
        v-model:items-per-page="itemsPerPage"
        v-model:page="page"
        :items="resData"
        :items-length="totalData"
        :headers="headers"
        class="text-no-wrap"
        @update:options="updateOptions"
      >
        <template #item.actions="{ item }">
          <IconBtn @click="selectData(item.id_roles)">
            <VIcon icon="tabler-edit" />
          </IconBtn>
          <IconBtn @click="updateDeleteData(item.id_roles); isConfirmDialogOpen = true">
            <VIcon icon="tabler-trash" />
          </IconBtn>
        </template>

        <template #bottom>
          <VDivider />
          <div class="d-flex align-center justify-sm-space-between justify-center flex-wrap gap-3 pa-5 pt-3">
            <p class="text-sm text-disabled mb-0">
              {{ paginationMeta({ page, itemsPerPage }, totalData) }}
            </p>

            <VPagination
              v-model="page"
              :length="Math.ceil(totalData / (itemsPerPage === -1 ? totalData : itemsPerPage))"
              :total-visible="6"
            >
              <template #prev="slotProps">
                <VBtn variant="tonal" color="default" v-bind="slotProps" :icon="false">
                  Previous
                </VBtn>
              </template>
              <template #next="slotProps">
                <VBtn variant="tonal" color="default" v-bind="slotProps" :icon="false">
                  Next
                </VBtn>
              </template>
            </VPagination>
          </div>
        </template>
      </VDataTableServer>
    </VCard>

    <!-- Drawer untuk tambah/edit role -->
    <AddNewRoleDrawer
      v-model:isDrawerOpen="isAddNewRoleDrawerVisible"
      v-model:roles-data="detailData"
      @submit="submitProcess"
    />

    <!-- Dialog konfirmasi hapus -->
    <ConfirmDialog
      v-model:isDialogVisible="isConfirmDialogOpen"
      confirmation-question="Are you sure you want to delete this role?"
      confirm-title="Deleted!"
      confirm-msg="Your role has been deleted successfully."
      cancel-title="Cancelled"
      cancel-msg="Role deletion cancelled!"
      @confirm="deleteData"
    />
  </section>

  <VSnackbar
    v-model="isSnackbarVisible"
    transition="scroll-y-reverse-transition"
    location="top end"
    :timeout="2000"
    :color="snackBarColour"
  >
    {{ snackBarText }}
  </VSnackbar>
</template>
<!-- coded by: Hita Pradipta Heroestyo -->
