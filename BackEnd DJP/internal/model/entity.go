package model

import "time"

type JobMisi struct {
	ID            int       `gorm:"primaryKey;column:id" json:"id"`
	JobTitle      string    `gorm:"column:job_title" json:"job_title"`
	Misi          string    `gorm:"column:misi" json:"misi"`
	Penjelasan    string    `gorm:"column:penjelasan" json:"penjelasan"`
	Jenjang       string    `gorm:"column:jenjang" json:"jenjang"`
	CreatedAt     time.Time `gorm:"column:created_at" json:"created_at"`
	IDFungsiKerja string    `gorm:"column:id_fungsi_kerja" json:"id_fungsi_kerja"`
}

type TjuImportStaging struct {
	ID                 int    `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	IDTju              string `gorm:"column:id_tju" json:"id_tju"`
	JobTitle           string `gorm:"column:job_title" json:"job_title"`
	TanggungJawabUtama string `gorm:"column:tanggung_jawab_utama" json:"tanggung_jawab_utama"`
	Output             string `gorm:"column:output" json:"output"`
	KPI                string `gorm:"column:kpi" json:"kpi"`
	TingkatKepentingan string `gorm:"column:tingkat_kepentingan" json:"tingkat_kepentingan"`
	Kewenangan         string `gorm:"column:kewenangan" json:"kewenangan"`
}

func (TjuImportStaging) TableName() string {
	return "tju_import_staging"
}

type AktivitaPekerjaan struct {
	ID                 int       `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	JobTitle           string    `gorm:"column:job_title" json:"job_title"`
	TanggungJawabUtama string    `gorm:"column:tanggung_jawab_utama" json:"tanggung_jawab_utama"`
	Aktivitas          string    `gorm:"column:aktivitas" json:"aktivitas"`
	SubAktivitas       string    `gorm:"column:sub_aktivitas" json:"sub_aktivitas"`
	Satuan             string    `gorm:"column:satuan" json:"satuan"`
	Target             int       `gorm:"column:target" json:"target"`
	Status             string    `gorm:"column:status" json:"status"`
	Kode               string    `gorm:"column:kode" json:"kode"`
	CreatedAt          time.Time `gorm:"column:created_at" json:"created_at"`
}

func (AktivitaPekerjaan) TableName() string {
	return "aktivita_pekerjaan"
}

type Sertifikat struct {
	IDSert          int       `gorm:"primaryKey;column:id_sert;autoIncrement" json:"id_sert"`
	JobTitle        string    `gorm:"column:job_title" json:"job_title"`
	NamaSertifikat  string    `gorm:"column:nama_sertifikat" json:"nama_sertifikat"`
	Status          string    `gorm:"column:status" json:"status"`
	MasaBerlaku     string    `gorm:"column:masa_berlaku" json:"masa_berlaku"`
	LembagaPenerbit string    `gorm:"column:lembaga_penerbit" json:"lembaga_penerbit"`
	Kode            string    `gorm:"column:kode" json:"kode"`
	CreatedAt       time.Time `gorm:"column:created_at" json:"created_at"`
}

func (Sertifikat) TableName() string {
	return "sertifikat"
}

type MstOutput struct {
	ID         int       `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	Kode       string    `gorm:"column:kode" json:"kode"`
	Nama       string    `gorm:"column:nama" json:"nama"`
	TipeFungsi string    `gorm:"column:tipe_fungsi" json:"tipe_fungsi"`
	Keterangan string    `gorm:"column:keterangan" json:"keterangan"`
	Status     string    `gorm:"column:status" json:"status"`
	CreatedAt  time.Time `gorm:"column:created_at" json:"created_at"`
	UpdatedAt  time.Time `gorm:"column:updated_at" json:"updated_at"`
}

func (MstOutput) TableName() string {
	return "mst_output"
}

type PengalamanKerja struct {
	IDExp          int       `gorm:"primaryKey;column:id_exp" json:"id_exp"`
	JobTitle       string    `gorm:"column:job_title" json:"job_title"`
	LamaPengalaman string    `gorm:"column:lama_pengalaman" json:"lama_pengalaman"`
	Bidang         string    `gorm:"column:bidang" json:"bidang"`
	CreatedAt      time.Time `gorm:"column:created_at" json:"created_at"`
}

func (PengalamanKerja) TableName() string {
	return "pengalaman_kerja"
}

type PendidikanKualifikasi struct {
	ID                int       `gorm:"primaryKey;column:id" json:"id"`
	JobTitle          string    `gorm:"column:job_title" json:"job_title"`
	TingkatPendidikan string    `gorm:"column:tingkat_pendidikan" json:"tingkat_pendidikan"`
	Jurusan           string    `gorm:"column:jurusan" json:"jurusan"`
	CreatedAt         time.Time `gorm:"column:created_at" json:"created_at"`
}

func (PendidikanKualifikasi) TableName() string {
	return "pendidikan_kualifikasi"
}

type LingkunganKerja struct {
	IDLingkungan    int       `gorm:"primaryKey;column:id_lingkungan" json:"id_lingkungan"`
	JobTitle        string    `gorm:"column:job_title" json:"job_title"`
	LingkunganKerja string    `gorm:"column:lingkungan_kerja" json:"lingkungan_kerja"`
	Skala           int       `gorm:"column:skala" json:"skala"`
	CreatedAt       time.Time `gorm:"column:created_at" json:"created_at"`
}

func (LingkunganKerja) TableName() string {
	return "lingkungan_kerja"
}

type HubunganInternal struct {
	ID               int       `gorm:"primaryKey;column:id" json:"id"`
	JobTitle         string    `gorm:"column:job_title" json:"job_title"`
	HubunganInternal string    `gorm:"column:hubungan_internal" json:"hubungan_internal"`
	IsInformatif     bool      `gorm:"column:is_informatif" json:"is_informatif"`
	IsKonsultatif    bool      `gorm:"column:is_konsultatif" json:"is_konsultatif"`
	IsKoordinatif    bool      `gorm:"column:is_koordinatif" json:"is_koordinatif"`
	Deskripsi        string    `gorm:"column:deskripsi" json:"deskripsi"`
	CreatedAt        time.Time `gorm:"column:created_at" json:"created_at"`
}

func (HubunganInternal) TableName() string {
	return "hubungan_internal"
}

type HubunganEksternal struct {
	ID                int       `gorm:"primaryKey;column:id" json:"id"`
	JobTitle          string    `gorm:"column:job_title" json:"job_title"`
	HubunganEksternal string    `gorm:"column:hubungan_eksternal" json:"hubungan_eksternal"`
	IsInformatif      bool      `gorm:"column:is_informatif" json:"is_informatif"`
	IsKonsultatif     bool      `gorm:"column:is_konsultatif" json:"is_konsultatif"`
	IsKoordinatif     bool      `gorm:"column:is_koordinatif" json:"is_koordinatif"`
	Deskripsi         string    `gorm:"column:deskripsi" json:"deskripsi"`
	CreatedAt         time.Time `gorm:"column:created_at" json:"created_at"`
}

func (HubunganEksternal) TableName() string {
	return "hubungan_eksternal"
}

// Master Data from mst_so DB
type MstSO struct {
	ID          int        `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	Name        string     `gorm:"column:name" json:"name"`
	Description string     `gorm:"column:description" json:"description"`
	Code        string     `gorm:"column:code" json:"code"`
	Status      string     `gorm:"column:status" json:"status"`
	StatusTrx   int        `gorm:"column:status_trx" json:"status_trx"`
	ParentID    *int       `gorm:"column:parent_id" json:"parent_id"`
	CreatedAt   time.Time  `gorm:"column:created_at" json:"created_at"`
	CreatedBy   int        `gorm:"column:created_by" json:"created_by"`
	StructID    *int       `gorm:"column:struct_id" json:"struct_id"`
	Year        int        `gorm:"column:year" json:"year"`
}

func (MstSO) TableName() string {
	return "mst_so"
}

type MstStructural struct {
	ID          int       `gorm:"primaryKey;column:id" json:"id"`
	Description string    `gorm:"column:description" json:"description"`
	Status      string    `gorm:"column:status" json:"status"`
	Code        string    `gorm:"column:code" json:"code"`
	Grade       int       `gorm:"column:grade" json:"grade"`
	CreatedAt   time.Time `gorm:"column:created_at" json:"created_at"`
	CreatedBy   int       `gorm:"column:created_by" json:"created_by"`
	StatusTrx   int       `gorm:"column:status_trx" json:"status_trx"`
	StructID    *int      `gorm:"column:struct_id" json:"struct_id"`
}

func (MstStructural) TableName() string {
	return "mst_structural"
}

type MstUserLogin struct {
	ID          int        `gorm:"primaryKey;column:id" json:"id"`
	Username    string     `gorm:"column:username" json:"username"`
	Password    string     `gorm:"column:password" json:"password"`
	FullName    string     `gorm:"column:full_name" json:"full_name"`
	Email       string     `gorm:"column:email" json:"email"`
	LastLogin   *time.Time `gorm:"column:last_login" json:"last_login"`
	PhoneNumber string     `gorm:"column:phone_number" json:"phone_number"`
	Status      string     `gorm:"column:status" json:"status"`
	CreatedAt   time.Time  `gorm:"column:created_at" json:"created_at"`
	CreatedBy   int        `gorm:"column:created_by" json:"created_by"`
	MasterSO    *int       `gorm:"column:masterso" json:"masterso"`
	StructID    *int       `gorm:"column:struct_id" json:"struct_id"`
	RoleID      int        `gorm:"column:role_id" json:"role_id"`
	IsSSO       bool       `gorm:"column:is_sso" json:"is_sso"`
	NIK         string     `gorm:"column:nik" json:"nik"`
	NIP         string     `gorm:"column:nip" json:"nip"`
	JobTitle    string     `gorm:"column:job_title" json:"job_title"`
	Divisi      string     `gorm:"column:divisi" json:"divisi"`
	Jenjang     string     `gorm:"column:jenjang" json:"jenjang"`
}

func (MstUserLogin) TableName() string {
	return "mst_user_login"
}

// AppAccessLog records user login/access history for superadmin monitoring
type AppAccessLog struct {
	ID         int       `gorm:"primaryKey;autoIncrement;column:id" json:"id"`
	UserID     int       `gorm:"column:user_id" json:"user_id"`
	Username   string    `gorm:"column:username;size:150" json:"username"`
	FullName   string    `gorm:"column:full_name;size:255" json:"full_name"`
	Email      string    `gorm:"column:email;size:255" json:"email"`
	RoleName   string    `gorm:"column:role_name;size:100" json:"role_name"`
	Divisi     string    `gorm:"column:divisi;size:255" json:"divisi"`
	IPAddress  string    `gorm:"column:ip_address;size:100" json:"ip_address"`
	UserAgent  string    `gorm:"column:user_agent;type:text" json:"user_agent"`
	Status     string    `gorm:"column:status;size:50" json:"status"`
	AccessedAt time.Time `gorm:"column:accessed_at" json:"accessed_at"`
}

func (AppAccessLog) TableName() string {
	return "app_access_logs"
}

// Master Kamus Kompetensi
type MstKompetensi struct {
	ID        int       `gorm:"primaryKey;column:id" json:"id"`
	Kode      string    `gorm:"column:kode" json:"kode"`
	Nama      string    `gorm:"column:nama" json:"nama"`
	Kategori           string    `gorm:"column:kategori" json:"kategori"`
	DefinisiKompetensi string    `gorm:"column:definisi_kompetensi" json:"definisi_kompetensi"`
	Urutan             int       `gorm:"column:urutan" json:"urutan"`
	CreatedAt time.Time `gorm:"column:created_at" json:"created_at"`
}

func (MstKompetensi) TableName() string {
	return "mst_kompetensi"
}

// Matriks Standar Kompetensi per Jabatan
type JobKompetensi struct {
	ID             int       `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	Year           string    `gorm:"column:year" json:"year"`
	Divisi         string    `gorm:"column:divisi" json:"divisi"`
	Bagian         string    `gorm:"column:bagian" json:"bagian"`
	JobTitle       string    `gorm:"column:job_title" json:"job_title"`
	LevelJabatan   string    `gorm:"column:level_jabatan" json:"level_jabatan"`
	KodeKompetensi string    `gorm:"column:kode_kompetensi" json:"kode_kompetensi"`
	NamaKompetensi string    `gorm:"column:nama_kompetensi" json:"nama_kompetensi"`
	Kategori       string    `gorm:"column:kategori" json:"kategori"`
	StandarLevel   int       `gorm:"column:standar_level" json:"standar_level"`
	CreatedAt      time.Time `gorm:"column:created_at" json:"created_at"`
	UpdatedAt      time.Time `gorm:"column:updated_at" json:"updated_at"`
}

func (JobKompetensi) TableName() string {
	return "job_kompetensi"
}

// SKD Organisasi
type SkdOrganisasi struct {
	ID               int       `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	Year             int       `gorm:"column:year;unique" json:"year"`
	NomorSKD         string    `gorm:"column:nomor_skd" json:"nomor_skd"`
	SkdCode          string    `gorm:"column:skd_code" json:"skd_code"`
	Perihal          string    `gorm:"column:perihal" json:"perihal"`
	TanggalPenetapan string    `gorm:"column:tanggal_penetapan" json:"tanggal_penetapan"`
	TanggalBerlaku   string    `gorm:"column:tanggal_berlaku" json:"tanggal_berlaku"`
	FileName         string    `gorm:"column:file_name" json:"file_name"`
	FilePath         string    `gorm:"column:file_path" json:"file_path"`
	FileSize         int64     `gorm:"column:file_size" json:"file_size"`
	Keterangan       string    `gorm:"column:keterangan" json:"keterangan"`
	TotalPositions   int       `gorm:"column:total_positions" json:"total_positions"`
	CreatedAt        time.Time `gorm:"column:created_at" json:"created_at"`
	UpdatedAt        time.Time `gorm:"column:updated_at" json:"updated_at"`
}

func (SkdOrganisasi) TableName() string {
	return "skd_organisasi"
}

type SkdParseResultDTO struct {
	Success          bool   `json:"success"`
	NomorSKD         string `json:"nomor_skd"`
	Tahun            int    `json:"tahun"`
	Perihal          string `json:"perihal"`
	TanggalPenetapan string `json:"tanggal_penetapan"`
	TanggalBerlaku   string `json:"tanggal_berlaku"`
	SkdCode          string `json:"skd_code"`
	TempFilePath     string `json:"temp_file_path,omitempty"`
	FileName         string `json:"file_name,omitempty"`
	Message          string `json:"message,omitempty"`
}

type GenerateSORequestDTO struct {
	Year             int    `json:"year"`
	NomorSKD         string `json:"nomor_skd"`
	Perihal          string `json:"perihal"`
	TanggalPenetapan string `json:"tanggal_penetapan"`
	TanggalBerlaku   string `json:"tanggal_berlaku"`
	BaselineYear     int    `json:"baseline_year"`
	TempFilePath     string `json:"temp_file_path"`
}


type DJPDokumen struct {
	ID                 int        `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	JobTitle           string     `gorm:"column:job_title" json:"job_title"`
	Year               int        `gorm:"column:year" json:"year"`
	Version            int        `gorm:"column:version" json:"version"`
	Status             string     `gorm:"column:status" json:"status"`
	IsFirm             bool       `gorm:"column:is_firm" json:"is_firm"`
	ParentDJPID        *int       `gorm:"column:parent_djp_id" json:"parent_djp_id"`
	KodeDokumen        string     `gorm:"column:kode_dokumen" json:"kode_dokumen"`
	Direktorat         string     `gorm:"column:direktorat" json:"direktorat"`
	Divisi             string     `gorm:"column:divisi" json:"divisi"`
	Bagian             string     `gorm:"column:bagian" json:"bagian"`
	Jenjang            string     `gorm:"column:jenjang" json:"jenjang"`
	AtasanLangsung     string     `gorm:"column:atasan_langsung" json:"atasan_langsung"`
	BawahanLangsung    string     `gorm:"column:bawahan_langsung" json:"bawahan_langsung"`
	MisiJabatan        string     `gorm:"column:misi_jabatan" json:"misi_jabatan"`
	Penjelasan         string     `gorm:"column:penjelasan" json:"penjelasan"`
	CatatanPenyesuaian string     `gorm:"column:catatan_penyesuaian" json:"catatan_penyesuaian"`
	CreatedBy          string     `gorm:"column:created_by" json:"created_by"`
	CreatedAt          time.Time  `gorm:"column:created_at" json:"created_at"`
	ReviewedByKabag    string     `gorm:"column:reviewed_by_kabag" json:"reviewed_by_kabag"`
	ReviewedKabagAt    *time.Time `gorm:"column:reviewed_kabag_at" json:"reviewed_kabag_at"`
	ApprovedByKadiv    string     `gorm:"column:approved_by_kadiv" json:"approved_by_kadiv"`
	ApprovedKadivAt    *time.Time `gorm:"column:approved_kadiv_at" json:"approved_kadiv_at"`
	DataJSON           string     `gorm:"column:data_json;type:jsonb" json:"data_json"`
}

func (DJPDokumen) TableName() string {
	return "djp_dokumen"
}

// PeopleReport Entity
type PeopleReport struct {
	ID                   int       `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	EmployeeID           string    `gorm:"column:employee_id" json:"employee_id"`
	NIP                  string    `gorm:"column:nip" json:"nip"`
	IdUser               *int      `gorm:"column:id_user" json:"id_user"`
	IdTempatTinggal      *int      `gorm:"column:id_tempat_tinggal" json:"id_tempat_tinggal"`
	Provinsi             string    `gorm:"column:provinsi" json:"provinsi"`
	KotaKabupaten        string    `gorm:"column:kota_kabupaten" json:"kota_kabupaten"`
	Kecamatan            string    `gorm:"column:kecamatan" json:"kecamatan"`
	KelurahanDesa        string    `gorm:"column:kelurahan_desa" json:"kelurahan_desa"`
	Alamat               string    `gorm:"column:alamat" json:"alamat"`
	KodePos              string    `gorm:"column:kode_pos" json:"kode_pos"`
	NoTelepon            string    `gorm:"column:no_telepon" json:"no_telepon"`
	NoPonsel             string    `gorm:"column:no_ponsel" json:"no_ponsel"`
	Latitude             *float64  `gorm:"column:latitude" json:"latitude"`
	Longitude            *float64  `gorm:"column:longitude" json:"longitude"`
	NIK                  string    `gorm:"column:nik" json:"nik"`
	NoKaryawan           string    `gorm:"column:no_karyawan" json:"no_karyawan"`
	Nama                 string    `gorm:"column:nama" json:"nama"`
	Posisi               string    `gorm:"column:posisi" json:"posisi"`
	Jabatan              string    `gorm:"column:jabatan" json:"jabatan"`
	Grade                string    `gorm:"column:grade" json:"grade"`
	Pangkat              string    `gorm:"column:pangkat" json:"pangkat"`
	Direktorat           string    `gorm:"column:direktorat" json:"direktorat"`
	Divisi               string    `gorm:"column:divisi" json:"divisi"`
	FungsiKerja          string    `gorm:"column:fungsi_kerja" json:"fungsi_kerja"`
	Email                string    `gorm:"column:email" json:"email"`
	JenisKelamin         string    `gorm:"column:jenis_kelamin" json:"jenis_kelamin"`
	TempatLahir          string    `gorm:"column:tempat_lahir" json:"tempat_lahir"`
	TanggalLahir         string    `gorm:"column:tanggal_lahir" json:"tanggal_lahir"`
	TanggalFirstJoin     string    `gorm:"column:tanggal_first_join" json:"tanggal_first_join"`
	StatusKepegawaian    string    `gorm:"column:status_kepegawaian" json:"status_kepegawaian"`
	Status               string    `gorm:"column:status;default:Aktif" json:"status"`
	Foto                 string    `gorm:"column:foto" json:"foto"`
	PendidikanSummary    string    `gorm:"column:pendidikan_summary" json:"pendidikan_summary"`
	HistoriCareerSummary string    `gorm:"column:histori_career_summary" json:"histori_career_summary"`
	BSCKategori2022      string    `gorm:"column:bsc_kategori_2022" json:"bsc_kategori_2022"`
	BSCRealisasi2022     *float64  `gorm:"column:bsc_realisasi_2022" json:"bsc_realisasi_2022"`
	BSCKategori2023      string    `gorm:"column:bsc_kategori_2023" json:"bsc_kategori_2023"`
	BSCRealisasi2023     *float64  `gorm:"column:bsc_realisasi_2023" json:"bsc_realisasi_2023"`
	BSCKategori2024      string    `gorm:"column:bsc_kategori_2024" json:"bsc_kategori_2024"`
	BSCRealisasi2024     *float64  `gorm:"column:bsc_realisasi_2024" json:"bsc_realisasi_2024"`
	CapaianIKU           *float64  `gorm:"column:capaian_iku" json:"capaian_iku"`
	JmlHandleKaryawan    *int      `gorm:"column:jml_handle_karyawan" json:"jml_handle_karyawan"`
	HasilAsesmenSHL      string    `gorm:"column:hasil_asesmen_shl" json:"hasil_asesmen_shl"`
	HasilAsesmenPPM      string    `gorm:"column:hasil_asesmen_ppm" json:"hasil_asesmen_ppm"`
	TahunAsesmen         string    `gorm:"column:tahun_asesmen" json:"tahun_asesmen"`
	AreaOfImprovement    string    `gorm:"column:area_of_improvement" json:"area_of_improvement"`
	IntervensiPelatihan  string    `gorm:"column:intervensi_pelatihan" json:"intervensi_pelatihan"`
	PersentasePemenuhan  *float64  `gorm:"column:persentase_pemenuhan" json:"persentase_pemenuhan"`
	TrainingSummary      string    `gorm:"column:training_summary" json:"training_summary"`
	SertifikasiSummary   string    `gorm:"column:sertifikasi_summary" json:"sertifikasi_summary"`
	CreatedAt            time.Time `gorm:"column:created_at" json:"created_at"`
	UpdatedAt            time.Time `gorm:"column:updated_at" json:"updated_at"`
}

func (PeopleReport) TableName() string {
	return "people_report"
}

type PeopleReportEducation struct {
	ID             int    `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	PeopleReportID int    `gorm:"column:people_report_id" json:"people_report_id"`
	Urutan         int    `gorm:"column:urutan" json:"urutan"`
	Jenjang        string `gorm:"column:jenjang" json:"jenjang"`
	Institusi      string `gorm:"column:institusi" json:"institusi"`
	Jurusan        string `gorm:"column:jurusan" json:"jurusan"`
	Tahun          string `gorm:"column:tahun" json:"tahun"`
}

func (PeopleReportEducation) TableName() string {
	return "people_report_education"
}

type PeopleReportCareer struct {
	ID             int    `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	PeopleReportID int    `gorm:"column:people_report_id" json:"people_report_id"`
	Urutan         int    `gorm:"column:urutan" json:"urutan"`
	Keterangan     string `gorm:"column:keterangan" json:"keterangan"`
	Posisi         string `gorm:"column:posisi" json:"posisi"`
	Perusahaan     string `gorm:"column:perusahaan" json:"perusahaan"`
	Periode        string `gorm:"column:periode" json:"periode"`
}

func (PeopleReportCareer) TableName() string {
	return "people_report_career"
}

type PeopleReportTraining struct {
	ID              int    `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	PeopleReportID  *int   `gorm:"column:people_report_id" json:"people_report_id"`
	Urutan          int    `gorm:"column:urutan" json:"urutan"`
	NamaPelatihan   string `gorm:"column:nama_pelatihan" json:"nama_pelatihan"`
	TahunAnggaran   string `gorm:"column:tahun_anggaran" json:"tahun_anggaran"`
	JudulPelatihan  string `gorm:"column:judul_pelatihan" json:"judul_pelatihan"`
	Mulai           string `gorm:"column:mulai" json:"mulai"`
	Selesai         string `gorm:"column:selesai" json:"selesai"`
	Metode          string `gorm:"column:metode" json:"metode"`
	Penyelenggara   string `gorm:"column:penyelenggara" json:"penyelenggara"`
	JenisPelatihan  string `gorm:"column:jenis_pelatihan" json:"jenis_pelatihan"`
	KompetensiUtama string `gorm:"column:kompetensi_utama" json:"kompetensi_utama"`
	Kehadiran       string `gorm:"column:kehadiran" json:"kehadiran"`
	UnitKerja       string `gorm:"column:unit_kerja" json:"unit_kerja"`
}

func (PeopleReportTraining) TableName() string {
	return "people_report_training"
}

type PeopleReportCertification struct {
	ID               int    `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	PeopleReportID   *int   `gorm:"column:people_report_id" json:"people_report_id"`
	Urutan           int    `gorm:"column:urutan" json:"urutan"`
	NamaSertifikat   string `gorm:"column:nama_sertifikat" json:"nama_sertifikat"`
	TahunAnggaran    string `gorm:"column:tahun_anggaran" json:"tahun_anggaran"`
	JenisSertifikasi string `gorm:"column:jenis_sertifikasi" json:"jenis_sertifikasi"`
	Penyelenggara    string `gorm:"column:penyelenggara" json:"penyelenggara"`
	KompetensiUtama  string `gorm:"column:kompetensi_utama" json:"kompetensi_utama"`
	Mulai            string `gorm:"column:mulai" json:"mulai"`
	Selesai          string `gorm:"column:selesai" json:"selesai"`
	Metode           string `gorm:"column:metode" json:"metode"`
	Kehadiran        string `gorm:"column:kehadiran" json:"kehadiran"`
	Status           string `gorm:"column:status" json:"status"`
}

func (PeopleReportCertification) TableName() string {
	return "people_report_certification"
}

type PeopleReportImprovement struct {
	ID                  int      `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	PeopleReportID      int      `gorm:"column:people_report_id" json:"people_report_id"`
	Urutan              int      `gorm:"column:urutan" json:"urutan"`
	AreaOfImprovement   string   `gorm:"column:area_of_improvement" json:"area_of_improvement"`
	NamaKompetensi      string   `gorm:"column:nama_kompetensi" json:"nama_kompetensi"`
	LevelStandar        *float64 `gorm:"column:level_standar" json:"level_standar"`
	LevelAktual         *float64 `gorm:"column:level_aktual" json:"level_aktual"`
	Gap                 *float64 `gorm:"column:gap" json:"gap"`
	IntervensiPelatihan string   `gorm:"column:intervensi_pelatihan" json:"intervensi_pelatihan"`
	PersentasePemenuhan *float64 `gorm:"column:persentase_pemenuhan" json:"persentase_pemenuhan"`
	Status              string   `gorm:"column:status" json:"status"`
}

func (PeopleReportImprovement) TableName() string {
	return "people_report_improvement"
}

type MstJabatanKompetensiTarget struct {
	ID                 int       `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	IDJabatan          string    `gorm:"column:id_jabatan" json:"id_jabatan"`
	Tahun              int       `gorm:"column:tahun" json:"tahun"`
	NamaJabatan        string    `gorm:"column:nama_jabatan" json:"nama_jabatan"`
	KodeKompetensi     string    `gorm:"column:kode_kompetensi" json:"kode_kompetensi"`
	KolomKompetensi    string    `gorm:"column:kolom_kompetensi" json:"kolom_kompetensi"`
	NamaKompetensi     string    `gorm:"column:nama_kompetensi" json:"nama_kompetensi"`
	KelompokKompetensi string    `gorm:"column:kelompok_kompetensi" json:"kelompok_kompetensi"`
	DefinisiKompetensi string    `gorm:"column:definisi_kompetensi" json:"definisi_kompetensi"`
	LevelTarget        float64   `gorm:"column:level_target" json:"level_target"`
	CreatedAt          time.Time `gorm:"column:created_at" json:"created_at"`
}

func (MstJabatanKompetensiTarget) TableName() string {
	return "mst_jabatan_kompetensi_target"
}

type PeopleReportIKU struct {
	ID               int       `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	NoUrut           int       `gorm:"column:no_urut" json:"no_urut"`
	NamaKaryawan     string    `gorm:"column:nama_karyawan" json:"nama_karyawan"`
	CapaianIKU       float64   `gorm:"column:capaian_iku" json:"capaian_iku"`
	CapaianIKUPersen float64   `gorm:"column:capaian_iku_persen" json:"capaian_iku_persen"`
	KategoriIKU      string    `gorm:"column:kategori_iku" json:"kategori_iku"`
	PeopleReportID   *int      `gorm:"column:people_report_id" json:"people_report_id"`
	CreatedAt        time.Time `gorm:"column:created_at" json:"created_at"`
	UpdatedAt        time.Time `gorm:"column:updated_at" json:"updated_at"`
}

func (PeopleReportIKU) TableName() string {
	return "people_report_iku"
}

// coded by: Hita Pradipta Heroestyo
