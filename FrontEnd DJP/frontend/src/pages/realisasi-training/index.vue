<script setup lang="ts">
// Realisasi & Training – Master Data (CRUD table) + Dashboard view
import { computed, onMounted, reactive, ref, watch } from 'vue'
import { useRoute } from 'vue-router'

const API_BASE = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8088'

interface RealisasiItem {
  id: number
  nomor_induk_pegawai: string
  nama_karyawan: string
  fungsi_kerja: string
  jabatan: string
  unit_kerja: string
  judul_pelatihan: string
  mulai: string | null
  selesai: string | null
  metode: string
  penyelenggara: string
  jenis_pelatihan: string
  kompetensi_utama: string
  kode_fungsi_kerja: string
  cluster_kompetensi: string
  kehadiran: string
  biaya_akomodasi: number
  biaya_konsumsi: number
  biaya_transportasi: number
  uang_saku: number
  biaya_training: number
  biaya_lainlain: number
  total: number
  tahun_anggaran: number
  jenis_kelamin: string
  direktorat: string
  pre_test: number
  post_test: number
  lulus_tidak_lulus: string
  nilai_evaluasi_pelaksanaan: number
  status_pelatihan: string
  status_pembayaran: string
  jam_mulai: string
  jam_selesai: string
  jumlah_hari: number
  durasi_jam: number
  arahan_direksi: string
  nip: string
}

interface Summary {
  total_peserta: number
  total_realisasi: number
  total_biaya_trainer: number
  total_biaya_konsumsi: number
  total_biaya_akomodasi: number
  total_uang_saku: number
  total_biaya_transportasi: number
  total_biaya_lainlain: number
  rata_rata_biaya: number
  avg_post_test: number
  avg_evaluasi: number
}

// ── View mode ──────────────────────────────────────────────────────────────────
const route = useRoute()
const viewMode = ref<'dashboard' | 'masterdata'>(
  (route.query.view as string) === 'masterdata' ? 'masterdata' : 'dashboard',
)
// Sync when nav query changes
watch(() => route.query.view, (v) => {
  viewMode.value = v === 'masterdata' ? 'masterdata' : 'dashboard'
})

// ── Filters ───────────────────────────────────────────────────────────────────
const selectedYear = ref<string>('ALL')
const yearList = ref<string[]>(['ALL'])
const searchQuery = ref('')
const selectedUnitKerja = ref('ALL')
const selectedJenisPelatihan = ref('ALL')

// ── State ─────────────────────────────────────────────────────────────────────
const listData = ref<RealisasiItem[]>([])
const summary = ref<Summary | null>(null)
const isLoading = ref(false)
const totalEntries = ref(0)
const totalPages = ref(1)
const currentPage = ref(1)
const itemsPerPage = ref(20)

// ── Snackbar ──────────────────────────────────────────────────────────────────
const snackbar = ref({ show: false, message: '', color: 'success' })
const showToast = (message: string, color: 'success' | 'error' | 'warning' = 'success') => {
  snackbar.value = { show: true, message, color }
}

// ── Dialog ────────────────────────────────────────────────────────────────────
const isModalVisible = ref(false)
const isEditing = ref(false)
const isSaving = ref(false)
const editingId = ref<number | null>(null)
const deleteDialog = ref(false)
const isDeleting = ref(false)
const itemToDelete = ref<RealisasiItem | null>(null)

const emptyForm = () => ({
  nomor_induk_pegawai: '',
  nama_karyawan: '',
  fungsi_kerja: '',
  jabatan: '',
  unit_kerja: '',
  judul_pelatihan: '',
  mulai: '',
  selesai: '',
  metode: '',
  penyelenggara: '',
  jenis_pelatihan: '',
  kompetensi_utama: '',
  kode_fungsi_kerja: '',
  cluster_kompetensi: '',
  kehadiran: 'Hadir',
  biaya_akomodasi: 0,
  biaya_konsumsi: 0,
  biaya_transportasi: 0,
  uang_saku: 0,
  biaya_training: 0,
  biaya_lainlain: 0,
  total: 0,
  tahun_anggaran: new Date().getFullYear(),
  jenis_kelamin: 'Laki-Laki',
  direktorat: '',
  pre_test: 0,
  post_test: 0,
  lulus_tidak_lulus: 'Lulus',
  nilai_evaluasi_pelaksanaan: 0,
  status_pelatihan: 'Done',
  status_pembayaran: 'Done',
  jam_mulai: '08:00',
  jam_selesai: '17:00',
  jumlah_hari: 1,
  durasi_jam: 0,
  arahan_direksi: '',
  nip: '',
})

const formData = reactive(emptyForm())

// ── Computed filter options ────────────────────────────────────────────────────
const unitKerjaOptions = computed(() => {
  const all = ['ALL', ...new Set(listData.value.map(x => x.unit_kerja).filter(Boolean))]
  return all
})
const jenisPelatihanOptions = computed(() => {
  const all = ['ALL', ...new Set(listData.value.map(x => x.jenis_pelatihan).filter(Boolean))]
  return all
})

// ── Format helpers ─────────────────────────────────────────────────────────────
const formatRp = (val: number) => {
  if (!val) return 'Rp0'
  return 'Rp' + val.toLocaleString('id-ID')
}
const formatDate = (val: string | null) => {
  if (!val) return '-'
  return val.split('T')[0]
}

// ── Fetch data ────────────────────────────────────────────────────────────────
const fetchYears = async () => {
  try {
    const res = await fetch(`${API_BASE}/api/realisasi-training/years`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      yearList.value = ['ALL', ...json.data.map(String)]
    }
  }
  catch (err) {
    console.error('Gagal mengambil tahun:', err)
  }
}

const fetchData = async () => {
  isLoading.value = true
  try {
    const params = new URLSearchParams()
    if (selectedYear.value !== 'ALL') params.append('year', selectedYear.value)
    if (searchQuery.value.trim()) params.append('search', searchQuery.value.trim())
    if (selectedUnitKerja.value !== 'ALL') params.append('unit_kerja', selectedUnitKerja.value)
    if (selectedJenisPelatihan.value !== 'ALL') params.append('jenis_pelatihan', selectedJenisPelatihan.value)
    params.append('page', currentPage.value.toString())
    params.append('limit', itemsPerPage.value.toString())

    const res = await fetch(`${API_BASE}/api/realisasi-training/list?${params.toString()}`)
    const json = await res.json()
    if (json.success) {
      listData.value = json.data?.data || []
      totalEntries.value = json.data?.total || 0
      totalPages.value = json.data?.total_pages || 1
    }
  }
  catch (err) {
    showToast('Gagal mengambil data', 'error')
  }
  finally {
    isLoading.value = false
  }
}

const fetchSummary = async () => {
  try {
    const year = selectedYear.value !== 'ALL' ? selectedYear.value : ''
    const res = await fetch(`${API_BASE}/api/realisasi-training/summary${year ? `?year=${year}` : ''}`)
    const json = await res.json()
    if (json.success) summary.value = json.data
  }
  catch (err) {
    console.error('Gagal mengambil summary:', err)
  }
}

// ── Watch filters ─────────────────────────────────────────────────────────────
watch([selectedYear, searchQuery, selectedUnitKerja, selectedJenisPelatihan, currentPage], () => {
  fetchData()
  fetchSummary()
})

// ── CRUD operations ───────────────────────────────────────────────────────────
const openAdd = () => {
  isEditing.value = false
  editingId.value = null
  Object.assign(formData, emptyForm())
  isModalVisible.value = true
}

const openEdit = (item: RealisasiItem) => {
  isEditing.value = true
  editingId.value = item.id
  Object.assign(formData, {
    ...item,
    mulai: item.mulai ? item.mulai.split('T')[0] : '',
    selesai: item.selesai ? item.selesai.split('T')[0] : '',
  })
  isModalVisible.value = true
}

const saveItem = async () => {
  if (!formData.nama_karyawan.trim()) {
    showToast('Nama Karyawan wajib diisi', 'error')
    return
  }
  isSaving.value = true
  try {
    const payload = { ...formData, id: editingId.value || undefined }
    const url = isEditing.value
      ? `${API_BASE}/api/realisasi-training/update`
      : `${API_BASE}/api/realisasi-training/create`
    const method = isEditing.value ? 'PUT' : 'POST'

    const res = await fetch(url, {
      method,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    })
    const json = await res.json()
    if (json.success) {
      showToast(isEditing.value ? 'Data berhasil diperbarui' : 'Data berhasil ditambahkan')
      isModalVisible.value = false
      fetchData()
      fetchSummary()
    }
    else {
      showToast(json.message || 'Gagal menyimpan', 'error')
    }
  }
  catch (err) {
    showToast('Terjadi kesalahan', 'error')
  }
  finally {
    isSaving.value = false
  }
}

const confirmDelete = (item: RealisasiItem) => {
  itemToDelete.value = item
  deleteDialog.value = true
}

const deleteItem = async () => {
  if (!itemToDelete.value) return
  isDeleting.value = true
  try {
    const res = await fetch(`${API_BASE}/api/realisasi-training/delete?id=${itemToDelete.value.id}`, {
      method: 'DELETE',
    })
    const json = await res.json()
    if (json.success) {
      showToast('Data berhasil dihapus')
      deleteDialog.value = false
      itemToDelete.value = null
      fetchData()
      fetchSummary()
    }
    else {
      showToast(json.message || 'Gagal menghapus', 'error')
    }
  }
  catch (err) {
    showToast('Terjadi kesalahan', 'error')
  }
  finally {
    isDeleting.value = false
  }
}

onMounted(async () => {
  await fetchYears()
  await Promise.all([fetchData(), fetchSummary()])
})
</script>

<template>
  <div style="background:#f7f4fc; min-height:100vh; padding:0;">
    <!-- ── Header ─────────────────────────────────────────────────────────── -->
    <div
      style="background:linear-gradient(135deg,#6c3baa 0%,#9b5de5 100%);
             color:#fff; padding:20px 32px 16px; display:flex;
             align-items:center; justify-content:space-between; gap:16px; flex-wrap:wrap;"
    >
      <div>
        <div style="font-size:11px;font-weight:600;letter-spacing:1.5px;opacity:.7;text-transform:uppercase;">
          DASBOARD SDM
        </div>
        <div style="font-size:22px;font-weight:800;letter-spacing:.5px;">
          REALISASI DAN TRAINING
        </div>
      </div>

      <!-- View toggle -->
      <div style="display:flex;gap:8px;">
        <VBtn
          :variant="viewMode === 'dashboard' ? 'elevated' : 'outlined'"
          color="white"
          size="small"
          @click="viewMode = 'dashboard'"
        >
          <VIcon start>tabler-chart-bar</VIcon> Dashboard
        </VBtn>
        <VBtn
          :variant="viewMode === 'masterdata' ? 'elevated' : 'outlined'"
          color="white"
          size="small"
          @click="viewMode = 'masterdata'"
        >
          <VIcon start>tabler-database</VIcon> Master Data
        </VBtn>
      </div>
    </div>

    <!-- ── Filter bar ─────────────────────────────────────────────────────── -->
    <div style="background:#fff; padding:12px 32px; display:flex; gap:12px; flex-wrap:wrap; align-items:center; border-bottom:1px solid #e8e0f0;">
      <!-- Year filter -->
      <div>
        <div style="font-size:11px;color:#9b5de5;font-weight:700;margin-bottom:2px;">Tahun Anggaran</div>
        <VSelect
          v-model="selectedYear"
          :items="yearList"
          density="compact"
          variant="outlined"
          style="min-width:120px;"
          hide-details
        />
      </div>

      <!-- Search -->
      <div style="flex:1;min-width:200px;">
        <div style="font-size:11px;color:#9b5de5;font-weight:700;margin-bottom:2px;">Cari Karyawan / Pelatihan</div>
        <VTextField
          v-model="searchQuery"
          density="compact"
          variant="outlined"
          placeholder="Ketik nama atau judul pelatihan..."
          prepend-inner-icon="tabler-search"
          clearable
          hide-details
        />
      </div>

      <!-- Unit Kerja -->
      <div>
        <div style="font-size:11px;color:#9b5de5;font-weight:700;margin-bottom:2px;">Unit Kerja</div>
        <VSelect
          v-model="selectedUnitKerja"
          :items="unitKerjaOptions"
          density="compact"
          variant="outlined"
          style="min-width:160px;"
          hide-details
        />
      </div>

      <!-- Jenis Pelatihan -->
      <div>
        <div style="font-size:11px;color:#9b5de5;font-weight:700;margin-bottom:2px;">Jenis Pelatihan</div>
        <VSelect
          v-model="selectedJenisPelatihan"
          :items="jenisPelatihanOptions"
          density="compact"
          variant="outlined"
          style="min-width:140px;"
          hide-details
        />
      </div>

      <!-- Add button (master data only) -->
      <div v-if="viewMode === 'masterdata'" style="margin-left:auto;">
        <VBtn color="#6c3baa" @click="openAdd">
          <VIcon start>tabler-plus</VIcon> Tambah Data
        </VBtn>
      </div>
    </div>

    <!-- ───────────────────────────────────────────────────────────────────── -->
    <!-- DASHBOARD VIEW                                                       -->
    <!-- ───────────────────────────────────────────────────────────────────── -->
    <div v-if="viewMode === 'dashboard'" style="padding:24px 32px;">
      <!-- Summary cards -->
      <div v-if="summary" style="display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:16px;margin-bottom:24px;">
        <div
          v-for="(card, idx) in [
            { label:'Total Peserta', value: summary.total_peserta + ' orang', icon:'tabler-users', color:'#6c3baa' },
            { label:'Total Realisasi', value: formatRp(summary.total_realisasi), icon:'tabler-cash', color:'#9b5de5' },
            { label:'Biaya Training', value: formatRp(summary.total_biaya_trainer), icon:'tabler-school', color:'#7c4fc9' },
            { label:'Biaya Konsumsi', value: formatRp(summary.total_biaya_konsumsi), icon:'tabler-tools-kitchen', color:'#a16bec' },
            { label:'Biaya Akomodasi', value: formatRp(summary.total_biaya_akomodasi), icon:'tabler-building', color:'#6c3baa' },
            { label:'Uang Saku', value: formatRp(summary.total_uang_saku), icon:'tabler-wallet', color:'#9b5de5' },
            { label:'Biaya Transportasi', value: formatRp(summary.total_biaya_transportasi), icon:'tabler-bus', color:'#7c4fc9' },
            { label:'Biaya Lain-Lain', value: formatRp(summary.total_biaya_lainlain), icon:'tabler-dots-circle-horizontal', color:'#a16bec' },
          ]"
          :key="idx"
          style="background:#fff;border-radius:12px;padding:16px 20px;box-shadow:0 2px 8px rgba(108,59,170,.10);"
        >
          <div style="display:flex;align-items:center;gap:10px;margin-bottom:6px;">
            <VIcon :color="card.color" size="22">{{ card.icon }}</VIcon>
            <span style="font-size:12px;color:#888;font-weight:600;">{{ card.label }}</span>
          </div>
          <div style="font-size:18px;font-weight:800;color:#333;">{{ card.value }}</div>
        </div>
      </div>

      <!-- Average cards row -->
      <div v-if="summary" style="display:grid;grid-template-columns:repeat(auto-fill,minmax(200px,1fr));gap:16px;margin-bottom:28px;">
        <div style="background:#fff;border-radius:12px;padding:16px 20px;box-shadow:0 2px 8px rgba(108,59,170,.10);">
          <div style="font-size:12px;color:#888;font-weight:600;">Rata-Rata Biaya</div>
          <div style="font-size:22px;font-weight:800;color:#6c3baa;">{{ formatRp(summary.rata_rata_biaya) }}</div>
        </div>
        <div style="background:#fff;border-radius:12px;padding:16px 20px;box-shadow:0 2px 8px rgba(108,59,170,.10);">
          <div style="font-size:12px;color:#888;font-weight:600;">Avg Post Test</div>
          <div style="font-size:22px;font-weight:800;color:#6c3baa;">{{ summary.avg_post_test.toFixed(1) }}</div>
        </div>
        <div style="background:#fff;border-radius:12px;padding:16px 20px;box-shadow:0 2px 8px rgba(108,59,170,.10);">
          <div style="font-size:12px;color:#888;font-weight:600;">Avg Evaluasi Pengajar</div>
          <div style="font-size:22px;font-weight:800;color:#6c3baa;">{{ summary.avg_evaluasi.toFixed(2) }}</div>
        </div>
      </div>

      <!-- Data table (read-only view) -->
      <div style="background:#fff;border-radius:12px;overflow:hidden;box-shadow:0 2px 8px rgba(108,59,170,.10);">
        <div style="background:#6c3baa;padding:12px 20px;color:#fff;font-weight:700;font-size:14px;">
          Data Realisasi Training — {{ totalEntries }} records
        </div>
        <VTable style="font-size:13px;">
          <thead style="background:#f4eeff;">
            <tr>
              <th class="text-left">No</th>
              <th class="text-left">Nama Karyawan</th>
              <th class="text-left">Unit Kerja</th>
              <th class="text-left">Judul Pelatihan</th>
              <th class="text-left">Jenis Pelatihan</th>
              <th class="text-left">Mulai</th>
              <th class="text-left">Selesai</th>
              <th class="text-right">Total (Rp)</th>
              <th class="text-left">Status</th>
              <th class="text-left">Lulus</th>
              <th class="text-left">Tahun</th>
            </tr>
          </thead>
          <tbody>
            <tr v-if="isLoading">
              <td colspan="11" class="text-center pa-6">
                <VProgressCircular indeterminate color="#6c3baa" />
              </td>
            </tr>
            <tr v-else-if="listData.length === 0">
              <td colspan="11" class="text-center pa-6 text-grey">Tidak ada data</td>
            </tr>
            <tr
              v-for="(item, idx) in listData"
              :key="item.id"
              style="cursor:pointer;"
              :style="idx % 2 === 1 ? 'background:#faf7ff' : ''"
            >
              <td style="font-size:12px;color:#aaa;">{{ (currentPage - 1) * itemsPerPage + idx + 1 }}</td>
              <td style="font-weight:600;">{{ item.nama_karyawan }}</td>
              <td>{{ item.unit_kerja }}</td>
              <td>{{ item.judul_pelatihan }}</td>
              <td>
                <VChip size="x-small" :color="item.jenis_pelatihan === 'In House' ? '#6c3baa' : '#9b5de5'" variant="flat" class="text-white">
                  {{ item.jenis_pelatihan }}
                </VChip>
              </td>
              <td>{{ formatDate(item.mulai) }}</td>
              <td>{{ formatDate(item.selesai) }}</td>
              <td class="text-right">{{ formatRp(item.total) }}</td>
              <td>
                <VChip
                  size="x-small"
                  :color="item.status_pelatihan === 'Done' ? 'success' : item.status_pelatihan === 'Cancel' ? 'error' : 'warning'"
                  variant="flat"
                >
                  {{ item.status_pelatihan }}
                </VChip>
              </td>
              <td>
                <VChip
                  size="x-small"
                  :color="item.lulus_tidak_lulus === 'Lulus' ? 'success' : item.lulus_tidak_lulus === 'Tidak Lulus' ? 'error' : 'default'"
                  variant="tonal"
                >
                  {{ item.lulus_tidak_lulus }}
                </VChip>
              </td>
              <td style="font-weight:700;color:#6c3baa;">{{ item.tahun_anggaran }}</td>
            </tr>
          </tbody>
          <!-- Footer total row -->
          <tfoot v-if="listData.length > 0">
            <tr style="background:#2d1a4a;color:#fff;font-weight:800;">
              <td colspan="7" style="padding:10px 16px;font-size:13px;">Total</td>
              <td class="text-right" style="padding:10px 16px;">
                {{ formatRp(listData.reduce((acc, x) => acc + (x.total || 0), 0)) }}
              </td>
              <td colspan="3"></td>
            </tr>
          </tfoot>
        </VTable>
        <!-- Pagination -->
        <div style="display:flex;justify-content:space-between;align-items:center;padding:12px 20px;border-top:1px solid #f0eaff;">
          <span style="font-size:12px;color:#888;">Menampilkan {{ listData.length }} dari {{ totalEntries }} data</span>
          <VPagination
            v-model="currentPage"
            :length="totalPages"
            :total-visible="7"
            color="#6c3baa"
            rounded
            size="small"
          />
        </div>
      </div>
    </div>

    <!-- ───────────────────────────────────────────────────────────────────── -->
    <!-- MASTER DATA VIEW (CRUD)                                              -->
    <!-- ───────────────────────────────────────────────────────────────────── -->
    <div v-else style="padding:24px 32px;">
      <div style="background:#fff;border-radius:12px;overflow:hidden;box-shadow:0 2px 8px rgba(108,59,170,.10);">
        <div style="background:#6c3baa;padding:12px 20px;color:#fff;font-weight:700;font-size:14px;display:flex;align-items:center;justify-content:space-between;">
          <span>Master Data Realisasi Training — {{ totalEntries }} records</span>
          <VBtn color="white" variant="outlined" size="small" @click="openAdd">
            <VIcon start>tabler-plus</VIcon> Tambah
          </VBtn>
        </div>
        <VTable style="font-size:13px;">
          <thead style="background:#f4eeff;">
            <tr>
              <th class="text-left">No</th>
              <th class="text-left">NIP</th>
              <th class="text-left">Nama Karyawan</th>
              <th class="text-left">Unit Kerja</th>
              <th class="text-left">Judul Pelatihan</th>
              <th class="text-left">Jenis Pelatihan</th>
              <th class="text-right">Total</th>
              <th class="text-left">Status</th>
              <th class="text-left">Tahun</th>
              <th class="text-center">Aksi</th>
            </tr>
          </thead>
          <tbody>
            <tr v-if="isLoading">
              <td colspan="10" class="text-center pa-6"><VProgressCircular indeterminate color="#6c3baa" /></td>
            </tr>
            <tr v-else-if="listData.length === 0">
              <td colspan="10" class="text-center pa-6 text-grey">Tidak ada data</td>
            </tr>
            <tr
              v-for="(item, idx) in listData"
              :key="item.id"
              :style="idx % 2 === 1 ? 'background:#faf7ff' : ''"
            >
              <td style="font-size:12px;color:#aaa;">{{ (currentPage - 1) * itemsPerPage + idx + 1 }}</td>
              <td style="font-size:11px;color:#888;">{{ item.nomor_induk_pegawai || item.nip || '-' }}</td>
              <td style="font-weight:600;">{{ item.nama_karyawan }}</td>
              <td>{{ item.unit_kerja }}</td>
              <td style="max-width:220px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">{{ item.judul_pelatihan }}</td>
              <td>
                <VChip size="x-small" :color="item.jenis_pelatihan === 'In House' ? '#6c3baa' : '#9b5de5'" variant="flat" class="text-white">{{ item.jenis_pelatihan }}</VChip>
              </td>
              <td class="text-right">{{ formatRp(item.total) }}</td>
              <td>
                <VChip size="x-small" :color="item.status_pelatihan === 'Done' ? 'success' : 'warning'" variant="flat">{{ item.status_pelatihan }}</VChip>
              </td>
              <td style="font-weight:700;color:#6c3baa;">{{ item.tahun_anggaran }}</td>
              <td class="text-center">
                <VBtn icon size="x-small" color="#6c3baa" variant="tonal" @click="openEdit(item)" class="mr-1">
                  <VIcon size="16">tabler-edit</VIcon>
                </VBtn>
                <VBtn icon size="x-small" color="error" variant="tonal" @click="confirmDelete(item)">
                  <VIcon size="16">tabler-trash</VIcon>
                </VBtn>
              </td>
            </tr>
          </tbody>
        </VTable>
        <!-- Pagination -->
        <div style="display:flex;justify-content:space-between;align-items:center;padding:12px 20px;border-top:1px solid #f0eaff;">
          <span style="font-size:12px;color:#888;">{{ listData.length }} dari {{ totalEntries }} data</span>
          <VPagination
            v-model="currentPage"
            :length="totalPages"
            :total-visible="7"
            color="#6c3baa"
            rounded
            size="small"
          />
        </div>
      </div>
    </div>

    <!-- ── Add / Edit Dialog ──────────────────────────────────────────────── -->
    <VDialog v-model="isModalVisible" max-width="860" scrollable>
      <VCard>
        <VCardTitle style="background:#6c3baa;color:#fff;padding:16px 24px;font-weight:700;">
          {{ isEditing ? 'Edit' : 'Tambah' }} Realisasi Training
        </VCardTitle>
        <VCardText style="padding:24px;">
          <VRow>
            <VCol cols="12" md="6">
              <div class="text-caption text-purple font-weight-bold mb-1">NIP / Nomor Induk Pegawai</div>
              <VTextField v-model="formData.nomor_induk_pegawai" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Nama Karyawan *</div>
              <VTextField v-model="formData.nama_karyawan" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Fungsi Kerja</div>
              <VTextField v-model="formData.fungsi_kerja" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Jabatan</div>
              <VTextField v-model="formData.jabatan" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Unit Kerja</div>
              <VTextField v-model="formData.unit_kerja" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Judul Pelatihan</div>
              <VTextField v-model="formData.judul_pelatihan" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Jenis Pelatihan</div>
              <VSelect
                v-model="formData.jenis_pelatihan"
                :items="['In House', 'Public Course', 'Sertifikasi', 'Sertifikasi Mandatory']"
                density="compact"
                variant="outlined"
                hide-details
                class="mb-3"
              />

              <div class="text-caption text-purple font-weight-bold mb-1">Metode</div>
              <VSelect
                v-model="formData.metode"
                :items="['Online', 'Offline', 'Hybrid']"
                density="compact"
                variant="outlined"
                hide-details
                class="mb-3"
              />

              <div class="text-caption text-purple font-weight-bold mb-1">Penyelenggara</div>
              <VTextField v-model="formData.penyelenggara" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Kompetensi Utama</div>
              <VTextField v-model="formData.kompetensi_utama" density="compact" variant="outlined" hide-details class="mb-3" />

              <VRow>
                <VCol cols="6">
                  <div class="text-caption text-purple font-weight-bold mb-1">Mulai</div>
                  <VTextField v-model="formData.mulai" type="date" density="compact" variant="outlined" hide-details />
                </VCol>
                <VCol cols="6">
                  <div class="text-caption text-purple font-weight-bold mb-1">Selesai</div>
                  <VTextField v-model="formData.selesai" type="date" density="compact" variant="outlined" hide-details />
                </VCol>
              </VRow>
            </VCol>

            <VCol cols="12" md="6">
              <div class="text-caption text-purple font-weight-bold mb-1">Tahun Anggaran</div>
              <VTextField v-model.number="formData.tahun_anggaran" type="number" density="compact" variant="outlined" hide-details class="mb-3" />

              <div class="text-caption text-purple font-weight-bold mb-1">Jenis Kelamin</div>
              <VSelect
                v-model="formData.jenis_kelamin"
                :items="['Laki-Laki', 'Perempuan']"
                density="compact"
                variant="outlined"
                hide-details
                class="mb-3"
              />

              <div class="text-caption text-purple font-weight-bold mb-1">Kehadiran</div>
              <VSelect
                v-model="formData.kehadiran"
                :items="['Hadir', 'On Going', 'Tidak Hadir']"
                density="compact"
                variant="outlined"
                hide-details
                class="mb-3"
              />

              <div class="text-caption text-purple font-weight-bold mb-1">Status Pelatihan</div>
              <VSelect
                v-model="formData.status_pelatihan"
                :items="['Done', 'On Going', 'Cancel']"
                density="compact"
                variant="outlined"
                hide-details
                class="mb-3"
              />

              <div class="text-caption text-purple font-weight-bold mb-1">Lulus / Tidak Lulus</div>
              <VSelect
                v-model="formData.lulus_tidak_lulus"
                :items="['Lulus', 'Tidak Lulus', 'On Going']"
                density="compact"
                variant="outlined"
                hide-details
                class="mb-3"
              />

              <VRow>
                <VCol cols="6">
                  <div class="text-caption text-purple font-weight-bold mb-1">Pre Test</div>
                  <VTextField v-model.number="formData.pre_test" type="number" density="compact" variant="outlined" hide-details />
                </VCol>
                <VCol cols="6">
                  <div class="text-caption text-purple font-weight-bold mb-1">Post Test</div>
                  <VTextField v-model.number="formData.post_test" type="number" density="compact" variant="outlined" hide-details />
                </VCol>
              </VRow>

              <div class="text-caption text-purple font-weight-bold mt-3 mb-1">Nilai Evaluasi Pengajar</div>
              <VTextField v-model.number="formData.nilai_evaluasi_pelaksanaan" type="number" density="compact" variant="outlined" hide-details class="mb-3" />

              <!-- Biaya section -->
              <div style="background:#f4eeff;border-radius:8px;padding:12px;margin-top:4px;">
                <div class="text-caption text-purple font-weight-bold mb-2">Biaya (Rp)</div>
                <VRow dense>
                  <VCol cols="6">
                    <div class="text-caption mb-1">Biaya Training</div>
                    <VTextField v-model.number="formData.biaya_training" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                  <VCol cols="6">
                    <div class="text-caption mb-1">Biaya Akomodasi</div>
                    <VTextField v-model.number="formData.biaya_akomodasi" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                  <VCol cols="6">
                    <div class="text-caption mb-1">Biaya Konsumsi</div>
                    <VTextField v-model.number="formData.biaya_konsumsi" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                  <VCol cols="6">
                    <div class="text-caption mb-1">Biaya Transportasi</div>
                    <VTextField v-model.number="formData.biaya_transportasi" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                  <VCol cols="6">
                    <div class="text-caption mb-1">Uang Saku</div>
                    <VTextField v-model.number="formData.uang_saku" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                  <VCol cols="6">
                    <div class="text-caption mb-1">Biaya Lain-Lain</div>
                    <VTextField v-model.number="formData.biaya_lainlain" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                  <VCol cols="12">
                    <div class="text-caption mb-1 font-weight-bold">Total</div>
                    <VTextField v-model.number="formData.total" type="number" density="compact" variant="outlined" hide-details />
                  </VCol>
                </VRow>
              </div>
            </VCol>
          </VRow>
        </VCardText>
        <VCardActions style="padding:12px 24px;border-top:1px solid #f0eaff;justify-content:flex-end;gap:8px;">
          <VBtn variant="text" @click="isModalVisible = false">Batal</VBtn>
          <VBtn color="#6c3baa" :loading="isSaving" @click="saveItem">
            {{ isEditing ? 'Simpan Perubahan' : 'Tambah Data' }}
          </VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- ── Delete Confirmation ────────────────────────────────────────────── -->
    <VDialog v-model="deleteDialog" max-width="400">
      <VCard>
        <VCardTitle class="pt-5 pl-5" style="font-weight:700;color:#c62828;">Konfirmasi Hapus</VCardTitle>
        <VCardText>
          Apakah Anda yakin ingin menghapus data training
          <strong>{{ itemToDelete?.judul_pelatihan }}</strong>
          untuk <strong>{{ itemToDelete?.nama_karyawan }}</strong>?
          <br><span class="text-caption text-grey">Tindakan ini tidak dapat dibatalkan.</span>
        </VCardText>
        <VCardActions class="justify-end pa-4">
          <VBtn variant="text" @click="deleteDialog = false">Batal</VBtn>
          <VBtn color="error" :loading="isDeleting" @click="deleteItem">Hapus</VBtn>
        </VCardActions>
      </VCard>
    </VDialog>

    <!-- ── Snackbar ───────────────────────────────────────────────────────── -->
    <VSnackbar v-model="snackbar.show" :color="snackbar.color" :timeout="3000" location="bottom right">
      {{ snackbar.message }}
      <template #actions>
        <VBtn variant="text" @click="snackbar.show = false">Tutup</VBtn>
      </template>
    </VSnackbar>
  </div>
</template>
<!-- coded by: Hita Pradipta Heroestyo -->
