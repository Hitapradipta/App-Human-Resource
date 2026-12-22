CREATE TABLE IF NOT EXISTS public.plafon_training (
    id              SERIAL PRIMARY KEY,
    divisi          VARCHAR(200) NOT NULL,
    id_divisi       VARCHAR(250) UNIQUE,
    plafond         NUMERIC(18,2) DEFAULT 0,
    tahun_anggaran  INTEGER NOT NULL,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_plafon_divisi ON public.plafon_training (divisi);
CREATE INDEX IF NOT EXISTS idx_plafon_tahun ON public.plafon_training (tahun_anggaran);
