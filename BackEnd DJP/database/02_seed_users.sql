-- 02_seed_users.sql: Seed 81 employee users and update superadmin password
-- Update superadmin password to 'SdM1212Jaya'
UPDATE mst_user_login SET password = 'SdM1212Jaya', updated_at = NOW() WHERE username = 'superadmin';
UPDATE mst_user_login SET password = 'SdM1212Jaya', updated_at = NOW() WHERE username = 'admin';

-- Make sure superadmin exists if not present
INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (1, 'superadmin', 'SdM1212Jaya', 'Super Admin SMF', 'superadmin@smf-indonesia.co.id', 1, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE SET password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, status = 'ACTIVE';

-- Insert / Update 81 employee users

INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (3, 'achmadsyah', 'Smf#5HeVj6', 'Achmadsyah Abdurachman', 'achmadsyah@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (4, 'achwal.farisi', 'Smf#Lnt34S', 'Achwal Farisi', 'achwal.farisi@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (5, 'a.kurniawan', 'Smf#Lmu93U', 'Adi Kurniawan', 'a.kurniawan@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (6, 'adi.prabowo', 'Smf#uW2e7T', 'Adi Prabowo', 'adi.prabowo@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (7, 'adi.suryadi', 'Smf#y9Y2xF', 'Adi Suryadi', 'adi.suryadi@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (8, '151437000082', 'Smf#Q3q9hU', 'Adianto Bagus Cahyadi', 'admin.riset@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (9, 'aditya.ramadhan', 'Smf#c45HPd', 'Aditya Rizky Ramadhan', 'aditya.ramadhan@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (10, '151437000063', 'Smf#rA3z8A', 'Ady Firmansyah', 'ady@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (11, 'agung.suryo', 'Smf#wJYr42', 'Agung Suryo Utomo', 'agung.suryo@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (12, 'ahmad.mahyudin', 'Smf#yUv79V', 'Ahmad Mahyudin Subechi', 'ahmad.mahyudin@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (13, '151659000001', 'Smf#Ch53fK', 'Ahmad Zainudin', '151659000001@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (14, 'ahmad.hardiansya', 'Smf#NuL68s', 'Ahmad Zamahsyari Hardiansyah', 'ahmad.hardiansyah@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (15, 'aldino.sinatra', 'Smf#yR69Mz', 'Aldino Adi Sinatra', 'aldino.sinatra@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (16, '151437000019', 'Smf#7q7DWn', 'Alexandra Fauziah', 'alexandra.fauziah@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (17, 'admin.proc', 'Smf#Lwk7R2', 'Ali Agus', 'admin.proc@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (18, 'andi.miftahul', 'Smf#7N5ttQ', 'Andi Miftahul Syukron', 'andi.miftahul@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (19, 'andika.prastyawa', 'Smf#QKn7a3', 'Andika Febri Prastyawan', 'andika.prastyawan@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (20, 'anton.sihombing', 'Smf#5z9jHX', 'Anton Sihombing', 'anton.sihombing@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (21, 'arfan.rashad', 'Smf#L6Ekn8', 'Arfan Rashad', 'admin.pembiayaan02@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (22, 'arief.hidayat', 'Smf#29YrPg', 'Arief Hidayat', 'arief.hidayat@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (23, 'aries', 'Smf#T9mtY5', 'Aries Ridwanshah', 'aries@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (24, 'aryo.syahardiant', 'Smf#3XwLy8', 'Aryo Bagas Syahardianto', 'aryo.syahardianto@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (25, 'asad.awami', 'Smf#6Sga8H', 'Asad Awami', 'asad.awami@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (26, 'awwalina.risty', 'Smf#x4F8cQ', 'Awwalina Ghaida Ristyati', 'awwalina.risty@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (27, 'bachtera.irianto', 'Smf#k85sKB', 'Bachtera Irianto Sitepu', 'bachtera.irianto@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (28, 'bambang', 'Smf#c9UwZ3', 'Bambang Chrissantoro', 'bambang@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (29, 'bayu.priyandika', 'Smf#dsPW85', 'Bayu Priyandika Putra', 'bayu.priyandika@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (30, 'berta.pramitasar', 'Smf#mbNA72', 'Berta Pramitasari', 'berta.pramitasari@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (31, 'bhobby.akbar', 'Smf#3Y5mXd', 'Bhobby Akbar', 'bhobby.akbar@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (32, 'bima.sejati', 'Smf#rU32yQ', 'Bima Putranto Sejati', 'bima.sejati@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (33, 'bintar.prabowo', 'Smf#zG8uW3', 'Bintar Andhy Prabowo', 'bintar.prabowo@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (34, 'bsubiakto', 'Smf#eE2aR3', 'Bonai Subiakto', 'bsubiakto@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (35, 'brahmantio', 'Smf#ccX84W', 'Brahmantio Isdijoso', 'brahmantio.isdijoso@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (36, 'budi', 'Smf#38yLWn', 'Budi Susanto', 'budi@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (37, 'bunga.tama', 'Smf#yXh59H', 'Bunga Ade Tama', 'bunga.tama@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (38, 'cadika.cakra', 'Smf#ssD95A', 'Cadika Cakra Catura', 'cadika.cakra@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (39, 'cahaya.mundisari', 'Smf#2Jjd2L', 'Cahaya Namira Mundisari', 'cahaya.mundisari@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (40, 'candra.nba', 'Smf#37kEPu', 'Candra Nur Budiawan', 'candra.nba@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (41, 'conigiya.simarmata', 'Smf#S7L8kt', 'Conigiya Simarmata', 'conigiya.simarmata@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (42, '151437000079', 'Smf#zjL5H2', 'Cut Desara', 'admin.settlement@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (43, 'dany.noor', 'Smf#Mf4u6L', 'Dany Noor Isnaeni', 'dany.noor@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (44, 'david.nugroho', 'Smf#5WsY5j', 'David Nugroho', 'david.nugroho@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (45, 'deandra', 'Smf#g26ZkL', 'Deandra Novendrea Rangkuti', 'deandra@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (46, 'Dedy', 'Smf#z9sK7Q', 'Dedy Supriadi Priatna', 'dedy.supriadi@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (47, 'dhany.darmawan', 'Smf#J66zwH', 'Dhany Ramdhan D', 'dhany.darmawan@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (48, 'dhesi_h', 'Smf#73uuLS', 'Dhesi Hariwati', 'dhesi_h@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (49, 'dina.nurhayati', 'Smf#gd2S6N', 'Dina Nurhayati', 'dina.nurhayati@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (50, 'dinan.khalik', 'Smf#JL42ck', 'Dinan Abdul Khalik', 'dinan.khalik@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (51, '151659000009', 'Smf#e4RhL2', 'Dinda Septiani', '151659000008@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (52, 'dita.utami', 'Smf#WA87mt', 'Dita Utami', 'dita.utami@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (53, 'dudi.nurdin', 'Smf#3RVp6q', 'Dudi Muhammad Nurdin', 'dudi.nurdin@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (54, 'eka.septiana', 'Smf#4eN3cU', 'Eka Septiana', 'eka.septiana@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (55, '151437000042', 'Smf#Bh6Dd5', 'Eko Ardy Prasetyo', 'eko.prasetyo@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (56, '151437000030', 'Smf#p4FX3a', 'Fajar Ibnu Sina', 'fajar.sina@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (57, 'farley.leardo', 'Smf#PRe8j2', 'Farley Richie Leardo', 'farley.leardo@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (58, 'faruq.kamal', 'Smf#3H9eMj', 'Faruq Kamal', 'faruq.kamal@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (59, 'fatmawati', 'Smf#Ch36Hy', 'Fatmawati', 'fatmawati@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (60, 'febrina.wahyuni', 'Smf#qDQf66', 'Febrina Sri Wahyuni', 'febrina.wahyuni@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (61, '151659000008', 'Smf#vF7sK7', 'Fimadendi', '151659000008@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (62, 'forandra.rachman', 'Smf#ck23BN', 'Forandra Rachman', 'forandra.rachman@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (63, 'frans.fernando', 'Smf#9LP7dc', 'Frans Fernando Nainggolan', 'frans.fernando@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (64, 'fransiska.wati', 'Smf#ey89BS', 'Fransiska Wati', 'fransiska@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (65, 'gerry.gusta', 'Smf#JeZ53c', 'Gerry Gusta Baskara', 'gerry.gusta@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (66, 'gostav.adam', 'Smf#HAr6t5', 'Gostav Adam', 'gostav.adam@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (67, 'gumanti.simbolon', 'Smf#3Bn7bM', 'Gumanti Oloan Simbolon', 'gumanti.simbolon@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (68, 'hafshah.ashrawi', 'Smf#kLF92c', 'Hafshah Najma Ashrawi', 'hafshah.ashrawi@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (69, 'haikal.qinthara', 'Smf#9Q2Htq', 'Haikal Qinthara', 'haikal.qinthara@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (70, 'hanik.farihatin', 'Smf#5EkZz5', 'Hanik Farihatin', 'hanik.farihatin@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (71, 'harya.narendra', 'Smf#YcgA29', 'Harya Narendra', 'harya.narendra@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (72, 'haryanti.novitas', 'Smf#7zeV3X', 'Haryanti Novitasari', 'haryanti.novitasari@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (73, 'Hasanudin', 'Smf#8hFsG8', 'Hasanudin', 'hasanudin@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (74, 'helda.helmy', 'Smf#8E5nmQ', 'Helda Helmy', 'helda.helmy@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (75, 'topo', 'Smf#qF7x8B', 'Heliantopo', 'topo@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (76, 'hendry.alfiansya', 'Smf#3tqWT3', 'Hendry Alfiansyah', 'hendry.alfiansyah@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (77, 'henricus.hendraw', 'Smf#rRRv32', 'Henricus Bayu Hendrawan', 'henricus.hendrawan@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (78, 'heru.abrianta', 'Smf#uz76LS', 'Heru Abrianta', 'heru.abrianta@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (79, 'hilman.asyrofi', 'Smf#4wDWh7', 'Hilman Asyrofi', 'hilman.asyrofi@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (80, 'hutami.kumala', 'Smf#D2Vt8r', 'Hutami Kumala Said Berbhuwana', 'hutami.kumala@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (81, 'admin.spi', 'Smf#2F4Uyh', 'Ihsan Hibatur Rahman', 'admin.spi@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (82, 'ikhbal.mega', 'Smf#xx9TU5', 'Ikhbal Mega Wisesa', 'ikhbal.mega@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();


INSERT INTO mst_user_login (id, username, password, full_name, email, role_id, status, created_at, created_by)
VALUES (83, 'admin.sdm3', 'Smf#b7FeP5', 'Irfan Maulana Siddik', 'admin.sdm3@smf-indonesia.co.id', 2, 'ACTIVE', NOW(), 1)
ON CONFLICT (id) DO UPDATE 
SET username = EXCLUDED.username, password = EXCLUDED.password, full_name = EXCLUDED.full_name, email = EXCLUDED.email, role_id = EXCLUDED.role_id, status = 'ACTIVE', updated_at = NOW();

SELECT setval('public.mst_user_login_id_seq', (SELECT MAX(id) FROM mst_user_login));
-- coded by: Hita Pradipta Heroestyo
