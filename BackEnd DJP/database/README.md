# Database Unifikasi DJP (djp_db)

Dokumentasi penyatuan 9 database parsial ke dalam 1 database tunggal PostgreSQL (`djp_db`).

## 1. Konfigurasi Koneksi Database
- **Host**: `localhost`
- **Port**: `5432`
- **User**: `postgres`
- **Password**: `H1t@09122003`
- **Database**: `djp_db`

## 2. Tabel-Tabel yang Digabungkan (9 Sumber)

| No | Nama Tabel di `djp_db` | Sumber Asli | File Export (.sql) | Jumlah Data (Rows) | Primary Key / ID |
|---|---|---|---|---|---|
| 1 | `job_misi` | DB `job_title` | `job_misi_202610280835.sql` | 80 | `id` (PK, Sequence) |
| 2 | `tju_import_staging` | DB `tju` | `tju_import_staging_202610280836.sql` | 528 | `id_tju` |
| 3 | `aktivita_pekerjaan` | DB `activity` | `aktivita_pekerjaan_202610280832.sql` | 2.720 | `id` (PK, Sequence) |
| 4 | `sertifikat` | DB `certificate` | `sertifikat_202610280833.sql` | 108 | `id_sert` (PK, Sequence) |
| 5 | `pengalaman_kerja` | DB `experience` | `pengalaman_kerja_202610280833.sql` | 98 | `id_exp` (PK, Sequence) |
| 6 | `pendidikan_kualifikasi` | DB `pendidikan` | `pendidikan_kualifikasi_202610280836.sql` | 246 | `id` (PK, Sequence) |
| 7 | `lingkungan_kerja` | DB `lingkungan` / `esg` | `lingkungan_kerja_202610280836.sql` | 38 | `id_lingkungan` (PK, Sequence) |
| 8 | `hubungan_internal` | DB `hubinternal` | `hubungan_internal_202610280834.sql` | 287 | `id` (PK, Sequence) |
| 9 | `hubungan_eksternal` | DB `hubexternal` | `hubungan_eksternal_202610280834.sql` | 230 | `id` (PK, Sequence) |

### Fitur Tambahan & Kompatibilitas:
- **View Kompatibilitas `aktivitas_pekerjaan`**: Dibuat view `public.aktivitas_pekerjaan` yang mereferensi `public.aktivita_pekerjaan` agar query dengan nama "aktivitas" maupun "aktivita" tetap berjalan mulus.
- **Tabel `esg_evaluasi`**: Dibuat tabel untuk mengakomodasi query indikator ESG pada service backend.
- **Sequence Auto-Increment**: Semua tabel dengan ID integer (`id`, `id_sert`, `id_exp`, `id_lingkungan`) telah memiliki sequence PostgreSQL yang nilainya diselaraskan dengan `MAX(id)` saat ini.

## 3. Berkas Skrip
- [`01_create_tables.sql`](file:///c:/Users/Hita%20Pradipta/Documents/SMF%20Internship/2026/APP%20DJP/BackEnd%20DJP/database/01_create_tables.sql): Skrip DDL pembuatan tabel dan sequence di `djp_db`.
- [`02_import_all_data.ps1`](file:///c:/Users/Hita%20Pradipta/Documents/SMF%20Internship/2026/APP%20DJP/BackEnd%20DJP/database/02_import_all_data.ps1): Skrip otomatis PowerShell untuk mengeksekusi DDL, import 9 file export `.sql`, reset sequence, dan verifikasi total baris data.
