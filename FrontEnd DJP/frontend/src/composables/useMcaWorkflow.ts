import { computed, ref } from 'vue'

export interface McaItem {
  id: number
  nomorRegistrasi: string
  pemohonNama: string
  pemohonNip: string
  subAktivitas: string
  tglPengajuan: string
  durasi: string
  poin: number
  vol: string
  statusSla: 'On-Time' | 'Overdue'
  workflowStatus: 'Pending Checker (SME)' | 'Pending Approver (Kadiv)' | 'Approved' | 'Rejected' | 'Revisi'
  statusSelesai: 'Selesai' | 'Dalam Proses' | 'Ditolak'
  catatan?: string
}

// Global reactive state shared across all components
const mcaList = ref<McaItem[]>([
  {
    id: 1,
    nomorRegistrasi: 'REQ-202608-01',
    pemohonNama: 'Andi Pratama',
    pemohonNip: '199302',
    subAktivitas: 'Penyusunan Surat Keterangan Kerja',
    tglPengajuan: '12 Aug 2026',
    durasi: '2.5 Jam',
    poin: 3.0,
    vol: '3 Surat',
    statusSla: 'On-Time',
    workflowStatus: 'Approved',
    statusSelesai: 'Selesai',
  },
  {
    id: 2,
    nomorRegistrasi: 'REQ-202608-02',
    pemohonNama: 'Rina Kusuma',
    pemohonNip: '198511',
    subAktivitas: 'Pengurusan BPJS & Asuransi',
    tglPengajuan: '14 Aug 2026',
    durasi: '4.0 Jam',
    poin: 4.0,
    vol: '5 Berkas',
    statusSla: 'On-Time',
    workflowStatus: 'Pending Checker (SME)',
    statusSelesai: 'Dalam Proses',
  },
  {
    id: 3,
    nomorRegistrasi: 'REQ-202608-05',
    pemohonNama: 'Budi Santoso',
    pemohonNip: '198812',
    subAktivitas: 'Verifikasi Berkas Cuti',
    tglPengajuan: '15 Aug 2026',
    durasi: '2.5 Jam',
    poin: 2.5,
    vol: '4 Berkas',
    statusSla: 'On-Time',
    workflowStatus: 'Pending Approver (Kadiv)',
    statusSelesai: 'Dalam Proses',
  },
])

export const useMcaWorkflow = () => {
  // Pending items are those that start with 'Pending'
  const pendingItems = computed(() => {
    return mcaList.value.filter(item =>
      item.workflowStatus === 'Pending Checker (SME)' || item.workflowStatus === 'Pending Approver (Kadiv)',
    )
  })

  // Reactive pending count
  const pendingCount = computed(() => pendingItems.value.length)

  // Actions
  const approveRequest = (id: number, catatan?: string) => {
    const item = mcaList.value.find(i => i.id === id)
    if (item) {
      item.workflowStatus = 'Approved'
      item.statusSelesai = 'Selesai'
      item.catatan = catatan
    }
  }

  const rejectRequest = (id: number, catatan?: string) => {
    const item = mcaList.value.find(i => i.id === id)
    if (item) {
      item.workflowStatus = 'Rejected'
      item.statusSelesai = 'Ditolak'
      item.catatan = catatan
    }
  }

  const requestRevision = (id: number, catatan?: string) => {
    const item = mcaList.value.find(i => i.id === id)
    if (item) {
      item.workflowStatus = 'Revisi'
      item.statusSelesai = 'Dalam Proses'
      item.catatan = catatan
    }
  }

  const addRequest = (payload: Omit<McaItem, 'id'>) => {
    const newId = mcaList.value.length > 0 ? Math.max(...mcaList.value.map(i => i.id)) + 1 : 1
    mcaList.value.unshift({
      ...payload,
      id: newId,
    })
  }

  return {
    mcaList,
    pendingItems,
    pendingCount,
    approveRequest,
    rejectRequest,
    requestRevision,
    addRequest,
  }
}
// coded by: Hita Pradipta Heroestyo
