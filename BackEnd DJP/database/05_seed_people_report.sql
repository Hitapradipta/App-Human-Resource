
DROP TABLE IF EXISTS public.people_report_improvement CASCADE;
DROP TABLE IF EXISTS public.people_report_certification CASCADE;
DROP TABLE IF EXISTS public.people_report_training CASCADE;
DROP TABLE IF EXISTS public.people_report_career CASCADE;
DROP TABLE IF EXISTS public.people_report_education CASCADE;
DROP TABLE IF EXISTS public.people_report CASCADE;

CREATE TABLE public.people_report (
    id SERIAL PRIMARY KEY,
    employee_id VARCHAR(50),
    nik VARCHAR(50),
    no_karyawan VARCHAR(50),
    nama VARCHAR(255) NOT NULL,
    posisi VARCHAR(255),
    jabatan VARCHAR(255),
    grade VARCHAR(100),
    pangkat VARCHAR(100),
    direktorat VARCHAR(255),
    divisi VARCHAR(255),
    fungsi_kerja VARCHAR(255),
    email VARCHAR(255),
    jenis_kelamin VARCHAR(20),
    tempat_lahir VARCHAR(100),
    tanggal_lahir VARCHAR(50),
    tanggal_first_join VARCHAR(50),
    status_kepegawaian VARCHAR(50),
    foto TEXT,
    
    -- Summary text columns
    pendidikan_summary TEXT,
    histori_career_summary TEXT,
    
    -- BSC Performance
    bsc_kategori_2022 VARCHAR(50),
    bsc_realisasi_2022 NUMERIC(8,4),
    bsc_kategori_2023 VARCHAR(50),
    bsc_realisasi_2023 NUMERIC(8,4),
    bsc_kategori_2024 VARCHAR(50),
    bsc_realisasi_2024 NUMERIC(8,4),
    
    -- Asesmen
    jml_handle_karyawan INTEGER,
    hasil_asesmen_shl VARCHAR(100),
    hasil_asesmen_ppm VARCHAR(100),
    tahun_asesmen VARCHAR(50),
    
    -- Area of improvement & gap
    area_of_improvement TEXT,
    intervensi_pelatihan TEXT,
    persentase_pemenuhan NUMERIC(6,2),
    
    -- Training & Sertifikasi raw text
    training_summary TEXT,
    sertifikasi_summary TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE public.people_report_education (
    id SERIAL PRIMARY KEY,
    people_report_id INT NOT NULL REFERENCES public.people_report(id) ON DELETE CASCADE,
    urutan INT DEFAULT 1,
    jenjang VARCHAR(50),
    institusi VARCHAR(255),
    jurusan VARCHAR(255),
    tahun VARCHAR(50)
);

CREATE TABLE public.people_report_career (
    id SERIAL PRIMARY KEY,
    people_report_id INT NOT NULL REFERENCES public.people_report(id) ON DELETE CASCADE,
    urutan INT DEFAULT 1,
    keterangan TEXT NOT NULL,
    posisi VARCHAR(255),
    perusahaan VARCHAR(255),
    periode VARCHAR(100)
);

CREATE TABLE public.people_report_training (
    id SERIAL PRIMARY KEY,
    people_report_id INT NOT NULL REFERENCES public.people_report(id) ON DELETE CASCADE,
    urutan INT DEFAULT 1,
    nama_pelatihan TEXT NOT NULL,
    tahun_anggaran VARCHAR(50) DEFAULT '2023'
);

CREATE TABLE public.people_report_certification (
    id SERIAL PRIMARY KEY,
    people_report_id INT NOT NULL REFERENCES public.people_report(id) ON DELETE CASCADE,
    urutan INT DEFAULT 1,
    nama_sertifikat TEXT NOT NULL,
    tahun_anggaran VARCHAR(50) DEFAULT '2023'
);

CREATE TABLE public.people_report_improvement (
    id SERIAL PRIMARY KEY,
    people_report_id INT NOT NULL REFERENCES public.people_report(id) ON DELETE CASCADE,
    urutan INT DEFAULT 1,
    area_of_improvement TEXT NOT NULL,
    intervensi_pelatihan TEXT,
    persentase_pemenuhan NUMERIC(6,2) DEFAULT 0
);

CREATE INDEX idx_people_report_nama ON public.people_report(nama);
CREATE INDEX idx_people_report_divisi ON public.people_report(divisi);
CREATE INDEX idx_people_report_nik ON public.people_report(nik);


        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            1, '1', '01005100427', '1005100427', 'Harya Narendra', 'Kepala Divisi Manajemen Kredit', 'Kepala Divisi', 'Grade 4 - Senior Vice President', 'Senior Vice President',
            'Direktorat Bisnis', 'Divisi Manajemen Kredit', 'Kepala Divisi Manajemen Kredit', 'harya.narendra@smf-indonesia.co.id', 'Laki-laki', 'Tegal',
            '1979-04-27', '2016-01-01', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQHRsZ_jJj7FoA/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1672809224346?e=1750896000&v=beta&t=1gMuD8KqT1VV2IhT2ak8_O4cBlQFGpC_t5mcWJqmWKg',
            'S1 Universitas Krisnadwipayana Jakarta
Jurusan Akuntansi', '1. DJLK, Departemen Keuangan, Staf Direktorat Perbankan dan Usaha Jasa Pembiayaan
2. Staf Akuntansi & Pelaporan di PT SMF, 2005 - 2008
3. Staf Divisi Marketing & Product Development di PT SMF, 2008 - 2011
4. Staf Divisi Sekuritisasi & Pembiayaan di PT SMF, 2011 - 2015
5. Kabag Divisi Sekuritisasi & Pembiayaan di PT SMF, 2015 - 2017
6. Plt. Kadiv MRK di PT SMF, 2017
7. Kadiv Pengembangan Bisnis di PT SMF, 2018 - 2021
8. Kadiv Sekuritisasi & Program Khusus di PT SMF, 2021 - 2024
9. Kadiv Manajemen Kredit di PT SMF, 2024 - sekarang',
            'Baik Sekali', 1.0352,
            'Baik Sekali', 1.105,
            NULL, NULL,
            11, '2', NULL, '2022',
            '1. Orientasi Pelanggan
2. Leadership
3. Creative Problem Solving
4. Kolaborasi
5. Digital Literasi', '1. Workshop Change Leader & Change Agent (2023) : Leadership
2. Executive Coaching, 2025 : Leadership, Creative Problem Solving', 40.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (1, 1, 'S1', 'S1 Universitas Krisnadwipayana Jakarta', 'Akuntansi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (1, 1, '1. DJLK, Departemen Keuangan, Staf Direktorat Perbankan dan Usaha Jasa Pembiayaan');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (1, 2, '2. Staf Akuntansi & Pelaporan di PT SMF, 2005 - 2008');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (1, 3, '3. Staf Divisi Marketing & Product Development di PT SMF, 2008 - 2011');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (1, 4, '4. Staf Divisi Sekuritisasi & Pembiayaan di PT SMF, 2011 - 2015');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (1, 5, '5. Kabag Divisi Sekuritisasi & Pembiayaan di PT SMF, 2015 - 2017');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (1, 6, '6. Plt. Kadiv MRK di PT SMF, 2017');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (1, 7, '7. Kadiv Pengembangan Bisnis di PT SMF, 2018 - 2021');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (1, 8, '8. Kadiv Sekuritisasi & Program Khusus di PT SMF, 2021 - 2024');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (1, 9, '9. Kadiv Manajemen Kredit di PT SMF, 2024 - sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (1, 1, '1. Orientasi Pelanggan', '1. Workshop Change Leader & Change Agent (2023) : Leadership', 40.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (1, 2, '2. Leadership', '2. Executive Coaching, 2025 : Leadership, Creative Problem Solving', 40.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (1, 3, '3. Creative Problem Solving', '1. Workshop Change Leader & Change Agent (2023) : Leadership
2. Executive Coaching, 2025 : Leadership, Creative Problem Solving', 40.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (1, 4, '4. Kolaborasi', '1. Workshop Change Leader & Change Agent (2023) : Leadership
2. Executive Coaching, 2025 : Leadership, Creative Problem Solving', 40.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (1, 5, '5. Digital Literasi', '1. Workshop Change Leader & Change Agent (2023) : Leadership
2. Executive Coaching, 2025 : Leadership, Creative Problem Solving', 40.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            2, '2', '12117111101', '12117111101', 'Asad Awami', 'Kepala Divisi SDM', 'Kepala Divisi', 'Grade 4 - Vice President', 'Vice President',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi SDM', 'Kepala Divisi SDM', 'asad.awami@smf-indonesia.co.id', 'Laki-laki', 'Kebumen',
            '1975-07-25', '2017-11-01', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5103AQFeiEhoyAFV8w/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1516967837861?e=1750896000&v=beta&t=EAjcQTEDywwavEH8xva9A-rpnrJqlVSyTlLBnrmC7tg',
            'D3 STAN
Jurusan Akuntansi

S2 Universitas STIKUBANK
Manajemen (Konsentrasi Keuangan)', '1. Audit di BPKP - 2017
2. Kepala SPI di PT SMF, 2018 - 2021
3. Kadiv SDM di PT SMF, Agt 2021 - sekarang',
            'Baik Sekali', 1.0303,
            'Baik Sekali', 1.0405,
            'Baik Sekali', 1.05,
            4, '3', NULL, '2022',
            '1. Orientasi Pelanggan
2. Creative Problem Solving
3. Digital Literasi', '1. HR Analytics (2024) : Digital Literasi
2.Mastering Generative AI & Promp Engineering(2024) : Digital Literasi
3. Executive Coaching (2025)', 33.33,
            'Environmental , Social, & Governance ISO 22301:2019 - Workshop Change Leader & Change Agent - Finance For Non Finance - Analisa Kredit Pemilikan Rumah (KPR) Benchmarking BPPK, Mandiri', 'Advanced Human Capital Accomplish (AHCA) - Qualified Risk Management Professional (QRMP)'
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (2, 1, 'D3', 'D3 STAN', 'Akuntansi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (2, 2, 'S2', 'S2 Universitas STIKUBANK', 'Manajemen (Konsentrasi Keuangan)', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (2, 1, '1. Audit di BPKP - 2017');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (2, 2, '2. Kepala SPI di PT SMF, 2018 - 2021');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (2, 3, '3. Kadiv SDM di PT SMF, Agt 2021 - sekarang');
                

                    INSERT INTO public.people_report_training (people_report_id, urutan, nama_pelatihan, tahun_anggaran)
                    VALUES (2, 1, 'Environmental , Social, & Governance ISO 22301:2019', '2023');
                    

                    INSERT INTO public.people_report_training (people_report_id, urutan, nama_pelatihan, tahun_anggaran)
                    VALUES (2, 2, 'Workshop Change Leader & Change Agent', '2023');
                    

                    INSERT INTO public.people_report_training (people_report_id, urutan, nama_pelatihan, tahun_anggaran)
                    VALUES (2, 3, 'Finance For Non Finance', '2023');
                    

                    INSERT INTO public.people_report_training (people_report_id, urutan, nama_pelatihan, tahun_anggaran)
                    VALUES (2, 4, 'Analisa Kredit Pemilikan Rumah (KPR) Benchmarking BPPK, Mandiri', '2023');
                    

                    INSERT INTO public.people_report_certification (people_report_id, urutan, nama_sertifikat, tahun_anggaran)
                    VALUES (2, 1, 'Advanced Human Capital Accomplish (AHCA)', '2023');
                    

                    INSERT INTO public.people_report_certification (people_report_id, urutan, nama_sertifikat, tahun_anggaran)
                    VALUES (2, 2, 'Qualified Risk Management Professional (QRMP)', '2023');
                    

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (2, 1, '1. Orientasi Pelanggan', '1. HR Analytics (2024) : Digital Literasi', 33.33);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (2, 2, '2. Creative Problem Solving', '2.Mastering Generative AI & Promp Engineering(2024) : Digital Literasi', 33.33);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (2, 3, '3. Digital Literasi', '3. Executive Coaching (2025)', 33.33);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            3, '3', '14919040422', '14919040422', 'Hilman Asyrofi', 'Kepala Divisi Tresuri & Hubungan Investor', 'Kepala Divisi', 'Grade 4 - Senior Vice President', 'Senior Vice President',
            'Direktorat Bisnis', 'Divisi Tresuri & Hubungan Investor', 'Kepala Divisi Tresuri & Hubungan Investor', 'hilman.asyrofi@smf-indonesia.co.id', 'Laki-laki', 'jakarta',
            '1979-01-09', '2019-04-22', 'Karyawan Tetap', 'https://smfpersero-my.sharepoint.com/personal/admin_sdm_smf-indonesia_co_id/Documents/1.%20SDM/Foto%20Kadiv/Hilman%20A.jpg',
            'SI Universitas Indonesia
Jurusan Akuntansi

S2 Indonesia Banking School (STIE LPPI)
Jurusan Manajemen', '1. Officer Development Program di Bank Mandiri 2002-2003
2. Treasury Product Development & Structuring Team Leader di Bank Danamon Indonesia, 2007-2009
3. Head of Sharia Treasury and ALCO di Bank Permata, Syariah Banking Group, 2009-2017
4. Treasury Manager di PT Paragon Technology & Innovation, 2017-2019 
5. Kadiv Tresuri & Hubungan Investor di PT SMF, 2019 - sekarang',
            'Baik Sekali', 1.0449,
            'Baik Sekali', 1.0934,
            'Baik Sekali', 1.09,
            5, '3', NULL, '2022',
            '1. Creative Problem Solving', NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (3, 1, 'S1', 'SI Universitas Indonesia', 'Akuntansi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (3, 2, 'S2', 'S2 Indonesia Banking School (STIE LPPI)', 'Manajemen', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (3, 1, '1. Officer Development Program di Bank Mandiri 2002-2003');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (3, 2, '2. Treasury Product Development & Structuring Team Leader di Bank Danamon Indonesia, 2007-2009');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (3, 3, '3. Head of Sharia Treasury and ALCO di Bank Permata, Syariah Banking Group, 2009-2017');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (3, 4, '4. Treasury Manager di PT Paragon Technology & Innovation, 2017-2019');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (3, 5, '5. Kadiv Tresuri & Hubungan Investor di PT SMF, 2019 - sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (3, 1, '1. Creative Problem Solving', NULL, 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            4, '4', '04708090921', '04708090921', 'Eka Septiana', 'Kepala Unit Usaha Syariah', 'Kepala Divisi', 'Grade 4 - Vice President', 'Vice President',
            'Deputi Direktur Pembiayaan & Syariah', 'Unit Usaha Syariah', 'Kepala Unit Usaha Syariah', 'eka.septiana@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1986-09-21', '2016-01-01', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQGEf--_nP_fcQ/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1634222378167?e=1750896000&v=beta&t=xueR6saBanBMSLizYUV7mIh7SOcVBBHcTNSmUB163Hg',
            'S1 STIE Adhy Niaga
Jurusan Manajemen

S2 Universitas Pelita Harapan
Jurusan Kenotariatan

S2 Universitas Indonesia
Jurusan Hukum', '1. Staff Divisi Sekretaris Perusahaan di PT SMF (Persero), (2008-2012)
2. Staff Divisi Sekuritisasi & Pembiayaan di PT SMF (Persero),  (2012-2017)
3. Staff Divisi Pembiayaan & Pengembangan Pasar di PT SMF (Persero), (2017-2018)
4. Staff Divisi Unit Usaha Syariah di PT SMF (Persero), (2018-2021)
5. Kepala Bagian Bank Umum & BPD, Divisi Pembiayaan di PT SMF (Persero),  (2022 – 2023)
6. Kepala Bagian Komersil, Divisi Pembiayaan di PT SMF (Persero), (2023 – 2025)
5. Kepaa Unit Usaha Syariah di PT SMF, 2025 - Sekarang',
            'Baik Sekali', 1.006,
            'Baik Sekali', 1.1553,
            'Baik Sekali', 1.03,
            13, '3.8571428571428572', NULL, '2024',
            '1. Digital Literasi
2. Global business Savvy', '1. Future Leader Development Program (2024) : Global Business Savvy
2. Introduction to AI(2024) : Digital Lierasi
3. Executive Coaching (2025) : Global Business Savvy', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (4, 1, 'S1', 'S1 STIE Adhy Niaga', 'Manajemen', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (4, 2, 'S2', 'S2 Universitas Pelita Harapan', 'Kenotariatan', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (4, 3, 'S2', 'S2 Universitas Indonesia', 'Hukum', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (4, 1, '1. Staff Divisi Sekretaris Perusahaan di PT SMF (Persero), (2008-2012)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (4, 2, '2. Staff Divisi Sekuritisasi & Pembiayaan di PT SMF (Persero),  (2012-2017)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (4, 3, '3. Staff Divisi Pembiayaan & Pengembangan Pasar di PT SMF (Persero), (2017-2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (4, 4, '4. Staff Divisi Unit Usaha Syariah di PT SMF (Persero), (2018-2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (4, 5, '5. Kepala Bagian Bank Umum & BPD, Divisi Pembiayaan di PT SMF (Persero),  (2022 – 2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (4, 6, '6. Kepala Bagian Komersil, Divisi Pembiayaan di PT SMF (Persero), (2023 – 2025)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (4, 7, '5. Kepaa Unit Usaha Syariah di PT SMF, 2025 - Sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (4, 1, '1. Digital Literasi', '1. Future Leader Development Program (2024) : Global Business Savvy', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (4, 2, '2. Global business Savvy', '2. Introduction to AI(2024) : Digital Lierasi', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            5, '5', NULL, NULL, 'Primasari Setya Ningrum', 'Sekretaris Perusahaan', 'Sekretaris Perusahaan', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, 'https://media.licdn.com/dms/image/v2/D5603AQHgnTfgSNnhBQ/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1712213696768?e=1750896000&v=beta&t=vRuSojHkifpMelqyFs1QGiC-2YRSNlOu_uspucslkhc',
            'S1 Universitas Gadjah Mada
Jurusan Akuntansi

S2 Bournemouth University
Jurusan International Finance', '1. Staf Sekuritisasi & Pembiayaan di PT SMF, 2017
2. Staf Pembelian KPR di PT SMF, 2018
3. Staf EBA Ritel di PT SMF, 2019 - 2020
4. Kabag Penugasan Khusus & EBA Ritel di PT SMF, 2021 - 2022
5. Sekretaris Perusahaan di PT SMF, 2022 - sekarang',
            'Baik Sekali', 1.06,
            'Baik Sekali', 1.0314,
            'Baik Sekali', 1.08,
            11, '3.8181818181818183', NULL, '2022',
            '1. Customer Focus
2. Team Work
3. Managing Work', '1. Visionary Leader Development Program (2024) : Team Work, Managing Work
2. Workshop Change Leader & Change Agent (2023) : Team Work', 66.67,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (5, 1, 'S1', 'S1 Universitas Gadjah Mada', 'Akuntansi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (5, 2, 'S2', 'S2 Bournemouth University', 'International Finance', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (5, 1, '1. Staf Sekuritisasi & Pembiayaan di PT SMF, 2017');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (5, 2, '2. Staf Pembelian KPR di PT SMF, 2018');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (5, 3, '3. Staf EBA Ritel di PT SMF, 2019 - 2020');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (5, 4, '4. Kabag Penugasan Khusus & EBA Ritel di PT SMF, 2021 - 2022');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (5, 5, '5. Sekretaris Perusahaan di PT SMF, 2022 - sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (5, 1, '1. Customer Focus', '1. Visionary Leader Development Program (2024) : Team Work, Managing Work', 66.67);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (5, 2, '2. Team Work', '2. Workshop Change Leader & Change Agent (2023) : Team Work', 66.67);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (5, 3, '3. Managing Work', '1. Visionary Leader Development Program (2024) : Team Work, Managing Work
2. Workshop Change Leader & Change Agent (2023) : Team Work', 66.67);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            6, '6', '10817020216', '10817020216', 'Aries Ridwanshah', 'Kepala Divisi Strategi dan Pengembangan Korporasi', 'Kepala Divisi', 'Grade 4 - Vice President', 'Vice President',
            'Direktorat Utama', 'Divisi Strategi & Pengembangan Korporasi', 'Kepala Divisi Strategi dan Pengembangan Korporasi', 'aries@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1981-04-18', '2017-02-16', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5103AQGz4_mxLfUpCw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1553751601352?e=1750896000&v=beta&t=UqQDdjIyMSellrF7EA5Zg1Q7Y6ZRqLVmWyIZKqgWw4g',
            'S1 Sekolah Tinggi Ekonomi Keuangan & Perbankan Indonesia (Universitas Trilogi)
Jurusan Manajemen Keuangan

S2 PPM Manajemen
Jurusan Keuangan', '1. Staf Strategic Mgt Office di PT SMF, 2017 - 2018
2. Koordinator/Kabag Pengembangan Bisnis di PT SMF, 2018 - 2021
3. Kadiv Pengembangan Bisnis di PT SMF, 2021 - sekarang',
            'Baik Sekali', 1.0554,
            'Baik Sekali', 1.0323,
            'Baik Sekali', 1.075,
            8, '3', NULL, '2022',
            '1. Digital Literasi
2. Innovation
3. Global Business Savvy
4. Leadership
5. Managing Work', '1. Visionary Leader Development Program : Global Business Savvy, Leadership, Innovation
2. Leadership MasterClass- The Art of Executions by Ella Massa Manik : Leadership
3.Mastering Generative AI & Prompt Engineering : Digital Literasi', 100.0,
            'Knowledge Management Awareness Workshop', 'Qualified Risk Management Professional (QRMP) -  Professional Financial Modeler (PFM)'
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (6, 1, 'S1', 'S1 Sekolah Tinggi Ekonomi Keuangan & Perbankan Indonesia (Universitas Trilogi)', 'Manajemen Keuangan', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (6, 2, 'S2', 'S2 PPM Manajemen', 'Keuangan', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (6, 1, '1. Staf Strategic Mgt Office di PT SMF, 2017 - 2018');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (6, 2, '2. Koordinator/Kabag Pengembangan Bisnis di PT SMF, 2018 - 2021');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (6, 3, '3. Kadiv Pengembangan Bisnis di PT SMF, 2021 - sekarang');
                

                    INSERT INTO public.people_report_training (people_report_id, urutan, nama_pelatihan, tahun_anggaran)
                    VALUES (6, 1, 'Knowledge Management Awareness Workshop', '2023');
                    

                    INSERT INTO public.people_report_certification (people_report_id, urutan, nama_sertifikat, tahun_anggaran)
                    VALUES (6, 1, 'Qualified Risk Management Professional (QRMP)', '2023');
                    

                    INSERT INTO public.people_report_certification (people_report_id, urutan, nama_sertifikat, tahun_anggaran)
                    VALUES (6, 2, 'Professional Financial Modeler (PFM)', '2023');
                    

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (6, 1, '1. Digital Literasi', '1. Visionary Leader Development Program : Global Business Savvy, Leadership, Innovation', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (6, 2, '2. Innovation', '2. Leadership MasterClass- The Art of Executions by Ella Massa Manik : Leadership', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (6, 3, '3. Global Business Savvy', '3.Mastering Generative AI & Prompt Engineering : Digital Literasi', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (6, 4, '4. Leadership', '1. Visionary Leader Development Program : Global Business Savvy, Leadership, Innovation
2. Leadership MasterClass- The Art of Executions by Ella Massa Manik : Leadership
3.Mastering Generative AI & Prompt Engineering : Digital Literasi', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (6, 5, '5. Managing Work', '1. Visionary Leader Development Program : Global Business Savvy, Leadership, Innovation
2. Leadership MasterClass- The Art of Executions by Ella Massa Manik : Leadership
3.Mastering Generative AI & Prompt Engineering : Digital Literasi', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            7, '7', '09816050509', '9816050509', 'R. Wisnu Prihartono', 'Kepala Satuan Pengawasan Intern', 'Kepala Divisi', 'Grade 4 - Vice President', 'Vice President',
            'Direktorat Utama', 'Satuan Pengawasan Intern', 'Kepala Satuan Pengawasan Intern', 'wisnu.prihartono@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1971-08-14', '2016-01-01', 'Karyawan Tetap', 'https://smfpersero-my.sharepoint.com/personal/admin_sdm_smf-indonesia_co_id/Documents/1.%20SDM/Foto%20Kadiv/Wisnu%20Prihartono.jpg',
            'S1 Universitas Indonesia
Jurusan Business Administration

S2 Universitas Indonesia
Perencanaan Ekonomi dan Kebijakan Pembangunan', '1. Pimpinan Unit Usaha Syariah di Bussan Auto Finance, 2015
2. Kadiv Riset & Perencanaan Strategis di PT SMF, 2017 - 2018
3. Kadiv MRK di PT SMF, 2018 - 2023
4. Kepala SPI di PT SMF, 2023 - sekarang',
            'Baik Sekali', 1.0471,
            'Baik Sekali', 1.051,
            'Baik Sekali', 1.02,
            3, '2', NULL, '2022',
            '1. Orientasi Pelanggan
2. Creative Problem Solving
3. Digital Literasi', '1.Introduction to AI (2024) : Digital Literasi
2.Mastering Generative AI & Prompt Engineering (2024) : Digital Literasi', 33.33,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (7, 1, 'S1', 'S1 Universitas Indonesia', 'Business Administration', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (7, 2, 'S2', 'S2 Universitas Indonesia', 'Perencanaan Ekonomi dan Kebijakan Pembangunan', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (7, 1, '1. Pimpinan Unit Usaha Syariah di Bussan Auto Finance, 2015');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (7, 2, '2. Kadiv Riset & Perencanaan Strategis di PT SMF, 2017 - 2018');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (7, 3, '3. Kadiv MRK di PT SMF, 2018 - 2023');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (7, 4, '4. Kepala SPI di PT SMF, 2023 - sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (7, 1, '1. Orientasi Pelanggan', '1.Introduction to AI (2024) : Digital Literasi', 33.33);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (7, 2, '2. Creative Problem Solving', '2.Mastering Generative AI & Prompt Engineering (2024) : Digital Literasi', 33.33);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (7, 3, '3. Digital Literasi', '1.Introduction to AI (2024) : Digital Literasi
2.Mastering Generative AI & Prompt Engineering (2024) : Digital Literasi', 33.33);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            8, '8', '11017040425', '11017040425', 'Tribudi Setiawan', 'Kepala Divisi Manajemen Risiko & Kepatuhan', 'Kepala Divisi', 'Grade 4 - Vice President', 'Vice President',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Manajemen Risiko & Kepatuhan', 'Kepala Divisi Manajemen Risiko & Kepatuhan', 'tribudi.setiawan@smf-indonesia.co.id', 'Laki-laki', 'Pontianak',
            '1987-03-12', '2017-04-25', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C4D03AQFP9oCxUbm80g/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1516811139960?e=1750896000&v=beta&t=OO0bMgFQnq6oAQtK3N7EIW5hPVi8eUdRRrWopXM1P8Q',
            'S1 Universitas Negeri Tanjungpura
Jurusan Manajemen Keuangan

S2 Perbanas Institute
Jurusan Manajemen', '1. Financial Advisory di PT. Bank Kalbar, 2009 - 2011
2. Auditor Internal di PT Bank Mega Tbk, 2012 - 2014
3. Quality Assurace di Bank BTPN Tbk, 2014 - 2015
4. Auditor Internal (Team Manager) di Bank Permata Tbk, 2015 2017
5. Auditor di PT SMF, 2017 - 2018 
6. Staf Enterprise Risk Management di PT SMF, 2019 - 2020
7. Kabag MR di PT SMF, 2021 - 2023
8. Kadiv MRK di PT SMF, 2023 - sekarang',
            'Baik Sekali', 1.0407,
            'Baik Sekali', 1.05,
            'Baik Sekali', 1.1,
            9, '3.6363636363636362', NULL, '2023',
            '1. Customer Focus
2. Global Business Savvy
3. Managing Work
4. Problem Solving Decision Making', '1. Visionary Leader Development Program (2024): Global Business Savvy, Managing Work, Problem Solving Decision Making', 75.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (8, 1, 'S1', 'S1 Universitas Negeri Tanjungpura', 'Manajemen Keuangan', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (8, 2, 'S2', 'S2 Perbanas Institute', 'Manajemen', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (8, 1, '1. Financial Advisory di PT. Bank Kalbar, 2009 - 2011');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (8, 2, '2. Auditor Internal di PT Bank Mega Tbk, 2012 - 2014');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (8, 3, '3. Quality Assurace di Bank BTPN Tbk, 2014 - 2015');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (8, 4, '4. Auditor Internal (Team Manager) di Bank Permata Tbk, 2015 2017');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (8, 5, '5. Auditor di PT SMF, 2017 - 2018');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (8, 6, '6. Staf Enterprise Risk Management di PT SMF, 2019 - 2020');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (8, 7, '7. Kabag MR di PT SMF, 2021 - 2023');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (8, 8, '8. Kadiv MRK di PT SMF, 2023 - sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (8, 1, '1. Customer Focus', '1. Visionary Leader Development Program (2024): Global Business Savvy, Managing Work, Problem Solving Decision Making', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (8, 2, '2. Global Business Savvy', '1. Visionary Leader Development Program (2024): Global Business Savvy, Managing Work, Problem Solving Decision Making', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (8, 3, '3. Managing Work', '1. Visionary Leader Development Program (2024): Global Business Savvy, Managing Work, Problem Solving Decision Making', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (8, 4, '4. Problem Solving Decision Making', '1. Visionary Leader Development Program (2024): Global Business Savvy, Managing Work, Problem Solving Decision Making', 75.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            9, '9', '08414080804', '8414080804', 'Bintar Andhy Prabowo', 'Kepala Divisi Pengadaan & Manajemen Aset', 'Kepala Divisi', 'Grade 4 - Vice President', 'Vice President',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Pengadaan & Manajemen Aset', 'Kepala Divisi Pengadaan & Manajemen Aset', 'bintar.prabowo@smf-indonesia.co.id', 'Laki-laki', 'Banjarmasin',
            '1989-04-21', '2016-01-01', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQH3-10n7-mnLg/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1576568263741?e=1750896000&v=beta&t=2Fo-Oa4EZxoiPJ4TT0htTjdN2GBSQ4EbA_n0rloA-L0',
            'S1 Universitas Brawijaya
Jurusan Akuntansi

S2 Universitas Gadjah Mada
Master of Business Administration', '1. Staf Tresuri di PT SMF, 2014 - 2017
2. Staf Money Market di PT SMF, 2018 - 2020
3. Kabag Tresuri di PT SMF, 2021 - 2023
4. Kadiv Pengadaan dan Manajemen Aset di PT SMF, 2023 - sekarang',
            'Baik Sekali', 1.1507,
            'Baik Sekali', 1.0307,
            'Baik Sekali', 1.1,
            8, '3.9090909090909092', NULL, '2023',
            '1. Customer Focus
2. Global Business Savvy', '1. Leadership Training for Result : Unleash Talent in Others(2023)
2. Visionary Leader Development Program (2024) : Global Business Savvy', 50.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (9, 1, 'S1', 'S1 Universitas Brawijaya', 'Akuntansi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (9, 2, 'S2', 'S2 Universitas Gadjah Mada', 'Master of Business Administration', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (9, 1, '1. Staf Tresuri di PT SMF, 2014 - 2017');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (9, 2, '2. Staf Money Market di PT SMF, 2018 - 2020');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (9, 3, '3. Kabag Tresuri di PT SMF, 2021 - 2023');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (9, 4, '4. Kadiv Pengadaan dan Manajemen Aset di PT SMF, 2023 - sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (9, 1, '1. Customer Focus', '1. Leadership Training for Result : Unleash Talent in Others(2023)', 50.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (9, 2, '2. Global Business Savvy', '2. Visionary Leader Development Program (2024) : Global Business Savvy', 50.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            10, '10', '16220040428', '16220040428', 'Soraya Ramly', 'Kepala Divisi Pembiayaan', 'Kepala Divisi', 'Grade 4 - Vice President', 'Vice President',
            'Deputi Direktur Pembiayaan & Syariah', 'Divisi Pembiayaan', 'Kepala Divisi Pembiayaan', 'soraya.ramly@smf-indonesia.co.id', 'Perempuan', 'Denpasar',
            '1982-10-29', '2020-04-28', 'Karyawan Tetap', 'https://smfpersero-my.sharepoint.com/personal/admin_sdm_smf-indonesia_co_id/Documents/1.%20SDM/Foto%20Kadiv/Soraya%20Ramly.jpg',
            'S1 Institut Teknologi Bandung
Jurusan Matematika', '1. Business Manager Mortgage CIMB Niaga Bogor 2005 - 2014
Area Sales Manager Consumer Lending di PT. Bank ArthaGraha International, Tbk 2014 - 2015
2. Senior Relatiosnship Manager SME di PT. Bank KEB Hana Indonesia 2015 - 2020
3. Kabag Pembiayaan di PT SMF, 2020 - 2023
4. Kadiv Manajemen Kredit di PT SMF, 2023 - 2024
5. Kadiv Sekuritisasi, KPBU dan Program Khusus di PT SMF, 2024 - sekarang',
            'Terpenuhi', 1.0015,
            'Baik Sekali', 1.0935,
            'Baik Sekali', 1.11,
            5, '3.8181818181818183', NULL, '2023',
            '1. Team Work
2. Managing Work', '1. Visionary Leader Development Program, 2023 : Team Work, Managing Work', 100.0,
            'Di relate ke dashboard training', 'Di relate ke dashboard training'
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (10, 1, 'S1', 'S1 Institut Teknologi Bandung', 'Matematika', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (10, 1, '1. Business Manager Mortgage CIMB Niaga Bogor 2005 - 2014');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (10, 2, 'Area Sales Manager Consumer Lending di PT. Bank ArthaGraha International, Tbk 2014 - 2015');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (10, 3, '2. Senior Relatiosnship Manager SME di PT. Bank KEB Hana Indonesia 2015 - 2020');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (10, 4, '3. Kabag Pembiayaan di PT SMF, 2020 - 2023');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (10, 5, '4. Kadiv Manajemen Kredit di PT SMF, 2023 - 2024');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (10, 6, '5. Kadiv Sekuritisasi, KPBU dan Program Khusus di PT SMF, 2024 - sekarang');
                

                    INSERT INTO public.people_report_training (people_report_id, urutan, nama_pelatihan, tahun_anggaran)
                    VALUES (10, 1, 'Di relate ke dashboard training', '2023');
                    

                    INSERT INTO public.people_report_certification (people_report_id, urutan, nama_sertifikat, tahun_anggaran)
                    VALUES (10, 1, 'Di relate ke dashboard training', '2023');
                    

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (10, 1, '1. Team Work', '1. Visionary Leader Development Program, 2023 : Team Work, Managing Work', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (10, 2, '2. Managing Work', '1. Visionary Leader Development Program, 2023 : Team Work, Managing Work', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            11, '11', '21422040404', '21422040404', 'Febrina Sri Wahyuni', 'Kepala Divisi Teknologi Informasi', 'Kepala Divisi', 'Grade 4 - Vice President', 'Vice President',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Teknologi Informasi', 'Kepala Divisi Teknologi Infromasi', 'febrina.wahyuni@smf-indonesia.co.id', 'Perempuan', 'Pekanbaru',
            '1980-02-12', '2022-04-04', 'Karyawan Tetap', 'https://smfpersero-my.sharepoint.com/personal/admin_sdm_smf-indonesia_co_id/Documents/1.%20SDM/Foto%20Kadiv/Febrina%20Sri%20Wahyuni.jpg',
            'S1 Universitas Mercu Buana 
Sistem Informasi', '1. IT Business Alliance Specialist (VP) di Bank KB Bukopin Tbk, 2003 - 2022
2. Kadiv TI di PT SMF, 2022 - sekarang',
            'Baik Sekali', 1.0885,
            'Baik Sekali', 1.083,
            'Baik Sekali', 1.0569,
            9, '3', NULL, '2022',
            '1. Leadership
2. Creative Problem Solving', '1. Visionary Leadership Development Program (2024) : Leadership, Creative Problem Solving', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (11, 1, 'S1', 'S1 Universitas Mercu Buana', 'Sistem Informasi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (11, 1, '1. IT Business Alliance Specialist (VP) di Bank KB Bukopin Tbk, 2003 - 2022');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (11, 2, '2. Kadiv TI di PT SMF, 2022 - sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (11, 1, '1. Leadership', '1. Visionary Leadership Development Program (2024) : Leadership, Creative Problem Solving', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (11, 2, '2. Creative Problem Solving', '1. Visionary Leadership Development Program (2024) : Leadership, Creative Problem Solving', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            12, '12', '20021121213', '20021121213', 'Heru Abrianta', 'Kepala Divisi Keuangan & Penyelesaian Transaksi', 'Kepala Divisi', 'Grade 4 - Vice President', 'Vice President',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Keuangan & Penyelesaian Transaksi', 'Kepala Divisi Keuangan & Penyelesaian Transaksi', 'heru.abrianta@smf-indonesia.co.id', 'Laki-laki', 'Yogyakarta',
            '1975-02-08', '2021-12-13', 'Karyawan Tetap', 'https://smfpersero-my.sharepoint.com/personal/admin_sdm_smf-indonesia_co_id/Documents/1.%20SDM/Foto%20Kadiv/Heru%20Abrianta.jpg',
            'D3 STAN
Jurusan Akuntansi

S2 Universitas Gadjah Mada
Jurusan Manajemen Asset dan Penilaian Properti', '1. Auditor di BPKP, 1995-2021 
2. Kepala SPI di PT SMF, 2021 - 2022
2. Kadiv Keuangan & Penyelesaian Transaksi di PT SMF, 2022 - sekarang',
            'Baik Sekali', 1.0417,
            'Baik Sekali', 1.0621,
            'Baik Sekali', 1.1,
            10, '4', NULL, '2021',
            NULL, NULL, 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (12, 1, 'D3', 'D3 STAN', 'Akuntansi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (12, 2, 'S2', 'S2 Universitas Gadjah Mada', 'Manajemen Asset dan Penilaian Properti', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (12, 1, '1. Auditor di BPKP, 1995-2021');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (12, 2, '2. Kepala SPI di PT SMF, 2021 - 2022');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (12, 3, '2. Kadiv Keuangan & Penyelesaian Transaksi di PT SMF, 2022 - sekarang');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            13, '13', '18521050503', '18521050503', 'Martin Daniel Siyaranamual', 'Kepala Divisi Riset Ekonomi', 'Kepala Divisi', 'Grade 4 - Vice President', 'Vice President',
            'Direktorat Utama', 'Divisi Riset Ekonomi', 'Kepala Divisi Riset Ekonomi', 'martin.siyaranamual@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1981-07-09', '2021-05-03', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5103AQGMGB1xFdZT3A/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1565951705958?e=1750896000&v=beta&t=8NRQQQ1ovMdupSwc2kbho02OjBFWCUmKH_pUcgI5Mlc',
            'S1 Universitas Padjadjaran (UNPAD)
Jurusan Ekonomi

S2 Toulouse School of Economics
Jurusan Ekonomi

S3 Universita Ca'' Foscari Venezia
Jurusan Ekonomi', '1. Dosen Fakultas Ekonomi Universitas Padjadjaran 2014 
2. Chief Of Economist di PT SMF, 2021
3. Kepala Divisi Riset Ekonomi di PT SMF, 2022 - sekarang',
            'Baik Sekali', 1.0589,
            'Baik Sekali', 1.0884,
            'Baik Sekali', 1.01,
            2, '3', NULL, '2021',
            '1. Orientasi Pelanggan
2. Problem Solving', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (13, 1, 'S1', 'S1 Universitas Padjadjaran (UNPAD)', 'Ekonomi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (13, 2, 'S2', 'S2 Toulouse School of Economics', 'Ekonomi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (13, 3, 'S3', 'S3 Universita Ca'' Foscari Venezia', 'Ekonomi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (13, 1, '1. Dosen Fakultas Ekonomi Universitas Padjadjaran 2014');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (13, 2, '2. Chief Of Economist di PT SMF, 2021');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (13, 3, '3. Kepala Divisi Riset Ekonomi di PT SMF, 2022 - sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (13, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (13, 2, '2. Problem Solving', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            14, '14', '03206101229', '03206101229', 'Dhesi Hariwati', 'Staf Manajemen Risiko Bisnis', 'Staff', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Manajemen Risiko & Kepatuhan', 'Staf Manajemen Risiko Bisnis', 'dhesi_h@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1977-12-29', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Universitas Islam Indonesia Jogja
Jurusan Ekonomi Akuntansi

S2 MM Universitas Gadjah Mada Jakarta
Jurusan Ekonomi', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2021',
            '1. orientasi Pelanggan
2. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (14, 1, 'S1', 'S1 Universitas Islam Indonesia Jogja', 'Ekonomi Akuntansi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (14, 2, 'S2', 'S2 MM Universitas Gadjah Mada Jakarta', 'Ekonomi', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (14, 1, '1. orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (14, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            15, '16', '03407010305', '3407010305', 'Adnan Lukmanul Hakim', 'Kepala Bagian Manajemen Aset', 'Kepala Bagian', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Pengadaan & Manajemen Aset', 'Kepala Bagian Manajemen Aset', 'adnan.hakim@smf-indonesia.co.id', 'Laki-laki', 'Indramayu',
            '1982-03-05', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Sekolah Tinggi Manajemen Informatika dan Komputer (STMIK) Bandung
Jurusan Teknik Informatika', '1. Associate Agency Promotion Bakrie Life di Bakri Life, April – September 2004
2. IT Asisten Laboratorium Jaringan Komputer di STMIK BANDUNG, 2004 - 2005
3. IT Programmer di PT Dekatama Centra, 2005 - 2007
4. IT Programmer di PT SMF Persero 2007
5. IT Infrastruktur & Operasional di PT SMF Persero
6. Divisi Teknologi Informasi di PT SMF Persero 
7. Kepala Bagian Divisi Pengadaan dan Manajemen Aset di PT SMF 2023 - Sekarang',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.63', NULL, '2023',
            '1. Team Work
2. Global Business Savvy
3. Leadership
4. Managing Work', '1. Future Leader Development Program', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (15, 1, 'S1', 'S1 Sekolah Tinggi Manajemen Informatika dan Komputer (STMIK) Bandung', 'Teknik Informatika', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (15, 1, '1. Associate Agency Promotion Bakrie Life di Bakri Life, April – September 2004');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (15, 2, '2. IT Asisten Laboratorium Jaringan Komputer di STMIK BANDUNG, 2004 - 2005');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (15, 3, '3. IT Programmer di PT Dekatama Centra, 2005 - 2007');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (15, 4, '4. IT Programmer di PT SMF Persero 2007');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (15, 5, '5. IT Infrastruktur & Operasional di PT SMF Persero');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (15, 6, '6. Divisi Teknologi Informasi di PT SMF Persero');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (15, 7, '7. Kepala Bagian Divisi Pengadaan dan Manajemen Aset di PT SMF 2023 - Sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (15, 1, '1. Team Work', '1. Future Leader Development Program', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (15, 2, '2. Global Business Savvy', '1. Future Leader Development Program', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (15, 3, '3. Leadership', '1. Future Leader Development Program', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (15, 4, '4. Managing Work', '1. Future Leader Development Program', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            16, '17', NULL, NULL, 'Mohammad Adi Prasetyo', 'Auditor', 'Auditor', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, NULL,
            'S1 Universitas Mercu Buana
Jurusan Akuntansi

S2 Universitas Muhammadiyah Prof.HAMKA 
Jurusan Marketing', '1. Account Payable di PT Multipolar Perkasa-Walmart Store Inc  1996 - 1997
2. Senior Auditor di Kantor Akuntan Publik Soejatna, Mulyana & Rekan-in association with Hall Chadwick Australia, 1997 - 2002
3.  Internal Audit di PT Permodalan Nasional Madani (persero), 2002 - 2007
4. Pernah menjabat sebagai Internal Audit, Treasury, Keuangan Operasional, Admin Kredit, Admin Non Kredit di PT SMF (Persero), 2007 - Sekarang',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2021',
            '1.Orientasi Pelanggan
2. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (16, 1, 'S1', 'S1 Universitas Mercu Buana', 'Akuntansi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (16, 2, 'S2', 'S2 Universitas Muhammadiyah Prof.HAMKA', 'Marketing', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (16, 1, '1. Account Payable di PT Multipolar Perkasa-Walmart Store Inc  1996 - 1997');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (16, 2, '2. Senior Auditor di Kantor Akuntan Publik Soejatna, Mulyana & Rekan-in association with Hall Chadwick Australia, 1997 - 2002');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (16, 3, '3.  Internal Audit di PT Permodalan Nasional Madani (persero), 2002 - 2007');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (16, 4, '4. Pernah menjabat sebagai Internal Audit, Treasury, Keuangan Operasional, Admin Kredit, Admin Non Kredit di PT SMF (Persero), 2007 - Sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (16, 1, '1.Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (16, 2, '2. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            17, '18', '04208021224', '04208021224', 'Bambang Chrissantoro', 'Kepala Bagian Perencanaan Strategis dan Anak Usaha', 'Kepala Bagian', 'Grade 3 - Assistant Vice President', 'Assistant Vice President',
            'Direktorat Utama', 'Divisi Strategi & Pengembangan Korporasi', 'Kepala Bagian Perencanaan Strategis & ESG', 'bambang@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1980-12-24', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Universitas Brawijaya
Jurusan Akuntansi

S2 Universitas Gadjah Mada
Master of Business Administration', '1. Senior Auditor di RSM Internasional-KAP Amir Abadi Jusuf, 2004 - 2008
2. Senior Staf Perpajakan di PT Sarana Multigriya Finansial, 2008 - 2009
3. Senior Staf Perpajakan dan Keuangan di PT Sarana Multigriya Finansial, 2009 - 2012
4. Manajer Keuangan dan Perpajakan di PT Sarana Multigriya Finansial, 2010 - 2014
5. Senior Manajer Akuntansi dan Keuangan di PT Sarana Multigriya Finansial, 2014 - 2015
6. Senior Manajer Keuangan dan Perpajakan di PT Sarana Multigriya Finansial, 2015 - 2020
7. Asisten VP Keuangan dan Perpajakan di PT Sarana Multigriya Finansial, 2021 - Sekarang',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2', NULL, '2022',
            '1. Orientasi Pelanggan
2. Penyelesaian Masalah Secara Kreatif', '1. Future Leader Development Program (2024)', 50.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (17, 1, 'S1', 'S1 Universitas Brawijaya', 'Akuntansi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (17, 2, 'S2', 'S2 Universitas Gadjah Mada', 'Master of Business Administration', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (17, 1, '1. Senior Auditor di RSM Internasional-KAP Amir Abadi Jusuf, 2004 - 2008');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (17, 2, '2. Senior Staf Perpajakan di PT Sarana Multigriya Finansial, 2008 - 2009');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (17, 3, '3. Senior Staf Perpajakan dan Keuangan di PT Sarana Multigriya Finansial, 2009 - 2012');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (17, 4, '4. Manajer Keuangan dan Perpajakan di PT Sarana Multigriya Finansial, 2010 - 2014');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (17, 5, '5. Senior Manajer Akuntansi dan Keuangan di PT Sarana Multigriya Finansial, 2014 - 2015');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (17, 6, '6. Senior Manajer Keuangan dan Perpajakan di PT Sarana Multigriya Finansial, 2015 - 2020');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (17, 7, '7. Asisten VP Keuangan dan Perpajakan di PT Sarana Multigriya Finansial, 2021 - Sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (17, 1, '1. Orientasi Pelanggan', '1. Future Leader Development Program (2024)', 50.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (17, 2, '2. Penyelesaian Masalah Secara Kreatif', '1. Future Leader Development Program (2024)', 50.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            18, '20', '05410051204', '5410051204', 'Dany Noor Isnaeni', 'Staf Administrator Keamanan', 'Staff', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Teknologi Informasi', 'Staf Administrator Keamanan', 'dany.noor@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1983-12-04', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Universitas Gunadarma
Jurusan Sistem Komputer

S2 Univesitas Gadjah Mada
Jurusan Manajemen', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2022',
            '1.Orientasi Pelanggan
2. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (18, 1, 'S1', 'S1 Universitas Gunadarma', 'Sistem Komputer', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (18, 2, 'S2', 'S2 Univesitas Gadjah Mada', 'Manajemen', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (18, 1, '1.Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (18, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            19, '21', '05711030625', '5711030625', 'Candra Nur Budiawan', 'Kepala Bagian Pembiayaan Syariah Komersial', 'Kepala Bagian', 'Grade 3 - Assistant Vice President', 'Assistant Vice President',
            'Deputi Direktur Pembiayaan & Syariah', 'Unit Usaha Syariah', 'Kepala Bagian Pembiayaan Syariah', 'candra.nba@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1989-06-25', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Universitas Indonesia
Jurusan Ilmu Administrasi Fiskal

S2 Univesitas Gadjah Mada
Jurusan Manajemen', '1. Capital Market Activity, Corporate financing, Invesment settlement, Asset-Liability Committee di PT SMF (Persero) 2010-2014
2. Marketing Relationship, Tim Struktur Finance dalam penerbitan sekuritisasi, Marketing Pembiayaan, Kredit Admin di PT SMF (Persero), 2014-2021
3. Manager Marketing Pembiayaan Syariah di PT SMF (Persero) 2021- 2023
4. Kepala Bagian Pembiayaan Syariah, di PT SMF (Persero) 2023 - Sekarang',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '3', NULL, '2023',
            '1. Global Business Savvy', '1. Future Leader Development Program (Global Business Savvy,2024)', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (19, 1, 'S1', 'S1 Universitas Indonesia', 'Ilmu Administrasi Fiskal', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (19, 2, 'S2', 'S2 Univesitas Gadjah Mada', 'Manajemen', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (19, 1, '1. Capital Market Activity, Corporate financing, Invesment settlement, Asset-Liability Committee di PT SMF (Persero) 2010-2014');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (19, 2, '2. Marketing Relationship, Tim Struktur Finance dalam penerbitan sekuritisasi, Marketing Pembiayaan, Kredit Admin di PT SMF (Persero), 2014-2021');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (19, 3, '3. Manager Marketing Pembiayaan Syariah di PT SMF (Persero) 2021- 2023');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (19, 4, '4. Kepala Bagian Pembiayaan Syariah, di PT SMF (Persero) 2023 - Sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (19, 1, '1. Global Business Savvy', '1. Future Leader Development Program (Global Business Savvy,2024)', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            20, '22', NULL, NULL, 'I Gusti Ayu Puti Shita Pangestuti', 'Staf Anak Perusahaan', 'Staf Anak Perusahaan', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, NULL,
            'S1 Universitas Diponegoro
Jurusan Akuntansi

S2 Universitas Gadjah Mada
Jurusan Manajemen', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2022',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (20, 1, 'S1', 'S1 Universitas Diponegoro', 'Akuntansi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (20, 2, 'S2', 'S2 Universitas Gadjah Mada', 'Manajemen', '');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            21, '23', '07112111010', '7112111010', 'Rangga Dasa Cipta Noor', 'Specialist Project Finance', 'Staff', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Bisnis', 'Divisi Structured Product & Program Khusus', 'Project Finance Specialist', 'rangga.noors@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1988-10-10', '2016-01-01', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQEgQShyt7_IGw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1624855930460?e=1753315200&v=beta&t=EDJ42Igcv4BnNS8a3iN7MSbBdOl_5Tvf97iUjnCry4w',
            'S1 Universitas Bakrie
Jurusan Business Management

S2 Universitas Indonesia
Jurusan Manajemen Keuangan Syariah', '1. Strategic Management Officer di PT SMF (Persero), Nov 2012 - Dec 2016
2. Securitization Structuring Analyst Manager di PT SMF (Persero), Jan 2017 - Dec 2019
3. Sr. Manager Securitization di PT SMF (Persero), Jan 2020 - Jul 2023
4. Sr. Manager Project Finance Specialist di PT SMF (Persero), Jul 2023 - Sekarang',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.7', NULL, '2024',
            '1. Achievement Orientation
2. Customer Focus
3. Managing Work', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (21, 1, 'S1', 'S1 Universitas Bakrie', 'Business Management', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (21, 2, 'S2', 'S2 Universitas Indonesia', 'Manajemen Keuangan Syariah', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (21, 1, '1. Strategic Management Officer di PT SMF (Persero), Nov 2012 - Dec 2016');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (21, 2, '2. Securitization Structuring Analyst Manager di PT SMF (Persero), Jan 2017 - Dec 2019');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (21, 3, '3. Sr. Manager Securitization di PT SMF (Persero), Jan 2020 - Jul 2023');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (21, 4, '4. Sr. Manager Project Finance Specialist di PT SMF (Persero), Jul 2023 - Sekarang');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (21, 1, '1. Achievement Orientation', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (21, 2, '2. Customer Focus', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (21, 3, '3. Managing Work', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            22, '24', '07213040415', '7213040415', 'Dudi Muhammad Nurdin', 'Kepala Bagian Perencanaan & Pengembangan', 'Kepala Bagian', 'Grade 3 - Assistant Vice President', 'Assistant Vice President',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Teknologi Informasi', 'Kepala Bagian Perencanaan & Pengembangan', 'dudi.nurdin@smf-indonesia.co.id', 'Laki-laki', 'Sukabumi',
            '1979-04-15', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Universitas Gunadarma 
Jurusan Teknologi Informasi', '1.  Staf Teknologi Informasi di Rumah Sakit Karya Bhakti, Bogor, 2001 - 2005
2. Technical Development Ms Dynamics AX 3.0, di PT. Sierad Produce, Tbk , Jakarta 2006 - 2007
3. Technical Consultant di PT. Intechsolusindo, Jakarta  (Oct 2007 – Nov 2008)
4. Head of Technical Consultant di PT. Renaissance Inovasi Global, Jakarta (Des 2008 – Oct 2011)
5. Head of Technical Application di PT Sreeya Sewu Indonesia, Tbk, Jakarta (Oct 2011 – 2013)
6. IT Planning & Program Analyst di PT SMF (Persero), (April 2013 – 2018)
7. IT Project Manager di PT SMF (Persero), (April 2019 – 2020)
8. Kepala Bagian Perencanaan dan Pengembangan Teknologi Informasi di PT SMF (Persero), (2021 – Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '4', NULL, '2021',
            '1. Penyelesaian Masalah Secara Kreatif', '1. Critical Thingking (2023)
2. Future Leader Development Program (2024)', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (22, 1, 'S1', 'S1 Universitas Gunadarma', 'Teknologi Informasi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (22, 1, '1.  Staf Teknologi Informasi di Rumah Sakit Karya Bhakti, Bogor, 2001 - 2005');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (22, 2, '2. Technical Development Ms Dynamics AX 3.0, di PT. Sierad Produce, Tbk , Jakarta 2006 - 2007');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (22, 3, '3. Technical Consultant di PT. Intechsolusindo, Jakarta  (Oct 2007 – Nov 2008)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (22, 4, '4. Head of Technical Consultant di PT. Renaissance Inovasi Global, Jakarta (Des 2008 – Oct 2011)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (22, 5, '5. Head of Technical Application di PT Sreeya Sewu Indonesia, Tbk, Jakarta (Oct 2011 – 2013)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (22, 6, '6. IT Planning & Program Analyst di PT SMF (Persero), (April 2013 – 2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (22, 7, '7. IT Project Manager di PT SMF (Persero), (April 2019 – 2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (22, 8, '8. Kepala Bagian Perencanaan dan Pengembangan Teknologi Informasi di PT SMF (Persero), (2021 – Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (22, 1, '1. Penyelesaian Masalah Secara Kreatif', '1. Critical Thingking (2023)', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            23, '25', NULL, NULL, 'Dhany Ramdhan Darmawan', 'Kepala Bagian Pengadaan', 'Kepala Bagian Pengadaan', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, NULL,
            'S1 Universitas Pasundan Bandung
Jurusan Administrasi Bisnis', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '3', NULL, '2021',
            '1.Orientasi Pelanggan
2.Penyelesaian Masalah Secara Kreatif', '1. Future Leader Development Program (2024)', 50.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (23, 1, 'S1', 'S1 Universitas Pasundan Bandung', 'Administrasi Bisnis', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (23, 1, '1.Orientasi Pelanggan', '1. Future Leader Development Program (2024)', 50.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (23, 2, '2.Penyelesaian Masalah Secara Kreatif', '1. Future Leader Development Program (2024)', 50.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            24, '26', NULL, NULL, 'Hutami Kumala Said B', 'Kepala Bagian Manajemen Proyek, Evaluasi Kinerja dan HI', 'Kepala Bagian Manajemen Proyek, Evaluasi Kinerja dan HI', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, NULL,
            'S1 Universitas Trisakti & Edit Cown University
Jurusan Akuntansi & Business Administration', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.8', NULL, '2022',
            '1. Achievement Orientation
2. Global Business Savvy
3. Managing Work
4. Problem Solving Decision Making', '1. Future Leader Development Program ( GBS, Managing Work, Problem Solving Decision Making), 2024', 75.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (24, 1, 'S1', 'S1 Universitas Trisakti & Edit Cown University', 'Akuntansi & Business Administration', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (24, 1, '1. Achievement Orientation', '1. Future Leader Development Program ( GBS, Managing Work, Problem Solving Decision Making), 2024', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (24, 2, '2. Global Business Savvy', '1. Future Leader Development Program ( GBS, Managing Work, Problem Solving Decision Making), 2024', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (24, 3, '3. Managing Work', '1. Future Leader Development Program ( GBS, Managing Work, Problem Solving Decision Making), 2024', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (24, 4, '4. Problem Solving Decision Making', '1. Future Leader Development Program ( GBS, Managing Work, Problem Solving Decision Making), 2024', 75.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            25, '27', '07513060814', '7513060814', 'Rizal Efendi', 'Staf Penyelesaian Transaksi Bisnis & Operasional', 'Staff', 'Grade 1 - Senior Associate', 'Senior Associate',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Keuangan & Penyelesaian Transaksi', 'Staf Pelaporan', 'rizal.efendi@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1982-08-14', '2016-01-01', 'Karyawan Tetap', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.63', '2022',
            '1. Orientasi Pelanggan
2. Kepemimpinan
3.Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (25, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (25, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (25, 3, '3.Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            26, '28', '07613060207', '07613060207', 'Suyanto', 'Staf Manajemen Fasilitas', 'Staff', 'Grade 1 - Senior Associate', 'Senior Associate',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Pengadaan & Manajemen Aset', 'Staf Manajemen Fasilitas', 'suyanto@smf-indonesia.co.id', 'Laki-laki', 'Ngawi',
            '1979-02-02', '2016-01-01', 'Karyawan Tetap', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.63', '2022',
            '1. Orientasi Pelanggan
2. Kepemimpinan
3.Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (26, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (26, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (26, 3, '3.Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            27, '29', '08014040403', '08014040403', 'Arief Hidayat', 'Kepala Bagian TJSL & Pengembangan Komunitas', 'Kepala Bagian', 'Grade 3 - Assistant Vice President', 'Assistant Vice President',
            'Direktorat Utama', 'Sekretariat Perusahaan', 'Kepala Bagian TJSL & Pengembangan Komunitas', 'arief.hidayat@smf-indonesia.co.id', 'Laki-laki', 'Bogor',
            '1985-08-20', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Universitas Bina Niaga Indonesia
Jurusan Ekonomi', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.7', NULL, '2022',
            '1. Customer Focus
2. Global Business Savvy
3. Managing Work
4. Problem Solving Decision Making', '1. Crticical Thingking (Problem solving, decision making), 2023
2. Future Leader Development Program ( 2, 3,4 )2024', 75.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (27, 1, 'S1', 'S1 Universitas Bina Niaga Indonesia', 'Ekonomi', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (27, 1, '1. Customer Focus', '1. Crticical Thingking (Problem solving, decision making), 2023', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (27, 2, '2. Global Business Savvy', '2. Future Leader Development Program ( 2, 3,4 )2024', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (27, 3, '3. Managing Work', '1. Crticical Thingking (Problem solving, decision making), 2023
2. Future Leader Development Program ( 2, 3,4 )2024', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (27, 4, '4. Problem Solving Decision Making', '1. Crticical Thingking (Problem solving, decision making), 2023
2. Future Leader Development Program ( 2, 3,4 )2024', 75.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            28, '30', '08214060602', '8214060602', 'Helda Helmy', 'Sekretaris Direksi', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Utama', 'Sekretariat Perusahaan', 'Sekretaris Direksi', 'helda.helmy@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1972-10-30', '2016-01-01', 'Karyawan Tetap', NULL,
            'D3 Akademi Sekretaris Tarakanita
Jurusan Kesekretariatan', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2022',
            '1. Kepemimpinan
2. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (28, 1, 'D3', 'D3 Akademi Sekretaris Tarakanita', 'Kesekretariatan', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (28, 1, '1. Kepemimpinan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (28, 2, '2. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            29, '31', '08314070701', '8314070701', 'Dyah Ratna Anggraini', 'Kepala Bagian Manajemen Risiko', 'Kepala Bagian', 'Grade 3 - Assistant Vice President', 'Assistant Vice President',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Manajemen Risiko & Kepatuhan', 'Kepala Bagian Manajemen Risiko', 'dyah.anggraini@smf-indonesia.co.id', 'Perempuan', 'Surabaya',
            '1983-08-02', '2016-01-01', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQEX5XkdTSM_LA/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1718264474493?e=1753315200&v=beta&t=k4b9pXUOp-v1b4kY7DXd6E9O7zSnVmMEMAlg56cFFvU',
            'S1 Universitas Airlangga
Jurusan Ilmu Ekonomi Studi Pembangunan

S2 Universitas Prasetya Mulia
Jurusan Manajemen Bisnis', '1. HR Supervisor, PT Insera Sena, Sidoarjo Jawa Timur, Indonesia (2006 - 2008)
2. Officer Development Program, PT Bank Rakyat Indonesia, Jakarta, DKI Jakarta , Indonesia (2008 - 2009)
3. Assistant Manager Corporate University, PT Bank Rakyat Indonesia, Jakarta, DKI Jakarta, Indonesia (2009 - 2013)
4. People Development Manager, PT Mandiri Tunas Finance, Jakarta, DKI Jakarta, Indonesia (2013 - 2014)
5. Acting as HR & GA Division Head, PT Sarana Multigriya Finansial, Jakarta, DKI Jakarta, Indonesia (2021 - 2021)
6. Human Capital Department Head, PT Sarana Multigriya Finansial, Jakarta, DKI Jakarta, Indonesia (2014 - 2023)
7. Risk Management Department Head, PT Sarana Multigriya Finansial, Jakarta, DKI Jakarta, Indonesia (2023 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '4', NULL, '2022',
            '1. Penyelesaian Masalah Secara Kreatif', '1. Future Leader Development Program (2024)', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (29, 1, 'S1', 'S1 Universitas Airlangga', 'Ilmu Ekonomi Studi Pembangunan', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (29, 2, 'S2', 'S2 Universitas Prasetya Mulia', 'Manajemen Bisnis', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (29, 1, '1. HR Supervisor, PT Insera Sena, Sidoarjo Jawa Timur, Indonesia (2006 - 2008)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (29, 2, '2. Officer Development Program, PT Bank Rakyat Indonesia, Jakarta, DKI Jakarta , Indonesia (2008 - 2009)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (29, 3, '3. Assistant Manager Corporate University, PT Bank Rakyat Indonesia, Jakarta, DKI Jakarta, Indonesia (2009 - 2013)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (29, 4, '4. People Development Manager, PT Mandiri Tunas Finance, Jakarta, DKI Jakarta, Indonesia (2013 - 2014)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (29, 5, '5. Acting as HR & GA Division Head, PT Sarana Multigriya Finansial, Jakarta, DKI Jakarta, Indonesia (2021 - 2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (29, 6, '6. Human Capital Department Head, PT Sarana Multigriya Finansial, Jakarta, DKI Jakarta, Indonesia (2014 - 2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (29, 7, '7. Risk Management Department Head, PT Sarana Multigriya Finansial, Jakarta, DKI Jakarta, Indonesia (2023 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (29, 1, '1. Penyelesaian Masalah Secara Kreatif', '1. Future Leader Development Program (2024)', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            30, '32', '08614080811', '08614080811', 'Cahaya Namira Mundisari', 'Staf Manajemen Kas & Likuiditas', 'Kepala Bagian', 'Grade 3 - Assistant Vice President', 'Assistant Vice President',
            'Direktorat Bisnis', 'Divisi Tresuri & Hubungan Investor', 'Kepala Bagian Manajemen Kas & Likuiditas', 'cahaya.mundisari@smf-indonesia.co.id', 'Perempuan', 'Ujung Pandang',
            '1988-07-25', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Universitas Gadjah Mada
Jurusan Akuntansi

S2 Universitas Gadjah Mada
Master of Business Administration', '1. Management Trainee, PT. Asuransi Mitra Pelindung Mustika, General Insurance  & Wakil Kepala Kantor Perwakilan, PT. Asuransi Mitra Pelindung Mustika, Makassar (2012 – 2014)
2. PT Sarana Multigriya Finansial (Persero)
Treasury Division (2014 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, NULL, '2025',
            '1. Achievement Or
2. Digital Literasi
3. Managing Work
4. Problem Solving Decision Making
5.Anayltical Thingking
6. Information Seeking', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (30, 1, 'S1', 'S1 Universitas Gadjah Mada', 'Akuntansi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (30, 2, 'S2', 'S2 Universitas Gadjah Mada', 'Master of Business Administration', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (30, 1, '1. Management Trainee, PT. Asuransi Mitra Pelindung Mustika, General Insurance  & Wakil Kepala Kantor Perwakilan, PT. Asuransi Mitra Pelindung Mustika, Makassar (2012 – 2014)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (30, 2, '2. PT Sarana Multigriya Finansial (Persero)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (30, 3, 'Treasury Division (2014 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (30, 1, '1. Achievement Or', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (30, 2, '2. Digital Literasi', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (30, 3, '3. Managing Work', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (30, 4, '4. Problem Solving Decision Making', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (30, 5, '5.Anayltical Thingking', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (30, 6, '6. Information Seeking', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            31, '33', NULL, NULL, 'Widya Estiningrum', 'Deputi Direktur Pembiayaan & Syariah', 'Deputi Direktur Pembiayaan & Syariah', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, 'https://media.licdn.com/dms/image/v2/C4D03AQGqDOtZLk-rOw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1517619232023?e=1753315200&v=beta&t=7uHHKD7-ZJWUBRUQ4O10-WuG2eJ6BArguZT5iSzjRE4',
            'S1 STIE Adhy Niaga
Jurusan Manajemen

S2 Universitas Indonesia
Jurusan Keuangan', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.71', '2025',
            'All Kompetensi DD (managerial)', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (31, 1, 'S1', 'S1 STIE Adhy Niaga', 'Manajemen', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (31, 2, 'S2', 'S2 Universitas Indonesia', 'Keuangan', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (31, 1, 'All Kompetensi DD (managerial)', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            32, '34', '09015060604', '09015060604', 'Bhobby Akbar', 'Kepala Bagian Hukum Bisnis', 'Kepala Divisi', 'Grade 3 - Senior Assistant Vice President', 'Senior Assistant Vice President',
            'Direktorat Bisnis', 'Divisi Structured Product, Program Khusus & Hukum', 'Kepala Divisi Structured Product, Program Khusus & Hukum', 'bhobby.akbar@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1990-06-17', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Universitas Trisakti 
Jurusan Ilmu Hukum', '1. Section Manager Fresh Department, di PT. Hero Supermarket. Tbk (2012 - 2013)
2. Junior Lawye di Pilipus Tarigan Law Offic (2013 - 2014)
3. Legal Office di PT Asuransi Ekspor Indonesia (Persero) (2014 - 2015)
4. Sr. Asst Vice President – Legal, since July 2024 di PT SMF (Persero) (2015 - Sekerang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, NULL, '2024',
            '1. Customer Focus
2. Global Business Savvy
3. Leadership
4. Problem Solving Decision Making
5. Analytical Thingking', '1. Future Leader Development Program (2,3, 4, 5)', 80.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (32, 1, 'S1', 'S1 Universitas Trisakti', 'Ilmu Hukum', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (32, 1, '1. Section Manager Fresh Department, di PT. Hero Supermarket. Tbk (2012 - 2013)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (32, 2, '2. Junior Lawye di Pilipus Tarigan Law Offic (2013 - 2014)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (32, 3, '3. Legal Office di PT Asuransi Ekspor Indonesia (Persero) (2014 - 2015)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (32, 4, '4. Sr. Asst Vice President – Legal, since July 2024 di PT SMF (Persero) (2015 - Sekerang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (32, 1, '1. Customer Focus', '1. Future Leader Development Program (2,3, 4, 5)', 80.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (32, 2, '2. Global Business Savvy', '1. Future Leader Development Program (2,3, 4, 5)', 80.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (32, 3, '3. Leadership', '1. Future Leader Development Program (2,3, 4, 5)', 80.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (32, 4, '4. Problem Solving Decision Making', '1. Future Leader Development Program (2,3, 4, 5)', 80.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (32, 5, '5. Analytical Thingking', '1. Future Leader Development Program (2,3, 4, 5)', 80.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            33, '35', '09115070703', '9115070703', 'Sahrul Haetamy Ananto', 'Staf Pengembangan Komunitas (TJSL)', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Utama', 'Sekretariat Perusahaan', 'Staf Pengembangan Komunitas (TJSL)', 'sahrul.ananto@smf-indonesia.co.id', 'Laki-laki', 'Bandung',
            '1985-10-15', '2016-01-01', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D4D03AQHfvM3pYuNJUw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1681786776784?e=1753315200&v=beta&t=SIJRYeUceuda7Xo1S6u90b7twDZdiOHDQIXflc59j48',
            'S1 Universitas Padjadjaran
Jurusan Jurnalistik

S2 Universitas Indonesia
Jurusan Manajemen', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2022',
            '1. Orientasi Pelanggan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (33, 1, 'S1', 'S1 Universitas Padjadjaran', 'Jurnalistik', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (33, 2, 'S2', 'S2 Universitas Indonesia', 'Manajemen', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (33, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            34, '36', '09315101001', '9315101001', 'Deandra Novendrea Rangkuti', 'Staf Business Manager', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Deputi Direktur Pembiayaan & Syariah', 'Divisi Pembiayaan', 'Staf Business Manager', 'deandra@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1992-11-30', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Universtias Nasional
Jurusan Ilmu Hukum', '1. LEGAL & GOVERNMENT RELATION STAFF di PT Sarana Multigriya Finansial (Persero) (Aug 2015 - Jan 2017)
2. SPECIALIST CORPORATE LEGAL di PT Sarana Multigriya Finansial (Persero) (Jan 2017 - Jan 2020)
3. GOOD CORPORATE GOVERNANCE & QUALITY MANAGEMENT SPECIALIST di PT Sarana Multigriya Finansial (Persero) (Jan 2020 - Jul 2021)
4. SHARIA NETWORK DEVELOPMENT di PT Sarana Multigriya Finansial (Perero) (Jul 2021 - Present)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2021',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (34, 1, 'S1', 'S1 Universtias Nasional', 'Ilmu Hukum', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (34, 1, '1. LEGAL & GOVERNMENT RELATION STAFF di PT Sarana Multigriya Finansial (Persero) (Aug 2015 - Jan 2017)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (34, 2, '2. SPECIALIST CORPORATE LEGAL di PT Sarana Multigriya Finansial (Persero) (Jan 2017 - Jan 2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (34, 3, '3. GOOD CORPORATE GOVERNANCE & QUALITY MANAGEMENT SPECIALIST di PT Sarana Multigriya Finansial (Persero) (Jan 2020 - Jul 2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (34, 4, '4. SHARIA NETWORK DEVELOPMENT di PT Sarana Multigriya Finansial (Perero) (Jul 2021 - Present)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            35, '37', '09416020219', '9416020219', 'Awwalina Ghaida Ristyati', 'Staf Manajemen Risiko Bisnis', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Manajemen Risiko & Kepatuhan', 'Staf Manajemen Risiko Bisnis', 'awwalina.risty@smf-indonesia.co.id', 'Perempuan', 'Sukoharjo',
            '1993-09-19', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Universitas Gadjah Mada
Jurusan Statistika', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2021',
            '1. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (35, 1, 'S1', 'S1 Universitas Gadjah Mada', 'Statistika', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (35, 1, '1. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            36, '38', '09616040415', '9616040415', 'Rizki Maulida', 'Staf Human Capital Business Partner', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi SDM', 'Staf Human Capital Business Partner', 'rizki.maulida@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1990-10-08', '2016-01-01', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQGPt4QI7QV57A/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1726798485538?e=1753315200&v=beta&t=_0267iZpaG6CQERwtCuSVSSLx_rqCu5TlrjMMM6tml0',
            'S1 Universitas Jenderal Soedirman
Jurusan MIPA Biologi

S2 Universitas Muhammadiyah DR. Hamka
Jurusan Manajemen', '1. HR di Bank BCA Syariah (2015 - 2016)
2. HR Service di PT SMF (Persero) (2016 - 2017)
3. Compensation Benefit and Industrial Relation di PT SMF (Persero) (2017 - 2023)
4. HCBP di PT SMF (Persero) (2023 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2022',
            '1.Orientasi Pelanggan
2. Kepemimpinan', '1. Fundamentals of Communication Skills(1), 2023', 50.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (36, 1, 'S1', 'S1 Universitas Jenderal Soedirman', 'MIPA Biologi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (36, 2, 'S2', 'S2 Universitas Muhammadiyah DR. Hamka', 'Manajemen', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (36, 1, '1. HR di Bank BCA Syariah (2015 - 2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (36, 2, '2. HR Service di PT SMF (Persero) (2016 - 2017)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (36, 3, '3. Compensation Benefit and Industrial Relation di PT SMF (Persero) (2017 - 2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (36, 4, '4. HCBP di PT SMF (Persero) (2023 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (36, 1, '1.Orientasi Pelanggan', '1. Fundamentals of Communication Skills(1), 2023', 50.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (36, 2, '2. Kepemimpinan', '1. Fundamentals of Communication Skills(1), 2023', 50.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            37, '39', '09716040418', '09716040418', 'Aldino Adi Sinatra', 'Kepala Bagian Komunikasi Perusahaan & Hub Pemangku Kepenting', 'Kepala Bagian', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Utama', 'Sekretariat Perusahaan', 'Kepala Bagian Komunikasi Perusahaan&Hub Pemangku Kepentingan', 'aldino.sinatra@smf-indonesia.co.id', 'Laki-laki', 'Surakarta',
            '1991-09-19', '2016-01-01', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQFJhrsCfrVAVw/profile-displayphoto-shrink_800_800/B56ZOwZ3F.GwAc-/0/1733831390281?e=1753315200&v=beta&t=wcNFGmzUd9hKVR-FnTRSQhdhNf6lk4xAiPhBH3xbP60',
            'S1 Universitas Gadjah Mada
Jurusan Teknik Elektrik dan Teknoogi Informasi', '1. IT Infrastructure di PT SMF (Persero) (2016-2018)
2. Marketing Communication di PT SMF (Persero) (2018 - 2022)
3. Head of Corporate Communication & Stakeholder Relation di PT SMF (Persero) (2022-Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.6', NULL, '2022',
            '1. Customer Focus
2. Innovation
3. Leadership
4. Managing Work', '1. Critical Thingking (2023), 2
2. Future Leader Development Program (2024), 3,4', 75.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (37, 1, 'S1', 'S1 Universitas Gadjah Mada', 'Teknik Elektrik dan Teknoogi Informasi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (37, 1, '1. IT Infrastructure di PT SMF (Persero) (2016-2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (37, 2, '2. Marketing Communication di PT SMF (Persero) (2018 - 2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (37, 3, '3. Head of Corporate Communication & Stakeholder Relation di PT SMF (Persero) (2022-Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (37, 1, '1. Customer Focus', '1. Critical Thingking (2023), 2', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (37, 2, '2. Innovation', '2. Future Leader Development Program (2024), 3,4', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (37, 3, '3. Leadership', '1. Critical Thingking (2023), 2
2. Future Leader Development Program (2024), 3,4', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (37, 4, '4. Managing Work', '1. Critical Thingking (2023), 2
2. Future Leader Development Program (2024), 3,4', 75.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            38, '41', '10416060601', '10416060601', 'Wahyu Januar', 'Staf Administrator Basis Data & Pengembangan Operasional', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Teknologi Informasi', 'Staf Administrator Basis Data & Pengembangan Operasional', 'wahyu.januar@smf-indonesia.co.id', 'Laki-laki', 'jakarta',
            '1991-01-08', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Universitas M.H Thamrin Jakarta
Jurusan Teknik Informatika', '1. Information Technology Developer di PT SMF (Persero) (2011 - 2024)
2. IT DBA & DevOps di PT SMF (Persero) (2024 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2022',
            '1. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (38, 1, 'S1', 'S1 Universitas M.H Thamrin Jakarta', 'Teknik Informatika', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (38, 1, '1. Information Technology Developer di PT SMF (Persero) (2011 - 2024)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (38, 2, '2. IT DBA & DevOps di PT SMF (Persero) (2024 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (38, 1, '1. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            39, '42', '10016090905', '10016090905', 'Ahmad Mahyudin Subechi', 'Staf Manajemen Akuntansi', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Keuangan & Penyelesaian Transaksi', 'Staf Pengendalian Anggaran', 'ahmad.mahyudin@smf-indonesia.co.id', 'Laki-laki', 'Trenggalek',
            '1985-12-19', '2016-09-05', 'Karyawan Tetap', NULL,
            'S1 Universitas Negeri Malang
Jurusan Manajemen (Konsentrasi Keuangan)', '1. Admin Cluster di Danamon Simpan Pinjam Kepanjen
2.  Credit Analyst di Bess Finance Kepanjen
3.  Accounting di Jasaraharja Putera Kantor Pusat Jakarta 
4. Admin Kredit, Sistem Informasi Debitur (SID) BI, Pelaporan SLIK Syariah dan Konven, SLIK Cheking Syariah dan Konven di PT SMF (Persero)
5. Transaksi Operasional, Transaksi Eba Ritel, Approve Jurnal Transaksi di PT SMF (Persero)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2021',
            '1. Orientasi Pelanggan
2. Penyelesaian Masalah Secara Kreatif', '1. Komunikasi External, Internal & Teamwork (2023) - 1(Orientasi Pelanggan)', 50.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (39, 1, 'S1', 'S1 Universitas Negeri Malang', 'Manajemen (Konsentrasi Keuangan)', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (39, 1, '1. Admin Cluster di Danamon Simpan Pinjam Kepanjen');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (39, 2, '2.  Credit Analyst di Bess Finance Kepanjen');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (39, 3, '3.  Accounting di Jasaraharja Putera Kantor Pusat Jakarta');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (39, 4, '4. Admin Kredit, Sistem Informasi Debitur (SID) BI, Pelaporan SLIK Syariah dan Konven, SLIK Cheking Syariah dan Konven di PT SMF (Persero)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (39, 5, '5. Transaksi Operasional, Transaksi Eba Ritel, Approve Jurnal Transaksi di PT SMF (Persero)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (39, 1, '1. Orientasi Pelanggan', '1. Komunikasi External, Internal & Teamwork (2023) - 1(Orientasi Pelanggan)', 50.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (39, 2, '2. Penyelesaian Masalah Secara Kreatif', '1. Komunikasi External, Internal & Teamwork (2023) - 1(Orientasi Pelanggan)', 50.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            40, '43', '10116101003', '10116101003', 'Siti Nurkholifah', 'Kepala Bagian Akuntansi & Pelaporan', 'Kepala Bagian', 'Grade 3 - Assistant Vice President', 'Assistant Vice President',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Keuangan & Penyelesaian Transaksi', 'Kepala Bagian Akuntansi & Pelaporan', 'siti.nur@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1993-09-27', '2016-10-01', 'Karyawan Tetap', NULL,
            'S1 Universtias Negeri Jakarta
Jurusan Akuntasi', '1. Finance & Accounting Staf di PT IEV GAS (2014 - 2016)
2. Accounting & Reporting Staf di PT Sarana Multigriya Finansial (Persero) (2016 - 2020)
3. Tax Staf di PT Sarana Multigriya Finansial (Persero) (2020 - 2023)
4. Kepala Bagian Akuntansi & Pelaporan di PT Sarana Multigriya Finansial (2023 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.8', NULL, '2023',
            '1. Customer Focus
2. global Business Savvy
3. managing Work', '1. Effective Leadership - (Managing Work), 2024', 33.33,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (40, 1, 'S1', 'S1 Universtias Negeri Jakarta', 'Akuntasi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (40, 1, '1. Finance & Accounting Staf di PT IEV GAS (2014 - 2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (40, 2, '2. Accounting & Reporting Staf di PT Sarana Multigriya Finansial (Persero) (2016 - 2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (40, 3, '3. Tax Staf di PT Sarana Multigriya Finansial (Persero) (2020 - 2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (40, 4, '4. Kepala Bagian Akuntansi & Pelaporan di PT Sarana Multigriya Finansial (2023 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (40, 1, '1. Customer Focus', '1. Effective Leadership - (Managing Work), 2024', 33.33);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (40, 2, '2. global Business Savvy', '1. Effective Leadership - (Managing Work), 2024', 33.33);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (40, 3, '3. managing Work', '1. Effective Leadership - (Managing Work), 2024', 33.33);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            41, '44', '10216111101', '10216111101', 'Gerry Gusta Baskara', 'Lead Specialist Project Finance', 'Kepala Bagian', 'Grade 3 - Assistant Vice President', 'Assistant Vice President',
            'Direktorat Bisnis', 'Divisi Structured Product, Program Khusus & Hukum', 'Kepala Bagian Structured Product & Program Khusus', 'gerry.gusta@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1986-08-18', '2016-11-01', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQGSz-8amqS5mw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1647215327420?e=1753315200&v=beta&t=3dr7qKz1SZRnFbQABCP9zo1JJChVvHl0VugOp0AS5xM',
            'S1 Universitas Gadjah Mada
Jurusan Manajemen

S2 Institut Pertanian
Jurusan Manjemen Agribisnis', '1. Retail Banking Development Program (RBDP) di PT Bank Danamon Indonesia, Tbk. (2008 - 2009)
2. Relationship Manager /Credit Analyst di PT Bank Rakyat Indonesia (Persero) Tbk (2009 - 2016)
3. Marketing and Business Development di PT SMF (Persero) (2016 - 2017)
4. Manager Securitization and Loan Purchase Program di PT SMF (Persero) (2018 - 2020)
5. Assistant Vice President , Financing Division di PT SMF (Persero) (2020 - 2022)
6. Assistant Vice President Change Management & Project Management Office di PT SMF (Persero) (2022 - 2022)
7. Assistant Vice President Securitization, PPP & Special program di PT SMF (Persero) (2022 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.8', NULL, '2022',
            '1. Penyelesaian Masalah Secara Kreatif', '1. Future Leader Development Program, 2024', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (41, 1, 'S1', 'S1 Universitas Gadjah Mada', 'Manajemen', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (41, 2, 'S2', 'S2 Institut Pertanian', 'Manjemen Agribisnis', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (41, 1, '1. Retail Banking Development Program (RBDP) di PT Bank Danamon Indonesia, Tbk. (2008 - 2009)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (41, 2, '2. Relationship Manager /Credit Analyst di PT Bank Rakyat Indonesia (Persero) Tbk (2009 - 2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (41, 3, '3. Marketing and Business Development di PT SMF (Persero) (2016 - 2017)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (41, 4, '4. Manager Securitization and Loan Purchase Program di PT SMF (Persero) (2018 - 2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (41, 5, '5. Assistant Vice President , Financing Division di PT SMF (Persero) (2020 - 2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (41, 6, '6. Assistant Vice President Change Management & Project Management Office di PT SMF (Persero) (2022 - 2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (41, 7, '7. Assistant Vice President Securitization, PPP & Special program di PT SMF (Persero) (2022 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (41, 1, '1. Penyelesaian Masalah Secara Kreatif', '1. Future Leader Development Program, 2024', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            42, '45', '10617010101', '10617010101', 'Mike Anggraini', 'Staf Manajemen Stakeholder Internal', 'Staff', 'II/A', 'Assistant Manager',
            'Direktorat Utama', 'Sekretariat Perusahaan', 'Staf Manajemen Stakeholder Internal', 'mikeanggraini@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1990-05-17', '2016-01-01', 'Karyawan Tetap', NULL,
            'S1 Sekolah Tinggi IMMI Jakarta
Jurusan Manajemen', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2022',
            '1. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (42, 1, 'S1', 'S1 Sekolah Tinggi IMMI Jakarta', 'Manajemen', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (42, 1, '1. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            43, '46', '11417060620', '11417060620', 'Bunga Ade Tama', 'Staf Pengembangan Karyawan & Analitik', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi SDM', 'Staf Learning and Talent Development', 'bunga.tama@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1993-09-17', '2017-06-19', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQEKJsqTPe89Gw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1665730502835?e=1753315200&v=beta&t=qr8aSA6CLK-3rKBpUZXvHZvitxzrSeHsfYkhylN_ZPs',
            'S1 Universitas Islam Syarifhidayatullah Jakarta
Jurusan Psikologi

S2 PPM Manajemen
Jurusan Manajemen', '1. Academic Mentor di Jakarta State Islamic University (2024 - 2015)
2. Psychological Tester/Administrator di Humanika Consulting-(2014 - 2015)
3. Spoke Person di PT Paragon (Wardah) (2015 - 2016)
4. HR Services - Sr. Associate di PT SMF (Persero) (2017 - 2020)
5. Human Capital Business Partner - Manager di PT SMF (2020 - 2022)
6. Staf Learning and Talent Development - Manager di PT SMF (2022 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2022',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (43, 1, 'S1', 'S1 Universitas Islam Syarifhidayatullah Jakarta', 'Psikologi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (43, 2, 'S2', 'S2 PPM Manajemen', 'Manajemen', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (43, 1, '1. Academic Mentor di Jakarta State Islamic University (2024 - 2015)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (43, 2, '2. Psychological Tester/Administrator di Humanika Consulting-(2014 - 2015)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (43, 3, '3. Spoke Person di PT Paragon (Wardah) (2015 - 2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (43, 4, '4. HR Services - Sr. Associate di PT SMF (Persero) (2017 - 2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (43, 5, '5. Human Capital Business Partner - Manager di PT SMF (2020 - 2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (43, 6, '6. Staf Learning and Talent Development - Manager di PT SMF (2022 - Sekarang)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            44, '47', NULL, NULL, 'Leo Khadafi', 'Talent Exchange', 'Talent Exchange', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, NULL,
            'S1 Universitas Padjadjaran
Jurusan Akuntansi

S2 Universitas Islam Bandung
Jurusan Manajemen', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '3', NULL, '2022',
            '1. Orientasi Pelanggan
2. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (44, 1, 'S1', 'S1 Universitas Padjadjaran', 'Akuntansi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (44, 2, 'S2', 'S2 Universitas Islam Bandung', 'Manajemen', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (44, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (44, 2, '2. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            45, '48', '12818060621', '12818060621', 'Slamet Prabowo', 'Kepala Bagian Pengembangan Produk', 'Kepala Bagian', 'Grade 3 - Assistant Vice President', 'Assistant Vice President',
            'Direktorat Bisnis', 'Divisi Manajemen Kredit', 'Kepala Bagian Pengembangan Produk', 'slamet.prabowo@smf-indonesia.co.id', 'Laki-laki', 'Bandung',
            '1979-06-20', '2018-06-21', 'Karyawan Tetap', NULL,
            'S1 Institut Teknologi Bandung
Jurusan Teknik Lingkungan

S2 Universitas Prasetya Mulya
Jurusan Manajemen', '1. EasyPay Loan Analyst Supervisor for Instant Approval
Channel di Citibank, NA, Jakarta (2007 - 2009)
2. Credit Card Analyst Supervisor for Synergy & High Priority
Channel di Citibank (2010 - 2011)
3. CI - Verification Supervisor, di Citibank, NA, Jakarta (2011 - 2013)
4. Personal Loan - Credit Analyst Manager di PT Bank CIMB Niaga, Tbk (2013 - 2016)
5. Assistant Manager Level R di PT Bank CIMB Niaga, Tbk (2005 - 2013 )
6. Credit Initiation Department Head di PT Shinhan Indo Finance (Indomobil Group) (2016 - 2018)
7. Credit Administration & Settlement Department Head PT SMF Persero (2018-2022)
8. Credit Operation Department Head PT SMF Persero (2022-2023)
9. Product, Training & Advisory Department Head PT SMF Persero (2023 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '3', NULL, '2022',
            '1. Penyelesaian Masalah Secara Kreatif
2. Kolaborasi', '1. Future Leader Development Program (2024)- (Penyelesaian masalah secara kreatif, kolaborasi)', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (45, 1, 'S1', 'S1 Institut Teknologi Bandung', 'Teknik Lingkungan', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (45, 2, 'S2', 'S2 Universitas Prasetya Mulya', 'Manajemen', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (45, 1, '1. EasyPay Loan Analyst Supervisor for Instant Approval');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (45, 2, 'Channel di Citibank, NA, Jakarta (2007 - 2009)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (45, 3, '2. Credit Card Analyst Supervisor for Synergy & High Priority');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (45, 4, 'Channel di Citibank (2010 - 2011)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (45, 5, '3. CI - Verification Supervisor, di Citibank, NA, Jakarta (2011 - 2013)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (45, 6, '4. Personal Loan - Credit Analyst Manager di PT Bank CIMB Niaga, Tbk (2013 - 2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (45, 7, '5. Assistant Manager Level R di PT Bank CIMB Niaga, Tbk (2005 - 2013 )');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (45, 8, '6. Credit Initiation Department Head di PT Shinhan Indo Finance (Indomobil Group) (2016 - 2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (45, 9, '7. Credit Administration & Settlement Department Head PT SMF Persero (2018-2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (45, 10, '8. Credit Operation Department Head PT SMF Persero (2022-2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (45, 11, '9. Product, Training & Advisory Department Head PT SMF Persero (2023 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (45, 1, '1. Penyelesaian Masalah Secara Kreatif', '1. Future Leader Development Program (2024)- (Penyelesaian masalah secara kreatif, kolaborasi)', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (45, 2, '2. Kolaborasi', '1. Future Leader Development Program (2024)- (Penyelesaian masalah secara kreatif, kolaborasi)', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            46, '49', NULL, NULL, 'St Utami Harlianti Kaluku', 'Sekretaris Direksi', 'Sekretaris Direksi', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, NULL,
            'S1 The London School of Public Relations
Jurusan Public Relations', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2021',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (46, 1, 'S1', 'S1 The London School of Public Relations', 'Public Relations', '');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            47, '50', '13018060625', '13018060625', 'Mapilindo', 'Staf Business Manager I', 'Staff', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Sekuritisasi & Pembiayaan', 'Unit Usaha Syariah', 'Staf Business Manager I', 'mapilindo@smf-indonesia.co.id', 'Laki-laki', 'Padang',
            '1983-01-08', '2018-06-25', 'Karyawan Tetap', NULL,
            'S1 Sekolah Tinggi Manajemen IMMI
Jurusan Manajemen', '1. Staff Claim at PT Asuransi BRI Life (2008 – 2018) 
2. Consumer Loan Sales Leader at PT Bank Central Asia Tbk (2011 - 2009)
3. Office Channeling Manager Sharia Mortgage at PT Bank Permata Tbk (2018 - 2014)
4. Business Manager at PT Sarana Multigriya Finansial (Persero) (2018 – Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2022',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (47, 1, 'S1', 'S1 Sekolah Tinggi Manajemen IMMI', 'Manajemen', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (47, 1, '1. Staff Claim at PT Asuransi BRI Life (2008 – 2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (47, 2, '2. Consumer Loan Sales Leader at PT Bank Central Asia Tbk (2011 - 2009)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (47, 3, '3. Office Channeling Manager Sharia Mortgage at PT Bank Permata Tbk (2018 - 2014)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (47, 4, '4. Business Manager at PT Sarana Multigriya Finansial (Persero) (2018 – Sekarang)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            48, '51', '13118070723', '13118070723', 'Lastiur Prastika', 'Staf Admin Non Kredit', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Bisnis', 'Divisi Manajemen Kredit', 'Staf Pengembangan Produk', 'lastiur.prastika@smf-indonesia.co.id', 'Perempuan', 'jakarta',
            '1988-08-29', '2018-07-23', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D4D03AQGPOoZXHrhAOw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1710771644328?e=1753315200&v=beta&t=8MoCpDIVY7OSWVH-9mhbp0qSWMH2y7OWSGRkAAVxZGk',
            'S1 Universitas Padjadjaran 
Jurusan Hukum', '1. Relationship Manager di PT Bank Panin, Tbk (2012 - 2015)
2. Relationship Manager di PT Bank BTPN Tbk (2015 - 2016)
3. Relationship Manager di PT Bank CIMB Niaga (2016 - 2018)
4. Business Manager di PT Sarana Multigriya Finansial Persero (2018 - 2025)
5. Admin Non Kredit di PT Sarana Multigriya Finansial Persero (2025 - Mei 2025)
6. Staf Pengembangan Produk di PT Sarana Multigriya Finansial Persero (Mei 2025 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2022',
            '1. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (48, 1, 'S1', 'S1 Universitas Padjadjaran', 'Hukum', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (48, 1, '1. Relationship Manager di PT Bank Panin, Tbk (2012 - 2015)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (48, 2, '2. Relationship Manager di PT Bank BTPN Tbk (2015 - 2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (48, 3, '3. Relationship Manager di PT Bank CIMB Niaga (2016 - 2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (48, 4, '4. Business Manager di PT Sarana Multigriya Finansial Persero (2018 - 2025)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (48, 5, '5. Admin Non Kredit di PT Sarana Multigriya Finansial Persero (2025 - Mei 2025)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (48, 6, '6. Staf Pengembangan Produk di PT Sarana Multigriya Finansial Persero (Mei 2025 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (48, 1, '1. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            49, '52', '13218070730', '13218070730', 'Bima Putranto Sejati', 'Staf Senior Admin Non Kredit', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Sekuritisasi & Pembiayaan', 'Divisi Manajemen Kredit', 'Staf Senior Admin Non Kredit', 'bima.sejati@smf-indonesia.co.id', 'Laki-laki', 'Semarang',
            '1991-06-03', '2018-07-30', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQG6phVvcbOepw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1723662259170?e=1753315200&v=beta&t=Xr8yWPzq0m8aJVTeG8ty8aB2LLy1ArzXHn5UWoAw7Rk',
            'S1 Universitas Diponegoro
Jurusan Akuntansi', '1. Internship, Operational Department di Indonesia Eximbank (2015-2016) 
2. Officer, Operational Department di Indonesia Eximbank (2016-2018)
3. Staf Pengelolaan Data di PT SMF (Persero), (2021-2022)
4. Staf Pembiayaan Korporat & Komersil di PT SMF (Persero), (2022-2023)
5. Senior Staf Admin Non Kredit di PT SMF (Persero), (2023-Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2021',
            '1. Orientasi Pelanggan
2.Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (49, 1, 'S1', 'S1 Universitas Diponegoro', 'Akuntansi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (49, 1, '1. Internship, Operational Department di Indonesia Eximbank (2015-2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (49, 2, '2. Officer, Operational Department di Indonesia Eximbank (2016-2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (49, 3, '3. Staf Pengelolaan Data di PT SMF (Persero), (2021-2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (49, 4, '4. Staf Pembiayaan Korporat & Komersil di PT SMF (Persero), (2022-2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (49, 5, '5. Senior Staf Admin Non Kredit di PT SMF (Persero), (2023-Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (49, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (49, 2, '2.Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            50, '53', '13318080813', '13318080813', 'Hendry Alfiansyah', 'Staf GCG & Kebijakan Internal', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Manajemen Risiko & Kepatuhan', 'Staf GCG & Kebijakan Internal', 'hendry.alfiansyah@smf-indonesia.co.id', 'Laki-laki', 'Magelang',
            '1989-08-02', '2018-08-13', 'Karyawan Tetap', NULL,
            NULL, '1. Compliance Officer di PT Bank Raya Indonesia Tbk (2016 - 2018)
2. Compliance Supervisor di PT Clipan Finance Indonesia, Tbk
(2018 - 2018)
3. Risk Management & Compliance di PT Sarana Multigriya Finansial (Persero) (2018 - Sekarang)_x000D_',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2021',
            '1. Orientasi Pelanggan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (50, 1, '1. Compliance Officer di PT Bank Raya Indonesia Tbk (2016 - 2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (50, 2, '2. Compliance Supervisor di PT Clipan Finance Indonesia, Tbk');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (50, 3, '(2018 - 2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (50, 4, '3. Risk Management & Compliance di PT Sarana Multigriya Finansial (Persero) (2018 - Sekarang)_x000D_');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (50, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            51, '54', NULL, NULL, 'M Ilham Ramadhan', 'Kepala Bagian Manajemen Pendanaan dan  Hubungan Investor', 'Kepala Bagian Manajemen Pendanaan dan  Hubungan Investor', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, NULL,
            'S1 University of South Australia
Jurusan Appliad Finance', '1. Financial Consultant (Broker) di Valbury Asia Futures, Indonesia (2013 - 2013)
2. Product Officer, Liabilities Product Division di PT Bank Sinarmas Tbk, Indonesia (2014 - 2015)
3. Senior Corporate Dealer, Treasury di PT Bank Sinarmas Tbk, Indonesia (2015 - 2018)
4. Fixed Income Staff, Treasury and Investor Relation di PT Sarana Multigriya Finansial (Persero), Indonesia (2018 - 2023)
5. Kepala Bagian Manajemen Pendanaan dan Hubungan Investor di PT Sarana Multigriya Finansial (Persero), Indonesia (2023 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.7', NULL, '2023',
            '1. Achievement Orientation
2. Building Strategic Partnership
3. Global Business Savvy
4. Managing Work', '1. Future Leader Development Program: 2,3,4', 75.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (51, 1, 'S1', 'S1 University of South Australia', 'Appliad Finance', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (51, 1, '1. Financial Consultant (Broker) di Valbury Asia Futures, Indonesia (2013 - 2013)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (51, 2, '2. Product Officer, Liabilities Product Division di PT Bank Sinarmas Tbk, Indonesia (2014 - 2015)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (51, 3, '3. Senior Corporate Dealer, Treasury di PT Bank Sinarmas Tbk, Indonesia (2015 - 2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (51, 4, '4. Fixed Income Staff, Treasury and Investor Relation di PT Sarana Multigriya Finansial (Persero), Indonesia (2018 - 2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (51, 5, '5. Kepala Bagian Manajemen Pendanaan dan Hubungan Investor di PT Sarana Multigriya Finansial (Persero), Indonesia (2023 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (51, 1, '1. Achievement Orientation', '1. Future Leader Development Program: 2,3,4', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (51, 2, '2. Building Strategic Partnership', '1. Future Leader Development Program: 2,3,4', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (51, 3, '3. Global Business Savvy', '1. Future Leader Development Program: 2,3,4', 75.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (51, 4, '4. Managing Work', '1. Future Leader Development Program: 2,3,4', 75.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            52, '55', '14019030304', '14019030304', 'Achwal Farisi', 'Staf Manajemen Risiko Bisnis', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Manajemen Risiko & Kepatuhan', 'Staf Manajemen Risiko Bisnis', 'achwal.farisi@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1993-03-27', '2019-03-04', 'Karyawan Tetap', NULL,
            'S1 Universitas Negeri Jakarta
Jurusan Akuntansi', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2021',
            '1. Orientasi Pelanggan
2. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (52, 1, 'S1', 'S1 Universitas Negeri Jakarta', 'Akuntansi', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (52, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (52, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            53, '56', '14319030304', '14319030304', 'Aryo Bagas Syahardianto', 'Staf Hubungan Internasional', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Utama', 'Divisi Strategi & Pengembangan Korporasi', 'Staf Hubungan Internasional', 'aryo.syahardianto@smf-indonesia.co.id', 'Laki-laki', 'Cilacap',
            '1996-05-20', '2019-03-04', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQFSad4i7bcuPA/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1661857506779?e=1753315200&v=beta&t=SIqM1OsVQpFJ3s8hcF24QOi0m8TEHM4vPwvCYekmloo',
            'S1 Universitas Katolik Parahyangan
Jurusan Ilmu Sosial dan Politik', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2022',
            '1. Orientasi Pelanggan', '1. Leadership Communication Conference, Workshop Strategic PR dan Interpresonal Skill', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (53, 1, 'S1', 'S1 Universitas Katolik Parahyangan', 'Ilmu Sosial dan Politik', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (53, 1, '1. Orientasi Pelanggan', '1. Leadership Communication Conference, Workshop Strategic PR dan Interpresonal Skill', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            54, '57', '14219030304', '14219030304', 'Conigiya Simarmata', 'Staf Hukum Bisnis', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Bisnis', 'Divisi Structured Product, Program Khusus & Hukum', 'Staf Hukum Bisnis', 'conigiya.simarmata@smf-indonesia.co.id', 'Laki-laki', 'Pematang Siantar',
            '1994-10-16', '2019-03-01', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5103AQHb0xkIYtMxZw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1564631558339?e=1753315200&v=beta&t=T33bUOwbFoX4r0B35cua-lbzfiAET1v2YZQlIYJSfP8',
            'S1 Universitas Negeri Semarang
Jurusan Hukum', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2022',
            '1. Orientasi Pelanggan
2. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (54, 1, 'S1', 'S1 Universitas Negeri Semarang', 'Hukum', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (54, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (54, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            55, '58', '14419030304', '14419030304', 'Gumanti Oloan Simbolon', 'Specialist Project Finance', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Bisnis', 'Divisi Structured Product & Program Khusus', 'Project Finance Specialist', 'gumanti.simbolon@smf-indonesia.co.id', 'Laki-laki', 'Desa Bangun',
            '1995-06-06', '2019-03-04', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQGHAJuWFFXrvg/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1678943826180?e=1753315200&v=beta&t=Cl1EUIePDDl_D3IETqeixgu6OTQF0RVVKj06y4jrP_o',
            'S1 Universitas Indonesia
Jurusan Akuntansi', '1. Associate di PT Sarana Multigriya Finansial (Persero), Indonesia (2018 - 2019)
2. Assistant Manager – Project Finance Specialist di PT SMF Persero) (2019 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2021',
            '1. Orientasi Pelanggan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (55, 1, 'S1', 'S1 Universitas Indonesia', 'Akuntansi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (55, 1, '1. Associate di PT Sarana Multigriya Finansial (Persero), Indonesia (2018 - 2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (55, 2, '2. Assistant Manager – Project Finance Specialist di PT SMF Persero) (2019 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (55, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            56, '59', '14519030304', '14519030304', 'Naradipatya Pratanjana', 'Staf Hukum Korporasi', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Utama', 'Sekretariat Perusahaan', 'Staf Hukum Korporasi', 'naradipatya.pratanjana@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1996-04-04', '2019-03-04', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C4D03AQGQg3TRDwA7Dg/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1597158059074?e=1753315200&v=beta&t=d63reg3MURN7ce4SFYlyKtBye9j3nJ50dIeQdtaJ45c',
            'S1 Universitas Padjadjaran
Jurusan Hukum', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2022',
            '1. Orientasi Pelanggan
2. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (56, 1, 'S1', 'S1 Universitas Padjadjaran', 'Hukum', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (56, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (56, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            57, '60', '14619030304', '14619030304', 'Putri Utami', 'Staf Manajemen Pendanaan', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Bisnis', 'Divisi Tresuri & Hubungan Investor', 'Staf Manajemen Pendanaan', 'putri.utami@smf-indonesia.co.id', 'Perempuan', 'Binjai',
            '1994-06-24', '2019-03-04', 'Karyawan Tetap', NULL,
            'S1 Universitas Indonesia
Jurusan Ekonomi', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2021',
            '1. Orientasi Pelanggan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (57, 1, 'S1', 'S1 Universitas Indonesia', 'Ekonomi', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (57, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            58, '61', '14119030304', '14119030304', 'Yesi Septiani', 'Staf Business Manager I', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Sekuritisasi & Pembiayaan', 'Unit Usaha Syariah', 'Staf Business Manager I', 'yesi.septiani@smf-indonesia.co.id', 'Perempuan', 'Pacitan',
            '1994-09-01', '2017-11-06', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQEQm0P9z0K66Q/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1580874534571?e=1753315200&v=beta&t=qC8E7lB_0qZ46gUjR748G',
            'S1 Universitas Brawijaya
Jurusan Jurusan Ekonomi Pembangunan

S2 Universitas Gadjah Mada
Jurusan Manajemen', '1. Assistant Manager – Project Finance Specialist (Maret 2019 - saat ini)
2. Assistant Manager – Project Finance Specialist (Maret 2019 - saat ini)
3. Administration Staff di PT SMF (Persero) (2017-2019)
4. Graduate Development Program (GDP
SMF) di PT SMF (Persero) (2019-2020)
5. Business Manager of Financing Division di PT SMF (Persero) (2020-2021)',
            'Baik', 1.01,
            'Baik Sekali', 1.15,
            'Terpenuhi', 1.00,
            NULL, '(Kosong)', '88%', '2022',
            '1. Orientasi Pelanggan', 'N/A', 0.0,
            'Analisa Laporan Keuangan & Business Etiquette - Housing Finance Development - Penyelesaian Kredit Bermasalah (NPL) - Public Speaking & Professional', NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (58, 1, 'S1', 'S1 Universitas Brawijaya', 'Ekonomi Pembangunan', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (58, 2, 'S2', 'S2 Universitas Gadjah Mada', 'Manajemen', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (58, 1, '1. Assistant Manager – Project Finance Specialist (Maret 2019 - saat ini)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (58, 2, '2. Assistant Manager – Project Finance Specialist (Maret 2019 - saat ini)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (58, 3, '3. Administration Staff di PT SMF (Persero) (2017-2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (58, 4, '4. Graduate Development Program (GDP');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (58, 5, 'SMF) di PT SMF (Persero) (2019-2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (58, 6, '5. Business Manager of Financing Division di PT SMF (Persero) (2020-2021)');
                

                    INSERT INTO public.people_report_training (people_report_id, urutan, nama_pelatihan, tahun_anggaran)
                    VALUES (58, 1, 'Analisa Laporan Keuangan & Business Etiquette', '2023');
                    

                    INSERT INTO public.people_report_training (people_report_id, urutan, nama_pelatihan, tahun_anggaran)
                    VALUES (58, 2, 'Housing Finance Development', '2023');
                    

                    INSERT INTO public.people_report_training (people_report_id, urutan, nama_pelatihan, tahun_anggaran)
                    VALUES (58, 3, 'Penyelesaian Kredit Bermasalah (NPL)', '2023');
                    

                    INSERT INTO public.people_report_training (people_report_id, urutan, nama_pelatihan, tahun_anggaran)
                    VALUES (58, 4, 'Public Speaking & Professional', '2023');
                    

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (58, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            59, '62', '14719030325', '14719030325', 'Jona Adhitya Sembiring', 'Manager Proyek & Jaminan Kualitas Proyek', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Teknologi Informasi', 'Staf Manager Proyek & Jaminan Kualitas', 'jona.adhitya@smf-indonesia.co.id', 'Laki-laki', 'Medan',
            '1993-08-03', '2019-03-25', 'Karyawan Tetap', NULL,
            'S1 Royal Holloway University of London
Jurusan Management with International Business', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2022',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (59, 1, 'S1', 'S1 Royal Holloway University of London', 'Management with International Business', '');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            60, '63', '14819040401', '14819040401', 'Vedy Virnata', 'Kepala Bagian Perpajakan, Anggaran &  Penyelesaian Transaksi', 'Kepala Bagian', 'Grade 3 - Assistant Vice President', 'Assistant Vice President',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Keuangan & Penyelesaian Transaksi', 'Kepala Bagian Anggaran & Penyelesaian Transaksi', 'vedy.virnata@smf-indonesia.co.id', 'Laki-laki', 'Subang',
            '1977-08-27', '2019-04-01', 'Karyawan Tetap', NULL,
            'S1 Universitas Diponegoro
Jurusan Ilmu Ekonomi dan Studi Pembangunan

S2 Universitas Indoensia
Jurusan MMUniversitas Indonesia', '1. Calon Staf Angkatan 34 di PT. Bank Rakyat Indonesia (Persero) Tbk. (2002)
2. Staf Laporan Keuangan di PT. Bank Rakyat Indonesia (Persero) Tbk. (2003)
3. Staf Aset Liability Management (ALCO) di PT. Bank Rakyat Indonesia (Persero) Tbk. (2004 - 2009)
4. Kepala Unit Aset Liability Management (ALCO) di PT. Bank BRISyariah (2010 - 2012)
5. Kepala Bagian Accounting Policy & Procedures di PT. Bank BRISyariah (2012 - 2014)
6. Kepala Bagian Financial Performance Analysis  di PT. Bank BRISyariah (2014 - 2016)
7. Kepala Bagian Reporting & Information Analysis di PT. Bank BRISyariah (2016 - 2019)
8. Kepala Bagian Akuntansi dan Pelaporan di PT SMF (Persero) (2019 - 2023)
9. Kepala Bagian Perpajakan, Anggaran, Penyelesaian Transaksi  PT SMF (Persero) (2023 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '3', NULL, '2022',
            '1. Penyelesaian Masalah Secara Kreatif', '1. Future Leader Development Program', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (60, 1, 'S1', 'S1 Universitas Diponegoro', 'Ilmu Ekonomi dan Studi Pembangunan', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (60, 2, 'S2', 'S2 Universitas Indoensia', 'MMUniversitas Indonesia', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (60, 1, '1. Calon Staf Angkatan 34 di PT. Bank Rakyat Indonesia (Persero) Tbk. (2002)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (60, 2, '2. Staf Laporan Keuangan di PT. Bank Rakyat Indonesia (Persero) Tbk. (2003)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (60, 3, '3. Staf Aset Liability Management (ALCO) di PT. Bank Rakyat Indonesia (Persero) Tbk. (2004 - 2009)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (60, 4, '4. Kepala Unit Aset Liability Management (ALCO) di PT. Bank BRISyariah (2010 - 2012)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (60, 5, '5. Kepala Bagian Accounting Policy & Procedures di PT. Bank BRISyariah (2012 - 2014)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (60, 6, '6. Kepala Bagian Financial Performance Analysis  di PT. Bank BRISyariah (2014 - 2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (60, 7, '7. Kepala Bagian Reporting & Information Analysis di PT. Bank BRISyariah (2016 - 2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (60, 8, '8. Kepala Bagian Akuntansi dan Pelaporan di PT SMF (Persero) (2019 - 2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (60, 9, '9. Kepala Bagian Perpajakan, Anggaran, Penyelesaian Transaksi  PT SMF (Persero) (2023 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (60, 1, '1. Penyelesaian Masalah Secara Kreatif', '1. Future Leader Development Program', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            61, '64', '15019050513', '15019050513', 'Achmadsyah Abdurachman', 'Staf TPRK & Homestay', 'Staff', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Utama', 'Sekretariat Perusahaan', 'Staf TPRK & Homestay', 'achmadsyah@smf-indonesia.co.id', 'Laki-laki', 'Bandung',
            '1979-06-08', '2019-05-13', 'Karyawan Tetap', NULL,
            'D3 Univesitas Padjadjaran
Jurusan Sastra Jepang', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2022',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (61, 1, 'D3', 'D3 Univesitas Padjadjaran', 'Sastra Jepang', '');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            62, '65', NULL, NULL, 'Muhammad Wahyu Anhaza Lubis', 'Kepala Bagian Pembiayaan Grup II', 'Kepala Bagian Pembiayaan Grup II', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, NULL,
            'S1 Institut Teknologi Bandung
Jurusan Perencanaan Wilayah dan Kota

S2 University College London
Jurusan Economics and Policy of Energy anf the Environment', 'Resilience Development Initiative (RDI) (2015 - 2016)
2. Ministry of Public Works and Housing (MPWH), Directorate General of Housing Finance (2018 - 2019)
3. Assistant Manager – Strategic Planning, PT SMF (Persero) (2019-2019)
4. Manager – Special Assignment Program, PT SMF (Persero) (2020 - 2023)
5. Senior Manager – Project Finance, PT SMF (Persero) (2023- 2024)
6. Kepala Bagian Pembiayaan Grup PT SMF (Persero) (2024 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '2.6', '2024',
            '1. Customer Focus
2. teamwork
3. Global Business Savvy
4. Leadership', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (62, 1, 'S1', 'S1 Institut Teknologi Bandung', 'Perencanaan Wilayah dan Kota', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (62, 2, 'S2', 'S2 University College London', 'Economics and Policy of Energy anf the Environment', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (62, 1, 'Resilience Development Initiative (RDI) (2015 - 2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (62, 2, '2. Ministry of Public Works and Housing (MPWH), Directorate General of Housing Finance (2018 - 2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (62, 3, '3. Assistant Manager – Strategic Planning, PT SMF (Persero) (2019-2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (62, 4, '4. Manager – Special Assignment Program, PT SMF (Persero) (2020 - 2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (62, 5, '5. Senior Manager – Project Finance, PT SMF (Persero) (2023- 2024)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (62, 6, '6. Kepala Bagian Pembiayaan Grup PT SMF (Persero) (2024 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (62, 1, '1. Customer Focus', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (62, 2, '2. teamwork', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (62, 3, '3. Global Business Savvy', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (62, 4, '4. Leadership', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            63, '66', '15119060617', '15119060617', 'Farley Richie Leardo', 'Staf Hukum Bisnis', 'Staff', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Bisnis', 'Divisi Structured Product, Program Khusus & Hukum', 'Staf Hukum Bisnis', 'farley.leardo@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1992-05-14', '2019-06-17', 'Karyawan Tetap', NULL,
            'S1 Unpad
Jurusan Hukum

S2 Universitas Indonesia
Jurusan Kenotariatan', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2022',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (63, 1, 'S1', 'S1 Unpad', 'Hukum', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (63, 2, 'S2', 'S2 Universitas Indonesia', 'Kenotariatan', '');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            64, '67', '15319060624', '15319060624', 'Adi Suryadi', 'Staf Manajemen Vendor', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Pengadaan & Manajemen Aset', 'Staf Manajemen Vendor', 'adi.suryadi@smf-indonesia.co.id', 'Laki-laki', 'JAKARTA',
            '1989-03-21', '2019-06-24', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQEjnGCz0u7qvA/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1522293338970?e=1753315200&v=beta&t=sDKBSBTkxiWvjZL5z6p5kVmvX6tDCUFT_emi9K-dhj4',
            'S1 Universitas Nasional
Jurusan Sistem Informasi', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2021',
            '1. Orientasi Pelanggan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (64, 1, 'S1', 'S1 Universitas Nasional', 'Sistem Informasi', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (64, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            65, '68', '15619101028', '15619101028', 'Febri Anhar', 'Kepala Bagian Operasional Kredit', 'Kepala Bagian', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Bisnis', 'Divisi Manajemen Kredit', 'Kepala Bagian Operasional Kredit', 'febri.anhar@smf-indonesia.co.id', 'Laki-laki', 'Tangerang',
            '1989-02-16', '2019-10-28', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5103AQFeJJSKg-LXwQ/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1580527956222?e=1753315200&v=beta&t=4WUM1NqMWOMdAj-Pj45ajLD4WFyop-nUMnXerP9WM80',
            'S1 Universitas Trisakti
Jurusan Manajemen', '1. Mortgage Sales Specialist di Permatabank, Jakarta (2012 - 2014)
2. Sharia Personal Financing Support Manager at Permata Bank. Jakarta (2014 - 2016)
3. Sharia Funding Office Channeling Manager at PermataBank, Jakarta (2016 - 2019)
4. Divisi Pembiayaan at PT Sarana Multigriya Finansial (Persero) (2019 - 2023)
5. Kepala Bagian Operasional Kredit (Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.6', NULL, '2023',
            '1. Customer Focus
2. Global Business Savvy
3. Managing Work
4. Problem Solving Decision Making', '1. Effective Leadership - (Managing Work), 2024
2. Personality Program JRP (3,4), 2023', 50.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (65, 1, 'S1', 'S1 Universitas Trisakti', 'Manajemen', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (65, 1, '1. Mortgage Sales Specialist di Permatabank, Jakarta (2012 - 2014)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (65, 2, '2. Sharia Personal Financing Support Manager at Permata Bank. Jakarta (2014 - 2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (65, 3, '3. Sharia Funding Office Channeling Manager at PermataBank, Jakarta (2016 - 2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (65, 4, '4. Divisi Pembiayaan at PT Sarana Multigriya Finansial (Persero) (2019 - 2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (65, 5, '5. Kepala Bagian Operasional Kredit (Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (65, 1, '1. Customer Focus', '1. Effective Leadership - (Managing Work), 2024', 50.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (65, 2, '2. Global Business Savvy', '2. Personality Program JRP (3,4), 2023', 50.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (65, 3, '3. Managing Work', '1. Effective Leadership - (Managing Work), 2024
2. Personality Program JRP (3,4), 2023', 50.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (65, 4, '4. Problem Solving Decision Making', '1. Effective Leadership - (Managing Work), 2024
2. Personality Program JRP (3,4), 2023', 50.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            66, '69', '15719111118', '15719111118', 'Yudhi Mukti Prasetyo', 'Kepala Bagian Infrastruktur & Operasional TI', 'Kepala Bagian', 'Grade 3 - Assistant Vice President', 'Assistant Vice President',
            'Direktorat Keuangan & Operasional', 'Divisi Teknologi Informasi', 'Kepala Bagian Infrastruktur & Operasional TI', 'yudhi.mukti@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1991-03-12', '2019-11-18', 'Karyawan Tetap', NULL,
            'S1 Universitas Mercu Buana
Jurusan Teknik Elektro', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.7', NULL, '2022',
            '1. Digital Literacy
2. Building Strategic Parnership
3. Global Business Savvy
4. Managing Work', '1. Future Leader Development Program, 2024', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (66, 1, 'S1', 'S1 Universitas Mercu Buana', 'Teknik Elektro', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (66, 1, '1. Digital Literacy', '1. Future Leader Development Program, 2024', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (66, 2, '2. Building Strategic Parnership', '1. Future Leader Development Program, 2024', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (66, 3, '3. Global Business Savvy', '1. Future Leader Development Program, 2024', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (66, 4, '4. Managing Work', '1. Future Leader Development Program, 2024', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            67, '70', '16120030302', '16120030302', 'Agung Suryo Utomo', 'Staf Business Manager', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Deputi Direktur Pembiayaan & Syariah', 'Divisi Pembiayaan', 'Staf Business Manager', 'agung.suryo@smf-indonesia.co.id', 'Laki-laki', 'Bandung',
            '1990-09-17', '2020-06-02', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQE2CfVQzufUYw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1666740735774?e=1753315200&v=beta&t=pu7mucrMQwA7SbNvNuaTCzpYA93oVog18Is9yc13uAo',
            'S1 Universitas Katolik Parahyangan
Jurusan Ekonomi', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2021',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (67, 1, 'S1', 'S1 Universitas Katolik Parahyangan', 'Ekonomi', '');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            68, '71', '16720090928', '16720090928', 'Ahmad Zamahsyari Hardiansyah', 'Auditor', 'Staff', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Utama', 'Satuan Pengawasan Intern', 'Staf Auditor', 'ahmad.hardiansyah@smf-indonesia.co.id', 'Laki-laki', 'Lumajang',
            '1985-07-10', '2020-09-28', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQH52PSpM02fIQ/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1634100518988?e=1753315200&v=beta&t=cVaaeDWDSS5Eg4Q4rK_nmIqXIjeTcTaWeU91CvFScog',
            'S1 Universitas Brawijaya
Jurusan Teknik Elektro', '1. Junior Engineer Di PT Indah Kiat Pul & Paper, Tbk (2010 – 2010) 
2. Asisten Manager IT Audit Di PT Bank Negara Indonesia (Persero), Tbk (2011 – Juli)
3. Manager Operasional Di Yayasan Daaniyatul Choiriyah (2018 – 2019)
4. IT Audit Di PT Global Mediacom, Tbk (MNC Group) (2019 – 2020)
5. IT Audit Di PT Sarana Multigriya Finansial (Persero)
(2020 – 2022)
6. It Risk & Compliance Di PT Sarana Multigriya Finansial (Persero) (2022 – 
7. Staf Quality Assurance & Improvement Management Di PT Sarana Multigriya Finansial (Persero) (2024 – Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2021',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (68, 1, 'S1', 'S1 Universitas Brawijaya', 'Teknik Elektro', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (68, 1, '1. Junior Engineer Di PT Indah Kiat Pul & Paper, Tbk (2010 – 2010)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (68, 2, '2. Asisten Manager IT Audit Di PT Bank Negara Indonesia (Persero), Tbk (2011 – Juli)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (68, 3, '3. Manager Operasional Di Yayasan Daaniyatul Choiriyah (2018 – 2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (68, 4, '4. IT Audit Di PT Global Mediacom, Tbk (MNC Group) (2019 – 2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (68, 5, '5. IT Audit Di PT Sarana Multigriya Finansial (Persero)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (68, 6, '(2020 – 2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (68, 7, '6. It Risk & Compliance Di PT Sarana Multigriya Finansial (Persero) (2022 –');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (68, 8, '7. Staf Quality Assurance & Improvement Management Di PT Sarana Multigriya Finansial (Persero) (2024 – Sekarang)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            69, '72', '16820101009', '16820101009', 'Riyan Satrio Wibowo', 'Kepala Bagian Pembiayaan', 'Staff', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Bisnis', 'Divisi Manajemen Kredit', 'Staf Pengembangan Produk', 'riyan.satrio@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1993-07-17', '2020-10-06', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C4E03AQHXMeSVdqQERA/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1603362723707?e=1753315200&v=beta&t=CrjUeFkGUkKDvvEjLJ-8D1hRE67dGHibHEBYKiDLAdU',
            'S1 Universitas Islam Negeri Syarif Hidayatullah
Jurusan Perbankan Syariah

S2 Indonesia Banking School
Manajemen', '1. Account Officer – Mikro di BRI Syariah (2014 - 2015)
2. Staff Operasional Pajak – DivisiOperasional di Bank Bukopin (2015 - 2017)
3. Assistant Manager – Developer & Broker Relationship (Retail Banking Group) di Bank OCBC NISP (2017 - 2020)
4. Senior Manager Pengembangan Produk 2020 di PT SMF (Persero) – (2020 - 2026)
5. Kepala Bagian Pembiayaan (2026-Present)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.7', '1', '2021 (ppm)
2024 (SHL)',
            '1. Innovation
2. Global Business Savvy
3. Leadership
4. Problem Solving Decision Making', NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (69, 1, 'S1', 'S1 Universitas Islam Negeri Syarif Hidayatullah', 'Perbankan Syariah', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (69, 2, 'S2', 'S2 Indonesia Banking School', 'Manajemen', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (69, 1, '1. Account Officer – Mikro di BRI Syariah (2014 - 2015)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (69, 2, '2. Staff Operasional Pajak – DivisiOperasional di Bank Bukopin (2015 - 2017)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (69, 3, '3. Assistant Manager – Developer & Broker Relationship (Retail Banking Group) di Bank OCBC NISP (2017 - 2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (69, 4, '4. Senior Manager Pengembangan Produk 2020 di PT SMF (Persero) – (2020 - 2026)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (69, 5, '5. Kepala Bagian Pembiayaan (2026-Present)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (69, 1, '1. Innovation', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (69, 2, '2. Global Business Savvy', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (69, 3, '3. Leadership', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (69, 4, '4. Problem Solving Decision Making', NULL, 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            70, '73', '17120111116', '17120111116', 'Adi Prabowo', 'Staf Business Manager', 'Staff', 'Grade 1 - Senior Associate', 'Senior Associate',
            'Deputi Direktur Pembiayaan & Syariah', 'Divisi Pembiayaan', 'Staf Business Manager', 'adi.prabowo@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1994-12-27', '2019-05-23', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQGoX7K6Ft4bVQ/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1644567510176?e=1753315200&v=beta&t=Onz3NzAIB2-xSCxn40IVBFWMi2ITi_VfYr7As5DPcgU',
            'S1 Binus University
Jurusan Manajemen', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2021',
            '1.Orientasi Pelanggan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (70, 1, 'S1', 'S1 Binus University', 'Manajemen', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (70, 1, '1.Orientasi Pelanggan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            71, '74', '17020111116', '17020111116', 'Ikhbal Mega Wisesa', 'Staf Hub. Stakeholder & Pelaporan', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Utama', 'Sekretariat Perusahaan', 'Staf Hub. Stakeholder & Pelaporan', 'ikhbal.mega@smf-indonesia.co.id', 'Laki-laki', 'Malang',
            '1995-11-16', '2019-03-18', 'Karyawan Tetap', NULL,
            'S1 Universitas Gunadarma
Jurusan Ekonomi', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2022',
            '1. Orientasi Pelanggan
2. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (71, 1, 'S1', 'S1 Universitas Gunadarma', 'Ekonomi', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (71, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (71, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            72, '75', '17221010104', '17221010104', 'Forandra Rachman', 'Kepala Bagian Pengembangan Produk', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Bisnis', 'Divisi Manajemen Kredit', 'Staf Project Officer', 'forandra.rachman@smf-indonesia.co.id', 'Laki-laki', 'Bandar Lampung',
            '1989-12-12', '2021-04-01', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQGYNgnJjtP-zw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1613825425089?e=1753315200&v=beta&t=lpP-KJD2Pht-6XlSpAz7AcexIoFzYEakmPJNIKMhiNA',
            NULL, '1. Assistant Manager, Mortgage Division, 2012-2017 & 
Clerical, Credit Card Division, 2011-2012 di PT. Maybank Indonesia, Bandar Lampung
2. Owner di Sgie Production, Bandar Lampung (2017)
3. Regional Coordinator Task Force for The Development of Uninhabitable Houses di PT. Sarana Multigriya Finansial (Persero) (2021)
4. Assistant Manager - Training & Advisory di PT Sarana Multigriya Finansial (Persero) (2021-2024)
5. Project Officer di PT Sarana Multigriya Finansial (Persero)
(2024-2026)
6. Kepala Bagian Pengembangan Produk di PT Sarana Multigriya Finansial (Persero) (2026-Present)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '3.3', '0.88', '2026',
            '1. Orientasi Pelanggan (2022)
2. Analytical Thingking (2026)', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (72, 1, '1. Assistant Manager, Mortgage Division, 2012-2017 &');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (72, 2, 'Clerical, Credit Card Division, 2011-2012 di PT. Maybank Indonesia, Bandar Lampung');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (72, 3, '2. Owner di Sgie Production, Bandar Lampung (2017)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (72, 4, '3. Regional Coordinator Task Force for The Development of Uninhabitable Houses di PT. Sarana Multigriya Finansial (Persero) (2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (72, 5, '4. Assistant Manager - Training & Advisory di PT Sarana Multigriya Finansial (Persero) (2021-2024)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (72, 6, '5. Project Officer di PT Sarana Multigriya Finansial (Persero)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (72, 7, '(2024-2026)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (72, 8, '6. Kepala Bagian Pengembangan Produk di PT Sarana Multigriya Finansial (Persero) (2026-Present)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (72, 1, '1. Orientasi Pelanggan (2022)', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (72, 2, '2. Analytical Thingking (2026)', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            73, '76', '17321020201', '17321020201', 'Ladonna Asmanzo', 'Staf Pengelolaan Data Keuangan', 'Staff', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Keuangan & Penyelesaian Transaksi', 'Staf Pengelolaan Data Keuangan', 'ladonna.asmanzo@smf-indonesia.co.id', 'Laki-laki', 'Depok',
            '1984-10-24', '2021-02-01', 'Karyawan Tetap', NULL,
            'S1 Universitas Sahid
Jurusan Teknologi Pertanian

S2 Universitas Pancasila
Jurusan Manajemen', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2020',
            '1. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (73, 1, 'S1', 'S1 Universitas Sahid', 'Teknologi Pertanian', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (73, 2, 'S2', 'S2 Universitas Pancasila', 'Manajemen', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (73, 1, '1. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            74, '77', '17521030303', '17521030303', 'Irpan Salam', 'Staf Kompensasi & Manfaat', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Operasional', 'Divisi SDM', 'Staf Kompensasi & Manfaat', 'irpan.salam@smf-indonesia.co.id', 'Laki-laki', 'Tasikmalaya',
            '1996-01-30', '2021-03-03', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQETRAaC4IOXnw/profile-displayphoto-shrink_800_800/B56ZaKj7I3G4Ac-/0/1746081396233?e=1753315200&v=beta&t=VOyUgMNmAompZABe5qof7tCENSyIlwe0U4UicpJXMuY',
            'S1 Universitas Gunadarma
Jurusan Psikologi', '1. Koordinator Asisten Lab Psikologi di Universitas Gunadarma
2. HR Education and Training Division di PT. Indomarco Prismatama 
3. HRGA Operational Assistant di PT. Bank BNI Syariah
4. Staf Pengembangan Karyawan di PT SMF (Persero)
5. Staf Kompensasi & Manfaat di PT SMF (Persero)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2021',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (74, 1, 'S1', 'S1 Universitas Gunadarma', 'Psikologi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (74, 1, '1. Koordinator Asisten Lab Psikologi di Universitas Gunadarma');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (74, 2, '2. HR Education and Training Division di PT. Indomarco Prismatama');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (74, 3, '3. HRGA Operational Assistant di PT. Bank BNI Syariah');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (74, 4, '4. Staf Pengembangan Karyawan di PT SMF (Persero)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (74, 5, '5. Staf Kompensasi & Manfaat di PT SMF (Persero)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            75, '78', '17821030322', '17821030322', 'Chezia Verdiana Adi', 'Staf Business Manager', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Bisnis', 'Divisi Structured Product & Program Khusus', 'Project Finance Specialist', 'cheziav.adi@smf-indonesia.co.id', 'Perempuan', 'MALANG',
            '1996-10-28', '2021-06-14', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQHHx9vOCrGp3A/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1595822952194?e=1753315200&v=beta&t=ropbXLXmmYCkWjOgnon518oxtWl-ABe8iT8mDc54M18',
            'S1 Universitas Padjadjaran 
Jurusan Hubungan Internasional', '1. OTA Manager di OYO Rooms (2019 - 2020)
2. Business Manager di PT SMF (Persero) (2020)
3. Corporate Strategy (Secondment) di PT SMF 
4. Project Finance Specialist di PT SMF (Persero)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2020',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (75, 1, 'S1', 'S1 Universitas Padjadjaran', 'Hubungan Internasional', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (75, 1, '1. OTA Manager di OYO Rooms (2019 - 2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (75, 2, '2. Business Manager di PT SMF (Persero) (2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (75, 3, '3. Corporate Strategy (Secondment) di PT SMF');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (75, 4, '4. Project Finance Specialist di PT SMF (Persero)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            76, '79', '17921030322', '17921030322', 'Hafshah Najma Ashrawi', 'Specialist Project Finance', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Bisnis', 'Divisi Structured Product & Program Khusus', 'Project Finance Specialist', 'hafshah.ashrawi@smf-indonesia.co.id', 'Perempuan', 'Yogyakarta',
            '1993-08-19', '2021-06-14', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQHFXqIdC_klGw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1648961403391?e=1753315200&v=beta&t=t9CDzf4JUY0z16mEgmqQXQ7rknGDV07nlCzCHuw8S6I',
            'S1 Intsitut Teknologi Bandung
Jurusan Pernecanaan Wilayah dan Kota

S2 Institut d''etude Politique Paris
Jurusan City/Urban, Communnity, and Regional Planning', '1. Editor in Chief di kantor berita ITB (2013-2015)
2. Assistant Researcher (Academic Internship) di SKHA Management and Development Consulting Agency (2014)
3. Junior Staff (Individual Short-Term Consultant) di Kementerian Agraria dan Tata Ruang (ATR) (2015-2018)
4. Capstone Project mediated by Sciences Po Paris di Tractebel Engie (2019)
5. World Bank Group (Professional Internship) (2020)
6. GDP di PT SMF (Persero) (2021)
7. Specialist Project Finance di PT SMF (Persero) (2021-sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2020',
            '1. Orientasi Pelanggan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (76, 1, 'S1', 'S1 Intsitut Teknologi Bandung', 'Pernecanaan Wilayah dan Kota', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (76, 2, 'S2', 'S2 Institut d''etude Politique Paris', 'City/Urban, Communnity, and Regional Planning', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (76, 1, '1. Editor in Chief di kantor berita ITB (2013-2015)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (76, 2, '2. Assistant Researcher (Academic Internship) di SKHA Management and Development Consulting Agency (2014)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (76, 3, '3. Junior Staff (Individual Short-Term Consultant) di Kementerian Agraria dan Tata Ruang (ATR) (2015-2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (76, 4, '4. Capstone Project mediated by Sciences Po Paris di Tractebel Engie (2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (76, 5, '5. World Bank Group (Professional Internship) (2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (76, 6, '6. GDP di PT SMF (Persero) (2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (76, 7, '7. Specialist Project Finance di PT SMF (Persero) (2021-sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (76, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            77, '80', '18021030322', '18021030322', 'Halberto Sidiq', 'Staf Business Manager', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Deputi Direktur Pembiayaan & Syariah', 'Divisi Pembiayaan', 'Staf Business Manager', 'halberto.sidiq@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1997-06-14', '2021-06-14', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQFrsheVTqGY2Q/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1722155232206?e=1753315200&v=beta&t=5jumHdoR3FK5ates6VNJ1JdVPC7IxkRqDrDDgCwAVTs',
            'S1 Universitas Indonesia
Jurusan Teknik Sipil', '1. Research Analyst di Skha Consulting (2019 - 2019)
2. Ministry of Public Works and Housing Analyst - Directorate General of Infrastructure Financing (2020) 
3. Business Manager di PT SMF (Persero) (2020)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2020',
            '1.Orientasi Pelanggan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (77, 1, 'S1', 'S1 Universitas Indonesia', 'Teknik Sipil', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (77, 1, '1. Research Analyst di Skha Consulting (2019 - 2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (77, 2, '2. Ministry of Public Works and Housing Analyst - Directorate General of Infrastructure Financing (2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (77, 3, '3. Business Manager di PT SMF (Persero) (2020)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (77, 1, '1.Orientasi Pelanggan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            78, '81', NULL, NULL, 'Rahma Pandita', 'Staf Program EBA Retail', 'Staf Program EBA Retail', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, 'https://media.licdn.com/dms/image/v2/C5103AQHBCgidHhiOdg/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1575220707626?e=1753315200&v=beta&t=OQE4ebrpJEwIj8XUxw6zluBjM_VswtCXsMD9lAQQdFc',
            'S1 Universitas Brawijaya
Jurusan Komuniksi', '1. Public Relations - Internship di PT. Telkom Indonesia, Surabaya (2018 - August 2018)
2.  Marketing Communications Associate di PT. KEVA COSMETICS INTERNASIONAL (2019 - 2020)
3. Staf Program EBA Retail di PT SMF (Persero) (2020 - sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2020',
            '1. Kepemimpinan
2. Penyelesaian Masalah Secara Kreatif', '1. Workshop Change Leader & Change Agent
2.Team Building Change Agent
3. Critical Thingking
4. People and Profit How to Build + Manage a Happy and High Performing Team', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (78, 1, 'S1', 'S1 Universitas Brawijaya', 'Komuniksi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (78, 1, '1. Public Relations - Internship di PT. Telkom Indonesia, Surabaya (2018 - August 2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (78, 2, '2.  Marketing Communications Associate di PT. KEVA COSMETICS INTERNASIONAL (2019 - 2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (78, 3, '3. Staf Program EBA Retail di PT SMF (Persero) (2020 - sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (78, 1, '1. Kepemimpinan', '1. Workshop Change Leader & Change Agent', 100.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (78, 2, '2. Penyelesaian Masalah Secara Kreatif', '2.Team Building Change Agent', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            79, '82', '18221030322', '18221030322', 'Siti Humairoh', 'Staf Business Manager', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Deputi Direktur Pembiayaan & Syariah', 'Divisi Pembiayaan', 'Staf Business Manager', 'siti.humairoh@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1996-07-28', '2021-06-14', 'Karyawan Tetap', NULL,
            'S1 Universitas Brawijaya
Jurusan HUniversitas Brawijayaungan Internasional', '1. Secretary Director di Komite Nasional Ekonomi dan Keuangan Syariah (KNEKS) (2019)
2. Management Transition and Development staff di Komite Nasional Ekonomi dan Keuangan Syariah (KNEKS) (2020)
3. Analyst for Business and Entrepreneurship Directorate di Komite Nasional Ekonomi dan Keuangan Syariah (KNEKS) (2020-2021)
4. GDP di PT SMF (Persero) (2021)
5. Corporate Business Manager/Account Manager di PT SMF (Persero) (2021-sekarang)
6. Secondment in Securitization and Special Project Program di PT SMF (Persero) (Sep - Okt 2024)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2020',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (79, 1, 'S1', 'S1 Universitas Brawijaya', 'HUniversitas Brawijayaungan Internasional', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (79, 1, '1. Secretary Director di Komite Nasional Ekonomi dan Keuangan Syariah (KNEKS) (2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (79, 2, '2. Management Transition and Development staff di Komite Nasional Ekonomi dan Keuangan Syariah (KNEKS) (2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (79, 3, '3. Analyst for Business and Entrepreneurship Directorate di Komite Nasional Ekonomi dan Keuangan Syariah (KNEKS) (2020-2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (79, 4, '4. GDP di PT SMF (Persero) (2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (79, 5, '5. Corporate Business Manager/Account Manager di PT SMF (Persero) (2021-sekarang)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (79, 6, '6. Secondment in Securitization and Special Project Program di PT SMF (Persero) (Sep - Okt 2024)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            80, '83', '18421040412', '18421040412', 'Andika Febri Prastyawan', 'Staf Anggaran', 'Kepala Bagian', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Keuangan & Penyelesaian Transaksi', 'Kepala Bagian Anggaran & Penyelesaian Transaksi', 'andika.prastyawan@smf-indonesia.co.id', 'Laki-laki', 'Semarang',
            '1990-02-17', '2026-03-26', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5103AQGyWOy8VRfxLQ/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1544264855847?e=1753315200&v=beta&t=gjcm9T-DYb21fysR3JZtBa976wfv5i6XBvKbJ9g7msQ',
            'S1 Universitas Jenderal Soedirman
Jurusan Akuntansi
D3 Sekolah Tinggi Akuntansi Negara', '1. Auditor di BPKP/Finance and Development Supervisory Agency (Maret 2012-Maret 2021)
2. Internal Auditor di PT SMF (April 2021-September 2023)
3. Staf Budgeting di PT SMF (Oktober 2023- 2026)
4. Kepala Bagian Anggaran & Penyelesaian Transaksi (2026)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.7', '0.88', '1. 2021 (ppm)
2. 2026 (SHL)',
            '1. Orientasi Pelanggan (2021)
SHL:
1. Customer Focus
2. Building Strategic Partnership
3. Global Business Savvy
4. Leadership
5. Managing Work
6. Analytical Thingking
7. Information Seeking', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (80, 1, 'S1', 'S1 Universitas Jenderal Soedirman', 'Akuntansi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (80, 1, '1. Auditor di BPKP/Finance and Development Supervisory Agency (Maret 2012-Maret 2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (80, 2, '2. Internal Auditor di PT SMF (April 2021-September 2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (80, 3, '3. Staf Budgeting di PT SMF (Oktober 2023- 2026)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (80, 4, '4. Kepala Bagian Anggaran & Penyelesaian Transaksi (2026)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (80, 1, '1. Orientasi Pelanggan (2021)', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (80, 2, 'SHL:', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (80, 3, '1. Customer Focus', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (80, 4, '2. Building Strategic Partnership', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (80, 5, '3. Global Business Savvy', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (80, 6, '4. Leadership', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (80, 7, '5. Managing Work', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (80, 8, '6. Analytical Thingking', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (80, 9, '7. Information Seeking', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            81, '84', '18321040412', '18321040412', 'Henricus Bayu Hendrawan', 'Staf Manajemen Risiko Operasional', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Manajemen Risiko & Kepatuhan', 'Staf Manajemen Risiko Operasional', 'henricus.hendrawan@smf-indonesia.co.id', 'Laki-laki', 'Sragen',
            '1990-02-03', '2021-04-12', 'Karyawan Tetap', NULL,
            'S1 Politeknik Keuangan Negara
Jurusan Akuntansi', '1. Auditor at Headquarter Badan Pengawasan Keuangan dan Pembangunan (BPKP) (2012)
2. Auditor at Representative Office Badan Pengawasan Keuangan dan Pembangunan (BPKP) West Kalimantan Province (2012-2014)
3. Auditor at Join Audit - SKK Migas (2015-2016)
4. Auditor at Headquarter Badan Pengawasan Keuangan dan Pembangunan (BPKP) (2016)
5. Auditor at Representative Office Badan Pengawasan Keuangan dan Pembangunan (BPKP) North Sulawesi Province (2016-2020)
6. Senior Tax Consultant at Firma Sudiarta dan Rekan (Enforce Advisory Indonesia) (2020-2021)
7. Risk Management (including GCG & Internal Policy, Business Risk Management, Enterprise Risk Management,
Operational Risk Management) - PT Sarana Multigriya Finansial (Persero) (2021-Sekarang)
8. Board of Commissioner Expert Staff - PT Sejahtera Eka Graha (Sep - Oktober 2024)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2021',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (81, 1, 'S1', 'S1 Politeknik Keuangan Negara', 'Akuntansi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (81, 1, '1. Auditor at Headquarter Badan Pengawasan Keuangan dan Pembangunan (BPKP) (2012)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (81, 2, '2. Auditor at Representative Office Badan Pengawasan Keuangan dan Pembangunan (BPKP) West Kalimantan Province (2012-2014)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (81, 3, '3. Auditor at Join Audit - SKK Migas (2015-2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (81, 4, '4. Auditor at Headquarter Badan Pengawasan Keuangan dan Pembangunan (BPKP) (2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (81, 5, '5. Auditor at Representative Office Badan Pengawasan Keuangan dan Pembangunan (BPKP) North Sulawesi Province (2016-2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (81, 6, '6. Senior Tax Consultant at Firma Sudiarta dan Rekan (Enforce Advisory Indonesia) (2020-2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (81, 7, '7. Risk Management (including GCG & Internal Policy, Business Risk Management, Enterprise Risk Management,');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (81, 8, 'Operational Risk Management) - PT Sarana Multigriya Finansial (Persero) (2021-Sekarang)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (81, 9, '8. Board of Commissioner Expert Staff - PT Sejahtera Eka Graha (Sep - Oktober 2024)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            82, '85', '18621050524', '18621050524', 'Dinan Abdul Khalik', 'Staf Manajemen Risiko Bisnis', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Manajemen Risiko & Kepatuhan', 'Staf Manajemen Risiko Bisnis', 'dinan.khalik@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1993-03-31', '2021-05-24', 'Karyawan Tetap', NULL,
            'S1 Institut Teknologi Bandung
Jurusan Teknik Geodesi & Geomatics

S2 Monash University
Jurusan Bisnis', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2021',
            '1. Orientasi Pelanggan
2. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (82, 1, 'S1', 'S1 Institut Teknologi Bandung', 'Teknik Geodesi & Geomatics', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (82, 2, 'S2', 'S2 Monash University', 'Bisnis', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (82, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (82, 2, '2. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            83, '86', '19021080809', '19021080809', 'David Nugroho', 'Staf ESG & Evaluasi Kinerja dan Anak Usaha', 'Staff', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Utama', 'Sekretariat Perusahaan', 'Staf Executive Assistant', 'david.nugroho@smf-indonesia.co.id', 'Laki-laki', 'Magelang',
            '1989-05-31', '2021-08-09', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQGqbNzfcoNirQ/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1631761027501?e=1753315200&v=beta&t=zbSwQCrNnwkaUys8zGnNaFPYgzxed7NA4rPsjX39eF0',
            'S1 Universitas Sebelas Maret
Jurusan Akuntansi', '1. AUDITOR DI INDONESIA’S NATIONAL GOVERNMENT INTERNAL AUDITOR (BPKP) (OCTOBER 2012 – AUGUST 2021)
2. Manager of ESG, Performance Evaluation, and Corporate
Subsidiary di PT SARANA MULTIGRIYA FINANSIAL (PERSERO)
(2021 - 2025)
3. Executive Assistant di PT SARANA MULTIGRIYA FINANSIAL (PERSERO) (2025-Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2021',
            '1. Orientasi Pelanggan
2. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (83, 1, 'S1', 'S1 Universitas Sebelas Maret', 'Akuntansi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (83, 1, '1. AUDITOR DI INDONESIA’S NATIONAL GOVERNMENT INTERNAL AUDITOR (BPKP) (OCTOBER 2012 – AUGUST 2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (83, 2, '2. Manager of ESG, Performance Evaluation, and Corporate');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (83, 3, 'Subsidiary di PT SARANA MULTIGRIYA FINANSIAL (PERSERO)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (83, 4, '(2021 - 2025)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (83, 5, '3. Executive Assistant di PT SARANA MULTIGRIYA FINANSIAL (PERSERO) (2025-Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (83, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (83, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            84, '87', '19121080809', '19121080809', 'Hanik Farihatin', 'Staf Admin Kredit', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Bisnis', 'Divisi Manajemen Kredit', 'Staf Admin Kredit', 'hanik.farihatin@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1985-09-23', '2021-08-09', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C4D03AQGeXYL2G0004g/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1628478396751?e=1753315200&v=beta&t=gQ-4p9ySDuzcEXtd8hzDnsq_djiiqv8RebaT-arpfEo',
            'S1 Institut Teknologi Indonesia
Jurusan Teknik Informatika', '1. Call Center Telkom 147 Speedy Staf di PT Infomedia Nusantara (2008 - 2009)
2. Consumer Credit and Loan Admin Staf di PT Bank MNC (a.k.a PT Bank ICB Bumiputera) (2009 - 2012)
3. Jakarta Commercial Banking Credit Administration Staff di PT Bank CIMB Niaga Tbk (2012 - 2017)
4. Credit Administration & Control Checker di PT Bank UOB Indonesia (2017)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.63', '2021',
            '1. Orientasi Pelanggan
2. Kepemimpinan
3. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (84, 1, 'S1', 'S1 Institut Teknologi Indonesia', 'Teknik Informatika', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (84, 1, '1. Call Center Telkom 147 Speedy Staf di PT Infomedia Nusantara (2008 - 2009)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (84, 2, '2. Consumer Credit and Loan Admin Staf di PT Bank MNC (a.k.a PT Bank ICB Bumiputera) (2009 - 2012)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (84, 3, '3. Jakarta Commercial Banking Credit Administration Staff di PT Bank CIMB Niaga Tbk (2012 - 2017)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (84, 4, '4. Credit Administration & Control Checker di PT Bank UOB Indonesia (2017)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (84, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (84, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (84, 3, '3. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            85, '88', NULL, NULL, 'Aditya Rizki Ramadhan', 'Staf Akuntansi', 'Staf Akuntansi', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, NULL,
            'S1 Universitas Indonesia
Jurusan Akuntansi', '1. Magang di PT PT Samudera Surya Mandiri (2017)
2. Tax Division di PKF-Hadiwinata (2017-2018)
3. Accounting Officer di Yayasan Hasanah Titik BNI Syariah (2018-2021)
4. Staf Kebijakan Akuntansi di PT SMF (Persero), (2021-Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.63', '2021',
            '1. Orientasi Pelanggan
2. Kepemimpinan
3. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (85, 1, 'S1', 'S1 Universitas Indonesia', 'Akuntansi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (85, 1, '1. Magang di PT PT Samudera Surya Mandiri (2017)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (85, 2, '2. Tax Division di PKF-Hadiwinata (2017-2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (85, 3, '3. Accounting Officer di Yayasan Hasanah Titik BNI Syariah (2018-2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (85, 4, '4. Staf Kebijakan Akuntansi di PT SMF (Persero), (2021-Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (85, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (85, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (85, 3, '3. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            86, '89', '19321090913', '19321090913', 'Rendy Irawan', 'Staf Perencanaan Strategis', 'Staff', 'II/C', 'Manager',
            'Direktorat Utama', 'Divisi Strategi & Pengembangan Korporasi', 'Staf Perencanaan Strategis', 'rendy.irawan@smf-indonesia.co.id', 'Laki-laki', 'Semarang',
            '1995-08-10', '2021-09-13', 'Karyawan Tetap', NULL,
            'S1 Universitas Negeri Semarang
Jurusan Manajemen Keuangan', '1. Professional Development Program at PT BCA Finance (2018-2019)
2. Corporate Finance, Planning, and Investor Relation at PT BCA Finance (2019-2021)
3. Staf Anggaran di PT SMF (Persero), (2021)
4. Staf Perencanaan Strategis di PT SMF (Persero), (Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2021',
            '1. Orientasi Pelanggan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (86, 1, 'S1', 'S1 Universitas Negeri Semarang', 'Manajemen Keuangan', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (86, 1, '1. Professional Development Program at PT BCA Finance (2018-2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (86, 2, '2. Corporate Finance, Planning, and Investor Relation at PT BCA Finance (2019-2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (86, 3, '3. Staf Anggaran di PT SMF (Persero), (2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (86, 4, '4. Staf Perencanaan Strategis di PT SMF (Persero), (Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (86, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            87, '90', '19521090920', '19521090920', 'Satyadi Kusumandaru', 'Staf Manajemen Proyek & Manajemen Perubahan', 'Staff', 'II/C', 'Manager',
            'Direktorat Utama', 'Divisi Strategi & Pengembangan Korporasi', 'Staf Manajemen Proyek', 'satyadik@smf-indonesia.co.id', 'Laki-laki', 'Malang',
            '1984-12-22', '2021-09-20', 'Karyawan Tetap', NULL,
            'S1 President University
Jurusan Human Resources Management', '1. Recruitment Consultant di JAC Recruitment (2008-2011)
2. HR Executive di Technip (2011-2013)
3. Sr. Recruitment Consultant di Brunel (2013-2014)
4. Sr. Recruitment Consultant di Fircroft (2014-2016)
5. Sr. Recruitment Consultant di Airswift (2016-2017)
6. HR Recruitment and Site Coordinator di VINCI Energies (2017-2020)
7. Co-Founder di Gritama Solusi Talenta (2020-2022)
8. Project Management Officer di PT SMF (Persero) (2021-sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2021',
            '1. Kepemimpinan', 'People and Profit How to Build + Manage a Happy and High Performing Team', 100.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (87, 1, 'S1', 'S1 President University', 'Human Resources Management', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (87, 1, '1. Recruitment Consultant di JAC Recruitment (2008-2011)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (87, 2, '2. HR Executive di Technip (2011-2013)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (87, 3, '3. Sr. Recruitment Consultant di Brunel (2013-2014)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (87, 4, '4. Sr. Recruitment Consultant di Fircroft (2014-2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (87, 5, '5. Sr. Recruitment Consultant di Airswift (2016-2017)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (87, 6, '6. HR Recruitment and Site Coordinator di VINCI Energies (2017-2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (87, 7, '7. Co-Founder di Gritama Solusi Talenta (2020-2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (87, 8, '8. Project Management Officer di PT SMF (Persero) (2021-sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (87, 1, '1. Kepemimpinan', 'People and Profit How to Build + Manage a Happy and High Performing Team', 100.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            88, '91', '19421090920', '19421090920', 'Haryanti Novitasari', 'Plt. Kepala Bagian Manajemen Risiko', 'Kepala Bagian', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Operasional', 'Divisi Manajemen Risiko & Kepatuhan', 'Kepala Bagian Manajemen Risiko', 'haryanti.novitasari@smf-indonesia.co.id', 'Perempuan', 'Pati',
            '1992-11-16', '2026-01-26', 'Karyawan Tetap', NULL,
            'S1 Universitas Diponegoro
Jurusan Statistika', '1. ERM Staff di PT SMF  (2021- 2026)
2. Plt.  Kepala Bagian Manajemen Risiko (2026-Present)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.9', '1', '2021 (PPM)
2026 (SHL)',
            '1. Global Business Savvy
2. Analytical Thingking
3. Information Seeking
4.Communication Skill', NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (88, 1, 'S1', 'S1 Universitas Diponegoro', 'Statistika', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (88, 1, '1. ERM Staff di PT SMF  (2021- 2026)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (88, 2, '2. Plt.  Kepala Bagian Manajemen Risiko (2026-Present)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (88, 1, '1. Global Business Savvy', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (88, 2, '2. Analytical Thingking', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (88, 3, '3. Information Seeking', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (88, 4, '4.Communication Skill', NULL, 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            89, '92', NULL, NULL, 'Wendy Eko Praseto', 'Staf Pengadaan', 'Staf Pengadaan', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, NULL,
            'S1 Sekolah Tinggi Ilmu Komputer
Jurusan Sistem Informatika', '1. Product Analyst di PT.Gaiya Naratama Indonesia (2014-2016)
2. IT Support di PT Jovenindo Inti Solusi (2016-2017)
3. Divisi IT Operational and Infrastructure di PT. Kresna Sekuritas (KS), (2017 - 2021)
4. IT di PT SMF (Persero)
5. Staf Pengadaan di PT SMF (Persero) (Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2021',
            '1. Orientasi Pelanggan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (89, 1, 'S1', 'S1 Sekolah Tinggi Ilmu Komputer', 'Sistem Informatika', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (89, 1, '1. Product Analyst di PT.Gaiya Naratama Indonesia (2014-2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (89, 2, '2. IT Support di PT Jovenindo Inti Solusi (2016-2017)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (89, 3, '3. Divisi IT Operational and Infrastructure di PT. Kresna Sekuritas (KS), (2017 - 2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (89, 4, '4. IT di PT SMF (Persero)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (89, 5, '5. Staf Pengadaan di PT SMF (Persero) (Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (89, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            90, '93', '19921101025', '19921101025', 'Andi Miftahul Syukron', 'Staf Pelaporan', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Keuangan & Penyelesaian Transaksi', 'Staf Pelaporan', 'andi.miftahul@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1991-03-11', '2021-10-25', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQGj8eZsuVDzxA/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1648091728309?e=1753315200&v=beta&t=DRZmBRSr_08fIl0m71xIKrDWcqSatZM5I8D9F5DTi5c',
            'S1 ABFII Perbanas
Jurusan Akuntansi

S2 Universitas Gadjah Mada
Jurusan Akuntansi', '1. Junior Auditor di KAP TASNIM ALI WIDJANARKO (2013 - 2014)
2. Internal Auditor di PT GAMA MULTI USAHA MANDIRI (2014 -2015)
3. Accounting di Bank Sahabat Sampoerna (2017-2021)
4. ACCOUNTING & REPORTING di PT SMF (Persero) (2021 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2021',
            '1. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (90, 1, 'S1', 'S1 ABFII Perbanas', 'Akuntansi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (90, 2, 'S2', 'S2 Universitas Gadjah Mada', 'Akuntansi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (90, 1, '1. Junior Auditor di KAP TASNIM ALI WIDJANARKO (2013 - 2014)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (90, 2, '2. Internal Auditor di PT GAMA MULTI USAHA MANDIRI (2014 -2015)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (90, 3, '3. Accounting di Bank Sahabat Sampoerna (2017-2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (90, 4, '4. ACCOUNTING & REPORTING di PT SMF (Persero) (2021 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (90, 1, '1. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            91, '94', '20222010110', '20222010110', 'Wahyu Nugraha Soekasah', 'Staf Business Manager', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Deputi Direktur Pembiayaan & Syariah', 'Divisi Pembiayaan', 'Staf Business Manager', 'wahyu.soekasah@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1988-11-15', '2022-01-10', 'Karyawan Tetap', NULL,
            'S1 Universitas Al-Azhar
Jurusan Ekonomi

S2 CQ University (Central Queensland University Melbourne Australia)
Jurusan Akuntansi', '1. Magang di PT Bank Muamalat Indonesia (2011-2012)
2. Payable Accountant dan Finance Officer di Kangean Energy Indonesia (2016-2021)
3. Business Development Manager, Market Development Manager dan Product Development Manager di PT SMF (Persero), (2022 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2021',
            '1. Orientasi Pelanggan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (91, 1, 'S1', 'S1 Universitas Al-Azhar', 'Ekonomi', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (91, 2, 'S2', 'S2 CQ University (Central Queensland University Melbourne Australia)', 'Akuntansi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (91, 1, '1. Magang di PT Bank Muamalat Indonesia (2011-2012)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (91, 2, '2. Payable Accountant dan Finance Officer di Kangean Energy Indonesia (2016-2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (91, 3, '3. Business Development Manager, Market Development Manager dan Product Development Manager di PT SMF (Persero), (2022 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (91, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            92, '95', '20322010110', '20322010110', 'Frans Fernando Nainggolan', 'Staf Manajemen Fasilitas', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Pengadaan & Manajemen Aset', 'Staf Manajemen Fasilitas', 'frans.fernando@smf-indonesia.co.id', 'Laki-laki', 'Medan',
            '1991-11-12', '2022-01-10', 'Karyawan Tetap', NULL,
            'S1 Universitas Sumatra Utara
Jurusan Teknik Elektro', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2021',
            '1. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (92, 1, 'S1', 'S1 Universitas Sumatra Utara', 'Teknik Elektro', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (92, 1, '1. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            93, '96', '20522010124', '20522010124', 'Faruq Kamal', 'Staf Business Manager III', 'Staff', 'Grade 1 - Senior Associate', 'Assistant Manager',
            'Deputi Direktur Pembiayaan & Syariah', 'Unit Usaha Syariah', 'Staf Business Manager', 'faruq.kamal@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1998-07-09', '2022-01-24', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQFrziZh8-luFg/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1643720494199?e=1753315200&v=beta&t=CHcgBrOwKPl4tD8bLT8e-0AKLODjh1cpOh0zV9dQD_I',
            'S1 Binus University
Jurusan Teknik Sipil', '1. Superstructure Division Intern di 6 Ruas Jalan Tol Dalam Kota Project (PT Jaya Konstruksi), (2019)
2. Site Engineer Intern di Apartemen Residence Project
(PT Hutama Karya) (2019)
3. Civil Engineer (Expert Contract) di Feasibility Study PLTH in 19 Locations (PT Rekadaya Elektrika Consult) (2021 - 2022) 
4. Sharia Marketing Staff di PT SMF (Persero) (2022 - 2023)
5. Sharia Business Manager di PT SMF (Persero) (2024 - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.63', '2022',
            '1. Orientasi Pelanggan
2. Kepemimpinan
3. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (93, 1, 'S1', 'S1 Binus University', 'Teknik Sipil', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (93, 1, '1. Superstructure Division Intern di 6 Ruas Jalan Tol Dalam Kota Project (PT Jaya Konstruksi), (2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (93, 2, '2. Site Engineer Intern di Apartemen Residence Project');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (93, 3, '(PT Hutama Karya) (2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (93, 4, '3. Civil Engineer (Expert Contract) di Feasibility Study PLTH in 19 Locations (PT Rekadaya Elektrika Consult) (2021 - 2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (93, 5, '4. Sharia Marketing Staff di PT SMF (Persero) (2022 - 2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (93, 6, '5. Sharia Business Manager di PT SMF (Persero) (2024 - Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (93, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (93, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (93, 3, '3. Penyelesaian Masalah Secara Kreatif', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            94, '97', '20622010131', '20622010131', 'Bayu Priyandika Putra', 'Staf Layanan SDM', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi SDM', 'Staf Layanan SDM', 'bayu.priyandika@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1995-08-07', '2022-01-31', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQF4ar_XMA51BQ/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1668306093816?e=1753315200&v=beta&t=xOw6rEtWImLn_YUa0OtvxmIGGpEZLWsxHfc3davWg-s',
            'S1 Universitas Gunadarma
Jurusan Teknologi Informasi', '1. Laboratory Assistant at Informatics Laboratory University of Gunadarma (2014 - 2016)
2. Staff IT Operation & Support at PT Bank Riau Kepri 2018 - 2018
3. Staff Talent Management at PT. Bank Riau Kepri 2019 - 2021',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.75', '2021',
            '1. Orientasi Pelanggan
2. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (94, 1, 'S1', 'S1 Universitas Gunadarma', 'Teknologi Informasi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (94, 1, '1. Laboratory Assistant at Informatics Laboratory University of Gunadarma (2014 - 2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (94, 2, '2. Staff IT Operation & Support at PT Bank Riau Kepri 2018 - 2018');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (94, 3, '3. Staff Talent Management at PT. Bank Riau Kepri 2019 - 2021');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (94, 1, '1. Orientasi Pelanggan', 'N/A', 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (94, 2, '2. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            95, '98', '20722010103', '20722010103', 'Berta Pramitasari', 'Staf Pelatihan & Pendampingan', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Bisnis', 'Divisi Manajemen Kredit', 'Staf Pelatihan & Pendampingan', 'berta.pramitasari@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1989-11-20', '2017-05-02', 'Karyawan Tetap', NULL,
            'S1 Perbanas Institut
Jurusan Manajemen', '1. Secretary to Chief Manager of Credit & Services di PT Bank Central Asia tbk (2012-2014)
2. Secretary to Legal Head di UOB (2015)
3. Settlement di PT SMF (Persero) (2017-2019)
4. Training & Advisory di PT SMF (Persero) (2019-2021)
5. Senior Associate Training & Advisory (2022-sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.88', '2022',
            '1. Kepemimpinan', 'N/A', 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (95, 1, 'S1', 'S1 Perbanas Institut', 'Manajemen', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (95, 1, '1. Secretary to Chief Manager of Credit & Services di PT Bank Central Asia tbk (2012-2014)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (95, 2, '2. Secretary to Legal Head di UOB (2015)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (95, 3, '3. Settlement di PT SMF (Persero) (2017-2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (95, 4, '4. Training & Advisory di PT SMF (Persero) (2019-2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (95, 5, '5. Senior Associate Training & Advisory (2022-sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (95, 1, '1. Kepemimpinan', 'N/A', 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            96, '99', '20822010131', '20822010131', 'Muhammad Ridho Ar Robi', 'Staf Perencanaan Strategis', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Utama', 'Divisi Strategi & Pengembangan Korporasi', 'Staf Perencanaan Strategis', 'ridho.arrobi@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1997-08-20', '2022-01-31', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQEfkPoqeJiuRQ/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1689150677072?e=1753315200&v=beta&t=286hjX5PNE0015HPycUoFzsFEyPjbmrNVOAJMJ7NgmM',
            'S1 Institut Teknologi Sepuluh November
Jurusan Manajemen Bisnis', '1. Marketing Intern di PT Pertamina (Persero) (2018)
2. Junior Product Designer di Justika (2019)
3. Corporate Strategy di PT Rekayasa Engineering (2020-2022)
4. Strategic Planning Analyst di PT SMF Persero (2022-Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2022',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (96, 1, 'S1', 'S1 Institut Teknologi Sepuluh November', 'Manajemen Bisnis', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (96, 1, '1. Marketing Intern di PT Pertamina (Persero) (2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (96, 2, '2. Junior Product Designer di Justika (2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (96, 3, '3. Corporate Strategy di PT Rekayasa Engineering (2020-2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (96, 4, '4. Strategic Planning Analyst di PT SMF Persero (2022-Sekarang)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            97, '100', NULL, NULL, 'Tresnaning', 'Staf Penyelesaian Transaksi Bisnis & Operasional', 'Staf Penyelesaian Transaksi Bisnis & Operasional', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, NULL,
            'S1 Institut Teknologi Sepuluh November
Jurusan Sistem Informasi', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2022',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (97, 1, 'S1', 'S1 Institut Teknologi Sepuluh November', 'Sistem Informasi', '');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            98, '101', '21622060620', '21622060620', 'Cadika Cakra Catura', 'Staf Business Manager I', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Bisnis', 'Divisi Manajemen Kredit', 'Staf Project Officer', 'cadika.cakra@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1991-04-08', '2026-03-09', 'Karyawan Tetap', NULL,
            'S1 Universitas Brawijaya
Jurusan Marketing', '1. Finance & Marketing Staff di PT Dagota Investama, (July 2013 - January 2015)
2. Management Development Program di PT Bank Mega Syariah, (Jan 2015 - April 2016)
3. Credit Product Development Division di PT Bank Bukopin Tbk (May 2016 – July 2019)
4. Credit Policy & Portofolio Management Division di PT Bank Bukopin Tbk, (July 2019 – April 2020) 
5. Project Management Office di Badan Penyelenggara Tabungan Perumahan Rakyat, (April 2020 – April 2021)
6.  Relationship Manager – Badan Penyelenggara Tabungan Perumahan Rakyat, (April 2021 – June 2022)
7. Business Manager di PT Sarana Multigriya Finansial, (June 2022 – Present)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.92', '2022',
            '1.Inovasi', NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (98, 1, 'S1', 'S1 Universitas Brawijaya', 'Marketing', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (98, 1, '1. Finance & Marketing Staff di PT Dagota Investama, (July 2013 - January 2015)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (98, 2, '2. Management Development Program di PT Bank Mega Syariah, (Jan 2015 - April 2016)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (98, 3, '3. Credit Product Development Division di PT Bank Bukopin Tbk (May 2016 – July 2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (98, 4, '4. Credit Policy & Portofolio Management Division di PT Bank Bukopin Tbk, (July 2019 – April 2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (98, 5, '5. Project Management Office di Badan Penyelenggara Tabungan Perumahan Rakyat, (April 2020 – April 2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (98, 6, '6.  Relationship Manager – Badan Penyelenggara Tabungan Perumahan Rakyat, (April 2021 – June 2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (98, 7, '7. Business Manager di PT Sarana Multigriya Finansial, (June 2022 – Present)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (98, 1, '1.Inovasi', NULL, 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            99, '102', '21822080818', '21822080818', 'Qudsiyah Endah Nugrahati', 'Staf Business Manager I', 'Staff', 'Grade 2 - Senior Manager', 'Senior Manager',
            'Direktorat Sekuritisasi & Pembiayaan', 'Unit Usaha Syariah', 'Staf Business Manager I', 'qudsiyah.nugrahati@smf-indonesia.co.id', 'Perempuan', 'Nabire',
            '1979-10-31', '2022-08-18', 'Karyawan Tetap', NULL,
            'S1 Univesits Islam Bandung
Jurusan Ilmu Komunikasi', '1. Mortgage Specialist di Bank Permata (2013-2022)
2. Sharia Business Manager di PT SMF (Persero) (2022-sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2022',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (99, 1, 'S1', 'S1 Univesits Islam Bandung', 'Ilmu Komunikasi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (99, 1, '1. Mortgage Specialist di Bank Permata (2013-2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (99, 2, '2. Sharia Business Manager di PT SMF (Persero) (2022-sekarang)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            100, '103', '21922080818', '21922080818', 'Dita Utami', 'Staf Akuntansi', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Keuangan & Penyelesaian Transaksi', 'Staf Perpajakan', 'dita.utami@smf-indonesia.co.id', 'Perempuan', 'Tasikmalaya',
            '1996-12-22', '2022-08-18', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQElU3GcwqWV2A/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1614678940222?e=1753315200&v=beta&t=CcVVWGGBuXEqOFkzwGjEUinbvf0bBOrLVdAe3ZZCTtA',
            'S1 Universitas Jenderal Soedirman
Jurusan Akuntansi', '1. Intern di Direktorat Jendral Pajak Purwokerto (2019)
2. Professional Management Development Program di PT Bank KB Bukopin (2019-2020)
3. Accounting Officer di PT Bank Bukopin Tbk (2019-2022)
4. Assistant Manager of Accounting & Reporting di PT SMF (Persero) (2022-Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2022',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (100, 1, 'S1', 'S1 Universitas Jenderal Soedirman', 'Akuntansi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (100, 1, '1. Intern di Direktorat Jendral Pajak Purwokerto (2019)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (100, 2, '2. Professional Management Development Program di PT Bank KB Bukopin (2019-2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (100, 3, '3. Accounting Officer di PT Bank Bukopin Tbk (2019-2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (100, 4, '4. Assistant Manager of Accounting & Reporting di PT SMF (Persero) (2022-Sekarang)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            101, '104', NULL, NULL, 'Novi Amalia', 'Staf Business Manager', 'Staf Business Manager', NULL, NULL,
            NULL, NULL, NULL, NULL, NULL, NULL,
            NULL, NULL, NULL, 'https://media.licdn.com/dms/image/v2/D5603AQGxj198GVOJDg/profile-displayphoto-shrink_800_800/B56ZZoknwFHsAc-/0/1745511153171?e=1753315200&v=beta&t=JLft5608uO41uz9vX-yYVsUWc8f0KNueCDTtg249Avs',
            'S1 Universitas Pelita Harapan
Jurusan Hukum

S2 Universitas Pelita Harapan
Jurusan Hukum', '1. Bank Teller di PT Bank Nationalnobu Tbk (NobuBank) (2018)
2. Credit Administration Officer di PT Bank Nationalnobu Tbk (NobuBank) (2018 - 2022)
3. Assistant Manager Credit Operational di PT SMF (Persero) (2022-2025)
4. Business Manager di di PT SMF (Persero) (2025-Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2022',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (101, 1, 'S1', 'S1 Universitas Pelita Harapan', 'Hukum', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (101, 2, 'S2', 'S2 Universitas Pelita Harapan', 'Hukum', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (101, 1, '1. Bank Teller di PT Bank Nationalnobu Tbk (NobuBank) (2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (101, 2, '2. Credit Administration Officer di PT Bank Nationalnobu Tbk (NobuBank) (2018 - 2022)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (101, 3, '3. Assistant Manager Credit Operational di PT SMF (Persero) (2022-2025)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (101, 4, '4. Business Manager di di PT SMF (Persero) (2025-Sekarang)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            102, '105', '22122010102', '22122010102', 'Teguh Setiabudi', 'Staf Jaringan & Operasional', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Teknologi Informasi', 'Staf Jaringan & Operasional', 'teguh.setiabudi@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1988-03-28', '2023-01-02', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQGznxXxyCE2ow/profile-displayphoto-shrink_800_800/B56ZZDy60hH0Ag-/0/1744894144221?e=1753315200&v=beta&t=RxaFYUShG6bqI30uGC8Z-XgaGWvFIH70on9TCuPla1M',
            'S1 Universitas Gunadarma
Jurusan Teknik Informatika', '1. System Engineer di PT Graha Karya Informasi (2011-2012)
2. Network Engineer di PT Sisindokom Lintasbuana (2012-2013)
3. System Engineer di PT Multipolar Technology Tbk (2013-2018)
4. Information Technology di PT Bank Riau Kepri Syariah (Perseroda) (2018-2023)
5. Information Technology di PT SMF (Persero) (2023-Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.92', '2022',
            '1.Achievement Orientation', NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (102, 1, 'S1', 'S1 Universitas Gunadarma', 'Teknik Informatika', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (102, 1, '1. System Engineer di PT Graha Karya Informasi (2011-2012)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (102, 2, '2. Network Engineer di PT Sisindokom Lintasbuana (2012-2013)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (102, 3, '3. System Engineer di PT Multipolar Technology Tbk (2013-2018)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (102, 4, '4. Information Technology di PT Bank Riau Kepri Syariah (Perseroda) (2018-2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (102, 5, '5. Information Technology di PT SMF (Persero) (2023-Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (102, 1, '1.Achievement Orientation', NULL, 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            103, '106', '22223020227', '22223020227', 'Vanza Raitama', 'Staf Pengembang Sistem', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Teknologi Informasi', 'Staf Pengembang Sistem', 'vanza.raitama@smf-indonesia.co.id', 'Laki-laki', 'Bogor',
            '1991-08-02', '2023-02-27', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQHynzeKTQcYmw/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1682422085774?e=1753315200&v=beta&t=YcRnG8NAOk11Uj0Rke_DHRKxL5UhxOsZC66T5PLv2DY',
            'S1 STMK Nusa Mandiri
Jurusan Teknik Informatika', '1. Information Technology Operations Support di PT Infomedia Nusantara (2013-2014)
2. Full Stack Developer di PT Infomedia Nusantara (2014-2020)
3. Leader of RPA Developer di PT Infomedia Nusantara (2020-2023)
4. Full Stack Developer di PT SMF (Persero) (2023-Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2023',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (103, 1, 'S1', 'S1 STMK Nusa Mandiri', 'Teknik Informatika', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (103, 1, '1. Information Technology Operations Support di PT Infomedia Nusantara (2013-2014)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (103, 2, '2. Full Stack Developer di PT Infomedia Nusantara (2014-2020)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (103, 3, '3. Leader of RPA Developer di PT Infomedia Nusantara (2020-2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (103, 4, '4. Full Stack Developer di PT SMF (Persero) (2023-Sekarang)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            104, '107', '22323020227', '22323020227', 'Andi Suci Tenri Wulan', 'Staf Business Manager', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Deputi Direktur Pembiayaan & Syariah', 'Divisi Pembiayaan', 'Staf Business Manager', 'andi.suci@smf-indonesia.co.id', 'Perempuan', 'Kendari',
            '1996-06-25', '2023-02-27', 'Karyawan Tetap', NULL,
            'S1 London School of Public Relations & Business Institute
Jurusan International Relations & Business Affairs, Bachelors of Communication', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1', '2023',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (104, 1, 'S1', 'S1 London School of Public Relations & Business Institute', 'International Relations & Business Affairs, Bachelors of Communication', '');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            105, '108', '22423030301', '22423030301', 'Ryan Ramanda Prabangkara', 'Staf Teknis Jaringan & Server', 'Staff', 'II/C', 'Manager',
            'Direktorat Keuangan & Operasional', 'Divisi Teknologi Informasi', 'Staf Teknis Jaringan & Server', 'ryan.ramanda@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1992-08-29', '2023-02-27', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/C5603AQExkGwxhzXXWQ/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1638693460335?e=1753315200&v=beta&t=_Z614v3sjLSbOnC5WqtTD8WSdMD29TrZeFU3-UC_1_0',
            'S1 Universitas Gunadarma
Sistem Informatika', '1. Technical Service Engineer at IBM (2015 - 2021)
2. Staf Infrastruktur & Pusat Data di PT SMF (Persero) (.... - Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1.08', '2023',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (105, 1, 'S1', 'S1 Universitas Gunadarma', 'Sistem Informatika', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (105, 1, '1. Technical Service Engineer at IBM (2015 - 2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (105, 2, '2. Staf Infrastruktur & Pusat Data di PT SMF (Persero) (.... - Sekarang)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            106, '109', '23023080809', '23023080809', 'Rovina Putri Tesalonika', 'Staf Manajemen Vendor', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Pengadaan & Manajemen Aset', 'Staf Pengadaan', 'rovina.tesalonika@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1997-05-04', '2023-05-08', 'Karyawan Tetap', 'https://media.licdn.com/dms/image/v2/D5603AQHl-htc7WopEA/profile-displayphoto-shrink_800_800/profile-displayphoto-shrink_800_800/0/1667346661797?e=1753315200&v=beta&t=1ZLYuujIpYc3bQjV7xdauqgEV-iAgKAtKqEcB0ynHAg',
            'S1 Universitas Pendidikan Indonesia
Jurusan Ekonomi', '1. Planning and Owner Estimate Analyst di Bank Mandiri Taspen (2019-2021)
2. Vendor Management di Bank Mandiri Taspen (2021-2023)
3. Assistant Manager of Vendor Management di PT SMF (Persero) (2023-2024)
4. Procurement Assistant Manager di PT SMF (Persero) (2024-sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, NULL, NULL,
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (106, 1, 'S1', 'S1 Universitas Pendidikan Indonesia', 'Ekonomi', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (106, 1, '1. Planning and Owner Estimate Analyst di Bank Mandiri Taspen (2019-2021)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (106, 2, '2. Vendor Management di Bank Mandiri Taspen (2021-2023)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (106, 3, '3. Assistant Manager of Vendor Management di PT SMF (Persero) (2023-2024)');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (106, 4, '4. Procurement Assistant Manager di PT SMF (Persero) (2024-sekarang)');
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            107, '110', '22923060619', '22923060619', 'Bachtera Irianto Sitepu', 'Staf Hukum Bisnis', 'Staff', 'Grade 2 - Manager', 'Manager',
            'Direktorat Bisnis', 'Divisi Structured Product, Program Khusus & Hukum', 'Staf Hukum Bisnis', 'bachtera.irianto@smf-indonesia.co.id', 'Laki-laki', 'Bogor',
            '1992-10-28', '2023-06-19', 'Karyawan Tetap', NULL,
            'S1 Universitas Trisakti 
Jurusan Hukum

S2 Universitas Trisakti
Jurusan Hukum', '1. Internship Legal at KJPP AKR & Rekan 2015 - 2016
2. Legal Staff at AMG, PT Alternative Media Group 2016 - 2018
3. Associate at Dewi Djalal & Partners 2018 - 2019
4. Senior Legal Officer at AMG, PT Alternative Media Group 2019 - 2022
5. Staf Hukum Bisnis di PT SMF (Persero), (2022-Sekarang)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.83', '2023',
            '1. Customer Focus
2. Digital Literacy', NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (107, 1, 'S1', 'S1 Universitas Trisakti', 'Hukum', '');
                

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (107, 2, 'S2', 'S2 Universitas Trisakti', 'Hukum', '');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (107, 1, '1. Internship Legal at KJPP AKR & Rekan 2015 - 2016');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (107, 2, '2. Legal Staff at AMG, PT Alternative Media Group 2016 - 2018');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (107, 3, '3. Associate at Dewi Djalal & Partners 2018 - 2019');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (107, 4, '4. Senior Legal Officer at AMG, PT Alternative Media Group 2019 - 2022');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (107, 5, '5. Staf Hukum Bisnis di PT SMF (Persero), (2022-Sekarang)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (107, 1, '1. Customer Focus', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (107, 2, '2. Digital Literacy', NULL, 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            108, '111', '23623111113', '23623111113', 'Fatmawati', 'Staf Manajemen Kas & Likuiditas', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Bisnis', 'Divisi Tresuri & Hubungan Investor', 'Staf Manajemen Kas & Likuiditas', 'fatmawati@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1991-09-14', '2023-11-13', 'Karyawan Tetap', NULL,
            'S1 Institut Perbanas
Jurusan Ekonomi', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.92', '2024',
            '1. Innovation', NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_education (people_report_id, urutan, jenjang, institusi, jurusan, tahun)
                VALUES (108, 1, 'S1', 'S1 Institut Perbanas', 'Ekonomi', '');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (108, 1, '1. Innovation', NULL, 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            109, '112', '23824010102', '23824010102', 'Dina Nurhayati', 'Staf Analis TI', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Keuangan & Manajemen Risiko', 'Divisi Teknologi Informasi', 'Staf Analis TI', 'dina.nurhayati@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1997-06-02', '2024-01-02', 'Karyawan Tetap', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, NULL, NULL,
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            110, '113', '23924050502', '23924050502', 'Sarah Pricillia Hendra', 'Staf Hubungan Investor', 'Staff', 'Grade 1 - Senior Associate', 'Senior Associate',
            'Direktorat Bisnis', 'Divisi Tresuri & Hubungan Investor', 'Staf Hubungan Investor', 'sarah.pricillia@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1997-03-15', '2024-05-01', 'Karyawan Tetap', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, NULL, NULL,
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            111, '114', '24024050502', '24024050502', 'Anton Sihombing', 'Staf Analis', 'Staff', 'IV/B', 'Assistant Vice President',
            'Direktorat Utama', 'Divisi Riset Ekonomi', 'Staf Analis', 'anton.sihombing@smf-indonesia.co.id', 'Laki-laki', 'Sukabumi',
            '1984-04-18', '2024-05-02', 'Kontrak', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, NULL, NULL,
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            112, '115', '24124040426', '24124040426', 'Teddy Harvi Satrio', 'Staf Analis', 'Staff', 'II/A', 'Assistant Manager',
            'Direktorat Utama', 'Divisi Riset Ekonomi', 'Staf Analis', 'teddy.harvi@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '2000-02-07', '2022-11-01', 'Kontrak', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, NULL, NULL,
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            113, '116', '24324050527', '24324050527', 'Haikal Qinthara', 'Auditor', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Utama', 'Satuan Pengawasan Intern', 'Staf Auditor', 'haikal.qinthara@smf-indonesia.co.id', 'Laki-laki', 'Bekasi',
            '1999-03-18', '2024-05-27', 'Karyawan Tetap', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, NULL, NULL,
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            114, '117', '24424060603', '24424060603', 'Mega Juana Vardan', 'Staf Komunikasi Korporasi', 'Staff', 'Grade 2 - Assistant Manager', 'Assistant Manager',
            'Direktorat Utama', 'Sekretariat Perusahaan', 'Staf Komunikasi Korporasi', 'mega.juana@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1993-05-01', '2024-06-03', 'Karyawan Tetap', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, NULL, NULL,
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            115, '118', '24725010102', '24725010102', 'Oktaria Tyas Pambayun', 'Staf Business Manager', 'Staff', 'Grade 1 - Senior Associate', 'Senior Associate',
            'Deputi Direktur Pembiayaan & Syariah', 'Unit Usaha Syariah', 'Staf Business Manager', 'oktaria.tyas@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '1996-10-17', '2025-01-02', 'Karyawan Tetap', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '0.89', '2025',
            '1. Integrity
2. Analytical thingking
3. Information seeking', NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (115, 1, '1. Integrity', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (115, 2, '2. Analytical thingking', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (115, 3, '3. Information seeking', NULL, 0.0);
                

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            116, '119', '24825020203', '24825020203', 'Maghfira Safitri Yasmin', 'Staf Manajemen Fasilitas', 'Staff', 'Grade 1 - Senior Associate', 'Senior Associate',
            'Direktorat Keuangan & Operasional', 'Divisi Pengadaan & Manajemen Aset', 'Staf Manajemen Fasilitas', 'm.safitri@smf-indonesia.co.id', 'Perempuan', 'Jakarta',
            '2000-01-11', '2025-02-03', 'Kontrak', NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, NULL, '1.02', '2025',
            NULL, NULL, 0.0,
            NULL, NULL
        );
        

        INSERT INTO public.people_report (
            id, employee_id, nik, no_karyawan, nama, posisi, jabatan, grade, pangkat,
            direktorat, divisi, fungsi_kerja, email, jenis_kelamin, tempat_lahir,
            tanggal_lahir, tanggal_first_join, status_kepegawaian, foto,
            pendidikan_summary, histori_career_summary,
            bsc_kategori_2022, bsc_realisasi_2022,
            bsc_kategori_2023, bsc_realisasi_2023,
            bsc_kategori_2024, bsc_realisasi_2024,
            jml_handle_karyawan, hasil_asesmen_shl, hasil_asesmen_ppm, tahun_asesmen,
            area_of_improvement, intervensi_pelatihan, persentase_pemenuhan,
            training_summary, sertifikasi_summary
        ) VALUES (
            117, '120', '25326010112', '25326010112', 'Adi Kurniawan', 'Kepala Bagian Hukum', 'Kepala Bagian', 'Grade 3 - Senior Assistant Vice President', 'Senior Assistant Vice President',
            'Direktorat Bisnis', 'Divisi Structured Product, Program Khusus & Hukum', 'Kepala Bagian Hukum', 'a.kurniawan@smf-indonesia.co.id', 'Laki-laki', 'Jakarta',
            '1992-05-22', '2026-01-12', 'Percobaan', NULL,
            NULL, '1. AVP LEGAL – PT BRI DANAREKSA SEKURITAS
2. Kepala Bagian Hukum PT SMF (2026)',
            NULL, NULL,
            NULL, NULL,
            NULL, NULL,
            NULL, '2.9', NULL, '2025',
            '1. Customer Focus
2. Innovation
3. Global Business Savvy
4. Analytical Thingking
5. Information seeking', NULL, 0.0,
            NULL, NULL
        );
        

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (117, 1, '1. AVP LEGAL – PT BRI DANAREKSA SEKURITAS');
                

                INSERT INTO public.people_report_career (people_report_id, urutan, keterangan)
                VALUES (117, 2, '2. Kepala Bagian Hukum PT SMF (2026)');
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (117, 1, '1. Customer Focus', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (117, 2, '2. Innovation', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (117, 3, '3. Global Business Savvy', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (117, 4, '4. Analytical Thingking', NULL, 0.0);
                

                INSERT INTO public.people_report_improvement (people_report_id, urutan, area_of_improvement, intervensi_pelatihan, persentase_pemenuhan)
                VALUES (117, 5, '5. Information seeking', NULL, 0.0);
                
SELECT setval('public.people_report_id_seq', 117);
-- coded by: Hita Pradipta Heroestyo
