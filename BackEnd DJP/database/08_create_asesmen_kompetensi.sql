CREATE TABLE IF NOT EXISTS public.asesmen_kompetensi (
    id              SERIAL PRIMARY KEY,
    periode         INTEGER,
    nik             VARCHAR(50),
    nama_pegawai    VARCHAR(200),
    jabatan_id      VARCHAR(100),
    nama_jabatan    VARCHAR(200),
    kode_kompetensi VARCHAR(50),
    nama_kompetensi VARCHAR(200),
    level_target    NUMERIC(5,2),
    level_aktual    NUMERIC(5,2),
    sumber_asesmen  VARCHAR(100),
    tanggal_asesmen DATE,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_ak_nik ON public.asesmen_kompetensi (nik);
CREATE INDEX IF NOT EXISTS idx_ak_nama ON public.asesmen_kompetensi (nama_pegawai);
CREATE INDEX IF NOT EXISTS idx_ak_kode ON public.asesmen_kompetensi (kode_kompetensi);
