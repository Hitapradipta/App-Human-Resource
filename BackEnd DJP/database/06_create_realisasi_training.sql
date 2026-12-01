-- ============================================================
-- Table: realisasi_training
-- ============================================================
CREATE TABLE IF NOT EXISTS public.realisasi_training (
    id                              SERIAL PRIMARY KEY,
    nomor_induk_pegawai             VARCHAR(50),
    nama_karyawan                   VARCHAR(200) NOT NULL,
    fungsi_kerja                    VARCHAR(200),
    jabatan                         VARCHAR(200),
    unit_kerja                      VARCHAR(200),
    judul_pelatihan                 TEXT,
    mulai                           DATE,
    selesai                         DATE,
    metode                          VARCHAR(100),
    penyelenggara                   VARCHAR(200),
    jenis_pelatihan                 VARCHAR(100),
    kompetensi_utama                VARCHAR(200),
    kode_fungsi_kerja               VARCHAR(50),
    cluster_kompetensi              VARCHAR(200),
    kehadiran                       VARCHAR(50),
    biaya_akomodasi                 NUMERIC(18,2) DEFAULT 0,
    biaya_konsumsi                  NUMERIC(18,2) DEFAULT 0,
    biaya_transportasi              NUMERIC(18,2) DEFAULT 0,
    uang_saku                       NUMERIC(18,2) DEFAULT 0,
    biaya_training                  NUMERIC(18,2) DEFAULT 0,
    biaya_lainlain                  NUMERIC(18,2) DEFAULT 0,
    total                           NUMERIC(18,2) DEFAULT 0,
    tahun_anggaran                  INTEGER,
    jenis_kelamin                   VARCHAR(20),
    direktorat                      VARCHAR(200),
    pre_test                        NUMERIC(10,2) DEFAULT 0,
    post_test                       NUMERIC(10,2) DEFAULT 0,
    lulus_tidak_lulus               VARCHAR(50),
    nilai_evaluasi_pelaksanaan      NUMERIC(10,2) DEFAULT 0,
    status_pelatihan                VARCHAR(50),
    status_pembayaran               VARCHAR(50),
    jam_mulai                       TIME,
    jam_selesai                     TIME,
    jumlah_hari                     INTEGER DEFAULT 0,
    durasi_jam                      NUMERIC(10,2) DEFAULT 0,
    arahan_direksi                  VARCHAR(50),
    nip                             VARCHAR(50),
    created_at                      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at                      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_rt_tahun_anggaran ON public.realisasi_training (tahun_anggaran);
CREATE INDEX IF NOT EXISTS idx_rt_nama_karyawan ON public.realisasi_training (nama_karyawan);
CREATE INDEX IF NOT EXISTS idx_rt_unit_kerja ON public.realisasi_training (unit_kerja);
CREATE INDEX IF NOT EXISTS idx_rt_jenis_pelatihan ON public.realisasi_training (jenis_pelatihan);
-- coded by: Hita Pradipta Heroestyo
