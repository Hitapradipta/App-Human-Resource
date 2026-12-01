package model

type JobTitleListItemDTO struct {
	ID               int    `json:"id"`
	JobTitle         string `json:"job_title"`
	Divisi           string `json:"divisi"`
	Jenjang          string `json:"jenjang"`
	Code             string `json:"code"`
	StatusVerifikasi string `json:"status_verifikasi"`
	TglApproved      string `json:"tgl_approved"`
	Year             int    `json:"year"`
	Version          int    `json:"version"`
	IsFirm           bool   `json:"is_firm"`
	ParentDJPID      *int   `json:"parent_djp_id,omitempty"`
}

type TJUItemDTO struct {
	No                 int    `json:"no"`
	IDTju              string `json:"id_tju"`
	TanggungJawabUtama string `json:"tanggung_jawab_utama"`
	Output             string `json:"output"`
	KPI                string `json:"kpi"`
	TingkatKepentingan string `json:"tingkat_kepentingan"`
	Kewenangan         string `json:"kewenangan"`
}

type AktivitasItemDTO struct {
	No                 int    `json:"no"`
	ID                 int    `json:"id"`
	TanggungJawabUtama string `json:"tanggung_jawab_utama"`
	Aktivitas          string `json:"aktivitas"`
}

type LingkunganItemDTO struct {
	No              int    `json:"no"`
	IDLingkungan    int    `json:"id_lingkungan"`
	LingkunganKerja string `json:"lingkungan_kerja"`
	Skala           int    `json:"skala"` // 1: Tidak Pernah, 2: Jarang, 3: Sering, 4: Selalu
}

type HubunganKerjaItemDTO struct {
	No            int    `json:"no"`
	Pihak         string `json:"pihak"`
	IsInformatif  bool   `json:"is_informatif"`
	IsKonsultatif bool   `json:"is_konsultatif"`
	IsKoordinatif bool   `json:"is_koordinatif"`
	Deskripsi     string `json:"deskripsi"`
}

type PendidikanItemDTO struct {
	No                int    `json:"no"`
	TingkatPendidikan string `json:"tingkat_pendidikan"`
	Jurusan           string `json:"jurusan"`
}

type PengalamanItemDTO struct {
	No             int    `json:"no"`
	LamaPengalaman string `json:"lama_pengalaman"`
	Bidang         string `json:"bidang"`
}

type KompetensiItemDTO struct {
	No           int    `json:"no,omitempty"`
	ID           int    `json:"id,omitempty"`
	Kode         string `json:"kode"`
	Nama         string `json:"nama"`
	Kategori     string `json:"kategori"`
	StandarLevel int    `json:"standar_level"`
}

type DJPDetailDTO struct {
	ID                  int                    `json:"id"`
	JobTitle            string                 `json:"job_title"`
	KodeDokumen         string                 `json:"kode_dokumen"`
	Direktorat          string                 `json:"direktorat"`
	Divisi              string                 `json:"divisi"`
	Jenjang             string                 `json:"jenjang"`
	AtasanLangsung      string                 `json:"atasan_langsung"`
	BawahanLangsung     []string               `json:"bawahan_langsung"`
	CreatedReviewedDate string                 `json:"created_reviewed_date"`
	CreatedReviewedBy   string                 `json:"created_reviewed_by"`
	LastUpdatedDate     string                 `json:"last_updated_date"`
	LastUpdatedBy       string                 `json:"last_updated_by"`
	ApprovedDate        string                 `json:"approved_date"`
	ApprovedBy          string                 `json:"approved_by"`
	StatusVerifikasi    string                 `json:"status_verifikasi"`
	MisiJabatan         string                 `json:"misi_jabatan"`
	Penjelasan          string                 `json:"penjelasan"`
	TJUList             []TJUItemDTO           `json:"tju_list"`
	AktivitasList       []AktivitasItemDTO     `json:"aktivitas_list"`
	LingkunganKerja     []LingkunganItemDTO    `json:"lingkungan_kerja"`
	HubunganInternal    []HubunganKerjaItemDTO `json:"hubungan_internal"`
	HubunganEksternal   []HubunganKerjaItemDTO `json:"hubungan_eksternal"`
	PendidikanList      []PendidikanItemDTO    `json:"pendidikan_list"`
	SertifikatList      []string               `json:"sertifikat_list"`
	PengalamanList      []PengalamanItemDTO    `json:"pengalaman_list"`
	Kompetensi          string                 `json:"kompetensi"`
	KompetensiList      []KompetensiItemDTO    `json:"kompetensi_list"`
	Year                int                    `json:"year"`
	Version             int                    `json:"version"`
	IsFirm              bool                   `json:"is_firm"`
	ParentDJPID         *int                   `json:"parent_djp_id,omitempty"`
	CatatanPenyesuaian  string                 `json:"catatan_penyesuaian,omitempty"`
	ReviewedByKabag     string                 `json:"reviewed_by_kabag,omitempty"`
	ReviewedKabagAt     string                 `json:"reviewed_kabag_at,omitempty"`
	ApprovedByKadiv     string                 `json:"approved_by_kadiv,omitempty"`
	ApprovedKadivAt     string                 `json:"approved_kadiv_at,omitempty"`
}

type LoginRequestDTO struct {
	Username string `json:"username"`
	Email    string `json:"email,omitempty"`
	Password string `json:"password"`
}

type LoginResponseDTO struct {
	AccessToken      string         `json:"accessToken"`
	UserData         map[string]any `json:"userData"`
	UserAbilityRules []map[string]any `json:"userAbilityRules"`
}

type TJUListResponseDTO struct {
	Items      []TjuImportStaging `json:"items"`
	Total      int64              `json:"total"`
	Page       int                `json:"page"`
	Limit      int                `json:"limit"`
	TotalPages int                `json:"total_pages"`
}

type SOTreeNodeDTO struct {
	ID          int              `json:"id"`
	Name        string           `json:"name"`
	Code        string           `json:"code"`
	Description string           `json:"description"`
	Level       string           `json:"level"`
	Depth       int              `json:"depth"`
	ParentID    *int             `json:"parent_id"`
	ParentName  string           `json:"parent_name"`
	Year        int              `json:"year"`
	JobMisiID   *int             `json:"job_misi_id,omitempty"`
	Children    []*SOTreeNodeDTO `json:"children"`
}

type SOListItemDTO struct {
	ID            int    `json:"id"`
	Name          string `json:"name"`
	Code          string `json:"code"`
	Level         string `json:"level"`
	ParentID      *int   `json:"parent_id"`
	ParentName    string `json:"parent_name"`
	ChildrenCount int    `json:"children_count"`
	Year          int    `json:"year"`
	JobMisiID     *int   `json:"job_misi_id,omitempty"`
}

type AktivitasListResponseDTO struct {
	Items      []AktivitaPekerjaan `json:"items"`
	Total      int64               `json:"total"`
	Page       int                 `json:"page"`
	Limit      int                 `json:"limit"`
	TotalPages int                 `json:"total_pages"`
}

type OutputListResponseDTO struct {
	Items      []MstOutput `json:"items"`
	Total      int64       `json:"total"`
	Page       int         `json:"page"`
	Limit      int         `json:"limit"`
	TotalPages int         `json:"total_pages"`
}

type KompetensiListResponseDTO struct {
	Items      []MstKompetensi `json:"items"`
	Total      int64           `json:"total"`
	Page       int             `json:"page"`
	Limit      int             `json:"limit"`
	TotalPages int             `json:"total_pages"`
}

type SertifikatListResponseDTO struct {
	Items      []Sertifikat `json:"items"`
	Total      int64        `json:"total"`
	Page       int          `json:"page"`
	Limit      int          `json:"limit"`
	TotalPages int          `json:"total_pages"`
}

// Backwards compatibility struct for legacy code
type PegawaiFormPreviewDTO = DJPDetailDTO
type TJUDetailDTO = TJUItemDTO
type PengalamanDTO = PengalamanItemDTO
type LingkunganDTO = LingkunganItemDTO
type HubunganIntDTO = HubunganKerjaItemDTO
type HubunganExtDTO = HubunganKerjaItemDTO
type ESGDTO struct {
	IndikatorESG   string `json:"indikator_esg"`
	TargetEvaluasi string `json:"target_evaluasi"`
}

type CreateDJPRequestDTO struct {
	Year              int                    `json:"year"`
	JobTitle          string                 `json:"job_title"`
	Divisi            string                 `json:"divisi"`
	Bagian            string                 `json:"bagian"`
	Jenjang           string                 `json:"jenjang"`
	AtasanLangsung    string                 `json:"atasan_langsung"`
	BawahanLangsung   []string               `json:"bawahan_langsung"`
	MisiJabatan       string                 `json:"misi_jabatan"`
	Penjelasan        string                 `json:"penjelasan"`
	TJUList           []TJUItemDTO           `json:"tju_list"`
	AktivitasList     []AktivitasItemDTO     `json:"aktivitas_list"`
	KompetensiList    []KompetensiItemDTO    `json:"kompetensi_list"`
	PendidikanList    []PendidikanItemDTO    `json:"pendidikan_list"`
	PengalamanList    []PengalamanItemDTO    `json:"pengalaman_list"`
	SertifikatList    []string               `json:"sertifikat_list"`
	LingkunganKerja   []LingkunganItemDTO    `json:"lingkungan_kerja"`
	HubunganInternal  []HubunganKerjaItemDTO `json:"hubungan_internal"`
	HubunganEksternal []HubunganKerjaItemDTO `json:"hubungan_eksternal"`
	SubmitToApproval  bool                   `json:"submit_to_approval"`
	Catatan           string                 `json:"catatan"`
	CreatedBy         string                 `json:"created_by"`
}

type AdjustDJPRequestDTO struct {
	ParentDJPID        int                    `json:"parent_djp_id"`
	Year               int                    `json:"year"`
	JobTitle           string                 `json:"job_title"`
	Divisi             string                 `json:"divisi"`
	Bagian             string                 `json:"bagian"`
	Jenjang            string                 `json:"jenjang"`
	AtasanLangsung     string                 `json:"atasan_langsung"`
	BawahanLangsung    []string               `json:"bawahan_langsung"`
	MisiJabatan        string                 `json:"misi_jabatan"`
	Penjelasan         string                 `json:"penjelasan"`
	TJUList            []TJUItemDTO           `json:"tju_list"`
	AktivitasList      []AktivitasItemDTO     `json:"aktivitas_list"`
	KompetensiList     []KompetensiItemDTO    `json:"kompetensi_list"`
	PendidikanList     []PendidikanItemDTO    `json:"pendidikan_list"`
	PengalamanList     []PengalamanItemDTO    `json:"pengalaman_list"`
	SertifikatList     []string               `json:"sertifikat_list"`
	LingkunganKerja    []LingkunganItemDTO    `json:"lingkungan_kerja"`
	HubunganInternal   []HubunganKerjaItemDTO `json:"hubungan_internal"`
	HubunganEksternal  []HubunganKerjaItemDTO `json:"hubungan_eksternal"`
	CatatanPenyesuaian string                 `json:"catatan_penyesuaian"`
	CreatedBy          string                 `json:"created_by"`
}

type ApprovalActionDTO struct {
	DJPID   int    `json:"djp_id"`
	Action  string `json:"action"` // "approve_kabag", "approve_kadiv", "reject", "revision"
	Actor   string `json:"actor"`
	Catatan string `json:"catatan"`
}

// People Report DTOs
type PeopleReportDetailDTO struct {
	PeopleReport
	Educations     []PeopleReportEducation     `json:"educations"`
	Careers        []PeopleReportCareer        `json:"careers"`
	Trainings      []PeopleReportTraining      `json:"trainings"`
	Certifications []PeopleReportCertification `json:"certifications"`
	Improvements   []PeopleReportImprovement   `json:"improvements"`
}

type PeopleReportListResponseDTO struct {
	Items []PeopleReport `json:"items"`
	Total int64          `json:"total"`
	Page  int            `json:"page"`
	Limit int            `json:"limit"`
}
// coded by: Hita Pradipta Heroestyo
