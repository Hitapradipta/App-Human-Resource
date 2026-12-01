-- 04_seed_job_misi_aliases.sql
BEGIN;

-- Alias for 'Kepala Bagian Infrastruktur dan Keamanan' from 'Kepala Bagian Infrastruktur & Operasional TI'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Kepala Bagian Infrastruktur dan Keamanan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Kepala Bagian Infrastruktur & Operasional TI'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Kepala Bagian Infrastruktur dan Keamanan'
  );


-- Alias for 'Kepala Bagian Komunikasi Perusahaan dan Hub Pemangku Kepentingan' from 'Kepala Bagian Komunikasi Perusahaan dan Hubungan Pemangku Kepentingan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Kepala Bagian Komunikasi Perusahaan dan Hub Pemangku Kepentingan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Kepala Bagian Komunikasi Perusahaan dan Hubungan Pemangku Kepentingan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Kepala Bagian Komunikasi Perusahaan dan Hub Pemangku Kepentingan'
  );


-- Alias for 'Kepala Bagian Manajemen Kas dan Lukuiditas' from 'Senior Staf Manajemen Kas & Likuiditas'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Kepala Bagian Manajemen Kas dan Lukuiditas', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Manajemen Kas & Likuiditas'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Kepala Bagian Manajemen Kas dan Lukuiditas'
  );


-- Alias for 'Kepala Bagian Perencanaan & Pengembangan' from 'Kepala Bagian Pengembangan dan Perencanaan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Kepala Bagian Perencanaan & Pengembangan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Kepala Bagian Pengembangan dan Perencanaan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Kepala Bagian Perencanaan & Pengembangan'
  );


-- Alias for 'Kepala Bagian Perencanaan Strategis dan ESG' from 'Kepala Bagian Perencanaan Strategis dan Environmental, Social, & Governance (ESG)'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Kepala Bagian Perencanaan Strategis dan ESG', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Kepala Bagian Perencanaan Strategis dan Environmental, Social, & Governance (ESG)'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Kepala Bagian Perencanaan Strategis dan ESG'
  );


-- Alias for 'Kepala Bagian Structured Product dan Program Khusus' from 'Kepala Bagian Structured Product & Program Khusus'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Kepala Bagian Structured Product dan Program Khusus', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Kepala Bagian Structured Product & Program Khusus'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Kepala Bagian Structured Product dan Program Khusus'
  );


-- Alias for 'Kepala Divisi Manajemen Risiko & Kepatuhan' from 'Kepala Divisi Manajemen Risiko dan Kepatuhan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Kepala Divisi Manajemen Risiko & Kepatuhan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Kepala Divisi Manajemen Risiko dan Kepatuhan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Kepala Divisi Manajemen Risiko & Kepatuhan'
  );


-- Alias for 'Kepala Satuan Pengawasan Intern' from 'Kepala Satuan Pengawasan Internal'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Kepala Satuan Pengawasan Intern', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Kepala Satuan Pengawasan Internal'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Kepala Satuan Pengawasan Intern'
  );


-- Alias for 'Sekretaris Direksi' from 'Senior Staf Sekretaris Direksi'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Sekretaris Direksi', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Sekretaris Direksi'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Sekretaris Direksi'
  );


-- Alias for 'Sekretaris Perusahaan' from 'Kepala Divisi Sekretariat Perusahaan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Sekretaris Perusahaan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Kepala Divisi Sekretariat Perusahaan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Sekretaris Perusahaan'
  );


-- Alias for 'Staf Admin Kredit' from 'Senior Staf Admin Kredit'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Admin Kredit', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Admin Kredit'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Admin Kredit'
  );


-- Alias for 'Staf Admin Non Kredit' from 'Senior Staf Admin Non Kredit'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Admin Non Kredit', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Admin Non Kredit'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Admin Non Kredit'
  );


-- Alias for 'Staf Administrator Basis Data & Pengembangan Operasional' from 'Senior Staf Administrator Basis Data & Pengembangan Operasional'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Administrator Basis Data & Pengembangan Operasional', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Administrator Basis Data & Pengembangan Operasional'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Administrator Basis Data & Pengembangan Operasional'
  );


-- Alias for 'Staf Administrator Keamanan' from 'Senior Staf Administrator Keamanan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Administrator Keamanan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Administrator Keamanan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Administrator Keamanan'
  );


-- Alias for 'Staf Analis' from 'Senior Staf Analis'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Analis', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Analis'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Analis'
  );


-- Alias for 'Staf Analis TI' from 'Senior Staf Analis TI'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Analis TI', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Analis TI'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Analis TI'
  );


-- Alias for 'Staf Auditor' from 'Senior Staf Auditor'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Auditor', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Auditor'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Auditor'
  );


-- Alias for 'Staf Business Manager' from 'Senior Staf Business Manager Pembiayaan Grup I'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Business Manager', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Business Manager Pembiayaan Grup I'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Business Manager'
  );


-- Alias for 'Staf Business Manager Syariah' from 'Senior Staf Business Manager Pembiayaan Syariah'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Business Manager Syariah', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Business Manager Pembiayaan Syariah'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Business Manager Syariah'
  );


-- Alias for 'Staf EBA Retail' from 'Senior Staf EBA Retail'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf EBA Retail', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf EBA Retail'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf EBA Retail'
  );


-- Alias for 'Staf ESG, Evaluasi Kinerja dan Anak Perusahaan' from 'Senior Staf ESG & Evaluasi Kinerja dan Anak Usaha'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf ESG, Evaluasi Kinerja dan Anak Perusahaan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf ESG & Evaluasi Kinerja dan Anak Usaha'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf ESG, Evaluasi Kinerja dan Anak Perusahaan'
  );


-- Alias for 'Staf Enterprise Risk Management' from 'Senior Staf ERM'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Enterprise Risk Management', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf ERM'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Enterprise Risk Management'
  );


-- Alias for 'Staf Executive Assistant' from 'Senior Staf Executive Assitant'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Executive Assistant', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Executive Assitant'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Executive Assistant'
  );


-- Alias for 'Staf GCG & Kebijakan Internal' from 'Senior Staf GCG & Kebijakan Internal'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf GCG & Kebijakan Internal', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf GCG & Kebijakan Internal'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf GCG & Kebijakan Internal'
  );


-- Alias for 'Staf Hub Stakeholder dan Pelaporan' from 'Senior Staf Hub. Stakeholder & Pelaporan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Hub Stakeholder dan Pelaporan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Hub. Stakeholder & Pelaporan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Hub Stakeholder dan Pelaporan'
  );


-- Alias for 'Staf Hubungan International' from 'Senior Staf Hubungan Internasional'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Hubungan International', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Hubungan Internasional'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Hubungan International'
  );


-- Alias for 'Staf Hukum Bisnis' from 'Senior Staf Hukum Bisnis'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Hukum Bisnis', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Hukum Bisnis'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Hukum Bisnis'
  );


-- Alias for 'Staf Hukum Korporasi' from 'Senior Staf Hukum Korporasi'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Hukum Korporasi', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Hukum Korporasi'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Hukum Korporasi'
  );


-- Alias for 'Staf Infrastruktur & Pusat Data' from 'Senior Staf Infrastruktur & Pusat Data'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Infrastruktur & Pusat Data', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Infrastruktur & Pusat Data'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Infrastruktur & Pusat Data'
  );


-- Alias for 'Staf Jaringan & Operasional' from 'Senior Staf Jaringan & Operasional'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Jaringan & Operasional', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Jaringan & Operasional'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Jaringan & Operasional'
  );


-- Alias for 'Staf Kepatuhan' from 'Senior Staf Kepatuhan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Kepatuhan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Kepatuhan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Kepatuhan'
  );


-- Alias for 'Staf Komunikasi Korporasi' from 'Senior Staf Komunikasi Korporasi'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Komunikasi Korporasi', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Komunikasi Korporasi'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Komunikasi Korporasi'
  );


-- Alias for 'Staf Learning & Talent Development' from 'Senior Staf Learning & Talent Development'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Learning & Talent Development', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Learning & Talent Development'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Learning & Talent Development'
  );


-- Alias for 'Staf Manager Proyek & Jaminan Kualitas' from 'Senior Staf Manajer Proyek & Jaminan Kualitas Proyek'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Manager Proyek & Jaminan Kualitas', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Manajer Proyek & Jaminan Kualitas Proyek'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Manager Proyek & Jaminan Kualitas'
  );


-- Alias for 'Staf Manajemen Brand dan Aset Digital' from 'Senior Staf Manajemen Brand dan Asset Digital'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Manajemen Brand dan Aset Digital', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Manajemen Brand dan Asset Digital'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Manajemen Brand dan Aset Digital'
  );


-- Alias for 'Staf Manajemen Fasilitas' from 'Senior Staf Manajemen Fasilitas'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Manajemen Fasilitas', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Manajemen Fasilitas'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Manajemen Fasilitas'
  );


-- Alias for 'Staf Manajemen Proyek' from 'Senior Staf Manajemen Proyek'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Manajemen Proyek', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Manajemen Proyek'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Manajemen Proyek'
  );


-- Alias for 'Staf Manajemen Risiko Bisnis' from 'Senior Staf Manajemen Risiko Bisnis'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Manajemen Risiko Bisnis', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Manajemen Risiko Bisnis'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Manajemen Risiko Bisnis'
  );


-- Alias for 'Staf Manajemen Risiko Operasional' from 'Senior Staf Manajemen Risiko Operasional'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Manajemen Risiko Operasional', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Manajemen Risiko Operasional'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Manajemen Risiko Operasional'
  );


-- Alias for 'Staf Manajemen Stakeholder Internal' from 'Senior Staf Manajemen Stakeholder Internal'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Manajemen Stakeholder Internal', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Manajemen Stakeholder Internal'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Manajemen Stakeholder Internal'
  );


-- Alias for 'Staf Manajemen Vendor' from 'Senior Staf Manajemen Vendor'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Manajemen Vendor', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Manajemen Vendor'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Manajemen Vendor'
  );


-- Alias for 'Staf Pelaporan' from 'Senior Staf Pelaporan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Pelaporan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Pelaporan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Pelaporan'
  );


-- Alias for 'Staf Pelatihan & Pendampingan' from 'Senior Staf Pelatihan & Pendampingan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Pelatihan & Pendampingan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Pelatihan & Pendampingan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Pelatihan & Pendampingan'
  );


-- Alias for 'Staf Pengadaan' from 'Senior Staf Pengadaan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Pengadaan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Pengadaan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Pengadaan'
  );


-- Alias for 'Staf Pengelolaan Data Keuangan' from 'Senior Staf Pengelolaan Data Keuangan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Pengelolaan Data Keuangan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Pengelolaan Data Keuangan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Pengelolaan Data Keuangan'
  );


-- Alias for 'Staf Pengembang Sistem Aplikasi' from 'Senior Staf Pengembang Sistem'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Pengembang Sistem Aplikasi', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Pengembang Sistem'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Pengembang Sistem Aplikasi'
  );


-- Alias for 'Staf Pengembangan Komunitas (TJSL)' from 'Senior Staf Pengembangan Komunitas (TJSL)'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Pengembangan Komunitas (TJSL)', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Pengembangan Komunitas (TJSL)'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Pengembangan Komunitas (TJSL)'
  );


-- Alias for 'Staf Pengembangan Produk' from 'Senior Staf Pengembangan Produk'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Pengembangan Produk', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Pengembangan Produk'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Pengembangan Produk'
  );


-- Alias for 'Staf Penyelesaian Transaksi Bisnis & Operasional' from 'Senior Staf Penyelesaian Transaksi Bisnis & Operasional'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Penyelesaian Transaksi Bisnis & Operasional', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Penyelesaian Transaksi Bisnis & Operasional'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Penyelesaian Transaksi Bisnis & Operasional'
  );


-- Alias for 'Staf Perencanaan Pengadaan' from 'Senior Staf Perencanaan Pengadaan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Perencanaan Pengadaan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Perencanaan Pengadaan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Perencanaan Pengadaan'
  );


-- Alias for 'Staf Perencanaan Strategis' from 'Senior Staf Perencanaan Strategis'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Perencanaan Strategis', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Perencanaan Strategis'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Perencanaan Strategis'
  );


-- Alias for 'Staf Perencanaan dan Koordinator Proyek' from 'Senior Staf Perencanaan & Koordinator Proyek'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Perencanaan dan Koordinator Proyek', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Perencanaan & Koordinator Proyek'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Perencanaan dan Koordinator Proyek'
  );


-- Alias for 'Staf Perpajakan' from 'Senior Staf Perpajakan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Perpajakan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Perpajakan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Perpajakan'
  );


-- Alias for 'Staf Project Financial Specialist' from 'Senior Staf Project Finance Specialist'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Project Financial Specialist', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Project Finance Specialist'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Project Financial Specialist'
  );


-- Alias for 'Staf Project Officer' from 'Senior Staf Project Officer'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Project Officer', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Project Officer'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Project Officer'
  );


-- Alias for 'Staf Protokoler, Pengelolaan Arsip & Pelaporan' from 'Senior Staf Protokoler, Pengelolaan Arsip & Pelaporan'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Protokoler, Pengelolaan Arsip & Pelaporan', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Protokoler, Pengelolaan Arsip & Pelaporan'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Protokoler, Pengelolaan Arsip & Pelaporan'
  );


-- Alias for 'Staf Quality Assurance & Improvement Management' from 'Senior Staf Quality Assurance & Improvement Management'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Quality Assurance & Improvement Management', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Quality Assurance & Improvement Management'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Quality Assurance & Improvement Management'
  );


-- Alias for 'Staf Strategi & Arsitektur TI' from 'Senior Staf Strategi & Arsitektur TI'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf Strategi & Arsitektur TI', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf Strategi & Arsitektur TI'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf Strategi & Arsitektur TI'
  );


-- Alias for 'Staf TPRK & Homestay' from 'Senior Staf TPRK & Homestay'
INSERT INTO public.job_kompetensi (year, divisi, bagian, job_title, level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level)
SELECT year, divisi, bagian, 'Staf TPRK & Homestay', level_jabatan, kode_kompetensi, nama_kompetensi, kategori, standar_level
FROM public.job_kompetensi
WHERE job_title = 'Senior Staf TPRK & Homestay'
  AND NOT EXISTS (
    SELECT 1 FROM public.job_kompetensi WHERE job_title = 'Staf TPRK & Homestay'
  );

COMMIT;
-- coded by: Hita Pradipta Heroestyo
