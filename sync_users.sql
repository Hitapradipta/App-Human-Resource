BEGIN;
UPDATE mst_user_login SET 
            nik = '15019050513', 
            job_title = 'Staf TPRK & Homestay', 
            divisi = 'Sekretariat Perusahaan', 
            jenjang = 'Staff',
            masterso = 394
            WHERE id = 3;
UPDATE mst_user_login SET 
            nik = '14019030304', 
            job_title = 'Staf Manajemen Risiko Bisnis', 
            divisi = 'Divisi Manajemen Risiko & Kepatuhan', 
            jenjang = 'Staff',
            masterso = 407
            WHERE id = 4;
UPDATE mst_user_login SET 
            nik = '25326010112', 
            job_title = 'Kepala Bagian Hukum', 
            divisi = 'Divisi Structured Product, Program Khusus & Hukum', 
            jenjang = 'Kepala Bagian',
            masterso = 328
            WHERE id = 5;
UPDATE mst_user_login SET 
            nik = '17120111116', 
            job_title = 'Staf Business Manager', 
            divisi = 'Divisi Pembiayaan', 
            jenjang = 'Staff',
            masterso = 403
            WHERE id = 6;
UPDATE mst_user_login SET 
            nik = '15319060624', 
            job_title = 'Staf Manajemen Vendor', 
            divisi = 'Divisi Pengadaan & Manajemen Aset', 
            jenjang = 'Staff',
            masterso = 375
            WHERE id = 7;
UPDATE mst_user_login SET 
            nik = '170010101', 
            job_title = 'Admin Kredit', 
            divisi = 'Divisi Manajemen Kredit', 
            jenjang = 'Outsourcing',
            masterso = 353
            WHERE id = 8;
UPDATE mst_user_login SET 
            nik = '19721090906', 
            job_title = 'Staf Kebijakan Akuntansi', 
            divisi = 'Divisi Keuangan & Penyelesaian Transaksi', 
            jenjang = 'Staff',
            masterso = 361
            WHERE id = 9;
UPDATE mst_user_login SET 
            nik = '65', 
            job_title = 'Driver', 
            divisi = 'Divisi Pengadaan & Manajemen Aset', 
            jenjang = 'Outsourcing',
            masterso = NULL
            WHERE id = 10;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('afifah.nurdanti', 'Smf#2026!', 'Afifah Nurdanti', 'afifah.nurdanti@smf-indonesia.co.id', '170010101', 'Perencanaan & Koordinator Proyek TI', 'Divisi Teknologi Informasi', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('agreeardi.healmy', 'Smf#2026!', 'Agreeardi Healmy Allidea', 'agreeardi.healmy@smf-indonesia.co.id', '3201043007040002', 'Magang', 'Magang', 'Magang', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '16120030302', 
            job_title = 'Staf Business Manager', 
            divisi = 'Divisi Pembiayaan', 
            jenjang = 'Staff',
            masterso = 403
            WHERE id = 11;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('agus.priyono', 'Smf#2026!', 'Agus Priyono', 'agus.priyono@smf-indonesia.co.id', '2', 'Driver', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('agus.sudrajat', 'Smf#2026!', 'Agus Sudrajat', 'agus.sudrajat@smf-indonesia.co.id', '1211447', 'Cleaning Service', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '10016090905', 
            job_title = 'Staf Pengendalian Anggaran', 
            divisi = 'Divisi Keuangan & Penyelesaian Transaksi', 
            jenjang = 'Staff',
            masterso = 359
            WHERE id = 12;
UPDATE mst_user_login SET 
            nik = '170010101', 
            job_title = 'Cleaning Service', 
            divisi = 'Divisi Pengadaan & Manajemen Aset', 
            jenjang = 'Outsourcing',
            masterso = NULL
            WHERE id = 13;
UPDATE mst_user_login SET 
            nik = '16720090928', 
            job_title = 'Staf Quality Assurance & Improvement Management', 
            divisi = 'Satuan Pengawasan Intern', 
            jenjang = 'Staff',
            masterso = 398
            WHERE id = 14;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('airvian.trisakti', 'Smf#2026!', 'Airvian Trisakti', 'airvian.trisakti@smf-indonesia.co.id', '125080815', 'Komite Audit', 'Komite Audit', 'Komite Audit', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('akbar.basbara', 'Smf#2026!', 'Akbar Basbara', 'akbar.basbara@smf-indonesia.co.id', '126060615', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '9716040418', 
            job_title = 'Kepala Bagian Komunikasi Perusahaan&Hub Pemangku Kepentingan', 
            divisi = 'Sekretariat Perusahaan', 
            jenjang = 'Kepala Bagian',
            masterso = 379
            WHERE id = 15;
UPDATE mst_user_login SET 
            nik = '4', 
            job_title = 'Sekretaris Direktur Utama', 
            divisi = 'Sekretariat Perusahaan', 
            jenjang = 'Outsourcing',
            masterso = NULL
            WHERE id = 16;
UPDATE mst_user_login SET 
            nik = 'JKT-75.OB.010617.0013', 
            job_title = 'Admin Pengadaan', 
            divisi = 'Divisi Pengadaan & Manajemen Aset', 
            jenjang = 'Outsourcing',
            masterso = NULL
            WHERE id = 17;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('alifia.sasky', 'Smf#2026!', 'Alifia Sasky Zahrani', 'alifia.sasky@smf-indonesia.co.id', '3275086111020013', 'Staf Admin MRK', 'Divisi Manajemen Risiko & Kepatuhan', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('ananta.wiyogo', 'Smf#2026!', 'Ananta Wiyogo', 'ananta.wiyogo@smf-indonesia.co.id', '09916080825', 'Direktur Utama', 'Direksi', 'Direktur Utama', NULL, 1, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('andhiaz.bayu', 'Smf#2026!', 'Andhiaz Bayu Sugana', 'andhiaz.bayu@smf-indonesia.co.id', '3201022110030003', 'Magang', 'Divisi Pembiayaan', 'Magang', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '19921101025', 
            job_title = 'Staf Pelaporan', 
            divisi = 'Divisi Keuangan & Penyelesaian Transaksi', 
            jenjang = 'Staff',
            masterso = 363
            WHERE id = 18;
UPDATE mst_user_login SET 
            nik = '18421040412', 
            job_title = 'Kepala Bagian Anggaran & Penyelesaian Transaksi', 
            divisi = 'Divisi Keuangan & Penyelesaian Transaksi', 
            jenjang = 'Kepala Bagian',
            masterso = 333
            WHERE id = 19;
UPDATE mst_user_login SET 
            nik = '24024050502', 
            job_title = 'Staf Analis', 
            divisi = 'Divisi Riset Ekonomi', 
            jenjang = 'Staff',
            masterso = 386
            WHERE id = 20;
UPDATE mst_user_login SET 
            nik = '3174060108021002', 
            job_title = 'Staf Monitoring', 
            divisi = 'Divisi Pembiayaan', 
            jenjang = 'Outsourcing',
            masterso = NULL
            WHERE id = 21;
UPDATE mst_user_login SET 
            nik = '08014040403', 
            job_title = 'Kepala Bagian TJSL & Pengembangan Komunitas', 
            divisi = 'Sekretariat Perusahaan', 
            jenjang = 'Kepala Bagian',
            masterso = 380
            WHERE id = 22;
UPDATE mst_user_login SET 
            nik = '10817020216', 
            job_title = 'Kepala Divisi Strategi dan Pengembangan Korporasi', 
            divisi = 'Divisi Strategi & Pengembangan Korporasi', 
            jenjang = 'Kepala Divisi',
            masterso = NULL
            WHERE id = 23;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('arya.dwi', 'Smf#2026!', 'Arya Dwi Putera', 'arya.dwi@smf-indonesia.co.id', '125121212', 'Magang', 'Magang', 'Magang', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '14319030304', 
            job_title = 'Staf Hubungan Internasional', 
            divisi = 'Divisi Strategi & Pengembangan Korporasi', 
            jenjang = 'Staff',
            masterso = 342
            WHERE id = 24;
UPDATE mst_user_login SET 
            nik = '12117111101', 
            job_title = 'Kepala Divisi SDM', 
            divisi = 'Divisi SDM', 
            jenjang = 'Kepala Divisi',
            masterso = 323
            WHERE id = 25;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('audi.alviansyach', 'Smf#2026!', 'Audi Alviansyach', 'audi.alviansyach@smf-indonesia.co.id', '6', 'Admin Non Kredit', 'Divisi Manajemen Kredit', 'Outsourcing', 354, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '9416020219', 
            job_title = 'Staf Manajemen Risiko Bisnis', 
            divisi = 'Divisi Manajemen Risiko & Kepatuhan', 
            jenjang = 'Staff',
            masterso = 407
            WHERE id = 26;
UPDATE mst_user_login SET 
            nik = '22923060619', 
            job_title = 'Staf Hukum Bisnis', 
            divisi = 'Divisi Structured Product, Program Khusus & Hukum', 
            jenjang = 'Staff',
            masterso = 349
            WHERE id = 27;
UPDATE mst_user_login SET 
            nik = '04208021224', 
            job_title = 'Kepala Bagian Pengadaan', 
            divisi = 'Divisi Pengadaan & Manajemen Aset', 
            jenjang = 'Kepala Bagian',
            masterso = 337
            WHERE id = 28;
UPDATE mst_user_login SET 
            nik = '20622010131', 
            job_title = 'Staf Layanan SDM', 
            divisi = 'Divisi SDM', 
            jenjang = 'Staff',
            masterso = 346
            WHERE id = 29;
UPDATE mst_user_login SET 
            nik = '20722010103', 
            job_title = 'Staf Pelatihan & Pendampingan', 
            divisi = 'Divisi Manajemen Kredit', 
            jenjang = 'Staff',
            masterso = 356
            WHERE id = 30;
UPDATE mst_user_login SET 
            nik = '9015060604', 
            job_title = 'Kepala Divisi Structured Product, Program Khusus & Hukum', 
            divisi = 'Divisi Structured Product, Program Khusus & Hukum', 
            jenjang = 'Kepala Divisi',
            masterso = 316
            WHERE id = 31;
UPDATE mst_user_login SET 
            nik = '13218070730', 
            job_title = 'Staf Senior Admin Non Kredit', 
            divisi = 'Divisi Manajemen Kredit', 
            jenjang = 'Staff',
            masterso = NULL
            WHERE id = 32;
UPDATE mst_user_login SET 
            nik = '8414080804', 
            job_title = 'Kepala Divisi Pengadaan & Manajemen Aset', 
            divisi = 'Divisi Pengadaan & Manajemen Aset', 
            jenjang = 'Kepala Divisi',
            masterso = 325
            WHERE id = 33;
UPDATE mst_user_login SET 
            nik = '2406010807', 
            job_title = 'Direktur Keuangan & Manajemen Risiko', 
            divisi = 'Direktorat Keuangan & Manajemen Risiko', 
            jenjang = 'Direktur',
            masterso = NULL
            WHERE id = 34;
UPDATE mst_user_login SET 
            nik = '23123060619', 
            job_title = 'Komisaris', 
            divisi = 'Dewan Komisaris', 
            jenjang = 'Komisaris',
            masterso = NULL
            WHERE id = 35;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('bramantyo.danar', 'Smf#2026!', 'Bramantyo Danar Kurniawan', 'bramantyo.danar@smf-indonesia.co.id', '3276050212050008', 'Magang', 'Magang', 'Magang', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('budi.ratno', 'Smf#2026!', 'Budi Ratno Wibowo', 'budi.ratno@smf-indonesia.co.id', '8', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '11417060620', 
            job_title = 'Staf Learning and Talent Development', 
            divisi = 'Divisi SDM', 
            jenjang = 'Staff',
            masterso = NULL
            WHERE id = 37;
UPDATE mst_user_login SET 
            nik = '21622060620', 
            job_title = 'Staf Project Officer', 
            divisi = 'Divisi Manajemen Kredit', 
            jenjang = 'Staff',
            masterso = 357
            WHERE id = 38;
UPDATE mst_user_login SET 
            nik = '8614080811', 
            job_title = 'Kepala Bagian Manajemen Kas & Likuiditas', 
            divisi = 'Divisi Tresuri & Hubungan Investor', 
            jenjang = 'Kepala Bagian',
            masterso = 381
            WHERE id = 39;
UPDATE mst_user_login SET 
            nik = '5711030625', 
            job_title = 'Kepala Bagian Pembiayaan Syariah', 
            divisi = 'Unit Usaha Syariah', 
            jenjang = 'Kepala Bagian',
            masterso = 330
            WHERE id = 40;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('claudia.meliana', 'Smf#2026!', 'Claudia Meliana Putri', 'claudia.meliana@smf-indonesia.co.id', '9', 'EBA Ritel dan Homestay', 'Sekretariat Perusahaan', 'Outsourcing', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '14219030304', 
            job_title = 'Staf Hukum Bisnis', 
            divisi = 'Divisi Structured Product, Program Khusus & Hukum', 
            jenjang = 'Staff',
            masterso = 349
            WHERE id = 41;
UPDATE mst_user_login SET 
            nik = '151437000079', 
            job_title = 'Penyelesaian Transaksi Operasional', 
            divisi = 'Divisi Keuangan & Penyelesaian Transaksi', 
            jenjang = 'Outsourcing',
            masterso = NULL
            WHERE id = 42;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('danang.setiadi', 'Smf#2026!', 'Danang Setiadi', 'danang.setiadi@smf-indonesia.co.id', '10', 'Driver', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '5410051204', 
            job_title = 'Staf Administrator Keamanan', 
            divisi = 'Divisi Teknologi Informasi', 
            jenjang = 'Staff',
            masterso = 372
            WHERE id = 43;
UPDATE mst_user_login SET 
            nik = '19021080809', 
            job_title = 'Staf Executive Assistant', 
            divisi = 'Sekretariat Perusahaan', 
            jenjang = 'Staff',
            masterso = 388
            WHERE id = 44;
UPDATE mst_user_login SET 
            nik = '9315101001', 
            job_title = 'Staf Business Manager', 
            divisi = 'Divisi Pembiayaan', 
            jenjang = 'Staff',
            masterso = 403
            WHERE id = 45;
UPDATE mst_user_login SET 
            nik = '170010101', 
            job_title = 'Komisaris', 
            divisi = 'Dewan Komisaris', 
            jenjang = 'Komisaris',
            masterso = NULL
            WHERE id = 46;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('devi.zahra', 'Smf#2026!', 'Devi Zahra Aulia', 'devi.zahra@smf-indonesia.co.id', '3275057005020005', 'Magang', 'Divisi SDM', 'Magang', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '7313040622', 
            job_title = 'Kepala Bagian Manajemen Aset', 
            divisi = 'Divisi Pengadaan & Manajemen Aset', 
            jenjang = 'Kepala Bagian',
            masterso = 338
            WHERE id = 47;
UPDATE mst_user_login SET 
            nik = '3206101229', 
            job_title = 'Staf Manajemen Risiko Bisnis', 
            divisi = 'Divisi Manajemen Risiko & Kepatuhan', 
            jenjang = 'Staff',
            masterso = 407
            WHERE id = 48;
UPDATE mst_user_login SET 
            nik = '23824010102', 
            job_title = 'Staf Analis TI', 
            divisi = 'Divisi Teknologi Informasi', 
            jenjang = 'Staff',
            masterso = 367
            WHERE id = 49;
UPDATE mst_user_login SET 
            nik = '18621050524', 
            job_title = 'Staf Manajemen Risiko Bisnis', 
            divisi = 'Divisi Manajemen Risiko & Kepatuhan', 
            jenjang = 'Staff',
            masterso = 407
            WHERE id = 50;
UPDATE mst_user_login SET 
            nik = '170010101', 
            job_title = 'Cleaning Service', 
            divisi = 'Divisi Pengadaan & Manajemen Aset', 
            jenjang = 'Outsourcing',
            masterso = NULL
            WHERE id = 51;
UPDATE mst_user_login SET 
            nik = '21922080818', 
            job_title = 'Staf Perpajakan', 
            divisi = 'Divisi Keuangan & Penyelesaian Transaksi', 
            jenjang = 'Staff',
            masterso = 362
            WHERE id = 52;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('doddy.kristianto', 'Smf#2026!', 'Doddy Kristianto', 'doddy.kristianto@smf-indonesia.co.id', '124050501', 'Komite Pemantau Risiko', 'Komite Pemantau Risiko', 'Komite Pemantau Risiko', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('dodi.purnomo', 'Smf#2026!', 'Dodi Purnomo Sidi', 'dodi.purnomo@smf-indonesia.co.id', '', 'Tenaga Ahli Komite Nominasi & Remunerasi', 'Komite Nominasi & Remunerasi', 'Komite Nominasi & Remunerasi', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '7213040415', 
            job_title = 'Kepala Bagian Perencanaan & Pengembangan', 
            divisi = 'Divisi Teknologi Informasi', 
            jenjang = 'Kepala Bagian',
            masterso = 335
            WHERE id = 53;
UPDATE mst_user_login SET 
            nik = '4708090921', 
            job_title = 'Kepala Unit Usaha Syariah', 
            divisi = 'Unit Usaha Syariah', 
            jenjang = 'Kepala Divisi',
            masterso = 318
            WHERE id = 54;
UPDATE mst_user_login SET 
            nik = '13', 
            job_title = 'Travel & Fleet', 
            divisi = 'Divisi Pengadaan & Manajemen Aset', 
            jenjang = 'Outsourcing',
            masterso = NULL
            WHERE id = 55;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('elsa.putri', 'Smf#2026!', 'Elsa Putri Nurul Iman', 'elsa.putri@smf-indonesia.co.id', '170010101', 'Staf Admin UUS', 'Unit Usaha Syariah', 'Outsourcing', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '18', 
            job_title = 'Admin Non Kredit', 
            divisi = 'Divisi Manajemen Kredit', 
            jenjang = 'Outsourcing',
            masterso = 354
            WHERE id = 56;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('farel.jevon', 'Smf#2026!', 'Farel Jevon Batti', 'farel.jevon@smf-indonesia.co.id', '6471050703010006', 'Magang', 'Divisi SDM', 'Magang', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '15119060617', 
            job_title = 'Staf Hukum Bisnis', 
            divisi = 'Divisi Structured Product, Program Khusus & Hukum', 
            jenjang = 'Staff',
            masterso = 349
            WHERE id = 57;
UPDATE mst_user_login SET 
            nik = '20522010124', 
            job_title = 'Staf Business Manager', 
            divisi = 'Unit Usaha Syariah', 
            jenjang = 'Staff',
            masterso = 403
            WHERE id = 58;
UPDATE mst_user_login SET 
            nik = '23623111113', 
            job_title = 'Staf Manajemen Kas & Likuiditas', 
            divisi = 'Divisi Tresuri & Hubungan Investor', 
            jenjang = 'Staff',
            masterso = 399
            WHERE id = 59;
UPDATE mst_user_login SET 
            nik = '21422040404', 
            job_title = 'Kepala Divisi Teknologi Informasi', 
            divisi = 'Divisi Teknologi Informasi', 
            jenjang = 'Kepala Divisi',
            masterso = 324
            WHERE id = 60;
UPDATE mst_user_login SET 
            nik = '170010101', 
            job_title = 'Cleaning Service', 
            divisi = 'Divisi Pengadaan & Manajemen Aset', 
            jenjang = 'Outsourcing',
            masterso = NULL
            WHERE id = 61;
UPDATE mst_user_login SET 
            nik = '17221010104', 
            job_title = 'Kepala Bagian Pengembangan Produk', 
            divisi = 'Divisi Manajemen Kredit', 
            jenjang = 'Kepala Bagian',
            masterso = 332
            WHERE id = 62;
UPDATE mst_user_login SET 
            nik = '20322010110', 
            job_title = 'Staf Manajemen Fasilitas', 
            divisi = 'Divisi Pengadaan & Manajemen Aset', 
            jenjang = 'Staff',
            masterso = 378
            WHERE id = 63;
UPDATE mst_user_login SET 
            nik = '21', 
            job_title = 'Petty Cash', 
            divisi = 'Divisi Pengadaan & Manajemen Aset', 
            jenjang = 'Outsourcing',
            masterso = NULL
            WHERE id = 64;
UPDATE mst_user_login SET 
            nik = '10216111101', 
            job_title = 'Kepala Bagian Structured Product & Program Khusus', 
            divisi = 'Divisi Structured Product, Program Khusus & Hukum', 
            jenjang = 'Kepala Bagian',
            masterso = 329
            WHERE id = 65;
UPDATE mst_user_login SET 
            nik = '125121223', 
            job_title = 'Komite Audit', 
            divisi = 'Komite Audit', 
            jenjang = 'Komite Audit',
            masterso = NULL
            WHERE id = 66;
UPDATE mst_user_login SET 
            nik = '14419030304', 
            job_title = 'Project Finance Specialist', 
            divisi = 'Divisi Structured Product, Program Khusus & Hukum', 
            jenjang = 'Staff',
            masterso = 351
            WHERE id = 67;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('haekal.azmi', 'Smf#2026!', 'Haekal Azmi', 'haekal.azmi@smf-indonesia.co.id', '3172022412990007', 'Admin Divisi RE', 'Divisi Riset Ekonomi', 'Outsourcing', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '17921030322', 
            job_title = 'Project Finance Specialist', 
            divisi = 'Divisi Structured Product, Program Khusus & Hukum', 
            jenjang = 'Staff',
            masterso = 351
            WHERE id = 68;
UPDATE mst_user_login SET 
            nik = '24324050527', 
            job_title = 'Staf Auditor', 
            divisi = 'Satuan Pengawasan Intern', 
            jenjang = 'Staff',
            masterso = 397
            WHERE id = 69;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('hana.hanifah', 'Smf#2026!', 'Hana Hanifah', 'hana.hanifah@smf-indonesia.co.id', '3174047105030009', 'Magang', 'Magang', 'Magang', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '19121080809', 
            job_title = 'Staf Admin Kredit', 
            divisi = 'Divisi Manajemen Kredit', 
            jenjang = 'Staff',
            masterso = 353
            WHERE id = 70;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('harianto', 'Smf#2026!', 'Harianto', 'harianto@smf-indonesia.co.id', '25', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '1005100427', 
            job_title = 'Kepala Divisi Manajemen Kredit', 
            divisi = 'Divisi Manajemen Kredit', 
            jenjang = 'Kepala Divisi',
            masterso = 320
            WHERE id = 71;
UPDATE mst_user_login SET 
            nik = '19421090920', 
            job_title = 'Kepala Bagian Manajemen Risiko', 
            divisi = 'Divisi Manajemen Risiko & Kepatuhan', 
            jenjang = 'Kepala Bagian',
            masterso = 385
            WHERE id = 72;
UPDATE mst_user_login SET 
            nik = '13418070719', 
            job_title = 'Dewan Pengawas Syariah', 
            divisi = 'Dewan Pengawas Syariah', 
            jenjang = 'Dewan Pengawas Syariah',
            masterso = NULL
            WHERE id = 73;
UPDATE mst_user_login SET 
            nik = '8214060602', 
            job_title = 'Sekretaris Direksi', 
            divisi = 'Sekretariat Perusahaan', 
            jenjang = 'Staff',
            masterso = 389
            WHERE id = 74;
UPDATE mst_user_login SET 
            nik = '06812010117', 
            job_title = 'Direktur Bisnis', 
            divisi = 'Direktorat Bisnis', 
            jenjang = 'Direktur',
            masterso = NULL
            WHERE id = 75;
UPDATE mst_user_login SET 
            nik = '13318080813', 
            job_title = 'Staf Kepatuhan', 
            divisi = 'Divisi Manajemen Risiko & Kepatuhan', 
            jenjang = 'Staff',
            masterso = 404
            WHERE id = 76;
UPDATE mst_user_login SET 
            nik = '18321040412', 
            job_title = 'Staf Manajemen Risiko Operasional', 
            divisi = 'Divisi Manajemen Risiko & Kepatuhan', 
            jenjang = 'Staff',
            masterso = 406
            WHERE id = 77;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('heri.permana', 'Smf#2026!', 'Heri Permana Putra', 'heri.permana@smf-indonesia.co.id', '170010101', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '20021121213', 
            job_title = 'Kepala Divisi Keuangan & Penyelesaian Transaksi', 
            divisi = 'Divisi Keuangan & Penyelesaian Transaksi', 
            jenjang = 'Kepala Divisi',
            masterso = 322
            WHERE id = 78;
UPDATE mst_user_login SET 
            nik = '14919040422', 
            job_title = 'Kepala Divisi Tresuri & Hubungan Investor', 
            divisi = 'Divisi Tresuri & Hubungan Investor', 
            jenjang = 'Kepala Divisi',
            masterso = 319
            WHERE id = 79;
UPDATE mst_user_login SET 
            nik = '7413061005', 
            job_title = 'Kepala Bagian Manajemen Proyek dan Hubungan Internasional', 
            divisi = 'Divisi Strategi & Pengembangan Korporasi', 
            jenjang = 'Kepala Bagian',
            masterso = 327
            WHERE id = 80;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('i.wayan', 'Smf#2026!', 'I Wayan Sukadi Arta', 'i.wayan@smf-indonesia.co.id', '27', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '3174071906000008', 
            job_title = 'Admin SPI', 
            divisi = 'Satuan Pengawasan Intern', 
            jenjang = 'Outsourcing',
            masterso = NULL
            WHERE id = 81;
UPDATE mst_user_login SET 
            nik = '17020111116', 
            job_title = 'Staf Hub. Stakeholder & Pelaporan', 
            divisi = 'Sekretariat Perusahaan', 
            jenjang = 'Staff',
            masterso = NULL
            WHERE id = 82;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('imam.firmansyah', 'Smf#2026!', 'Imam Firmansyah', 'imam.firmansyah@smf-indonesia.co.id', '28', 'Teknisi', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
UPDATE mst_user_login SET 
            nik = '29', 
            job_title = 'Training & Pengadaan', 
            divisi = 'Divisi SDM', 
            jenjang = 'Outsourcing',
            masterso = NULL
            WHERE id = 83;
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('irpan.salam', 'Smf#2026!', 'Irpan Salam', 'irpan.salam@smf-indonesia.co.id', '17521030303', 'Staf Kompensasi & Manfaat', 'Divisi SDM', 'Staff', 347, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('irsyad.afif', 'Smf#2026!', 'Irsyad Afif', 'irsyad.afif@smf-indonesia.co.id', '66', 'Paralegal dan Admin Divisi DSPPKH', 'Divisi Structured Product, Program Khusus & Hukum', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('is.wahyu', 'Smf#2026!', 'Is Wahyu Nugroho', 'is.wahyu@smf-indonesia.co.id', '170010101', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('ismudjoko', 'Smf#2026!', 'Ismudjoko', 'ismudjoko@smf-indonesia.co.id', '30', 'Driver', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('jona.adhitya', 'Smf#2026!', 'Jona Adhitya Sembiring', 'jona.adhitya@smf-indonesia.co.id', '14719030325', 'Staf Manager Proyek & Jaminan Kualitas', 'Divisi Teknologi Informasi', 'Staff', 366, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('kusno.utomo', 'Smf#2026!', 'Kusno Utomo', 'kusno.utomo@smf-indonesia.co.id', '170010101', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('ladonna.asmanzo', 'Smf#2026!', 'Ladonna Asmanzo', 'ladonna.asmanzo@smf-indonesia.co.id', '17321020201', 'Staf Pengelolaan Data Keuangan', 'Divisi Keuangan & Penyelesaian Transaksi', 'Staff', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('lastiur.prastika', 'Smf#2026!', 'Lastiur Prastika', 'lastiur.prastika@smf-indonesia.co.id', '13118070723', 'Staf Pengembangan Produk', 'Divisi Manajemen Kredit', 'Staff', 355, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('leo.khadafi', 'Smf#2026!', 'Leo Khadafi', 'leo.khadafi@smf-indonesia.co.id', '12517121227', 'Talent Exchange - Direktur PT SEG', 'Divisi SDM', 'Direktur', NULL, 1, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('leticia.angesti', 'Smf#2026!', 'Leticia Angesti', 'leticia.angesti@smf-indonesia.co.id', '3175014605051001', 'Magang', 'Magang', 'Magang', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('lili.nur', 'Smf#2026!', 'Lili Nur Indahsari', 'lili.nur@smf-indonesia.co.id', '1211234', 'Anggaran', 'Divisi Keuangan & Penyelesaian Transaksi', 'Outsourcing', 333, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('lusya.happy', 'Smf#2026!', 'Lusya Happy Diana', 'lusya.happy@smf-indonesia.co.id', '32', 'Admin Divisi TI', 'Divisi Teknologi Informasi', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('m.adi', 'Smf#2026!', 'M. Adi Prasetyo', 'm.adi@smf-indonesia.co.id', '3807030806', 'Staf Auditor', 'Satuan Pengawasan Intern', 'Staff', 397, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('m.daffa', 'Smf#2026!', 'M. Daffa Alfarisy', 'm.daffa@smf-indonesia.co.id', '3174060309020008', 'Magang', 'Magang', 'Magang', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('m.wahyu', 'Smf#2026!', 'M. Wahyu Anhaza Lubis', 'm.wahyu@smf-indonesia.co.id', '15219060617', 'Kepala Bagian Perencanaan Strategis & ESG', 'Divisi Strategi & Pengembangan Korporasi', 'Kepala Bagian', 326, 2, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('maghfira.safitri', 'Smf#2026!', 'Maghfira Safitri Yasmin', 'maghfira.safitri@smf-indonesia.co.id', '24825020203', 'Staf Manajemen Fasilitas', 'Divisi Pengadaan & Manajemen Aset', 'Staff', 378, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('mapilindo', 'Smf#2026!', 'Mapilindo', 'mapilindo@smf-indonesia.co.id', '13018060625', 'Staf Business Manager I', 'Unit Usaha Syariah', 'Staff', 403, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('martin.daniel', 'Smf#2026!', 'Martin Daniel Siyaranamual', 'martin.daniel@smf-indonesia.co.id', '18521050503', 'Kepala Divisi Riset Ekonomi', 'Divisi Riset Ekonomi', 'Kepala Divisi', 315, 3, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('maryono', 'Smf#2026!', 'Maryono', 'maryono@smf-indonesia.co.id', '124050501', 'Driver', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('mathias.s', 'Smf#2026!', 'Mathias S. Nunggu', 'mathias.s@smf-indonesia.co.id', 'mathias.nunggu', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('mega.juana', 'Smf#2026!', 'Mega Juana Vardan', 'mega.juana@smf-indonesia.co.id', '24424060603', 'Staf Komunikasi Korporasi', 'Sekretariat Perusahaan', 'Staff', 393, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('meisa.atavia', 'Smf#2026!', 'Meisa Atavia Putri', 'meisa.atavia@smf-indonesia.co.id', '3674025305030001', 'Magang', 'Divisi Manajemen Kredit', 'Magang', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('mike.anggraini', 'Smf#2026!', 'Mike Anggraini', 'mike.anggraini@smf-indonesia.co.id', '10617010101', 'Sekretaris Direksi', 'Sekretariat Perusahaan', 'Staff', 389, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('mikha.chandra', 'Smf#2026!', 'Mikha Chandra', 'mikha.chandra@smf-indonesia.co.id', '125080801', 'Komite Pemantau Risiko', 'Komite Pemantau Risiko', 'Komite Pemantau Risiko', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('misara.satian', 'Smf#2026!', 'Misara Satian', 'misara.satian@smf-indonesia.co.id', '170010101', 'Staf Admin DKPT', 'Divisi Keuangan & Penyelesaian Transaksi', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('mohamad.ilham', 'Smf#2026!', 'Mohamad Ilham Ramadhan', 'mohamad.ilham@smf-indonesia.co.id', '13618111126', 'Kepala Bagian Manajemen Pendanaan & Hubungan Investor', 'Divisi Tresuri & Hubungan Investor', 'Kepala Bagian', 382, 2, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('muhamad.rizki', 'Smf#2026!', 'Muhamad Rizki Pratama', 'muhamad.rizki@smf-indonesia.co.id', 'Dapensi', 'IT Helpdesk', 'Divisi Teknologi Informasi', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('muhamad.tadho', 'Smf#2026!', 'Muhamad Tadho', 'muhamad.tadho@smf-indonesia.co.id', 'JKT-75.OB.010617.0008', 'Admin Kredit', 'Divisi Manajemen Kredit', 'Outsourcing', 353, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('muhammad.arvin', 'Smf#2026!', 'Muhammad Arvin Athallah', 'muhammad.arvin@smf-indonesia.co.id', '3674050805020001', 'Staf Monitoring dan Pembiayaan FLPP', 'Divisi Pembiayaan', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('muhammad.fauzan', 'Smf#2026!', 'Muhammad Fauzan Maulana', 'muhammad.fauzan@smf-indonesia.co.id', '3276042505020003', 'Magang', 'Magang', 'Magang', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('muhammad.husni', 'Smf#2026!', 'Muhammad Husni Alwi', 'muhammad.husni@smf-indonesia.co.id', '34', 'Kurir', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('muhammad.ridho', 'Smf#2026!', 'Muhammad Ridho Ar Robi', 'muhammad.ridho@smf-indonesia.co.id', '20822010131', 'Staf Perencanaan Strategis', 'Divisi Strategi & Pengembangan Korporasi', 'Staff', 339, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('muhammad.rizky', 'Smf#2026!', 'Muhammad Rizky', 'muhammad.rizky@smf-indonesia.co.id', '170010101', 'Cleaning Service', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('mukhibatun.nisa', 'Smf#2026!', 'Mukhibatun Nisa', 'mukhibatun.nisa@smf-indonesia.co.id', '170010101', 'Cleaning Service', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('nana.sutrisna', 'Smf#2026!', 'Nana Sutrisna', 'nana.sutrisna@smf-indonesia.co.id', 'JKT-75.D.010617.0006', 'Driver', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('nanda.wisnu', 'Smf#2026!', 'Nanda Wisnu Arya Bumantara', 'nanda.wisnu@smf-indonesia.co.id', '170010101', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('naradipatya.pratanjana', 'Smf#2026!', 'Naradipatya Pratanjana', 'naradipatya.pratanjana@smf-indonesia.co.id', '14519030304', 'Staf Hukum Korporasi', 'Divisi Structured Product, Program Khusus & Hukum', 'Staff', 350, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('naufalino.raihan', 'Smf#2026!', 'Naufalino Raihan Yudo F', 'naufalino.raihan@smf-indonesia.co.id', '3171073007030003', 'Magang', 'Magang', 'Magang', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('nazyra.syafa', 'Smf#2026!', 'Nazyra Syafa Pramesti Diadara', 'nazyra.syafa@smf-indonesia.co.id', '3273235007020002', 'Magang', 'Divisi SDM', 'Magang', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('nelly.nerisa', 'Smf#2026!', 'Nelly Nerisa Ardiyah', 'nelly.nerisa@smf-indonesia.co.id', '3276027112020012', 'Staf Admin COE', 'Divisi Riset Ekonomi', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('neysa.quraini', 'Smf#2026!', 'Neysa Quraini Mayano', 'neysa.quraini@smf-indonesia.co.id', '3175067103060005', 'Magang', 'Magang', 'Magang', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('ni.putu', 'Smf#2026!', 'Ni Putu Gladys Nabila Paramita', 'ni.putu@smf-indonesia.co.id', '3174035811060001', 'Magang', 'Magang', 'Magang', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('novi.amalia', 'Smf#2026!', 'Novi Amalia Safitri', 'novi.amalia@smf-indonesia.co.id', '22022101003', 'Staf Business Manager', 'Divisi Pembiayaan', 'Staff', 403, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('nufransa.wira', 'Smf#2026!', 'Nufransa Wira Sakti', 'nufransa.wira@smf-indonesia.co.id', '170010101', 'Komisaris Utama', 'Dewan Komisaris', 'Komisaris Utama', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('nur.amalia', 'Smf#2026!', 'Nur Amalia', 'nur.amalia@smf-indonesia.co.id', '170010101', 'Admin Divisi MK', 'Divisi Manajemen Kredit', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('nurdin.ibrahim', 'Smf#2026!', 'Nurdin Ibrahim', 'nurdin.ibrahim@smf-indonesia.co.id', '124050501', 'Cleaning Service', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('oktaria.tyas', 'Smf#2026!', 'Oktaria Tyas Pambayun', 'oktaria.tyas@smf-indonesia.co.id', '24725010102', 'Staf Business Manager', 'Unit Usaha Syariah', 'Staff', 403, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('prayitno', 'Smf#2026!', 'Prayitno', 'prayitno@smf-indonesia.co.id', '3174071606680006', 'Driver', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('primasari.setyaningrum', 'Smf#2026!', 'Primasari Setyaningrum', 'primasari.setyaningrum@smf-indonesia.co.id', '8514080811', 'Sekretaris Perusahaan', 'Sekretariat Perusahaan', 'Kepala Divisi', 313, 3, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('putri.utami', 'Smf#2026!', 'Putri Utami', 'putri.utami@smf-indonesia.co.id', '14619030304', 'Staf Manajemen Pendanaan', 'Divisi Tresuri & Hubungan Investor', 'Staff', 400, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('qorina.rayza', 'Smf#2026!', 'Qorina Rayza Azzahra', 'qorina.rayza@smf-indonesia.co.id', '3276115603040001', 'Magang', 'Magang', 'Magang', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('qudsiyah.endah', 'Smf#2026!', 'Qudsiyah Endah Nugrahati', 'qudsiyah.endah@smf-indonesia.co.id', '21822080818', 'Staf Business Manager I', 'Unit Usaha Syariah', 'Staff', 403, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('qusnul.khotimah', 'Smf#2026!', 'Qusnul Khotimah Meiana Putri', 'qusnul.khotimah@smf-indonesia.co.id', '1211375', 'Admin Divisi MK', 'Divisi Manajemen Kredit', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('r.wisnu', 'Smf#2026!', 'R. Wisnu Prihartono', 'r.wisnu@smf-indonesia.co.id', '9816050509', 'Kepala Satuan Pengawasan Intern', 'Satuan Pengawasan Intern', 'Kepala Divisi', 314, 3, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('rafli.setiawan', 'Smf#2026!', 'Rafli Setiawan', 'rafli.setiawan@smf-indonesia.co.id', '170010101', 'Cleaning Service', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('rahadian.setya', 'Smf#2026!', 'Rahadian Setya Pamungkas', 'rahadian.setya@smf-indonesia.co.id', '125080801', 'Driver', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('rahma.pandita', 'Smf#2026!', 'Rahma Pandita Iriani', 'rahma.pandita@smf-indonesia.co.id', '18121030322', 'Staf Program EBA Retail', 'Sekretariat Perusahaan', 'Staff', 387, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('rakha.darmawan', 'Smf#2026!', 'Rakha Darmawan Subarkah', 'rakha.darmawan@smf-indonesia.co.id', '3174102404030002', 'Magang', 'Divisi Teknologi Informasi', 'Magang', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('rangga.dasa', 'Smf#2026!', 'Rangga Dasa Cipta Noor', 'rangga.dasa@smf-indonesia.co.id', '7112111010', 'Project Finance Specialist', 'Divisi Structured Product, Program Khusus & Hukum', 'Staff', 351, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('rendy.irawan', 'Smf#2026!', 'Rendy Irawan', 'rendy.irawan@smf-indonesia.co.id', '19321090913', 'Staf Perencanaan Strategis', 'Divisi Strategi & Pengembangan Korporasi', 'Staff', 339, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('reza.agung', 'Smf#2026!', 'Reza Agung Purnama', 'reza.agung@smf-indonesia.co.id', '170010101', 'Manajemen Brand Dan Aset Digital', 'Sekretariat Perusahaan', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('rifani.nur', 'Smf#2026!', 'Rifani Nur Aulia', 'rifani.nur@smf-indonesia.co.id', '3175076709920008', 'Admin Divisi TI', 'Divisi Teknologi Informasi', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('riyan.satrio', 'Smf#2026!', 'Riyan Satrio Wibowo', 'riyan.satrio@smf-indonesia.co.id', '16820101009', 'Kepala Bagian Pembiayaan Grup I', 'Divisi Pembiayaan', 'Kepala Bagian', 383, 2, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('rizal.efendi', 'Smf#2026!', 'Rizal Efendi', 'rizal.efendi@smf-indonesia.co.id', '7513060814', 'Staf Pelaporan', 'Divisi Keuangan & Penyelesaian Transaksi', 'Staff', 363, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('rizki.maulida', 'Smf#2026!', 'Rizki Maulida', 'rizki.maulida@smf-indonesia.co.id', '9616040415', 'Staf Human Capital Business Partner', 'Divisi SDM', 'Staff', 345, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('rizki.pratama', 'Smf#2026!', 'Rizki Pratama', 'rizki.pratama@smf-indonesia.co.id', '3307101410010007', 'Driver', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('rizqiyah.hilmi', 'Smf#2026!', 'Rizqiyah Hilmi', 'rizqiyah.hilmi@smf-indonesia.co.id', '1211435', 'Business Support Service', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('rovina.putri', 'Smf#2026!', 'Rovina Putri Tesalonika', 'rovina.putri@smf-indonesia.co.id', '23023080809', 'Staf Pengadaan', 'Divisi Pengadaan & Manajemen Aset', 'Staff', 374, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('ryan.ramanda', 'Smf#2026!', 'Ryan Ramanda Prabangkara', 'ryan.ramanda@smf-indonesia.co.id', '22423030301', 'Staf Teknis Jaringan & Server', 'Divisi Teknologi Informasi', 'Staff', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('sabrina.adinda', 'Smf#2026!', 'Sabrina Adinda Willyasarie', 'sabrina.adinda@smf-indonesia.co.id', '3174046406050003', 'Magang', 'Magang', 'Magang', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('saepul.bahru', 'Smf#2026!', 'Saepul Bahru', 'saepul.bahru@smf-indonesia.co.id', 'KK/RDC/IV/2019', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('sahrul.haetamy', 'Smf#2026!', 'Sahrul Haetamy Ananto', 'sahrul.haetamy@smf-indonesia.co.id', '9115070703', 'Staf Pengembangan Komunitas (TJSL)', 'Sekretariat Perusahaan', 'Staff', 395, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('saiful.bahri', 'Smf#2026!', 'Saiful Bahri', 'saiful.bahri@smf-indonesia.co.id', 'saiful.bahri', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('sarah.pricillia', 'Smf#2026!', 'Sarah Pricillia Hendra', 'sarah.pricillia@smf-indonesia.co.id', '23924050502', 'Staf Hubungan Investor', 'Divisi Tresuri & Hubungan Investor', 'Staff', 401, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('satyadi.kusumandaru', 'Smf#2026!', 'Satyadi Kusumandaru', 'satyadi.kusumandaru@smf-indonesia.co.id', '19521090920', 'Staf Manajemen Proyek', 'Divisi Strategi & Pengembangan Korporasi', 'Staff', 341, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('shafa.chaerima', 'Smf#2026!', 'Shafa Chaerima', 'shafa.chaerima@smf-indonesia.co.id', '1211357', 'Penyelesaian Transaksi Bisnis', 'Divisi Keuangan & Penyelesaian Transaksi', 'Outsourcing', 360, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('shita.pangestuti', 'Smf#2026!', 'Shita Pangestuti', 'shita.pangestuti@smf-indonesia.co.id', '6912111229', 'Staf ESG & Evaluasi Kinerja dan Anak Usaha', 'Divisi Strategi & Pengembangan Korporasi', 'Staff', 340, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('siti.humairoh', 'Smf#2026!', 'Siti Humairoh', 'siti.humairoh@smf-indonesia.co.id', '18221030322', 'Staf Enterprise Risk Management', 'Divisi Manajemen Risiko & Kepatuhan', 'Staff', 405, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('siti.nurkholifah', 'Smf#2026!', 'Siti Nurkholifah', 'siti.nurkholifah@smf-indonesia.co.id', '10116101003', 'Kepala Bagian Akuntansi & Pelaporan', 'Divisi Keuangan & Penyelesaian Transaksi', 'Kepala Bagian', 334, 2, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('soraya.ramly', 'Smf#2026!', 'Soraya Ramly', 'soraya.ramly@smf-indonesia.co.id', '16220040428', 'Kepala Divisi Pembiayaan', 'Divisi Pembiayaan', 'Kepala Divisi', 317, 3, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('sri.yuwono', 'Smf#2026!', 'Sri Yuwono Hari Sardjito', 'sri.yuwono@smf-indonesia.co.id', '126020218', 'Sekretaris Dewan Komisaris', 'Sekretaris Dewan Komisaris', 'Sekretaris Dewan Komisaris', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('stefanus.david', 'Smf#2026!', 'Stefanus David Ardiyanto', 'stefanus.david@smf-indonesia.co.id', '25225090901', 'Staf GCG & Kebijakan Internal', 'Divisi Manajemen Risiko & Kepatuhan', 'Staff', 408, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('subarja', 'Smf#2026!', 'Subarja', 'subarja@smf-indonesia.co.id', '170010101', 'Cleaning Service', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('suhaeri', 'Smf#2026!', 'Suhaeri', 'suhaeri@smf-indonesia.co.id', 'JKT-75.M.010617.0012', 'Kurir', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('sukarna', 'Smf#2026!', 'Sukarna', 'sukarna@smf-indonesia.co.id', '', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('suyanto', 'Smf#2026!', 'Suyanto', 'suyanto@smf-indonesia.co.id', '-', 'Teknisi', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('syifa.anetra', 'Smf#2026!', 'Syifa Anetra Putri', 'syifa.anetra@smf-indonesia.co.id', '124050513', 'Cleaning Service', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('syifa.salsabila', 'Smf#2026!', 'Syifa Salsabila', 'syifa.salsabila@smf-indonesia.co.id', '170010101', 'Admin Divisi SPK', 'Divisi Strategi & Pengembangan Korporasi', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('teddy.harvi', 'Smf#2026!', 'Teddy Harvi Satrio', 'teddy.harvi@smf-indonesia.co.id', '24124040426', 'Staf Analis', 'Divisi Riset Ekonomi', 'Staff', 386, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('teguh.mardiana', 'Smf#2026!', 'Teguh Mardiana', 'teguh.mardiana@smf-indonesia.co.id', '170010101', 'Cleaning Service', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('teguh.setiabudi', 'Smf#2026!', 'Teguh Setiabudi', 'teguh.setiabudi@smf-indonesia.co.id', '22122010102', 'Staf Administrator Keamanan', 'Divisi Teknologi Informasi', 'Staff', 372, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('tresnaning.arifiyah', 'Smf#2026!', 'Tresnaning Arifiyah', 'tresnaning.arifiyah@smf-indonesia.co.id', '20722020214', 'Staf Penyelesaian Transaksi Bisnis & Operasional', 'Divisi Keuangan & Penyelesaian Transaksi', 'Staff', 360, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('tri.hadi', 'Smf#2026!', 'Tri Hadi Purnomo', 'tri.hadi@smf-indonesia.co.id', '124050501', 'Driver', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('tribudi.setiawan', 'Smf#2026!', 'Tribudi Setiawan', 'tribudi.setiawan@smf-indonesia.co.id', '11017040425', 'Kepala Divisi Manajemen Risiko & Kepatuhan', 'Divisi Manajemen Risiko & Kepatuhan', 'Kepala Divisi', 321, 3, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('ulfa.nurul', 'Smf#2026!', 'Ulfa Nurul Badriah', 'ulfa.nurul@smf-indonesia.co.id', '170010101', 'Resepsionis', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('uswatun.khasanah', 'Smf#2026!', 'Uswatun Khasanah', 'uswatun.khasanah@smf-indonesia.co.id', '170010101', 'Staf Admin TRE', 'Divisi Tresuri & Hubungan Investor', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('vanza.raitama', 'Smf#2026!', 'Vanza Raitama', 'vanza.raitama@smf-indonesia.co.id', '22223020227', 'Staf Pengembang Sistem', 'Divisi Teknologi Informasi', 'Staff', 368, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('vedy.virnata', 'Smf#2026!', 'Vedy Virnata', 'vedy.virnata@smf-indonesia.co.id', '14819040401', 'Kepala Bagian Operasional Kredit', 'Divisi Manajemen Kredit', 'Kepala Bagian', 331, 2, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('wahyu.januar', 'Smf#2026!', 'Wahyu Januar', 'wahyu.januar@smf-indonesia.co.id', '10416060601', 'Staf Administrator Basis Data & Pengembangan Operasional', 'Divisi Teknologi Informasi', 'Staff', 370, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('wahyu.nugraha', 'Smf#2026!', 'Wahyu Nugraha Soekasah', 'wahyu.nugraha@smf-indonesia.co.id', '20222010110', 'Staf Business Manager', 'Divisi Pembiayaan', 'Staff', 403, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('wendy.eko', 'Smf#2026!', 'Wendy Eko Prasetyo', 'wendy.eko@smf-indonesia.co.id', '19821101019', 'Staf Pengadaan', 'Divisi Pengadaan & Manajemen Aset', 'Staff', 374, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('wendy.martin', 'Smf#2026!', 'Wendy Martin', 'wendy.martin@smf-indonesia.co.id', 'JKT-75.D.010617.0023', 'Driver', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('winda.ariyanita', 'Smf#2026!', 'Winda Ariyanita', 'winda.ariyanita@smf-indonesia.co.id', '151437000086', 'Perpajakan', 'Divisi Keuangan & Penyelesaian Transaksi', 'Outsourcing', 362, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('yatman.hasban', 'Smf#2026!', 'Yatman Hasban Salim', 'yatman.hasban@smf-indonesia.co.id', '170010101', 'Security', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('yesi.septiani', 'Smf#2026!', 'Yesi Septiani', 'yesi.septiani@smf-indonesia.co.id', '14119030304', 'Staf Business Manager I', 'Unit Usaha Syariah', 'Staff', 403, 4, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('yudhi.mukti', 'Smf#2026!', 'Yudhi Mukti Prasetyo', 'yudhi.mukti@smf-indonesia.co.id', '15719111118', 'Kepala Bagian Infrastruktur dan Keamanan', 'Divisi Teknologi Informasi', 'Kepala Bagian', NULL, 2, 'ACTIVE');
INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ('yusnita', 'Smf#2026!', 'Yusnita', 'yusnita@smf-indonesia.co.id', '170010101', 'Resepsionis', 'Divisi Pengadaan & Manajemen Aset', 'Outsourcing', NULL, 4, 'ACTIVE');
COMMIT;
-- coded by: Hita Pradipta Heroestyo
