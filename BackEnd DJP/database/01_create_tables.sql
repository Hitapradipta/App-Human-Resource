

-- 1. Table: job_misi
CREATE TABLE IF NOT EXISTS public.job_misi (
    id integer NOT NULL,
    job_title character varying(255) NOT NULL,
    misi text,
    penjelasan text,
    jenjang character varying(100),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT job_misi_pkey PRIMARY KEY (id)
);

CREATE SEQUENCE IF NOT EXISTS public.job_misi_id_seq;
ALTER TABLE public.job_misi ALTER COLUMN id SET DEFAULT nextval('public.job_misi_id_seq');
ALTER SEQUENCE public.job_misi_id_seq OWNED BY public.job_misi.id;

-- 2. Table: tju_import_staging
CREATE TABLE IF NOT EXISTS public.tju_import_staging (
    id_tju text,
    job_title text,
    tanggung_jawab_utama text,
    output text,
    kpi text,
    tingkat_kepentingan text,
    kewenangan text
);

-- 3. Table: aktivita_pekerjaan
CREATE TABLE IF NOT EXISTS public.aktivita_pekerjaan (
    id integer NOT NULL,
    job_title character varying(255) NOT NULL,
    tanggung_jawab_utama text NOT NULL,
    aktivitas text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT aktivita_pekerjaan_pkey PRIMARY KEY (id)
);

CREATE SEQUENCE IF NOT EXISTS public.aktivita_pekerjaan_id_seq;
ALTER TABLE public.aktivita_pekerjaan ALTER COLUMN id SET DEFAULT nextval('public.aktivita_pekerjaan_id_seq');
ALTER SEQUENCE public.aktivita_pekerjaan_id_seq OWNED BY public.aktivita_pekerjaan.id;

-- 4. Table: sertifikat
CREATE TABLE IF NOT EXISTS public.sertifikat (
    id_sert integer NOT NULL,
    job_title character varying(255) NOT NULL,
    nama_sertifikat text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT sertifikat_pkey PRIMARY KEY (id_sert)
);

CREATE SEQUENCE IF NOT EXISTS public.sertifikat_id_sert_seq;
ALTER TABLE public.sertifikat ALTER COLUMN id_sert SET DEFAULT nextval('public.sertifikat_id_sert_seq');
ALTER SEQUENCE public.sertifikat_id_sert_seq OWNED BY public.sertifikat.id_sert;

-- 5. Table: pengalaman_kerja
CREATE TABLE IF NOT EXISTS public.pengalaman_kerja (
    id_exp integer NOT NULL,
    job_title character varying(255) NOT NULL,
    lama_pengalaman character varying(100),
    bidang text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pengalaman_kerja_pkey PRIMARY KEY (id_exp)
);

CREATE SEQUENCE IF NOT EXISTS public.pengalaman_kerja_id_exp_seq;
ALTER TABLE public.pengalaman_kerja ALTER COLUMN id_exp SET DEFAULT nextval('public.pengalaman_kerja_id_exp_seq');
ALTER SEQUENCE public.pengalaman_kerja_id_exp_seq OWNED BY public.pengalaman_kerja.id_exp;

-- 6. Table: pendidikan_kualifikasi
CREATE TABLE IF NOT EXISTS public.pendidikan_kualifikasi (
    id integer NOT NULL,
    job_title character varying(255) NOT NULL,
    tingkat_pendidikan character varying(50),
    jurusan text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pendidikan_kualifikasi_pkey PRIMARY KEY (id)
);

CREATE SEQUENCE IF NOT EXISTS public.pendidikan_kualifikasi_id_seq;
ALTER TABLE public.pendidikan_kualifikasi ALTER COLUMN id SET DEFAULT nextval('public.pendidikan_kualifikasi_id_seq');
ALTER SEQUENCE public.pendidikan_kualifikasi_id_seq OWNED BY public.pendidikan_kualifikasi.id;

-- 7. Table: lingkungan_kerja
-- Note: Replace old empty UUID-based lingkungan_kerja if exists
DROP TABLE IF EXISTS public.lingkungan_kerja CASCADE;

CREATE TABLE public.lingkungan_kerja (
    id_lingkungan integer NOT NULL,
    job_title character varying(255) NOT NULL,
    lingkungan_kerja text NOT NULL,
    skala integer NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT lingkungan_kerja_pkey PRIMARY KEY (id_lingkungan)
);

CREATE SEQUENCE IF NOT EXISTS public.lingkungan_kerja_id_lingkungan_seq;
ALTER TABLE public.lingkungan_kerja ALTER COLUMN id_lingkungan SET DEFAULT nextval('public.lingkungan_kerja_id_lingkungan_seq');
ALTER SEQUENCE public.lingkungan_kerja_id_lingkungan_seq OWNED BY public.lingkungan_kerja.id_lingkungan;

-- 8. Table: hubungan_internal
CREATE TABLE IF NOT EXISTS public.hubungan_internal (
    id integer NOT NULL,
    job_title character varying(255) NOT NULL,
    hubungan_internal text NOT NULL,
    is_informatif boolean DEFAULT false,
    is_konsultatif boolean DEFAULT false,
    is_koordinatif boolean DEFAULT false,
    deskripsi text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT hubungan_internal_pkey PRIMARY KEY (id)
);

CREATE SEQUENCE IF NOT EXISTS public.hubungan_internal_id_seq;
ALTER TABLE public.hubungan_internal ALTER COLUMN id SET DEFAULT nextval('public.hubungan_internal_id_seq');
ALTER SEQUENCE public.hubungan_internal_id_seq OWNED BY public.hubungan_internal.id;

-- 9. Table: hubungan_eksternal
CREATE TABLE IF NOT EXISTS public.hubungan_eksternal (
    id integer NOT NULL,
    job_title character varying(255) NOT NULL,
    hubungan_eksternal text NOT NULL,
    is_informatif boolean DEFAULT false,
    is_konsultatif boolean DEFAULT false,
    is_koordinatif boolean DEFAULT false,
    deskripsi text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT hubungan_eksternal_pkey PRIMARY KEY (id)
);

CREATE SEQUENCE IF NOT EXISTS public.hubungan_eksternal_id_seq;
ALTER TABLE public.hubungan_eksternal ALTER COLUMN id SET DEFAULT nextval('public.hubungan_eksternal_id_seq');
ALTER SEQUENCE public.hubungan_eksternal_id_seq OWNED BY public.hubungan_eksternal.id;

-- Compatibility View: aktivitas_pekerjaan (supports both naming conventions)
DROP TABLE IF EXISTS public.aktivitas_pekerjaan CASCADE;
CREATE OR REPLACE VIEW public.aktivitas_pekerjaan AS
SELECT 
    id,
    job_title,
    tanggung_jawab_utama,
    aktivitas,
    created_at
FROM public.aktivita_pekerjaan;

-- 10. Table: esg_evaluasi
CREATE TABLE IF NOT EXISTS public.esg_evaluasi (
    id serial PRIMARY KEY,
    job_title character varying(255),
    indikator_esg text,
    target_evaluasi text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

-- 11. Table: mst_kompetensi (Master Kamus Kompetensi)
CREATE TABLE IF NOT EXISTS public.mst_kompetensi (
    id serial PRIMARY KEY,
    kode character varying(50) NOT NULL UNIQUE,
    nama character varying(255) NOT NULL,
    kategori character varying(255) NOT NULL,
    urutan integer NOT NULL DEFAULT 0,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);

-- 12. Table: mst_jabatan_kompetensi (Daftar Jabatan dalam Matriks)
CREATE TABLE IF NOT EXISTS public.mst_jabatan_kompetensi (
    id serial PRIMARY KEY,
    year character varying(10) DEFAULT '2025',
    divisi character varying(255),
    bagian character varying(255),
    job_title character varying(255) NOT NULL,
    level_jabatan character varying(50),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_mst_jabatan_kompetensi_title ON public.mst_jabatan_kompetensi(job_title);

-- 13. Table: job_kompetensi (Matriks Standar Kompetensi per Jabatan)
CREATE TABLE IF NOT EXISTS public.job_kompetensi (
    id serial PRIMARY KEY,
    year character varying(10) DEFAULT '2025',
    divisi character varying(255),
    bagian character varying(255),
    job_title character varying(255) NOT NULL,
    level_jabatan character varying(50),
    kode_kompetensi character varying(50) NOT NULL,
    nama_kompetensi character varying(255) NOT NULL,
    kategori character varying(255) NOT NULL,
    standar_level integer NOT NULL CHECK (standar_level >= 1 AND standar_level <= 5),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_job_kompetensi_job_title ON public.job_kompetensi(job_title);
CREATE INDEX IF NOT EXISTS idx_job_kompetensi_kode ON public.job_kompetensi(kode_kompetensi);
CREATE INDEX IF NOT EXISTS idx_job_kompetensi_kategori ON public.job_kompetensi(kategori);


-- 14. Table: djp_dokumen (Dokumen DJP, Versi, Histori & Approval)
CREATE TABLE IF NOT EXISTS public.djp_dokumen (
    id serial PRIMARY KEY,
    job_title character varying(255) NOT NULL,
    year integer NOT NULL DEFAULT 2026,
    version integer NOT NULL DEFAULT 1,
    status character varying(50) NOT NULL DEFAULT 'Firm', -- 'Firm', 'Histori', 'Draft', 'Menunggu Persetujuan Kabag', 'Menunggu Persetujuan Kadiv', 'Revisi', 'Ditolak'
    is_firm boolean NOT NULL DEFAULT true,
    parent_djp_id integer REFERENCES public.djp_dokumen(id),
    kode_dokumen character varying(100),
    direktorat character varying(255),
    divisi character varying(255),
    bagian character varying(255),
    jenjang character varying(100),
    atasan_langsung character varying(255),
    bawahan_langsung text,
    misi_jabatan text,
    penjelasan text,
    catatan_penyesuaian text,
    created_by character varying(100) DEFAULT 'Divisi SDM',
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    reviewed_by_kabag character varying(100),
    reviewed_kabag_at timestamp without time zone,
    approved_by_kadiv character varying(100),
    approved_kadiv_at timestamp without time zone,
    data_json jsonb
);

CREATE INDEX IF NOT EXISTS idx_djp_dokumen_job_title ON public.djp_dokumen(job_title);
CREATE INDEX IF NOT EXISTS idx_djp_dokumen_year ON public.djp_dokumen(year);
CREATE INDEX IF NOT EXISTS idx_djp_dokumen_status ON public.djp_dokumen(status);
CREATE INDEX IF NOT EXISTS idx_djp_dokumen_is_firm ON public.djp_dokumen(is_firm);
-- coded by: Hita Pradipta Heroestyo
