export const djpNav = [
  { heading: 'MODUL APLIKASI' },
  {
    title: 'Struktur Organisasi',
    to: { name: 'master-data-struktur-organisasi' },
    icon: { icon: 'tabler-sitemap' },
  },
  {
    title: 'DJP',
    icon: { icon: 'tabler-file-description' },
    children: [
      {
        title: 'Master Data DJP',
        icon: { icon: 'tabler-database' },
        children: [
          {
            title: 'Tanggung Jawab Utama',
            to: { name: 'master-data-tanggung-jawab-utama' },
            icon: { icon: 'tabler-award' },
          },
          {
            title: 'Aktivitas & Sub',
            to: { name: 'master-data-aktivitas-sub' },
            icon: { icon: 'tabler-list-check' },
          },
          {
            title: 'Kompetensi',
            to: { name: 'master-data-kompetensi' },
            icon: { icon: 'tabler-brain' },
          },
          {
            title: 'Sertifikat',
            to: { name: 'master-data-sertifikat' },
            icon: { icon: 'tabler-certificate' },
          },
        ],
      },
      {
        title: 'Transaksi DJP',
        icon: { icon: 'tabler-arrows-exchange' },
        children: [
          {
            title: 'Input DJP Baru',
            to: { name: 'transaksi-input-djp' },
            icon: { icon: 'tabler-file-plus' },
          },
          {
            title: 'Assignment TJU Pegawai',
            to: { name: 'transaksi-assignment-tju' },
            icon: { icon: 'tabler-user-check' },
          },
          {
            title: 'Inbox MCA (Approval)',
            to: { name: 'transaksi-inbox-mca' },
            icon: { icon: 'tabler-inbox' },
          },
        ],
      },
      {
        title: 'Dokumen DJP',
        to: { name: 'monitoring-cetak-dokumen' },
        icon: { icon: 'tabler-file-text' },
      },
    ],
  },
  {
    title: 'People Report',
    icon: { icon: 'tabler-users' },
    children: [
      {
        title: 'Dashboard People Report',
        to: { name: 'people-report-dashboard' },
        icon: { icon: 'tabler-chart-pie' },
      },
      {
        title: 'Master Data People Report',
        to: { name: 'people-report-master' },
        icon: { icon: 'tabler-table' },
      },
      {
        title: 'Asesmen Kompetensi SHL',
        to: { name: 'shl-assessment' },
        icon: { icon: 'tabler-certificate' },
      },
    ],
  },
  {
    title: 'Realisasi & Training',
    icon: { icon: 'tabler-report-analytics' },
    children: [
      {
        title: 'Master Data',
        to: { name: 'realisasi-training', query: { view: 'masterdata' } },
        icon: { icon: 'tabler-database' },
      },
      {
        title: 'Dashboard',
        icon: { icon: 'tabler-chart-bar' },
        children: [
          {
            title: 'Pelatihan & Sertifikasi',
            to: { name: 'realisasi-training-dashboard' },
            icon: { icon: 'tabler-certificate' },
          },
        ],
      },
    ],
  },
  {
    title: 'ADMIN',
    icon: { icon: 'tabler-shield-cog' },
    children: [
      {
        title: 'Manajemen Akses User',
        icon: { icon: 'tabler-shield-lock' },
        to: { name: 'user-management-user-list' },
      },
      {
        title: 'Log History',
        icon: { icon: 'tabler-history' },
        to: { name: 'user-management-log-history' },
      },
      {
        title: 'Data Karyawan',
        icon: { icon: 'tabler-users' },
        to: { name: 'user-management-data-karyawan' },
      },
    ],
  },
]

export const adminTI = djpNav
export const adminMRK = djpNav
export const makerDivisi = djpNav
export const checkerDivisi = djpNav
export const mitra = djpNav

export default djpNav
// coded by: Hita Pradipta Heroestyo
