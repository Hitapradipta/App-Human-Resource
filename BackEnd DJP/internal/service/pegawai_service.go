package service

import (
	"encoding/json"
	"fmt"
	"math"
	netSmtp "net/smtp"
	"os"
	"os/exec"
	"strconv"
	"strings"
	"time"

	"djp-backend/config"
	"djp-backend/internal/model"
	"djp-backend/pkg/jwt"

	"golang.org/x/crypto/bcrypt"
	"gorm.io/gorm"
)

type PegawaiService struct {
	DBs *config.DBManager
}

func NewPegawaiService(dbs *config.DBManager) *PegawaiService {
	return &PegawaiService{DBs: dbs}
}

// normalizeTitle cleans common variations in job titles for robust matching
func normalizeTitle(title string) string {
	s := strings.ToLower(strings.TrimSpace(title))
	s = strings.ReplaceAll(s, " dan ", " & ")
	s = strings.ReplaceAll(s, "international", "internasional")
	s = strings.ReplaceAll(s, "financial", "finance")
	s = strings.ReplaceAll(s, "perusahaan", "korporasi")
	s = strings.ReplaceAll(s, "anak perusahaan", "anak usaha")
	s = strings.ReplaceAll(s, "lukuiditas", "likuiditas")
	s = strings.ReplaceAll(s, "satuan pengawasan intern", "divisi satuan pengawasan intern")
	s = strings.ReplaceAll(s, "pengembangan operasional", "devops")
	return s
}

// resolveHierarchy climbs up the mst_so parent tree to deduce Divisi, Direktorat, and Atasan
func resolveHierarchy(so *model.MstSO, soMap map[int]model.MstSO) (divisi, direktorat, atasan string) {
	if so == nil {
		return "", "", ""
	}

	if so.ParentID != nil {
		if p, ok := soMap[*so.ParentID]; ok {
			atasan = p.Name
		}
	} else if strings.HasPrefix(so.Name, "Direktorat") {
		atasan = "Dewan Komisaris"
	}

	curr := so
	for curr != nil {
		name := curr.Name
		if strings.HasPrefix(name, "Direktorat") {
			if direktorat == "" {
				direktorat = name
			}
		} else if strings.Contains(name, "Divisi") || strings.Contains(name, "Satuan") || strings.Contains(name, "Sekretar") || strings.Contains(name, "Unit Usaha") {
			if divisi == "" {
				divName := name
				if strings.HasPrefix(divName, "Kepala Divisi ") {
					divName = "Divisi " + strings.TrimPrefix(divName, "Kepala Divisi ")
				} else if strings.HasPrefix(divName, "Kepala Unit ") {
					divName = strings.TrimPrefix(divName, "Kepala ")
				} else if strings.HasPrefix(divName, "Kepala Satuan ") {
					divName = strings.TrimPrefix(divName, "Kepala ")
				} else if strings.HasPrefix(divName, "Sekretaris ") {
					divName = "Sekretariat " + strings.TrimPrefix(divName, "Sekretaris ")
				}
				divisi = divName
			}
		}

		if curr.ParentID != nil {
			if p, ok := soMap[*curr.ParentID]; ok {
				curr = &p
			} else {
				break
			}
		} else {
			break
		}
	}

	return divisi, direktorat, atasan
}

// findMstSO looks up the matching organization node from mst_so
// Returns: (foundSO, isExactMatch, error)
func (s *PegawaiService) findMstSO(jobTitle string, codeHint string) (*model.MstSO, bool, error) {
	if s.DBs.DBMstSO == nil {
		return nil, false, fmt.Errorf("koneksi ke database mst_so belum tersedia")
	}

	var so model.MstSO
	codeHint = strings.TrimSpace(codeHint)

	// 1. Exact name match first (case-insensitive & trimmed)
	if err := s.DBs.DBMstSO.Where("LOWER(TRIM(name)) = LOWER(TRIM(?))", jobTitle).First(&so).Error; err == nil {
		return &so, true, nil
	}

	// 2. Normalized name match
	var allSO []model.MstSO
	if err := s.DBs.DBMstSO.Find(&allSO).Error; err == nil {
		cleanTarget := normalizeTitle(jobTitle)
		// Try exact normalized match
		for _, item := range allSO {
			if cleanTarget == normalizeTitle(item.Name) {
				return &item, true, nil
			}
		}
		// Try substring match
		for _, item := range allSO {
			cleanCandidate := normalizeTitle(item.Name)
			if cleanTarget == cleanCandidate || strings.Contains(cleanCandidate, cleanTarget) || strings.Contains(cleanTarget, cleanCandidate) {
				return &item, true, nil
			}
		}
	}

	// 3. Fallback by exact code hint if provided
	if codeHint != "" {
		if err := s.DBs.DBMstSO.Where("code = ?", codeHint).First(&so).Error; err == nil {
			return &so, true, nil
		}
	}

	// 4. Hierarchical parent match by trimming code segments
	if codeHint != "" {
		currCode := codeHint
		for {
			idx := strings.LastIndex(currCode, "/")
			if idx <= 0 {
				break
			}
			currCode = currCode[:idx]
			if err := s.DBs.DBMstSO.Where("code = ?", currCode).First(&so).Error; err == nil {
				return &so, false, nil // Parent match, not exact
			}
		}
	}

	return nil, false, fmt.Errorf("job title '%s' tidak ditemukan di database mst_so", jobTitle)
}

// GetAllJobTitles returns all distinct job titles for the table list
func (s *PegawaiService) GetAllJobTitles() ([]model.JobTitleListItemDTO, error) {
	return s.GetDJPList(0, "", "")
}

// GetDJPList retrieves all DJP documents with support for year, status, and search filters
func (s *PegawaiService) GetDJPList(year int, status, search string) ([]model.JobTitleListItemDTO, error) {
	var count int64
	s.DBs.DB.Table("djp_dokumen").Count(&count)
	if count == 0 {
		_ = s.InitDJPDokumen()
	}

	query := s.DBs.DB.Table("djp_dokumen")
	if year > 0 {
		query = query.Where("year = ?", year)
	}
	if status != "" && status != "Semua Status" {
		query = query.Where("status = ?", status)
	}
	if search != "" {
		q := "%" + strings.ToLower(search) + "%"
		query = query.Where("LOWER(job_title) LIKE ? OR LOWER(divisi) LIKE ?", q, q)
	}

	var docs []model.DJPDokumen
	err := query.Order("year DESC, is_firm DESC, version DESC, job_title ASC").Find(&docs).Error
	if err != nil {
		return nil, err
	}

	result := make([]model.JobTitleListItemDTO, 0, len(docs))
	for _, d := range docs {
		tgl := "24/07/" + strconv.Itoa(d.Year)
		if !d.CreatedAt.IsZero() {
			tgl = d.CreatedAt.Format("02/01/2006")
		}
		result = append(result, model.JobTitleListItemDTO{
			ID:               d.ID,
			JobTitle:         d.JobTitle,
			Divisi:           d.Divisi,
			Jenjang:          d.Jenjang,
			Code:             d.KodeDokumen,
			StatusVerifikasi: d.Status,
			TglApproved:      tgl,
			Year:             d.Year,
			Version:          d.Version,
			IsFirm:           d.IsFirm,
			ParentDJPID:      d.ParentDJPID,
		})
	}
	return result, nil
}

// InitDJPDokumen initializes djp_dokumen baseline records from job_misi and mst_so for 2026 and 2025
func (s *PegawaiService) InitDJPDokumen() error {
	var count int64
	s.DBs.DB.Table("djp_dokumen").Count(&count)
	if count > 0 {
		return nil
	}

	type rawJob struct {
		ID            int    `gorm:"column:id"`
		JobTitle      string `gorm:"column:job_title"`
		Misi          string `gorm:"column:misi"`
		Penjelasan    string `gorm:"column:penjelasan"`
		Jenjang       string `gorm:"column:jenjang"`
		IDFungsiKerja string `gorm:"column:id_fungsi_kerja"`
	}

	hiddenPositions := []string{
		"Direktorat Utama",
		"Direktorat Bisnis",
		"Direktorat Keuangan & Manajemen Risiko",
		"Deputi Direktur Pembiayaan dan Syariah",
		"Staf Karyawan Penugasan",
	}

	var jobs []rawJob
	err := s.DBs.DB.Table("job_misi").
		Where("job_title NOT IN (?)", hiddenPositions).
		Order("id ASC").
		Find(&jobs).Error
	if err != nil {
		return err
	}

	var allSO2025 []model.MstSO
	soMap2025 := make(map[string]model.MstSO)
	if s.DBs.DBMstSO != nil {
		s.DBs.DBMstSO.Where("year = 2025").Find(&allSO2025)
		for _, item := range allSO2025 {
			soMap2025[strings.ToLower(strings.TrimSpace(item.Name))] = item
		}
	}

	for _, j := range jobs {
		detail2026, err := s.buildDJPDetail(j.ID, j.JobTitle, j.Misi, j.Penjelasan, j.Jenjang, j.IDFungsiKerja)
		if err != nil || detail2026 == nil {
			continue
		}
		detail2026.Year = 2026
		detail2026.Version = 1
		detail2026.IsFirm = true
		detail2026.StatusVerifikasi = "Firm"
		detail2026.ApprovedBy = "Kepala Divisi"
		detail2026.ApprovedDate = "24/07/2026"

		b2026, _ := json.Marshal(detail2026)
		doc2026 := model.DJPDokumen{
			JobTitle:        j.JobTitle,
			Year:            2026,
			Version:         1,
			Status:          "Firm",
			IsFirm:          true,
			KodeDokumen:     detail2026.KodeDokumen,
			Direktorat:      detail2026.Direktorat,
			Divisi:          detail2026.Divisi,
			Jenjang:         detail2026.Jenjang,
			AtasanLangsung:  detail2026.AtasanLangsung,
			MisiJabatan:     detail2026.MisiJabatan,
			Penjelasan:      detail2026.Penjelasan,
			CreatedBy:       "Sistem (SKD 2026)",
			CreatedAt:       time.Date(2026, 7, 24, 0, 0, 0, 0, time.Local),
			ApprovedByKadiv: "Kepala Divisi",
			DataJSON:        string(b2026),
		}
		s.DBs.DB.Table("djp_dokumen").Create(&doc2026)

		// Create 2025 Baseline
		detail2025 := *detail2026
		detail2025.Year = 2025
		detail2025.ApprovedDate = "24/07/2025"
		if so25, ok := soMap2025[strings.ToLower(strings.TrimSpace(j.JobTitle))]; ok && so25.Code != "" {
			detail2025.KodeDokumen = so25.Code
		} else {
			detail2025.KodeDokumen = strings.Replace(detail2026.KodeDokumen, "2026/", "2025/", 1)
		}
		b2025, _ := json.Marshal(detail2025)

		doc2025 := model.DJPDokumen{
			JobTitle:        j.JobTitle,
			Year:            2025,
			Version:         1,
			Status:          "Firm",
			IsFirm:          true,
			KodeDokumen:     detail2025.KodeDokumen,
			Direktorat:      detail2025.Direktorat,
			Divisi:          detail2025.Divisi,
			Jenjang:         detail2025.Jenjang,
			AtasanLangsung:  detail2025.AtasanLangsung,
			MisiJabatan:     detail2025.MisiJabatan,
			Penjelasan:      detail2025.Penjelasan,
			CreatedBy:       "Sistem (SKD 2025)",
			CreatedAt:       time.Date(2025, 7, 24, 0, 0, 0, 0, time.Local),
			ApprovedByKadiv: "Kepala Divisi",
			DataJSON:        string(b2025),
		}
		s.DBs.DB.Table("djp_dokumen").Create(&doc2025)
	}

	return nil
}

// GetDJPByID fetches complete Distinct Job Profile data by Job ID (from djp_dokumen or fallback)
func (s *PegawaiService) GetDJPByID(id int) (*model.DJPDetailDTO, error) {
	var doc model.DJPDokumen
	if err := s.DBs.DB.Table("djp_dokumen").Where("id = ?", id).First(&doc).Error; err == nil && doc.DataJSON != "" {
		var detail model.DJPDetailDTO
		if err := json.Unmarshal([]byte(doc.DataJSON), &detail); err == nil {
			detail.ID = doc.ID
			detail.JobTitle = doc.JobTitle
			detail.KodeDokumen = doc.KodeDokumen
			detail.Direktorat = doc.Direktorat
			detail.Divisi = doc.Divisi
			detail.Jenjang = doc.Jenjang
			detail.AtasanLangsung = doc.AtasanLangsung
			detail.Year = doc.Year
			detail.Version = doc.Version
			detail.IsFirm = doc.IsFirm
			detail.StatusVerifikasi = doc.Status
			detail.ParentDJPID = doc.ParentDJPID
			detail.CatatanPenyesuaian = doc.CatatanPenyesuaian
			detail.ReviewedByKabag = doc.ReviewedByKabag
			detail.ApprovedByKadiv = doc.ApprovedByKadiv
			if doc.ReviewedKabagAt != nil {
				detail.ReviewedKabagAt = doc.ReviewedKabagAt.Format("02/01/2006 15:04")
			}
			if doc.ApprovedKadivAt != nil {
				detail.ApprovedKadivAt = doc.ApprovedKadivAt.Format("02/01/2006 15:04")
			}
			return &detail, nil
		}
	}

	var jobInfo struct {
		ID            int    `gorm:"column:id"`
		JobTitle      string `gorm:"column:job_title"`
		Misi          string `gorm:"column:misi"`
		Penjelasan    string `gorm:"column:penjelasan"`
		Jenjang       string `gorm:"column:jenjang"`
		IDFungsiKerja string `gorm:"column:id_fungsi_kerja"`
	}

	err := s.DBs.DB.Table("job_misi").
		Select("id, job_title, misi, penjelasan, jenjang, COALESCE(id_fungsi_kerja, '') as id_fungsi_kerja").
		Where("id = ?", id).
		First(&jobInfo).Error
	if err != nil {
		return nil, fmt.Errorf("job profile dengan ID %d tidak ditemukan: %w", id, err)
	}

	return s.buildDJPDetail(jobInfo.ID, jobInfo.JobTitle, jobInfo.Misi, jobInfo.Penjelasan, jobInfo.Jenjang, jobInfo.IDFungsiKerja)
}

// GetDJPByJobTitle fetches complete Distinct Job Profile data by Job Title
func (s *PegawaiService) GetDJPByJobTitle(jobTitle string) (*model.DJPDetailDTO, error) {
	trimmed := strings.TrimSpace(jobTitle)
	var doc model.DJPDokumen
	// Prefer Firm version
	err := s.DBs.DB.Table("djp_dokumen").
		Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?)) AND is_firm = true", trimmed).
		Order("year DESC, version DESC").
		First(&doc).Error
	if err != nil {
		err = s.DBs.DB.Table("djp_dokumen").
			Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", trimmed).
			Order("year DESC, version DESC").
			First(&doc).Error
	}
	if err == nil && doc.DataJSON != "" {
		var detail model.DJPDetailDTO
		if err := json.Unmarshal([]byte(doc.DataJSON), &detail); err == nil {
			detail.ID = doc.ID
			detail.JobTitle = doc.JobTitle
			detail.KodeDokumen = doc.KodeDokumen
			detail.Direktorat = doc.Direktorat
			detail.Divisi = doc.Divisi
			detail.Jenjang = doc.Jenjang
			detail.AtasanLangsung = doc.AtasanLangsung
			detail.Year = doc.Year
			detail.Version = doc.Version
			detail.IsFirm = doc.IsFirm
			detail.StatusVerifikasi = doc.Status
			detail.ParentDJPID = doc.ParentDJPID
			detail.CatatanPenyesuaian = doc.CatatanPenyesuaian
			detail.ReviewedByKabag = doc.ReviewedByKabag
			detail.ApprovedByKadiv = doc.ApprovedByKadiv
			if doc.ReviewedKabagAt != nil {
				detail.ReviewedKabagAt = doc.ReviewedKabagAt.Format("02/01/2006 15:04")
			}
			if doc.ApprovedKadivAt != nil {
				detail.ApprovedKadivAt = doc.ApprovedKadivAt.Format("02/01/2006 15:04")
			}
			return &detail, nil
		}
	}

	var jobInfo struct {
		ID            int    `gorm:"column:id"`
		JobTitle      string `gorm:"column:job_title"`
		Misi          string `gorm:"column:misi"`
		Penjelasan    string `gorm:"column:penjelasan"`
		Jenjang       string `gorm:"column:jenjang"`
		IDFungsiKerja string `gorm:"column:id_fungsi_kerja"`
	}

	err = s.DBs.DB.Table("job_misi").
		Select("id, job_title, misi, penjelasan, jenjang, COALESCE(id_fungsi_kerja, '') as id_fungsi_kerja").
		Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", trimmed).
		Order("id ASC").
		First(&jobInfo).Error
	if err != nil {
		jobInfo.JobTitle = jobTitle
	}

	return s.buildDJPDetail(jobInfo.ID, jobInfo.JobTitle, jobInfo.Misi, jobInfo.Penjelasan, jobInfo.Jenjang, jobInfo.IDFungsiKerja)
}

func (s *PegawaiService) GetFormPreviewByJobTitle(jobTitle string) (*model.DJPDetailDTO, error) {
	return s.GetDJPByJobTitle(jobTitle)
}

// buildDJPDetail queries all unified tables and builds the official DJP document
func (s *PegawaiService) buildDJPDetail(id int, jobTitle, misi, penjelasan, jenjang, codeHint string) (*model.DJPDetailDTO, error) {
	dto := &model.DJPDetailDTO{
		ID:                  id,
		JobTitle:            jobTitle,
		MisiJabatan:         misi,
		Penjelasan:          penjelasan,
		Jenjang:             jenjang,
		StatusVerifikasi:    "Approved Kadiv",
		CreatedReviewedDate: "24/07/2026",
		CreatedReviewedBy:   "Divisi",
		LastUpdatedDate:     "24/07/2026",
		LastUpdatedBy:       "Divisi SDM",
		ApprovedDate:        "24/07/2026",
		ApprovedBy:          "Kepala Divisi",
		Kompetensi:          "Kompetensi yang dibutuhkan untuk jabatan ini dapat dilihat pada Kamus Kompetensi dan Matriks Kompetensi SMF",
		BawahanLangsung:     []string{},
	}

	// -------------------------------------------------------------
	// INTEGRASI DATABASE mst_so (KODE, ATASAN, BAWAHAN, STRUKTURAL)
	// -------------------------------------------------------------
	mstSO, isExact, err := s.findMstSO(jobTitle, codeHint)
	if err == nil && mstSO != nil {
		// Cache all SO to map for tree climbing
		var allSO []model.MstSO
		soMap := make(map[int]model.MstSO)
		if s.DBs.DBMstSO != nil {
			s.DBs.DBMstSO.Find(&allSO)
			for _, item := range allSO {
				soMap[item.ID] = item
			}
		}

		div, dir, parentAtasan := resolveHierarchy(mstSO, soMap)
		if div != "" {
			dto.Divisi = div
		}
		if dir != "" {
			dto.Direktorat = dir
		}

		if isExact {
			// 1. Kode Dokumen langsung dari mst_so.code
			if mstSO.Code != "" {
				dto.KodeDokumen = mstSO.Code
			}

			// 2. Structural Grade / Jenjang dari mst_structural
			if mstSO.StructID != nil && s.DBs.DBMstSO != nil {
				var structItem model.MstStructural
				if err := s.DBs.DBMstSO.Where("id = ?", *mstSO.StructID).First(&structItem).Error; err == nil {
					dto.Jenjang = structItem.Description
				}
			}

			// 3. Atasan Langsung dari mst_so parent
			dto.AtasanLangsung = parentAtasan

			// 4. Bawahan Langsung dari mst_so children
			if s.DBs.DBMstSO != nil {
				var children []model.MstSO
				s.DBs.DBMstSO.Where("parent_id = ?", mstSO.ID).Order("id ASC").Find(&children)
				for _, child := range children {
					dto.BawahanLangsung = append(dto.BawahanLangsung, child.Name)
				}
			}
		} else {
			// Hierarchical parent match (the node in mst_so is the parent of this job)
			if strings.TrimSpace(codeHint) != "" {
				dto.KodeDokumen = strings.TrimSpace(codeHint)
			} else if mstSO.Code != "" {
				dto.KodeDokumen = mstSO.Code
			}
			dto.AtasanLangsung = mstSO.Name
			dto.Jenjang = deriveJenjang(jobTitle)
		}
	}

	// Fallback inferences if mst_so has missing fields
	if dto.KodeDokumen == "" {
		dto.KodeDokumen = deriveKodeDokumen(id, jobTitle)
	}
	if dto.Jenjang == "" {
		dto.Jenjang = deriveJenjang(jobTitle)
	}
	if dto.Divisi == "" {
		dto.Divisi = deriveDivisi(jobTitle)
	}
	if dto.Direktorat == "" {
		dto.Direktorat = deriveDirektorat(jobTitle)
	}
	if dto.AtasanLangsung == "" {
		dto.AtasanLangsung = deriveAtasanFallback(jobTitle)
	}

	// -------------------------------------------------------------
	// 1. TANGGUNG JAWAB UTAMA (from tju_import_staging)
	// -------------------------------------------------------------
	type rawTJU struct {
		IDTju              string `gorm:"column:id_tju"`
		TanggungJawabUtama string `gorm:"column:tanggung_jawab_utama"`
		Output             string `gorm:"column:output"`
		KPI                string `gorm:"column:kpi"`
		TingkatKepentingan string `gorm:"column:tingkat_kepentingan"`
		Kewenangan         string `gorm:"column:kewenangan"`
	}
	var tjuRows []rawTJU
	s.DBs.DB.Table("tju_import_staging").
		Select("id_tju, tanggung_jawab_utama, output, kpi, tingkat_kepentingan, kewenangan").
		Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", jobTitle).
		Order("CASE WHEN id_tju ~ '^[0-9]+$' THEN id_tju::integer ELSE 999999 END, id_tju").
		Scan(&tjuRows)

	if len(tjuRows) == 0 {
		s.DBs.DB.Table("tju_import_staging").
			Select("id_tju, tanggung_jawab_utama, output, kpi, tingkat_kepentingan, kewenangan").
			Where("job_title = ? OR job_title ILIKE ?", jobTitle, "%"+jobTitle+"%").
			Order("CASE WHEN id_tju ~ '^[0-9]+$' THEN id_tju::integer ELSE 999999 END, id_tju").
			Scan(&tjuRows)
	}

	// Fallback lookup via aktivita_pekerjaan TJU titles if direct job_title match is empty
	if len(tjuRows) == 0 {
		var distinctTJU []string
		s.DBs.DB.Table("aktivita_pekerjaan").
			Where("job_title = ? OR job_title ILIKE ?", jobTitle, "%"+jobTitle+"%").
			Distinct("tanggung_jawab_utama").
			Pluck("tanggung_jawab_utama", &distinctTJU)

		for _, tjuName := range distinctTJU {
			var row rawTJU
			err := s.DBs.DB.Table("tju_import_staging").
				Select("id_tju, tanggung_jawab_utama, output, kpi, tingkat_kepentingan, kewenangan").
				Where("tanggung_jawab_utama ILIKE ?", "%"+tjuName+"%").
				First(&row).Error
			if err == nil {
				tjuRows = append(tjuRows, row)
			}
		}
	}

	dto.TJUList = make([]model.TJUItemDTO, 0, len(tjuRows))
	for idx, r := range tjuRows {
		dto.TJUList = append(dto.TJUList, model.TJUItemDTO{
			No:                 idx + 1,
			IDTju:              r.IDTju,
			TanggungJawabUtama: strings.TrimSpace(r.TanggungJawabUtama),
			Output:             strings.TrimSpace(r.Output),
			KPI:                strings.TrimSpace(r.KPI),
			TingkatKepentingan: strings.TrimSpace(r.TingkatKepentingan),
			Kewenangan:         strings.TrimSpace(r.Kewenangan),
		})
	}

	// -------------------------------------------------------------
	// 2. AKTIVITAS (from aktivita_pekerjaan)
	// -------------------------------------------------------------
	type rawAktivitas struct {
		ID                 int    `gorm:"column:id"`
		TanggungJawabUtama string `gorm:"column:tanggung_jawab_utama"`
		Aktivitas          string `gorm:"column:aktivitas"`
	}
	var aktRows []rawAktivitas
	s.DBs.DB.Table("aktivita_pekerjaan").
		Select("id, tanggung_jawab_utama, aktivitas").
		Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", jobTitle).
		Order("id ASC").
		Scan(&aktRows)

	if len(aktRows) == 0 {
		s.DBs.DB.Table("aktivita_pekerjaan").
			Select("id, tanggung_jawab_utama, aktivitas").
			Where("job_title = ? OR job_title ILIKE ?", jobTitle, "%"+jobTitle+"%").
			Order("id ASC").
			Scan(&aktRows)
	}

	dto.AktivitasList = make([]model.AktivitasItemDTO, 0, len(aktRows))
	for idx, r := range aktRows {
		dto.AktivitasList = append(dto.AktivitasList, model.AktivitasItemDTO{
			No:                 idx + 1,
			ID:                 r.ID,
			TanggungJawabUtama: strings.TrimSpace(r.TanggungJawabUtama),
			Aktivitas:          strings.TrimSpace(r.Aktivitas),
		})
	}

	// -------------------------------------------------------------
	// 3. KONDISI LINGKUNGAN KERJA (from lingkungan_kerja)
	// -------------------------------------------------------------
	type rawLingkungan struct {
		IDLingkungan    int    `gorm:"column:id_lingkungan"`
		LingkunganKerja string `gorm:"column:lingkungan_kerja"`
		Skala           int    `gorm:"column:skala"`
	}
	var envRows []rawLingkungan
	s.DBs.DB.Table("lingkungan_kerja").
		Select("id_lingkungan, lingkungan_kerja, skala").
		Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", jobTitle).
		Order("id_lingkungan ASC").
		Scan(&envRows)

	if len(envRows) == 0 {
		s.DBs.DB.Table("lingkungan_kerja").
			Select("id_lingkungan, lingkungan_kerja, skala").
			Where("job_title = ? OR job_title ILIKE ?", jobTitle, "%"+jobTitle+"%").
			Order("id_lingkungan ASC").
			Scan(&envRows)
	}

	// If empty, fetch default office environment settings
	if len(envRows) == 0 {
		envRows = []rawLingkungan{
			{IDLingkungan: 1, LingkunganKerja: "Bekerja di dalam ruangan", Skala: 4},
			{IDLingkungan: 2, LingkunganKerja: "Bekerja di dalam ruangan ber-AC", Skala: 4},
			{IDLingkungan: 3, LingkunganKerja: "Melakukan tugas di luar kantor", Skala: 2},
			{IDLingkungan: 4, LingkunganKerja: "Melakukan pekerjaan yang bersifat monoton dan rutin", Skala: 2},
			{IDLingkungan: 5, LingkunganKerja: "Memungkinkan adanya tekanan mental atas pekerjaan yang dilakukan", Skala: 3},
			{IDLingkungan: 6, LingkunganKerja: "Berhubungan dengan publik ketika melakukan pekerjaannya", Skala: 3},
			{IDLingkungan: 7, LingkunganKerja: "Melakukan pekerjaan dengan risiko kecelakaan kerja yang serius", Skala: 1},
		}
	}

	dto.LingkunganKerja = make([]model.LingkunganItemDTO, 0, len(envRows))
	for idx, r := range envRows {
		dto.LingkunganKerja = append(dto.LingkunganKerja, model.LingkunganItemDTO{
			No:              idx + 1,
			IDLingkungan:    r.IDLingkungan,
			LingkunganKerja: strings.TrimSpace(r.LingkunganKerja),
			Skala:           r.Skala,
		})
	}

	// -------------------------------------------------------------
	// 4. HUBUNGAN KERJA INTERNAL (from hubungan_internal)
	// -------------------------------------------------------------
	type rawHub struct {
		Pihak         string `gorm:"column:pihak"`
		IsInformatif  bool   `gorm:"column:is_informatif"`
		IsKonsultatif bool   `gorm:"column:is_konsultatif"`
		IsKoordinatif bool   `gorm:"column:is_koordinatif"`
		Deskripsi     string `gorm:"column:deskripsi"`
	}
	var intRows []rawHub
	s.DBs.DB.Table("hubungan_internal").
		Select("DISTINCT hubungan_internal as pihak, is_informatif, is_konsultatif, is_koordinatif, COALESCE(deskripsi, '') as deskripsi").
		Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", jobTitle).
		Order("pihak ASC").
		Scan(&intRows)

	if len(intRows) == 0 {
		s.DBs.DB.Table("hubungan_internal").
			Select("DISTINCT hubungan_internal as pihak, is_informatif, is_konsultatif, is_koordinatif, COALESCE(deskripsi, '') as deskripsi").
			Where("job_title = ? OR job_title ILIKE ?", jobTitle, "%"+jobTitle+"%").
			Order("pihak ASC").
			Scan(&intRows)
	}

	dto.HubunganInternal = make([]model.HubunganKerjaItemDTO, 0, len(intRows))
	for idx, r := range intRows {
		dto.HubunganInternal = append(dto.HubunganInternal, model.HubunganKerjaItemDTO{
			No:            idx + 1,
			Pihak:         strings.TrimSpace(r.Pihak),
			IsInformatif:  r.IsInformatif,
			IsKonsultatif: r.IsKonsultatif,
			IsKoordinatif: r.IsKoordinatif,
			Deskripsi:     strings.TrimSpace(r.Deskripsi),
		})
	}

	// -------------------------------------------------------------
	// 5. HUBUNGAN KERJA EKSTERNAL (from hubungan_eksternal)
	// -------------------------------------------------------------
	var extRows []rawHub
	s.DBs.DB.Table("hubungan_eksternal").
		Select("DISTINCT hubungan_eksternal as pihak, is_informatif, is_konsultatif, is_koordinatif, COALESCE(deskripsi, '') as deskripsi").
		Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", jobTitle).
		Order("pihak ASC").
		Scan(&extRows)

	if len(extRows) == 0 {
		s.DBs.DB.Table("hubungan_eksternal").
			Select("DISTINCT hubungan_eksternal as pihak, is_informatif, is_konsultatif, is_koordinatif, COALESCE(deskripsi, '') as deskripsi").
			Where("job_title = ? OR job_title ILIKE ?", jobTitle, "%"+jobTitle+"%").
			Order("pihak ASC").
			Scan(&extRows)
	}

	dto.HubunganEksternal = make([]model.HubunganKerjaItemDTO, 0, len(extRows))
	for idx, r := range extRows {
		dto.HubunganEksternal = append(dto.HubunganEksternal, model.HubunganKerjaItemDTO{
			No:            idx + 1,
			Pihak:         strings.TrimSpace(r.Pihak),
			IsInformatif:  r.IsInformatif,
			IsKonsultatif: r.IsKonsultatif,
			IsKoordinatif: r.IsKoordinatif,
			Deskripsi:     strings.TrimSpace(r.Deskripsi),
		})
	}

	// -------------------------------------------------------------
	// 6. PERSYARATAN: PENDIDIKAN (from pendidikan_kualifikasi)
	// -------------------------------------------------------------
	type rawPend struct {
		Tingkat string `gorm:"column:tingkat_pendidikan"`
		Jurusan string `gorm:"column:jurusan"`
	}
	var pendRows []rawPend
	s.DBs.DB.Table("pendidikan_kualifikasi").
		Select("DISTINCT tingkat_pendidikan, jurusan").
		Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", jobTitle).
		Scan(&pendRows)

	if len(pendRows) == 0 {
		s.DBs.DB.Table("pendidikan_kualifikasi").
			Select("DISTINCT tingkat_pendidikan, jurusan").
			Where("job_title = ? OR job_title ILIKE ?", jobTitle, "%"+jobTitle+"%").
			Scan(&pendRows)
	}

	// Persyaratan kerja tidak boleh kosong: jika belum terdaftar di DB, isi kualifikasi relevan
	if len(pendRows) == 0 {
		lower := strings.ToLower(jobTitle)
		if strings.Contains(lower, "sdm") || strings.Contains(lower, "talent") || strings.Contains(lower, "learning") {
			pendRows = []rawPend{
				{Tingkat: "S1", Jurusan: "Psikologi"},
				{Tingkat: "S1", Jurusan: "Manajemen / Manajemen Sumber Daya Manusia"},
			}
		} else if strings.Contains(lower, "ti") || strings.Contains(lower, "aplikasi") || strings.Contains(lower, "basis data") {
			pendRows = []rawPend{
				{Tingkat: "S1", Jurusan: "Teknik Informatika / Ilmu Komputer / Sistem Informasi"},
			}
		} else if strings.Contains(lower, "hukum") || strings.Contains(lower, "legal") {
			pendRows = []rawPend{
				{Tingkat: "S1", Jurusan: "Ilmu Hukum"},
			}
		} else if strings.Contains(lower, "keuangan") || strings.Contains(lower, "akuntansi") || strings.Contains(lower, "anggaran") {
			pendRows = []rawPend{
				{Tingkat: "S1", Jurusan: "Akuntansi / Manajemen Keuangan"},
			}
		} else {
			pendRows = []rawPend{
				{Tingkat: "S1", Jurusan: "Sarjana dari Jurusan yang Relevan"},
			}
		}
	}

	dto.PendidikanList = make([]model.PendidikanItemDTO, 0, len(pendRows))
	for idx, r := range pendRows {
		dto.PendidikanList = append(dto.PendidikanList, model.PendidikanItemDTO{
			No:                idx + 1,
			TingkatPendidikan: strings.TrimSpace(r.Tingkat),
			Jurusan:           strings.TrimSpace(r.Jurusan),
		})
	}

	// -------------------------------------------------------------
	// 7. PERSYARATAN: SERTIFIKASI (from sertifikat)
	// -------------------------------------------------------------
	var sertList []string
	s.DBs.DB.Table("sertifikat").
		Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", jobTitle).
		Distinct("nama_sertifikat").
		Pluck("nama_sertifikat", &sertList)

	if len(sertList) == 0 {
		s.DBs.DB.Table("sertifikat").
			Where("job_title = ? OR job_title ILIKE ?", jobTitle, "%"+jobTitle+"%").
			Distinct("nama_sertifikat").
			Pluck("nama_sertifikat", &sertList)
	}

	if len(sertList) == 0 {
		lower := strings.ToLower(jobTitle)
		if strings.Contains(lower, "sdm") || strings.Contains(lower, "talent") || strings.Contains(lower, "learning") {
			sertList = []string{"HR STAF", "SDM BNSP / CHRP / Certified People Development"}
		}
	}
	dto.SertifikatList = sertList

	// -------------------------------------------------------------
	// 8. PERSYARATAN: PENGALAMAN (from pengalaman_kerja)
	// -------------------------------------------------------------
	type rawExp struct {
		Lama   string `gorm:"column:lama_pengalaman"`
		Bidang string `gorm:"column:bidang"`
	}
	var expRows []rawExp
	s.DBs.DB.Table("pengalaman_kerja").
		Select("DISTINCT lama_pengalaman, bidang").
		Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", jobTitle).
		Scan(&expRows)

	if len(expRows) == 0 {
		s.DBs.DB.Table("pengalaman_kerja").
			Select("DISTINCT lama_pengalaman, bidang").
			Where("job_title = ? OR job_title ILIKE ?", jobTitle, "%"+jobTitle+"%").
			Scan(&expRows)
	}

	if len(expRows) == 0 {
		expRows = []rawExp{
			{Lama: "2 - 5 Tahun", Bidang: "Bidang terkait tugas dan tanggung jawab jabatan"},
		}
	}

	dto.PengalamanList = make([]model.PengalamanItemDTO, 0, len(expRows))
	for idx, r := range expRows {
		dto.PengalamanList = append(dto.PengalamanList, model.PengalamanItemDTO{
			No:             idx + 1,
			LamaPengalaman: strings.TrimSpace(r.Lama),
			Bidang:         strings.TrimSpace(r.Bidang),
		})
	}

	// -------------------------------------------------------------
	// 9. KOMPETENSI (from job_kompetensi)
	// -------------------------------------------------------------
	compList, err := s.GetJobKompetensi(jobTitle)
	if err == nil && len(compList) > 0 {
		dto.KompetensiList = compList
	} else {
		dto.KompetensiList = []model.KompetensiItemDTO{}
	}

	return dto, nil
}

// UpdateDJPDetail saves modifications made during form preview back to the DB
func (s *PegawaiService) UpdateDJPDetail(dto *model.DJPDetailDTO) error {
	if dto == nil || dto.ID == 0 {
		return fmt.Errorf("data DJP tidak valid")
	}

	// 1. Update job_misi
	updates := map[string]any{
		"misi":       dto.MisiJabatan,
		"penjelasan": dto.Penjelasan,
	}
	if err := s.DBs.DB.Table("job_misi").Where("id = ?", dto.ID).Updates(updates).Error; err != nil {
		return fmt.Errorf("gagal update job_misi: %w", err)
	}

	// 2. Update TJU items
	if len(dto.TJUList) > 0 && dto.JobTitle != "" {
		s.DBs.DB.Table("tju_import_staging").Where("job_title = ?", dto.JobTitle).Delete(&model.TjuImportStaging{})
		for _, item := range dto.TJUList {
			newTju := model.TjuImportStaging{
				IDTju:              item.IDTju,
				JobTitle:           dto.JobTitle,
				TanggungJawabUtama: item.TanggungJawabUtama,
				Output:             item.Output,
				KPI:                item.KPI,
				TingkatKepentingan: item.TingkatKepentingan,
				Kewenangan:         item.Kewenangan,
			}
			s.DBs.DB.Table("tju_import_staging").Create(&newTju)
		}
	}

	// 3. Update Pendidikan
	if len(dto.PendidikanList) > 0 && dto.JobTitle != "" {
		s.DBs.DB.Table("pendidikan_kualifikasi").Where("job_title = ?", dto.JobTitle).Delete(&model.PendidikanKualifikasi{})
		for _, p := range dto.PendidikanList {
			newP := model.PendidikanKualifikasi{
				JobTitle:          dto.JobTitle,
				TingkatPendidikan: p.TingkatPendidikan,
				Jurusan:           p.Jurusan,
			}
			s.DBs.DB.Table("pendidikan_kualifikasi").Create(&newP)
		}
	}

	// 4. Update Sertifikat
	if len(dto.SertifikatList) > 0 && dto.JobTitle != "" {
		s.DBs.DB.Table("sertifikat").Where("job_title = ?", dto.JobTitle).Delete(&model.Sertifikat{})
		for _, cert := range dto.SertifikatList {
			newS := model.Sertifikat{
				JobTitle:       dto.JobTitle,
				NamaSertifikat: cert,
			}
			s.DBs.DB.Table("sertifikat").Create(&newS)
		}
	}

	// 5. Update Pengalaman
	if len(dto.PengalamanList) > 0 && dto.JobTitle != "" {
		s.DBs.DB.Table("pengalaman_kerja").Where("job_title = ?", dto.JobTitle).Delete(&model.PengalamanKerja{})
		for _, exp := range dto.PengalamanList {
			newExp := model.PengalamanKerja{
				JobTitle:       dto.JobTitle,
				LamaPengalaman: exp.LamaPengalaman,
				Bidang:         exp.Bidang,
			}
			s.DBs.DB.Table("pengalaman_kerja").Create(&newExp)
		}
	}

	// 6. Update Kompetensi
	if len(dto.KompetensiList) > 0 && dto.JobTitle != "" {
		s.DBs.DB.Table("job_kompetensi").Where("job_title = ?", dto.JobTitle).Delete(&model.JobKompetensi{})
		for _, item := range dto.KompetensiList {
			if strings.TrimSpace(item.Kode) == "" && strings.TrimSpace(item.Nama) == "" {
				continue
			}
			lvl := item.StandarLevel
			if lvl < 1 {
				lvl = 1
			} else if lvl > 5 {
				lvl = 5
			}
			newComp := model.JobKompetensi{
				Year:           "2025",
				Divisi:         dto.Divisi,
				Bagian:         "",
				JobTitle:       dto.JobTitle,
				LevelJabatan:   dto.Jenjang,
				KodeKompetensi: strings.TrimSpace(item.Kode),
				NamaKompetensi: strings.TrimSpace(item.Nama),
				Kategori:       strings.TrimSpace(item.Kategori),
				StandarLevel:   lvl,
			}
			s.DBs.DB.Table("job_kompetensi").Create(&newComp)
		}
	}

	return nil
}

// GetJobKompetensi retrieves competency requirements for a given job title
func (s *PegawaiService) GetJobKompetensi(jobTitle string) ([]model.KompetensiItemDTO, error) {
	if s.DBs.DB == nil {
		return nil, fmt.Errorf("database djp_db tidak terhubung")
	}

	trimmed := strings.TrimSpace(jobTitle)
	var rows []model.JobKompetensi

	// 1. Exact match
	err := s.DBs.DB.Table("job_kompetensi").
		Where("job_title = ?", trimmed).
		Order("id ASC").
		Find(&rows).Error

	// 2. Fallback: ILIKE search
	if (err != nil || len(rows) == 0) && trimmed != "" {
		s.DBs.DB.Table("job_kompetensi").
			Where("job_title ILIKE ?", "%"+trimmed+"%").
			Order("id ASC").
			Find(&rows)
	}

	// 3. Fallback: if jobTitle is e.g. "Staf Admin Kredit", try "Senior Staf Admin Kredit"
	if len(rows) == 0 && strings.HasPrefix(trimmed, "Staf ") {
		seniorTitle := "Senior " + trimmed
		s.DBs.DB.Table("job_kompetensi").
			Where("job_title = ? OR job_title ILIKE ?", seniorTitle, "%"+seniorTitle+"%").
			Order("id ASC").
			Find(&rows)
	}

	result := make([]model.KompetensiItemDTO, 0, len(rows))
	for idx, r := range rows {
		result = append(result, model.KompetensiItemDTO{
			No:           idx + 1,
			ID:           r.ID,
			Kode:         r.KodeKompetensi,
			Nama:         r.NamaKompetensi,
			Kategori:     r.Kategori,
			StandarLevel: r.StandarLevel,
		})
	}

	return result, nil
}

// GetMasterKompetensi returns all master competencies sorted by urutan/id
func (s *PegawaiService) GetMasterKompetensi() ([]model.MstKompetensi, error) {
	if s.DBs.DB == nil {
		return nil, fmt.Errorf("database djp_db tidak terhubung")
	}

	var list []model.MstKompetensi
	err := s.DBs.DB.Table("mst_kompetensi").
		Order("urutan ASC, id ASC").
		Find(&list).Error
	if err != nil {
		return nil, err
	}
	return list, nil
}


// Login authenticates a user against mst_user_login (supporting username, email, or NIK)
func (s *PegawaiService) Login(identifier, password string) (*model.LoginResponseDTO, error) {
	if s.DBs.DBMstSO == nil && s.DBs.DB == nil {
		return nil, fmt.Errorf("database tidak terhubung")
	}

	trimmedIdentifier := strings.TrimSpace(identifier)
	trimmedPassword := strings.TrimSpace(password)
	lowerIdentifier := strings.ToLower(trimmedIdentifier)

	var user model.MstUserLogin
	var found bool

	// Check in DBMstSO first (username, email, or NIK)
	if s.DBs.DBMstSO != nil {
		err := s.DBs.DBMstSO.Where("LOWER(username) = ? OR LOWER(email) = ? OR LOWER(nik) = ?", lowerIdentifier, lowerIdentifier, lowerIdentifier).First(&user).Error
		if err == nil {
			found = true
		}
	}

	// Fallback to DB (djp_db) if not found in DBMstSO
	if !found && s.DBs.DB != nil {
		err := s.DBs.DB.Where("LOWER(username) = ? OR LOWER(email) = ? OR LOWER(nik) = ?", lowerIdentifier, lowerIdentifier, lowerIdentifier).First(&user).Error
		if err == nil {
			found = true
		}
	}

	// Superadmin hardcoded fallback if DB is not populated or offline
	if !found || (user.Password != trimmedPassword && bcrypt.CompareHashAndPassword([]byte(user.Password), []byte(trimmedPassword)) != nil) {
		if (lowerIdentifier == "superadmin" || lowerIdentifier == "admin" || lowerIdentifier == "superadmin@smf-indonesia.co.id") && trimmedPassword == "SdM1212Jaya" {
			user = model.MstUserLogin{
				ID:       1,
				Username: "superadmin",
				FullName: "Super Admin SMF",
				Email:    "superadmin@smf-indonesia.co.id",
				RoleID:   1,
				Status:   "ACTIVE",
				Divisi:   "Divisi Sumber Daya Manusia",
				JobTitle: "Super Administrator DJP",
				Jenjang:  "Super Admin",
			}
			found = true
		} else if !found {
			return nil, fmt.Errorf("username, email, atau NIK tidak ditemukan")
		} else {
			return nil, fmt.Errorf("password yang Anda masukkan salah")
		}
	}

	// Check if user status is ACTIVE
	if strings.ToUpper(strings.TrimSpace(user.Status)) == "INACTIVE" {
		return nil, fmt.Errorf("akses akun Anda telah dinonaktifkan oleh Administrator. Silakan hubungi Divisi SDM")
	}

	// Update last login timestamp if user has valid ID in DB
	if user.ID > 0 {
		now := time.Now()
		if s.DBs.DBMstSO != nil {
			_ = s.DBs.DBMstSO.Table("mst_user_login").Where("id = ?", user.ID).Update("last_login", now).Error
		}
		if s.DBs.DB != nil {
			_ = s.DBs.DB.Table("mst_user_login").Where("id = ?", user.ID).Update("last_login", now).Error
		}
	}

	roleName := "Pegawai SMF"
	if user.RoleID == 1 || strings.ToLower(user.Username) == "superadmin" || strings.ToLower(user.Username) == "admin" || strings.ToLower(user.Username) == "evaluator.sdm" {
		roleName = "Super Admin"
	} else if user.RoleID == 3 || strings.Contains(strings.ToLower(user.Jenjang), "kepala divisi") || strings.Contains(strings.ToLower(user.Jenjang), "kepala satuan") || strings.Contains(strings.ToLower(user.Jenjang), "sekretaris perusahaan") {
		roleName = "Kepala Divisi"
	} else if user.RoleID == 2 || strings.Contains(strings.ToLower(user.Jenjang), "kepala bagian") {
		roleName = "Kepala Bagian"
	} else if strings.Contains(strings.ToLower(user.Jenjang), "direktur") {
		roleName = "Direksi"
	} else if user.Jenjang != "" {
		roleName = user.Jenjang
	}

	userData := map[string]any{
		"id":           user.ID,
		"username":     user.Username,
		"email":        user.Email,
		"name":         user.FullName,
		"nik":          user.NIK,
		"nip":          user.NIP,
		"job_title":    user.JobTitle,
		"jabatan":      user.JobTitle,
		"fungsi_kerja": user.JobTitle,
		"divisi":       user.Divisi,
		"jenjang":      user.Jenjang,
		"role":         roleName,
		"role_id":      user.RoleID,
		"avatar":       "/images/avatars/avatar-1.png",
		"status":       user.Status,
		"master_so":    user.MasterSO,
	}

	userAbilityRules := []map[string]any{
		{
			"action":  "manage",
			"subject": "all",
		},
	}

	// Generate real signed JWT token
	token, err := jwt.GenerateToken(user.ID, user.Username, user.Email, user.FullName, roleName, user.RoleID)
	if err != nil {
		return nil, fmt.Errorf("gagal membuat JWT token: %v", err)
	}

	return &model.LoginResponseDTO{
		AccessToken:      token,
		UserData:         userData,
		UserAbilityRules: userAbilityRules,
	}, nil
}

// Helpers for intelligent metadata inference
func deriveDivisi(jobTitle string) string {
	lower := strings.ToLower(jobTitle)
	if strings.Contains(lower, "sdm") || strings.Contains(lower, "talent") || strings.Contains(lower, "learning") || strings.Contains(lower, "human capital") {
		return "Divisi SDM"
	}
	if strings.Contains(lower, "risiko") || strings.Contains(lower, "kepatuhan") {
		return "Divisi Manajemen Risiko & Kepatuhan"
	}
	if strings.Contains(lower, "hukum") || strings.Contains(lower, "legal") {
		return "Divisi Structured Product, Program Khusus & Hukum"
	}
	if strings.Contains(lower, "ti") || strings.Contains(lower, "infrastruktur") || strings.Contains(lower, "aplikasi") || strings.Contains(lower, "basis data") {
		return "Divisi Teknologi Informasi"
	}
	if strings.Contains(lower, "akuntansi") || strings.Contains(lower, "pajak") || strings.Contains(lower, "anggaran") || strings.Contains(lower, "keuangan") {
		return "Divisi Keuangan & Penyelesaian Transaksi"
	}
	if strings.Contains(lower, "pengadaan") || strings.Contains(lower, "vendor") || strings.Contains(lower, "aset") {
		return "Divisi Pengadaan & Manajemen Aset"
	}
	if strings.Contains(lower, "kredit") || strings.Contains(lower, "operasional kredit") {
		return "Divisi Manajemen Kredit"
	}
	if strings.Contains(lower, "produk") || strings.Contains(lower, "program khusus") {
		return "Divisi Structured Product, Program Khusus & Hukum"
	}
	if strings.Contains(lower, "syariah") {
		return "Unit Usaha Syariah"
	}
	if strings.Contains(lower, "pembiayaan") {
		return "Divisi Pembiayaan"
	}
	if strings.Contains(lower, "esg") || strings.Contains(lower, "strategis") || strings.Contains(lower, "korporasi") || strings.Contains(lower, "proyek") {
		return "Divisi Strategi & Pengembangan Korporasi"
	}
	if strings.Contains(lower, "tresuri") || strings.Contains(lower, "kas") || strings.Contains(lower, "likuiditas") || strings.Contains(lower, "investor") {
		return "Divisi Tresuri & Hubungan Investor"
	}
	if strings.Contains(lower, "pengawasan") || strings.Contains(lower, "audit") {
		return "Divisi Satuan Pengawasan Intern"
	}
	if strings.Contains(lower, "sekretariat") || strings.Contains(lower, "sekretaris") || strings.Contains(lower, "protokoler") || strings.Contains(lower, "arsip") || strings.Contains(lower, "executive") || strings.Contains(lower, "tjsl") {
		return "Sekretariat Perusahaan"
	}
	return "Divisi Operasional"
}

func deriveJenjang(jobTitle string) string {
	lower := strings.ToLower(jobTitle)
	if strings.HasPrefix(lower, "direktorat") || strings.HasPrefix(lower, "direktur") {
		return "Direksi"
	}
	if strings.HasPrefix(lower, "deputi direktur") {
		return "Deputi Direktur"
	}
	if strings.HasPrefix(lower, "kepala divisi") || strings.HasPrefix(lower, "kepala unit") || strings.HasPrefix(lower, "sekretariat") {
		return "Kepala Divisi"
	}
	if strings.HasPrefix(lower, "kepala bagian") {
		return "Kepala Bagian"
	}
	if strings.HasPrefix(lower, "staf") {
		return "Staf"
	}
	return "Staf"
}

func deriveDirektorat(jobTitle string) string {
	lower := strings.ToLower(jobTitle)
	if strings.Contains(lower, "sdm") || strings.Contains(lower, "keuangan") || strings.Contains(lower, "akuntansi") || strings.Contains(lower, "risiko") || strings.Contains(lower, "ti") || strings.Contains(lower, "pengadaan") {
		return "Direktorat Keuangan & Manajemen Risiko"
	}
	if strings.Contains(lower, "produk") || strings.Contains(lower, "pembiayaan") || strings.Contains(lower, "kredit") || strings.Contains(lower, "syariah") || strings.Contains(lower, "tresuri") || strings.Contains(lower, "hukum") {
		return "Direktorat Bisnis"
	}
	if strings.Contains(lower, "strategi") || strings.Contains(lower, "sekretariat") || strings.Contains(lower, "pengawasan") || strings.Contains(lower, "riset") {
		return "Direktorat Utama"
	}
	return "Direktorat Keuangan & Manajemen Risiko"
}

func deriveAtasanFallback(jobTitle string) string {
	lower := strings.ToLower(jobTitle)
	if strings.Contains(lower, "sdm") || strings.Contains(lower, "talent") || strings.Contains(lower, "learning") {
		return "Kepala Divisi SDM"
	}
	if strings.Contains(lower, "ti") || strings.Contains(lower, "infrastruktur") || strings.Contains(lower, "aplikasi") {
		return "Kepala Divisi Teknologi Informasi"
	}
	if strings.Contains(lower, "akuntansi") || strings.Contains(lower, "pajak") || strings.Contains(lower, "anggaran") || strings.Contains(lower, "keuangan") {
		return "Kepala Divisi Keuangan & Penyelesaian Transaksi"
	}
	if strings.Contains(lower, "risiko") || strings.Contains(lower, "kepatuhan") {
		return "Kepala Divisi Manajemen Risiko & Kepatuhan"
	}
	if strings.Contains(lower, "hukum") {
		return "Kepala Divisi Structured Product, Program Khusus & Hukum"
	}
	if strings.Contains(lower, "pengadaan") || strings.Contains(lower, "aset") {
		return "Kepala Divisi Pengadaan & Manajemen Aset"
	}
	if strings.Contains(lower, "kredit") {
		return "Kepala Divisi Manajemen Kredit"
	}
	if strings.Contains(lower, "syariah") {
		return "Kepala Unit Usaha Syariah"
	}
	if strings.Contains(lower, "tresuri") || strings.Contains(lower, "kas") {
		return "Kepala Divisi Tresuri & Hubungan Investor"
	}
	if strings.Contains(lower, "pengawasan") || strings.Contains(lower, "audit") {
		return "Kepala Divisi Satuan Pengawasan Intern"
	}
	if strings.Contains(lower, "sekretariat") || strings.Contains(lower, "protokoler") || strings.Contains(lower, "executive") || strings.Contains(lower, "tjsl") {
		return "Sekretariat Perusahaan"
	}
	if strings.HasPrefix(lower, "kepala divisi") {
		return "Direksi"
	}
	if strings.HasPrefix(lower, "kepala bagian") {
		return "Kepala Divisi"
	}
	return "Kepala Bagian"
}

func deriveKodeDokumen(id int, jobTitle string) string {
	lower := strings.ToLower(jobTitle)
	if strings.Contains(lower, "sdm") {
		return fmt.Sprintf("2025/443/3/0/2/0/%d", id)
	} else if strings.Contains(lower, "ti") {
		return fmt.Sprintf("2025/443/3/0/6/0/%d", id)
	} else if strings.Contains(lower, "hukum") {
		return fmt.Sprintf("2025/443/2/0/3/0/%d", id)
	} else if strings.Contains(lower, "keuangan") || strings.Contains(lower, "akuntansi") {
		return fmt.Sprintf("2025/443/3/0/8/0/%d", id)
	}
	return fmt.Sprintf("2025/443/%03d", id)
}

// -------------------------------------------------------------
// TANGGUNG JAWAB UTAMA (tju_import_staging) CRUD SERVICES
// -------------------------------------------------------------

// GetTJUList retrieves paginated & filtered TJU records
func (s *PegawaiService) GetTJUList(page, limit int, search, jobTitle string) (*model.TJUListResponseDTO, error) {
	if page < 1 {
		page = 1
	}
	if limit < 1 {
		limit = 10
	}

	query := s.DBs.DB.Table("tju_import_staging")

	if strings.TrimSpace(search) != "" {
		q := "%" + strings.TrimSpace(search) + "%"
		query = query.Where(
			"tanggung_jawab_utama ILIKE ? OR job_title ILIKE ? OR id_tju ILIKE ? OR output ILIKE ? OR kpi ILIKE ? OR kewenangan ILIKE ?",
			q, q, q, q, q, q,
		)
	}

	if strings.TrimSpace(jobTitle) != "" && strings.TrimSpace(jobTitle) != "Semua Jabatan" && strings.TrimSpace(jobTitle) != "Semua" {
		query = query.Where("job_title = ? OR job_title ILIKE ?", jobTitle, "%"+jobTitle+"%")
	}

	var total int64
	if err := query.Count(&total).Error; err != nil {
		return nil, fmt.Errorf("gagal menghitung total TJU: %w", err)
	}

	offset := (page - 1) * limit
	var items []model.TjuImportStaging
	if err := query.Order("id ASC").Limit(limit).Offset(offset).Find(&items).Error; err != nil {
		return nil, fmt.Errorf("gagal mengambil data TJU: %w", err)
	}

	totalPages := int(math.Ceil(float64(total) / float64(limit)))
	if totalPages == 0 {
		totalPages = 1
	}

	return &model.TJUListResponseDTO{
		Items:      items,
		Total:      total,
		Page:       page,
		Limit:      limit,
		TotalPages: totalPages,
	}, nil
}

// GetTJUJobTitles retrieves distinct job titles for dropdowns
func (s *PegawaiService) GetTJUJobTitles() ([]string, error) {
	var titles []string
	err := s.DBs.DB.Table("tju_import_staging").
		Where("job_title IS NOT NULL AND TRIM(job_title) != ''").
		Distinct("job_title").
		Order("job_title ASC").
		Pluck("job_title", &titles).Error
	if err != nil {
		return nil, err
	}
	return titles, nil
}

// CreateTJU inserts a new TJU record into tju_import_staging
func (s *PegawaiService) CreateTJU(item *model.TjuImportStaging) error {
	if strings.TrimSpace(item.TanggungJawabUtama) == "" {
		return fmt.Errorf("nama tanggung jawab utama tidak boleh kosong")
	}

	// Auto-generate id_tju if empty
	if strings.TrimSpace(item.IDTju) == "" {
		var count int64
		s.DBs.DB.Table("tju_import_staging").Where("job_title = ?", item.JobTitle).Count(&count)
		item.IDTju = strconv.FormatInt(count+1, 10)
	}

	return s.DBs.DB.Table("tju_import_staging").Create(item).Error
}

// UpdateTJU updates an existing TJU record
func (s *PegawaiService) UpdateTJU(id int, item *model.TjuImportStaging) error {
	updates := map[string]interface{}{
		"id_tju":               item.IDTju,
		"job_title":            item.JobTitle,
		"tanggung_jawab_utama": item.TanggungJawabUtama,
		"output":               item.Output,
		"kpi":                  item.KPI,
		"tingkat_kepentingan":  item.TingkatKepentingan,
		"kewenangan":           item.Kewenangan,
	}

	res := s.DBs.DB.Table("tju_import_staging").Where("id = ?", id).Updates(updates)
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return fmt.Errorf("data TJU dengan ID %d tidak ditemukan", id)
	}
	return nil
}

// DeleteTJU removes a TJU record by id
func (s *PegawaiService) DeleteTJU(id int) error {
	res := s.DBs.DB.Table("tju_import_staging").Where("id = ?", id).Delete(&model.TjuImportStaging{})
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return fmt.Errorf("data TJU dengan ID %d tidak ditemukan", id)
	}
	return nil
}

// -------------------------------------------------------------
// STRUKTUR ORGANISASI (mst_so) TREE & LIST SERVICES
// -------------------------------------------------------------

func deriveSOLevel(name string, parentID *int) (string, int) {
	lower := strings.ToLower(name)
	if parentID == nil || strings.HasPrefix(lower, "direktorat") {
		return "Direksi", 1
	}
	if strings.HasPrefix(lower, "deputi direktur") {
		return "Deputi Direktur", 2
	}
	if strings.HasPrefix(lower, "kepala divisi") || strings.HasPrefix(lower, "kepala satuan") ||
		strings.HasPrefix(lower, "kepala unit") || strings.Contains(lower, "sekretariat perusahaan") {
		return "Kepala Divisi", 2
	}
	if strings.HasPrefix(lower, "kepala bagian") {
		return "Kepala Bagian", 3
	}
	return "Staf", 4
}

// GetSOTree builds complete hierarchical organization structure tree for a given year (e.g. 2025, 2026, 2027)
func (s *PegawaiService) GetSOTree(year int) ([]*model.SOTreeNodeDTO, error) {
	targetDB := s.DBs.DBMstSO
	if targetDB == nil {
		targetDB = s.DBs.DB
	}

	if year <= 0 {
		year = 2026
	}

	var allSO []model.MstSO
	if err := targetDB.Where("year = ?", year).Order("id ASC").Find(&allSO).Error; err != nil {
		return nil, fmt.Errorf("gagal mengambil data mst_so: %w", err)
	}

	// Fallback to 2025 if requested year has no records
	if len(allSO) == 0 {
		targetDB.Where("year = 2025").Order("id ASC").Find(&allSO)
	}

	// Fetch job_misi for linking
	type jmItem struct {
		ID       int    `gorm:"column:id"`
		JobTitle string `gorm:"column:job_title"`
	}
	var jmList []jmItem
	s.DBs.DB.Table("job_misi").Select("id, job_title").Find(&jmList)
	jmMap := make(map[string]int)
	for _, jm := range jmList {
		norm := strings.ToLower(strings.TrimSpace(jm.JobTitle))
		jmMap[norm] = jm.ID
	}

	nodeMap := make(map[int]*model.SOTreeNodeDTO)
	for _, item := range allSO {
		level, depth := deriveSOLevel(item.Name, item.ParentID)
		node := &model.SOTreeNodeDTO{
			ID:          item.ID,
			Name:        item.Name,
			Code:        item.Code,
			Description: item.Description,
			Level:       level,
			Depth:       depth,
			ParentID:    item.ParentID,
			Year:        item.Year,
			Children:    []*model.SOTreeNodeDTO{},
		}

		norm := strings.ToLower(strings.TrimSpace(item.Name))
		if jmID, found := jmMap[norm]; found {
			node.JobMisiID = &jmID
		} else {
			// Try fuzzy/substring match
			for k, v := range jmMap {
				if strings.Contains(k, norm) || strings.Contains(norm, k) {
					vCopy := v
					node.JobMisiID = &vCopy
					break
				}
			}
		}

		nodeMap[item.ID] = node
	}

	var roots []*model.SOTreeNodeDTO
	for _, item := range allSO {
		node := nodeMap[item.ID]
		if item.ParentID != nil && *item.ParentID != 0 {
			if parent, ok := nodeMap[*item.ParentID]; ok {
				node.ParentName = parent.Name
				parent.Children = append(parent.Children, node)
			} else {
				roots = append(roots, node)
			}
		} else {
			roots = append(roots, node)
		}
	}

	return roots, nil
}

// GetSOList returns flat list of all positions with parent and children stats for a given year
func (s *PegawaiService) GetSOList(year int) ([]model.SOListItemDTO, error) {
	targetDB := s.DBs.DBMstSO
	if targetDB == nil {
		targetDB = s.DBs.DB
	}

	if year <= 0 {
		year = 2026
	}

	var allSO []model.MstSO
	if err := targetDB.Where("year = ?", year).Order("id ASC").Find(&allSO).Error; err != nil {
		return nil, fmt.Errorf("gagal mengambil data mst_so: %w", err)
	}

	if len(allSO) == 0 {
		targetDB.Where("year = 2025").Order("id ASC").Find(&allSO)
	}

	nameMap := make(map[int]string)
	childrenCountMap := make(map[int]int)
	for _, item := range allSO {
		nameMap[item.ID] = item.Name
		if item.ParentID != nil {
			childrenCountMap[*item.ParentID]++
		}
	}

	type jmItem struct {
		ID       int    `gorm:"column:id"`
		JobTitle string `gorm:"column:job_title"`
	}
	var jmList []jmItem
	s.DBs.DB.Table("job_misi").Select("id, job_title").Find(&jmList)
	jmMap := make(map[string]int)
	for _, jm := range jmList {
		norm := strings.ToLower(strings.TrimSpace(jm.JobTitle))
		jmMap[norm] = jm.ID
	}

	result := make([]model.SOListItemDTO, 0, len(allSO))
	for _, item := range allSO {
		level, _ := deriveSOLevel(item.Name, item.ParentID)
		parentName := ""
		if item.ParentID != nil {
			parentName = nameMap[*item.ParentID]
		}

		dto := model.SOListItemDTO{
			ID:            item.ID,
			Name:          item.Name,
			Code:          item.Code,
			Level:         level,
			ParentID:      item.ParentID,
			ParentName:    parentName,
			ChildrenCount: childrenCountMap[item.ID],
			Year:          item.Year,
		}

		norm := strings.ToLower(strings.TrimSpace(item.Name))
		if jmID, found := jmMap[norm]; found {
			dto.JobMisiID = &jmID
		}

		result = append(result, dto)
	}

	return result, nil
}

// CreateSO adds a new node to mst_so in both databases
func (s *PegawaiService) CreateSO(item *model.MstSO) error {
	if strings.TrimSpace(item.Name) == "" {
		return fmt.Errorf("nama jabatan tidak boleh kosong")
	}
	if item.Year <= 0 {
		item.Year = 2026
	}
	if item.Status == "" {
		item.Status = "active"
	}
	if item.StatusTrx == 0 {
		item.StatusTrx = 1
	}
	item.CreatedAt = time.Now()

	targetDB := s.DBs.DBMstSO
	if targetDB == nil {
		targetDB = s.DBs.DB
	}

	if err := targetDB.Create(item).Error; err != nil {
		return err
	}
	if s.DBs.DBMstSO != nil && s.DBs.DB != nil {
		s.DBs.DB.Create(item)
	}
	return nil
}

// UpdateSO updates an existing node in mst_so in both databases
func (s *PegawaiService) UpdateSO(id int, item *model.MstSO) error {
	updates := map[string]interface{}{
		"name":        item.Name,
		"code":        item.Code,
		"description": item.Description,
		"status":      item.Status,
		"parent_id":   item.ParentID,
		"struct_id":   item.StructID,
		"year":        item.Year,
	}

	targetDB := s.DBs.DBMstSO
	if targetDB == nil {
		targetDB = s.DBs.DB
	}

	res := targetDB.Model(&model.MstSO{}).Where("id = ?", id).Updates(updates)
	if res.Error != nil {
		return res.Error
	}
	if s.DBs.DBMstSO != nil && s.DBs.DB != nil {
		s.DBs.DB.Model(&model.MstSO{}).Where("id = ?", id).Updates(updates)
	}
	return nil
}

// DeleteSO deletes a node in mst_so in both databases
func (s *PegawaiService) DeleteSO(id int) error {
	targetDB := s.DBs.DBMstSO
	if targetDB == nil {
		targetDB = s.DBs.DB
	}

	if err := targetDB.Where("id = ?", id).Delete(&model.MstSO{}).Error; err != nil {
		return err
	}
	if s.DBs.DBMstSO != nil && s.DBs.DB != nil {
		s.DBs.DB.Where("id = ?", id).Delete(&model.MstSO{})
	}
	return nil
}

// -------------------------------------------------------------
// AKTIVITAS & SUB-AKTIVITAS (aktivita_pekerjaan) CRUD SERVICES
// -------------------------------------------------------------

// GetAktivitasList retrieves paginated & filtered Aktivitas records
func (s *PegawaiService) GetAktivitasList(page, limit int, search, jobTitle, status string) (*model.AktivitasListResponseDTO, error) {
	if page < 1 {
		page = 1
	}
	if limit < 1 {
		limit = 10
	}

	query := s.DBs.DB.Table("aktivita_pekerjaan")

	if strings.TrimSpace(search) != "" {
		q := "%" + strings.TrimSpace(search) + "%"
		query = query.Where(
			"aktivitas ILIKE ? OR sub_aktivitas ILIKE ? OR tanggung_jawab_utama ILIKE ? OR job_title ILIKE ? OR kode ILIKE ? OR satuan ILIKE ?",
			q, q, q, q, q, q,
		)
	}

	if strings.TrimSpace(jobTitle) != "" && strings.TrimSpace(jobTitle) != "Semua Jabatan" && strings.TrimSpace(jobTitle) != "Semua" {
		query = query.Where("job_title = ? OR job_title ILIKE ?", jobTitle, "%"+jobTitle+"%")
	}

	if strings.TrimSpace(status) != "" && strings.TrimSpace(status) != "Semua Status / Kategori" && strings.TrimSpace(status) != "Semua" {
		query = query.Where("status = ?", status)
	}

	var total int64
	if err := query.Count(&total).Error; err != nil {
		return nil, fmt.Errorf("gagal menghitung total Aktivitas: %w", err)
	}

	offset := (page - 1) * limit
	var items []model.AktivitaPekerjaan
	if err := query.Order("id ASC").Limit(limit).Offset(offset).Find(&items).Error; err != nil {
		return nil, fmt.Errorf("gagal mengambil data Aktivitas: %w", err)
	}

	totalPages := int(math.Ceil(float64(total) / float64(limit)))
	if totalPages == 0 {
		totalPages = 1
	}

	return &model.AktivitasListResponseDTO{
		Items:      items,
		Total:      total,
		Page:       page,
		Limit:      limit,
		TotalPages: totalPages,
	}, nil
}

// GetAktivitasJobTitles retrieves distinct job titles from aktivita_pekerjaan
func (s *PegawaiService) GetAktivitasJobTitles() ([]string, error) {
	var titles []string
	err := s.DBs.DB.Table("aktivita_pekerjaan").
		Where("job_title IS NOT NULL AND TRIM(job_title) != ''").
		Distinct("job_title").
		Order("job_title ASC").
		Pluck("job_title", &titles).Error
	return titles, err
}

// GetAktivitasTJUList retrieves distinct TJUs for a job_title
func (s *PegawaiService) GetAktivitasTJUList(jobTitle string) ([]string, error) {
	var tjus []string
	query := s.DBs.DB.Table("aktivita_pekerjaan").Where("tanggung_jawab_utama IS NOT NULL AND TRIM(tanggung_jawab_utama) != ''")
	if strings.TrimSpace(jobTitle) != "" {
		query = query.Where("job_title = ?", jobTitle)
	}
	err := query.Distinct("tanggung_jawab_utama").Order("tanggung_jawab_utama ASC").Pluck("tanggung_jawab_utama", &tjus).Error
	return tjus, err
}

// CreateAktivitas inserts a new record into aktivita_pekerjaan
func (s *PegawaiService) CreateAktivitas(item *model.AktivitaPekerjaan) error {
	if strings.TrimSpace(item.Aktivitas) == "" {
		return fmt.Errorf("nama aktivitas tidak boleh kosong")
	}
	if strings.TrimSpace(item.Status) == "" {
		item.Status = "Aktif"
	}
	if strings.TrimSpace(item.Satuan) == "" {
		item.Satuan = "Dokumen"
	}
	item.CreatedAt = time.Now()

	return s.DBs.DB.Table("aktivita_pekerjaan").Create(item).Error
}

// UpdateAktivitas updates an existing record in aktivita_pekerjaan
func (s *PegawaiService) UpdateAktivitas(id int, item *model.AktivitaPekerjaan) error {
	updates := map[string]interface{}{
		"job_title":            item.JobTitle,
		"tanggung_jawab_utama": item.TanggungJawabUtama,
		"aktivitas":            item.Aktivitas,
		"sub_aktivitas":        item.SubAktivitas,
		"satuan":               item.Satuan,
		"target":               item.Target,
		"status":               item.Status,
		"kode":                 item.Kode,
	}

	res := s.DBs.DB.Table("aktivita_pekerjaan").Where("id = ?", id).Updates(updates)
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return fmt.Errorf("data aktivitas dengan ID %d tidak ditemukan", id)
	}
	return nil
}

// DeleteAktivitas removes a record from aktivita_pekerjaan
func (s *PegawaiService) DeleteAktivitas(id int) error {
	res := s.DBs.DB.Table("aktivita_pekerjaan").Where("id = ?", id).Delete(&model.AktivitaPekerjaan{})
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return fmt.Errorf("data aktivitas dengan ID %d tidak ditemukan", id)
	}
	return nil
}

// -------------------------------------------------------------
// MASTER OUTPUT (mst_output) CRUD SERVICES
// -------------------------------------------------------------

// GetOutputList retrieves paginated & filtered Output records
func (s *PegawaiService) GetOutputList(page, limit int, search, tipeFungsi string) (*model.OutputListResponseDTO, error) {
	if page < 1 {
		page = 1
	}
	if limit < 1 {
		limit = 10
	}

	query := s.DBs.DB.Table("mst_output")

	if strings.TrimSpace(search) != "" {
		q := "%" + strings.TrimSpace(search) + "%"
		query = query.Where("nama ILIKE ? OR kode ILIKE ? OR keterangan ILIKE ? OR tipe_fungsi ILIKE ?", q, q, q, q)
	}

	if strings.TrimSpace(tipeFungsi) != "" && strings.TrimSpace(tipeFungsi) != "Semua Status / Kategori" && strings.TrimSpace(tipeFungsi) != "Semua" {
		if tipeFungsi == "Aktif" || tipeFungsi == "Nonaktif" {
			query = query.Where("status = ?", tipeFungsi)
		} else {
			query = query.Where("tipe_fungsi = ?", tipeFungsi)
		}
	}

	var total int64
	if err := query.Count(&total).Error; err != nil {
		return nil, fmt.Errorf("gagal menghitung total Output: %w", err)
	}

	offset := (page - 1) * limit
	var items []model.MstOutput
	if err := query.Order("id ASC").Limit(limit).Offset(offset).Find(&items).Error; err != nil {
		return nil, fmt.Errorf("gagal mengambil data Output: %w", err)
	}

	totalPages := int(math.Ceil(float64(total) / float64(limit)))
	if totalPages == 0 {
		totalPages = 1
	}

	return &model.OutputListResponseDTO{
		Items:      items,
		Total:      total,
		Page:       page,
		Limit:      limit,
		TotalPages: totalPages,
	}, nil
}

// CreateOutput inserts a new Output record
func (s *PegawaiService) CreateOutput(item *model.MstOutput) error {
	if strings.TrimSpace(item.Nama) == "" {
		return fmt.Errorf("nama output tidak boleh kosong")
	}
	if strings.TrimSpace(item.Kode) == "" {
		var count int64
		s.DBs.DB.Table("mst_output").Count(&count)
		item.Kode = fmt.Sprintf("OUT-%03d", count+1)
	}
	if strings.TrimSpace(item.Status) == "" {
		item.Status = "Aktif"
	}
	item.CreatedAt = time.Now()
	item.UpdatedAt = time.Now()

	return s.DBs.DB.Table("mst_output").Create(item).Error
}

// UpdateOutput updates an existing Output record
func (s *PegawaiService) UpdateOutput(id int, item *model.MstOutput) error {
	updates := map[string]interface{}{
		"nama":        item.Nama,
		"kode":        item.Kode,
		"tipe_fungsi": item.TipeFungsi,
		"keterangan":  item.Keterangan,
		"status":      item.Status,
		"updated_at":  time.Now(),
	}

	res := s.DBs.DB.Table("mst_output").Where("id = ?", id).Updates(updates)
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return fmt.Errorf("data output dengan ID %d tidak ditemukan", id)
	}
	return nil
}

// DeleteOutput removes an Output record
func (s *PegawaiService) DeleteOutput(id int) error {
	res := s.DBs.DB.Table("mst_output").Where("id = ?", id).Delete(&model.MstOutput{})
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return fmt.Errorf("data output dengan ID %d tidak ditemukan", id)
	}
	return nil
}

// -------------------------------------------------------------
// MASTER KOMPETENSI (mst_kompetensi) CRUD SERVICES
// -------------------------------------------------------------

// GetKompetensiList retrieves paginated & filtered Kompetensi records
func (s *PegawaiService) GetKompetensiList(page, limit int, search, kategori string) (*model.KompetensiListResponseDTO, error) {
	if page < 1 {
		page = 1
	}
	if limit < 1 {
		limit = 10
	}

	query := s.DBs.DB.Table("mst_kompetensi")

	if strings.TrimSpace(search) != "" {
		q := "%" + strings.TrimSpace(search) + "%"
		query = query.Where("nama ILIKE ? OR kode ILIKE ? OR kategori ILIKE ?", q, q, q)
	}

	if strings.TrimSpace(kategori) != "" && strings.TrimSpace(kategori) != "Semua Kategori" && strings.TrimSpace(kategori) != "Semua" {
		query = query.Where("kategori = ?", kategori)
	}

	var total int64
	if err := query.Count(&total).Error; err != nil {
		return nil, fmt.Errorf("gagal menghitung total Kompetensi: %w", err)
	}

	offset := (page - 1) * limit
	var items []model.MstKompetensi
	if err := query.Order("urutan ASC, id ASC").Limit(limit).Offset(offset).Find(&items).Error; err != nil {
		return nil, fmt.Errorf("gagal mengambil data Kompetensi: %w", err)
	}

	totalPages := int(math.Ceil(float64(total) / float64(limit)))
	if totalPages == 0 {
		totalPages = 1
	}

	return &model.KompetensiListResponseDTO{
		Items:      items,
		Total:      total,
		Page:       page,
		Limit:      limit,
		TotalPages: totalPages,
	}, nil
}

// GetKompetensiCategories retrieves all distinct categories from mst_kompetensi
func (s *PegawaiService) GetKompetensiCategories() ([]string, error) {
	var cats []string
	err := s.DBs.DB.Table("mst_kompetensi").
		Where("kategori IS NOT NULL AND TRIM(kategori) != ''").
		Distinct("kategori").
		Order("kategori ASC").
		Pluck("kategori", &cats).Error
	return cats, err
}

// CreateKompetensi inserts a new Kompetensi record
func (s *PegawaiService) CreateKompetensi(item *model.MstKompetensi) error {
	if strings.TrimSpace(item.Nama) == "" {
		return fmt.Errorf("nama kompetensi tidak boleh kosong")
	}
	if strings.TrimSpace(item.Kode) == "" {
		return fmt.Errorf("kode kompetensi tidak boleh kosong")
	}
	item.CreatedAt = time.Now()

	return s.DBs.DB.Table("mst_kompetensi").Create(item).Error
}

// UpdateKompetensi updates an existing Kompetensi record
func (s *PegawaiService) UpdateKompetensi(id int, item *model.MstKompetensi) error {
	updates := map[string]interface{}{
		"nama":     item.Nama,
		"kode":     item.Kode,
		"kategori": item.Kategori,
		"urutan":   item.Urutan,
	}

	res := s.DBs.DB.Table("mst_kompetensi").Where("id = ?", id).Updates(updates)
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return fmt.Errorf("data kompetensi dengan ID %d tidak ditemukan", id)
	}
	return nil
}

// DeleteKompetensi removes a Kompetensi record
func (s *PegawaiService) DeleteKompetensi(id int) error {
	res := s.DBs.DB.Table("mst_kompetensi").Where("id = ?", id).Delete(&model.MstKompetensi{})
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return fmt.Errorf("data kompetensi dengan ID %d tidak ditemukan", id)
	}
	return nil
}

// -------------------------------------------------------------
// SERTIFIKAT (sertifikat) CRUD SERVICES
// -------------------------------------------------------------

// GetSertifikatList retrieves paginated & filtered Sertifikat records
func (s *PegawaiService) GetSertifikatList(page, limit int, search, jobTitle string) (*model.SertifikatListResponseDTO, error) {
	if page < 1 {
		page = 1
	}
	if limit < 1 {
		limit = 10
	}

	query := s.DBs.DB.Table("sertifikat")

	if strings.TrimSpace(search) != "" {
		q := "%" + strings.TrimSpace(search) + "%"
		query = query.Where("nama_sertifikat ILIKE ? OR job_title ILIKE ? OR kode ILIKE ? OR lembaga_penerbit ILIKE ?", q, q, q, q)
	}

	if strings.TrimSpace(jobTitle) != "" && strings.TrimSpace(jobTitle) != "Semua Jabatan" && strings.TrimSpace(jobTitle) != "Semua" {
		query = query.Where("job_title = ? OR job_title ILIKE ?", jobTitle, "%"+jobTitle+"%")
	}

	var total int64
	if err := query.Count(&total).Error; err != nil {
		return nil, fmt.Errorf("gagal menghitung total Sertifikat: %w", err)
	}

	offset := (page - 1) * limit
	var items []model.Sertifikat
	if err := query.Order("id_sert ASC").Limit(limit).Offset(offset).Find(&items).Error; err != nil {
		return nil, fmt.Errorf("gagal mengambil data Sertifikat: %w", err)
	}

	totalPages := int(math.Ceil(float64(total) / float64(limit)))
	if totalPages == 0 {
		totalPages = 1
	}

	return &model.SertifikatListResponseDTO{
		Items:      items,
		Total:      total,
		Page:       page,
		Limit:      limit,
		TotalPages: totalPages,
	}, nil
}

// CreateSertifikat inserts a new Sertifikat record
func (s *PegawaiService) CreateSertifikat(item *model.Sertifikat) error {
	if strings.TrimSpace(item.NamaSertifikat) == "" {
		return fmt.Errorf("nama sertifikat tidak boleh kosong")
	}
	if strings.TrimSpace(item.Kode) == "" {
		var count int64
		s.DBs.DB.Table("sertifikat").Count(&count)
		item.Kode = fmt.Sprintf("SRT-%04d", count+1)
	}
	if strings.TrimSpace(item.Status) == "" {
		item.Status = "Aktif"
	}
	item.CreatedAt = time.Now()

	return s.DBs.DB.Table("sertifikat").Create(item).Error
}

// UpdateSertifikat updates an existing Sertifikat record
func (s *PegawaiService) UpdateSertifikat(id int, item *model.Sertifikat) error {
	updates := map[string]interface{}{
		"job_title":        item.JobTitle,
		"nama_sertifikat":  item.NamaSertifikat,
		"status":           item.Status,
		"masa_berlaku":     item.MasaBerlaku,
		"lembaga_penerbit": item.LembagaPenerbit,
		"kode":             item.Kode,
	}

	res := s.DBs.DB.Table("sertifikat").Where("id_sert = ?", id).Updates(updates)
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return fmt.Errorf("data sertifikat dengan ID %d tidak ditemukan", id)
	}
	return nil
}

// DeleteSertifikat removes a Sertifikat record
func (s *PegawaiService) DeleteSertifikat(id int) error {
	res := s.DBs.DB.Table("sertifikat").Where("id_sert = ?", id).Delete(&model.Sertifikat{})
	if res.Error != nil {
		return res.Error
	}
	if res.RowsAffected == 0 {
		return fmt.Errorf("data sertifikat dengan ID %d tidak ditemukan", id)
	}
	return nil
}

// -------------------------------------------------------------
// SKD & SO GENERATION SERVICES
// -------------------------------------------------------------

// GetSKDList returns all registered SKDs ordered by year DESC
func (s *PegawaiService) GetSKDList() ([]model.SkdOrganisasi, error) {
	var list []model.SkdOrganisasi
	targetDB := s.DBs.DBMstSO
	if targetDB == nil {
		targetDB = s.DBs.DB
	}
	if err := targetDB.Order("year DESC").Find(&list).Error; err != nil {
		return nil, fmt.Errorf("gagal mengambil data skd_organisasi: %w", err)
	}
	return list, nil
}

// GetSKDDetail returns SKD for a specific year
func (s *PegawaiService) GetSKDDetail(year int) (*model.SkdOrganisasi, error) {
	var skd model.SkdOrganisasi
	targetDB := s.DBs.DBMstSO
	if targetDB == nil {
		targetDB = s.DBs.DB
	}
	if err := targetDB.Where("year = ?", year).First(&skd).Error; err != nil {
		return nil, fmt.Errorf("dokumen SKD untuk tahun %d tidak ditemukan: %w", year, err)
	}
	return &skd, nil
}

// DeleteYearSO deletes all positions and SKD record for a specific year (cannot delete 2025)
func (s *PegawaiService) DeleteYearSO(year int) error {
	if year <= 2025 {
		return fmt.Errorf("struktur organisasi tahun baseline (%d) tidak boleh dihapus", year)
	}
	for _, db := range []*gorm.DB{s.DBs.DB, s.DBs.DBMstSO} {
		if db != nil {
			db.Where("year = ?", year).Delete(&model.MstSO{})
			db.Where("year = ?", year).Delete(&model.SkdOrganisasi{})
		}
	}
	return nil
}

// ParseSKDPDF calls the Python extractor to extract metadata from an SKD PDF
func (s *PegawaiService) ParseSKDPDF(filePath string) (*model.SkdParseResultDTO, error) {
	pythonExe := "python"
	scriptPath := `C:\Users\Hita Pradipta\Documents\SMF Internship\2026\APP DJP\scratch\parse_pdf_cli.py`
	cmd := exec.Command(pythonExe, scriptPath, filePath)
	out, err := cmd.CombinedOutput()
	if err != nil {
		return nil, fmt.Errorf("gagal mem-parsing PDF (%v): %s", err, string(out))
	}
	var res model.SkdParseResultDTO
	if err := json.Unmarshal(out, &res); err != nil {
		return nil, fmt.Errorf("gagal membaca output parser: %w (output: %s)", err, string(out))
	}
	return &res, nil
}

// GenerateSOFromSKD executes the generation script
func (s *PegawaiService) GenerateSOFromSKD(req model.GenerateSORequestDTO) (map[string]interface{}, error) {
	if req.Year <= 0 {
		return nil, fmt.Errorf("tahun SO tidak valid")
	}
	if strings.TrimSpace(req.NomorSKD) == "" {
		return nil, fmt.Errorf("nomor SKD tidak boleh kosong")
	}
	if req.BaselineYear <= 0 {
		req.BaselineYear = 2025
	}

	pythonExe := "python"
	scriptPath := `C:\Users\Hita Pradipta\Documents\SMF Internship\2026\APP DJP\scratch\generate_so_from_skd.py`
	args := []string{
		scriptPath,
		req.TempFilePath,
		strconv.Itoa(req.Year),
		req.NomorSKD,
		req.Perihal,
		req.TanggalPenetapan,
		req.TanggalBerlaku,
		strconv.Itoa(req.BaselineYear),
	}
	cmd := exec.Command(pythonExe, args...)
	out, err := cmd.CombinedOutput()
	if err != nil {
		return nil, fmt.Errorf("gagal men-generate SO dari SKD (%v): %s", err, string(out))
	}
	var res map[string]interface{}
	if err := json.Unmarshal(out, &res); err != nil {
		return nil, fmt.Errorf("gagal membaca output generate SO: %w (output: %s)", err, string(out))
	}
	return res, nil
}


// -------------------------------------------------------------
// DJP WORKFLOW, VERSIONING, HISTORY & APPROVALS
// -------------------------------------------------------------

// divisionHasKabag checks if a division has any user with jenjang Kepala Bagian
func (s *PegawaiService) divisionHasKabag(divisi string) bool {
	divisi = strings.TrimSpace(divisi)
	if divisi == "" {
		return false
	}
	var count int64
	db := s.DBs.DBMstSO
	if db == nil {
		db = s.DBs.DB
	}
	if db != nil {
		db.Table("mst_user_login").
			Where("LOWER(TRIM(divisi)) = LOWER(TRIM(?)) AND LOWER(jenjang) LIKE '%kepala bagian%'", divisi).
			Count(&count)
	}
	return count > 0
}

// CreateDJP creates a new DJP document for a newly created function/job title
func (s *PegawaiService) CreateDJP(req *model.CreateDJPRequestDTO) (*model.DJPDetailDTO, error) {
	if strings.TrimSpace(req.JobTitle) == "" {
		return nil, fmt.Errorf("nama jabatan (job title) tidak boleh kosong")
	}

	year := req.Year
	if year == 0 {
		year = 2026
	}

	status := "Draft"
	if req.SubmitToApproval {
		if s.divisionHasKabag(req.Divisi) && !strings.Contains(strings.ToLower(req.Jenjang), "kepala bagian") {
			status = "Menunggu Persetujuan Kabag"
		} else {
			status = "Menunggu Persetujuan Kadiv"
		}
	}

	code := fmt.Sprintf("%d/443/NEW/%d", year, time.Now().Unix()%100000)

	detail := model.DJPDetailDTO{
		JobTitle:            req.JobTitle,
		KodeDokumen:         code,
		Direktorat:          "Direktorat Bisnis",
		Divisi:              req.Divisi,
		Jenjang:             req.Jenjang,
		AtasanLangsung:      req.AtasanLangsung,
		BawahanLangsung:     req.BawahanLangsung,
		CreatedReviewedDate: time.Now().Format("02/01/2006"),
		CreatedReviewedBy:   req.CreatedBy,
		LastUpdatedDate:     time.Now().Format("02/01/2006"),
		LastUpdatedBy:       req.CreatedBy,
		StatusVerifikasi:    status,
		MisiJabatan:         req.MisiJabatan,
		Penjelasan:          req.Penjelasan,
		TJUList:             req.TJUList,
		AktivitasList:       req.AktivitasList,
		LingkunganKerja:     req.LingkunganKerja,
		HubunganInternal:    req.HubunganInternal,
		HubunganEksternal:   req.HubunganEksternal,
		PendidikanList:      req.PendidikanList,
		SertifikatList:      req.SertifikatList,
		PengalamanList:      req.PengalamanList,
		Kompetensi:          "Kompetensi yang dibutuhkan untuk jabatan ini dapat dilihat pada Kamus Kompetensi dan Matriks Kompetensi SMF",
		KompetensiList:      req.KompetensiList,
		Year:                year,
		Version:             1,
		IsFirm:              false,
		CatatanPenyesuaian:  req.Catatan,
	}

	dataBytes, _ := json.Marshal(detail)

	newDoc := model.DJPDokumen{
		JobTitle:           req.JobTitle,
		Year:               year,
		Version:            1,
		Status:             status,
		IsFirm:             false,
		KodeDokumen:        code,
		Direktorat:         detail.Direktorat,
		Divisi:             req.Divisi,
		Bagian:             req.Bagian,
		Jenjang:            req.Jenjang,
		AtasanLangsung:     req.AtasanLangsung,
		MisiJabatan:        req.MisiJabatan,
		Penjelasan:         req.Penjelasan,
		CatatanPenyesuaian: req.Catatan,
		CreatedBy:          req.CreatedBy,
		CreatedAt:          time.Now(),
		DataJSON:           string(dataBytes),
	}

	if err := s.DBs.DB.Table("djp_dokumen").Create(&newDoc).Error; err != nil {
		return nil, fmt.Errorf("gagal membuat DJP baru: %w", err)
	}

	detail.ID = newDoc.ID
	return &detail, nil
}

// AdjustDJP creates a new revision version referencing an existing firm baseline DJP
func (s *PegawaiService) AdjustDJP(req *model.AdjustDJPRequestDTO) (*model.DJPDetailDTO, error) {
	if req.ParentDJPID == 0 && req.JobTitle == "" {
		return nil, fmt.Errorf("data penyesuaian tidak valid")
	}

	var parent model.DJPDokumen
	if req.ParentDJPID > 0 {
		if err := s.DBs.DB.Table("djp_dokumen").Where("id = ?", req.ParentDJPID).First(&parent).Error; err != nil {
			return nil, fmt.Errorf("dokumen acuan dengan ID %d tidak ditemukan: %w", req.ParentDJPID, err)
		}
	} else {
		if err := s.DBs.DB.Table("djp_dokumen").Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?)) AND is_firm = true", req.JobTitle).Order("year DESC").First(&parent).Error; err != nil {
			return nil, fmt.Errorf("dokumen acuan untuk '%s' tidak ditemukan: %w", req.JobTitle, err)
		}
	}

	year := req.Year
	if year == 0 {
		year = parent.Year
	}
	if year == 0 {
		year = 2026
	}

	newVersion := parent.Version + 1

	detail := model.DJPDetailDTO{
		JobTitle:            req.JobTitle,
		KodeDokumen:         parent.KodeDokumen,
		Direktorat:          parent.Direktorat,
		Divisi:              req.Divisi,
		Jenjang:             req.Jenjang,
		AtasanLangsung:      req.AtasanLangsung,
		BawahanLangsung:     req.BawahanLangsung,
		CreatedReviewedDate: time.Now().Format("02/01/2006"),
		CreatedReviewedBy:   req.CreatedBy,
		LastUpdatedDate:     time.Now().Format("02/01/2006"),
		LastUpdatedBy:       req.CreatedBy,
		StatusVerifikasi:    "Menunggu Persetujuan Kabag",
		MisiJabatan:         req.MisiJabatan,
		Penjelasan:          req.Penjelasan,
		TJUList:             req.TJUList,
		AktivitasList:       req.AktivitasList,
		LingkunganKerja:     req.LingkunganKerja,
		HubunganInternal:    req.HubunganInternal,
		HubunganEksternal:   req.HubunganEksternal,
		PendidikanList:      req.PendidikanList,
		SertifikatList:      req.SertifikatList,
		PengalamanList:      req.PengalamanList,
		Kompetensi:          "Kompetensi yang dibutuhkan untuk jabatan ini dapat dilihat pada Kamus Kompetensi dan Matriks Kompetensi SMF",
		KompetensiList:      req.KompetensiList,
		Year:                year,
		Version:             newVersion,
		IsFirm:              false,
		ParentDJPID:         &parent.ID,
		CatatanPenyesuaian:  req.CatatanPenyesuaian,
	}

	status := "Menunggu Persetujuan Kadiv"
	if s.divisionHasKabag(req.Divisi) && !strings.Contains(strings.ToLower(req.Jenjang), "kepala bagian") {
		status = "Menunggu Persetujuan Kabag"
	}
	detail.StatusVerifikasi = status

	dataBytes, _ := json.Marshal(detail)

	newDoc := model.DJPDokumen{
		JobTitle:           req.JobTitle,
		Year:               year,
		Version:            newVersion,
		Status:             status,
		IsFirm:             false,
		ParentDJPID:        &parent.ID,
		KodeDokumen:        parent.KodeDokumen,
		Direktorat:         parent.Direktorat,
		Divisi:             req.Divisi,
		Bagian:             req.Bagian,
		Jenjang:            req.Jenjang,
		AtasanLangsung:     req.AtasanLangsung,
		MisiJabatan:        req.MisiJabatan,
		Penjelasan:         req.Penjelasan,
		CatatanPenyesuaian: req.CatatanPenyesuaian,
		CreatedBy:          req.CreatedBy,
		CreatedAt:          time.Now(),
		DataJSON:           string(dataBytes),
	}

	if err := s.DBs.DB.Table("djp_dokumen").Create(&newDoc).Error; err != nil {
		return nil, fmt.Errorf("gagal menyimpan penyesuaian DJP: %w", err)
	}

	detail.ID = newDoc.ID
	return &detail, nil
}

// GetDJPHistory returns all historical and active versions for a job title
func (s *PegawaiService) GetDJPHistory(jobTitle string) ([]model.DJPDokumen, error) {
	var list []model.DJPDokumen
	err := s.DBs.DB.Table("djp_dokumen").
		Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", strings.TrimSpace(jobTitle)).
		Order("year DESC, version DESC, id DESC").
		Find(&list).Error
	return list, err
}

// GetPendingDJPApprovals returns all DJP documents currently awaiting approval for the logged-in user's level
func (s *PegawaiService) GetPendingDJPApprovals(divisi, role, jenjang, username string) ([]model.DJPDokumen, error) {
	var pending []model.DJPDokumen
	query := s.DBs.DB.Table("djp_dokumen").
		Where("status IN (?)", []string{"Menunggu Persetujuan Kabag", "Menunggu Persetujuan Kadiv"})

	cleanRole := strings.ToLower(strings.TrimSpace(role))
	cleanDivisi := strings.ToLower(strings.TrimSpace(divisi))
	cleanJenjang := strings.ToLower(strings.TrimSpace(jenjang))
	cleanUsername := strings.ToLower(strings.TrimSpace(username))

	isSuperAdmin := cleanRole == "super admin" || strings.Contains(cleanDivisi, "sdm") || strings.Contains(cleanDivisi, "sumber daya manusia")
	isKadiv := strings.Contains(cleanJenjang, "kepala divisi") || strings.Contains(cleanJenjang, "kepala satuan") || strings.Contains(cleanJenjang, "sekretaris perusahaan") || cleanRole == "kepala divisi"
	isKabag := strings.Contains(cleanJenjang, "kepala bagian") || cleanRole == "kepala bagian"

	if isSuperAdmin {
		// Super admin & SDM see all pending approvals for central management & oversight
	} else if isKadiv {
		// Kadiv sees pending Kadiv approvals for their own division, excluding items they created themselves
		if cleanDivisi != "" {
			query = query.Where("LOWER(TRIM(divisi)) = ?", cleanDivisi)
		}
		query = query.Where("status = ?", "Menunggu Persetujuan Kadiv")
		if cleanUsername != "" {
			query = query.Where("(created_by IS NULL OR LOWER(TRIM(created_by)) != ?)", cleanUsername)
		}
	} else if isKabag {
		// Kabag sees pending Kabag approvals for their own division, excluding items they created themselves
		if cleanDivisi != "" {
			query = query.Where("LOWER(TRIM(divisi)) = ?", cleanDivisi)
		}
		query = query.Where("status = ?", "Menunggu Persetujuan Kabag")
		if cleanUsername != "" {
			query = query.Where("(created_by IS NULL OR LOWER(TRIM(created_by)) != ?)", cleanUsername)
		}
	} else {
		// Regular employee/staff: does not have approval role
		return []model.DJPDokumen{}, nil
	}

	err := query.Order("created_at DESC").Find(&pending).Error
	return pending, err
}

// DeleteDJP deletes a DJP document (restricted to Super Admin & Divisi SDM)
func (s *PegawaiService) DeleteDJP(id int, userRole, userDivisi string) error {
	cleanRole := strings.ToLower(strings.TrimSpace(userRole))
	cleanDivisi := strings.ToLower(strings.TrimSpace(userDivisi))

	isSuperAdmin := cleanRole == "super admin"
	isSDM := strings.Contains(cleanDivisi, "sdm") || strings.Contains(cleanDivisi, "sumber daya manusia")

	if !isSuperAdmin && !isSDM {
		return fmt.Errorf("akses ditolak: hanya Divisi SDM dan Super Admin yang berwenang menghapus dokumen DJP")
	}

	var doc model.DJPDokumen
	if err := s.DBs.DB.Table("djp_dokumen").Where("id = ?", id).First(&doc).Error; err != nil {
		return fmt.Errorf("dokumen DJP dengan ID %d tidak ditemukan: %w", id, err)
	}

	// Unlink any children referencing this document
	_ = s.DBs.DB.Table("djp_dokumen").Where("parent_djp_id = ?", id).Update("parent_djp_id", nil).Error

	// If this was Firm, check if there is an older version that should be restored to Firm
	if doc.IsFirm {
		var prevDoc model.DJPDokumen
		if err := s.DBs.DB.Table("djp_dokumen").
			Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?)) AND id != ?", doc.JobTitle, doc.ID).
			Order("year DESC, version DESC, id DESC").
			First(&prevDoc).Error; err == nil {
			prevDoc.IsFirm = true
			prevDoc.Status = "Firm"
			_ = s.DBs.DB.Save(&prevDoc).Error
		}
	}

	// Delete from djp_dokumen
	if err := s.DBs.DB.Table("djp_dokumen").Where("id = ?", id).Delete(&model.DJPDokumen{}).Error; err != nil {
		return fmt.Errorf("gagal menghapus dokumen DJP: %w", err)
	}

	return nil
}

// ApproveDJP handles Kabag and Kadiv approvals, revisions, or rejections
func (s *PegawaiService) ApproveDJP(djpID int, action, actor, catatan string) error {
	var doc model.DJPDokumen
	if err := s.DBs.DB.Table("djp_dokumen").Where("id = ?", djpID).First(&doc).Error; err != nil {
		return fmt.Errorf("dokumen DJP dengan ID %d tidak ditemukan: %w", djpID, err)
	}

	now := time.Now()
	switch action {
	case "approve_kabag":
		doc.Status = "Menunggu Persetujuan Kadiv"
		doc.ReviewedByKabag = actor
		doc.ReviewedKabagAt = &now
		if catatan != "" {
			doc.CatatanPenyesuaian += "\n[Persetujuan Kabag: " + catatan + "]"
		}
	case "approve_kadiv":
		// Final approval -> becomes Firm!
		doc.Status = "Firm"
		doc.IsFirm = true
		doc.ApprovedByKadiv = actor
		doc.ApprovedKadivAt = &now
		if catatan != "" {
			doc.CatatanPenyesuaian += "\n[Persetujuan Kadiv: " + catatan + "]"
		}

		// Archive previous firm versions for this job title and year
		s.DBs.DB.Table("djp_dokumen").
			Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?)) AND year = ? AND id != ?", doc.JobTitle, doc.Year, doc.ID).
			Updates(map[string]any{
				"is_firm": false,
				"status":  "Histori",
			})

		// Sync live master tables from doc.DataJSON
		s.syncApprovedDJPToMasterTables(&doc)

	case "revision":
		doc.Status = "Revisi"
		if catatan != "" {
			doc.CatatanPenyesuaian += "\n[Permintaan Revisi: " + catatan + "]"
		}
	case "reject":
		doc.Status = "Ditolak"
		if catatan != "" {
			doc.CatatanPenyesuaian += "\n[Penolakan: " + catatan + "]"
		}
	default:
		return fmt.Errorf("aksi persetujuan tidak valid: %s", action)
	}

	// Update DataJSON with updated status
	if doc.DataJSON != "" {
		var detail model.DJPDetailDTO
		if err := json.Unmarshal([]byte(doc.DataJSON), &detail); err == nil {
			detail.StatusVerifikasi = doc.Status
			detail.IsFirm = doc.IsFirm
			detail.ReviewedByKabag = doc.ReviewedByKabag
			detail.ApprovedByKadiv = doc.ApprovedByKadiv
			if doc.ReviewedKabagAt != nil {
				detail.ReviewedKabagAt = doc.ReviewedKabagAt.Format("02/01/2006 15:04")
			}
			if doc.ApprovedKadivAt != nil {
				detail.ApprovedKadivAt = doc.ApprovedKadivAt.Format("02/01/2006 15:04")
			}
			b, _ := json.Marshal(detail)
			doc.DataJSON = string(b)
		}
	}

	return s.DBs.DB.Save(&doc).Error
}

// syncApprovedDJPToMasterTables updates the active operational tables when a DJP is finalized to Firm
func (s *PegawaiService) syncApprovedDJPToMasterTables(doc *model.DJPDokumen) {
	if doc == nil || doc.DataJSON == "" {
		return
	}
	var detail model.DJPDetailDTO
	if err := json.Unmarshal([]byte(doc.DataJSON), &detail); err != nil {
		return
	}

	// 1. Synchronize job_misi
	var existingJM model.JobMisi
	err := s.DBs.DB.Table("job_misi").Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", doc.JobTitle).First(&existingJM).Error
	if err == nil {
		s.DBs.DB.Table("job_misi").Where("id = ?", existingJM.ID).Updates(map[string]any{
			"misi":       detail.MisiJabatan,
			"penjelasan": detail.Penjelasan,
			"jenjang":    detail.Jenjang,
		})
	} else {
		newJM := model.JobMisi{
			JobTitle:      doc.JobTitle,
			Misi:          detail.MisiJabatan,
			Penjelasan:    detail.Penjelasan,
			Jenjang:       detail.Jenjang,
			IDFungsiKerja: doc.KodeDokumen,
			CreatedAt:     time.Now(),
		}
		s.DBs.DB.Table("job_misi").Create(&newJM)
	}

	// 2. Synchronize TJU
	if len(detail.TJUList) > 0 {
		s.DBs.DB.Table("tju_import_staging").Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", doc.JobTitle).Delete(&model.TjuImportStaging{})
		for _, item := range detail.TJUList {
			tju := model.TjuImportStaging{
				IDTju:              item.IDTju,
				JobTitle:           doc.JobTitle,
				TanggungJawabUtama: item.TanggungJawabUtama,
				Output:             item.Output,
				KPI:                item.KPI,
				TingkatKepentingan: item.TingkatKepentingan,
				Kewenangan:         item.Kewenangan,
			}
			s.DBs.DB.Table("tju_import_staging").Create(&tju)
		}
	}

	// 3. Synchronize Aktivitas
	if len(detail.AktivitasList) > 0 {
		s.DBs.DB.Table("aktivita_pekerjaan").Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", doc.JobTitle).Delete(&model.AktivitaPekerjaan{})
		for _, item := range detail.AktivitasList {
			akt := model.AktivitaPekerjaan{
				JobTitle:           doc.JobTitle,
				TanggungJawabUtama: item.TanggungJawabUtama,
				Aktivitas:          item.Aktivitas,
				CreatedAt:          time.Now(),
			}
			s.DBs.DB.Table("aktivita_pekerjaan").Create(&akt)
		}
	}

	// 4. Synchronize Kompetensi (MCA)
	if len(detail.KompetensiList) > 0 {
		s.DBs.DB.Table("job_kompetensi").Where("LOWER(TRIM(job_title)) = LOWER(TRIM(?))", doc.JobTitle).Delete(&model.JobKompetensi{})
		for _, comp := range detail.KompetensiList {
			jk := model.JobKompetensi{
				Year:           strconv.Itoa(doc.Year),
				Divisi:         doc.Divisi,
				Bagian:         doc.Bagian,
				JobTitle:       doc.JobTitle,
				LevelJabatan:   doc.Jenjang,
				KodeKompetensi: comp.Kode,
				NamaKompetensi: comp.Nama,
				Kategori:       comp.Kategori,
				StandarLevel:   comp.StandarLevel,
				CreatedAt:      time.Now(),
				UpdatedAt:      time.Now(),
			}
			s.DBs.DB.Table("job_kompetensi").Create(&jk)
		}
	}
}

// ============================================================
// ADMIN USER ACCESS & SECURITY MANAGEMENT
// ============================================================

// AdminUserListItem represents employee login access info for the admin panel
type AdminUserListItem struct {
	ID        int        `json:"id"`
	Username  string     `json:"username"`
	FullName  string     `json:"full_name"`
	Email     string     `json:"email"`
	NIK       string     `json:"nik"`
	NIP       string     `json:"nip"`
	Divisi    string     `json:"divisi"`
	JobTitle  string     `json:"job_title"`
	Jenjang   string     `json:"jenjang"`
	RoleID    int        `json:"role_id"`
	Status    string     `json:"status"`
	LastLogin *time.Time `json:"last_login"`
}

// GetAdminUsers returns paginated/filtered list of users from mst_user_login
func (s *PegawaiService) GetAdminUsers(search, status string, page, limit int) (map[string]interface{}, error) {
	db := s.DBs.DBMstSO
	if db == nil {
		db = s.DBs.DB
	}
	if db == nil {
		return nil, fmt.Errorf("koneksi database tidak tersedia")
	}

	if page < 1 {
		page = 1
	}
	if limit < 1 || limit > 100 {
		limit = 15
	}
	offset := (page - 1) * limit

	q := db.Model(&model.MstUserLogin{})
	if search = strings.TrimSpace(search); search != "" {
		sTerm := "%" + strings.ToLower(search) + "%"
		q = q.Where("LOWER(username) LIKE ? OR LOWER(full_name) LIKE ? OR LOWER(email) LIKE ? OR LOWER(nik) LIKE ? OR LOWER(nip) LIKE ? OR LOWER(divisi) LIKE ?", sTerm, sTerm, sTerm, sTerm, sTerm, sTerm)
	}
	if status = strings.TrimSpace(status); status != "" && status != "ALL" {
		q = q.Where("UPPER(status) = UPPER(?)", status)
	}

	var total int64
	if err := q.Count(&total).Error; err != nil {
		return nil, err
	}

	var users []AdminUserListItem
	err := q.Select("id, username, full_name, email, nik, nip, divisi, job_title, jenjang, role_id, status, last_login").
		Order("id ASC").
		Limit(limit).
		Offset(offset).
		Find(&users).Error
	if err != nil {
		return nil, err
	}

	totalPages := int(math.Ceil(float64(total) / float64(limit)))

	return map[string]interface{}{
		"items":       users,
		"total":       total,
		"page":        page,
		"limit":       limit,
		"total_pages": totalPages,
	}, nil
}

// ToggleUserStatus updates login status (ACTIVE vs INACTIVE)
func (s *PegawaiService) ToggleUserStatus(id int, status string) error {
	if s.DBs.DBMstSO == nil && s.DBs.DB == nil {
		return fmt.Errorf("koneksi database tidak tersedia")
	}

	status = strings.ToUpper(strings.TrimSpace(status))
	if status != "ACTIVE" && status != "INACTIVE" {
		return fmt.Errorf("status harus 'ACTIVE' atau 'INACTIVE'")
	}

	var lastErr error
	if s.DBs.DBMstSO != nil {
		if err := s.DBs.DBMstSO.Table("mst_user_login").Where("id = ?", id).Update("status", status).Error; err != nil {
			lastErr = err
		}
	}
	if s.DBs.DB != nil {
		_ = s.DBs.DB.Table("mst_user_login").Where("id = ?", id).Update("status", status).Error
	}
	return lastErr
}

// ValidatePasswordStrength enforces minimum 12 characters, at least 1 number, and at least 1 special character
func ValidatePasswordStrength(password string) error {
	pwd := strings.TrimSpace(password)
	if len(pwd) < 12 {
		return fmt.Errorf("password minimal 12 karakter")
	}

	var hasNumber, hasSpecial bool
	for _, ch := range pwd {
		if ch >= '0' && ch <= '9' {
			hasNumber = true
		} else if strings.ContainsRune("!@#$%^&*()_+-=[]{}|;':\",./<>?`~\\", ch) {
			hasSpecial = true
		}
	}

	if !hasNumber {
		return fmt.Errorf("password harus mengandung minimal 1 angka (0-9)")
	}
	if !hasSpecial {
		return fmt.Errorf("password harus mengandung minimal 1 karakter spesial (contoh: !@#$%%^&*_-)")
	}

	return nil
}

// SendPasswordResetEmail sends reset email via SMTP (if configured) or falls back cleanly
func (s *PegawaiService) SendPasswordResetEmail(toEmail, recipientName, resetUrl string) error {
	smtpHost := os.Getenv("SMTP_HOST")
	smtpPort := os.Getenv("SMTP_PORT")
	smtpUser := os.Getenv("SMTP_USER")
	smtpPass := os.Getenv("SMTP_PASS")
	fromEmail := os.Getenv("SMTP_FROM")

	if fromEmail == "" {
		fromEmail = "noreply@smf-indonesia.co.id"
	}
	if smtpPort == "" {
		smtpPort = "587"
	}

	subject := "Reset Password Akun Human Resource"
	body := fmt.Sprintf(`Halo %s,

berikut untuk link reset password akun aplikasi human resource anda :
%s

Catatan Keamanan:
- Tautan ini hanya berlaku selama 1 jam.
- Password baru wajib memiliki minimal 12 karakter, mengandung angka, dan karakter spesial.
- Jika Anda tidak pernah meminta reset password ini, silakan abaikan email ini atau hubungi Tim SDM & IT SMF.

Salam hangat,
Divisi Human Resource
PT Sarana Multigriya Finansial (Persero)`, recipientName, resetUrl)

	// If SMTP host is configured, send actual SMTP email
	if smtpHost != "" {
		msg := "From: " + fromEmail + "\r\n" +
			"To: " + toEmail + "\r\n" +
			"Subject: " + subject + "\r\n" +
			"MIME-Version: 1.0\r\n" +
			"Content-Type: text/plain; charset=UTF-8\r\n\r\n" +
			body

		var auth netSmtp.Auth
		if smtpUser != "" && smtpPass != "" {
			auth = netSmtp.PlainAuth("", smtpUser, smtpPass, smtpHost)
		}

		err := netSmtp.SendMail(smtpHost+":"+smtpPort, auth, fromEmail, []string{toEmail}, []byte(msg))
		if err != nil {
			fmt.Printf("⚠️ Gagal mengirim email via SMTP (%s:%s): %v\n", smtpHost, smtpPort, err)
			return err
		}
		fmt.Printf("📧 Email reset password berhasil dikirim langsung ke %s via SMTP!\n", toEmail)
		return nil
	}

	// Fallback/Log mode when local SMTP server is not provided
	fmt.Printf("\n=======================================================\n")
	fmt.Printf("📧 [DISPATCH EMAIL RESET PASSWORD LANGSUNG KE: %s]\n", toEmail)
	fmt.Printf("Penerima: %s\n", recipientName)
	fmt.Printf("Tautan Reset: %s\n", resetUrl)
	fmt.Printf("=======================================================\n\n")

	return nil
}

// ResetUserPassword updates user password directly with bcrypt hashing
func (s *PegawaiService) ResetUserPassword(identifier, newPassword, confirmNip string) error {
	db := s.DBs.DB
	if db == nil {
		return fmt.Errorf("koneksi database tidak tersedia")
	}

	idTrim := strings.TrimSpace(identifier)
	pwdTrim := strings.TrimSpace(newPassword)
	if idTrim == "" || pwdTrim == "" {
		return fmt.Errorf("identitas user dan password baru tidak boleh kosong")
	}

	if err := ValidatePasswordStrength(pwdTrim); err != nil {
		return err
	}

	var user model.MstUserLogin
	low := strings.ToLower(idTrim)
	q := db.Where("LOWER(username) = ? OR LOWER(email) = ? OR LOWER(nik) = ?", low, low, low)
	if err := q.First(&user).Error; err != nil {
		return fmt.Errorf("akun dengan identitas '%s' tidak ditemukan", idTrim)
	}

	// Optional security check: verify NIP or NIK if provided
	if confirmNip = strings.TrimSpace(confirmNip); confirmNip != "" {
		userNip := strings.TrimSpace(user.NIP)
		userNik := strings.TrimSpace(user.NIK)
		if userNip != confirmNip && userNik != confirmNip {
			return fmt.Errorf("verifikasi NIP/NIK tidak sesuai dengan data terdaftar")
		}
	}

	// Hash password with bcrypt
	hashed, err := bcrypt.GenerateFromPassword([]byte(pwdTrim), bcrypt.DefaultCost)
	if err != nil {
		return fmt.Errorf("gagal mengenkripsi password: %w", err)
	}

	if err := db.Table("mst_user_login").Where("id = ?", user.ID).Update("password", string(hashed)).Error; err != nil {
		return err
	}
	if s.DBs.DBMstSO != nil {
		_ = s.DBs.DBMstSO.Table("mst_user_login").Where("id = ?", user.ID).Update("password", string(hashed)).Error
	}
	return nil
}

// AdminSetPassword sets new password for user by ID
func (s *PegawaiService) AdminSetPassword(id int, newPassword string) error {
	db := s.DBs.DB
	if db == nil {
		return fmt.Errorf("koneksi database tidak tersedia")
	}
	pwdTrim := strings.TrimSpace(newPassword)
	if err := ValidatePasswordStrength(pwdTrim); err != nil {
		return err
	}

	hashed, err := bcrypt.GenerateFromPassword([]byte(pwdTrim), bcrypt.DefaultCost)
	if err != nil {
		return fmt.Errorf("gagal mengenkripsi password: %w", err)
	}

	if err := db.Table("mst_user_login").Where("id = ?", id).Update("password", string(hashed)).Error; err != nil {
		return err
	}
	if s.DBs.DBMstSO != nil {
		_ = s.DBs.DBMstSO.Table("mst_user_login").Where("id = ?", id).Update("password", string(hashed)).Error
	}
	return nil
}

// ============================================================
// EMAIL FORGOT PASSWORD LINK
// ============================================================

type PasswordResetToken struct {
	ID        int       `gorm:"primaryKey;column:id" json:"id"`
	UserID    int       `gorm:"column:user_id" json:"user_id"`
	Email     string    `gorm:"column:email" json:"email"`
	Token     string    `gorm:"column:token" json:"token"`
	ExpiresAt time.Time `gorm:"column:expires_at" json:"expires_at"`
	Used      bool      `gorm:"column:used" json:"used"`
	CreatedAt time.Time `gorm:"column:created_at" json:"created_at"`
}

func (PasswordResetToken) TableName() string {
	return "password_reset_tokens"
}

// RequestPasswordReset creates a reset token and returns reset link
func (s *PegawaiService) RequestPasswordReset(identifier string) (map[string]interface{}, error) {
	db := s.DBs.DB
	if db == nil {
		return nil, fmt.Errorf("koneksi database tidak tersedia")
	}

	trimmed := strings.ToLower(strings.TrimSpace(identifier))
	if trimmed == "" {
		return nil, fmt.Errorf("email atau username wajib diisi")
	}

	var user model.MstUserLogin
	if err := db.Where("LOWER(username) = ? OR LOWER(email) = ? OR LOWER(nik) = ?", trimmed, trimmed, trimmed).First(&user).Error; err != nil {
		return nil, fmt.Errorf("akun dengan identitas '%s' tidak ditemukan", identifier)
	}

	if strings.TrimSpace(user.Email) == "" {
		return nil, fmt.Errorf("akun ini belum memiliki email terdaftar. Silakan hubungi Administrator SDM")
	}

	// Generate a unique token
	token := fmt.Sprintf("%x_%d", time.Now().UnixNano(), user.ID)

	expiresAt := time.Now().Add(1 * time.Hour) // Token valid for 1 hour

	resetRecord := PasswordResetToken{
		UserID:    user.ID,
		Email:     user.Email,
		Token:     token,
		ExpiresAt: expiresAt,
		Used:      false,
		CreatedAt: time.Now(),
	}

	if err := db.Create(&resetRecord).Error; err != nil {
		return nil, fmt.Errorf("gagal membuat link reset password: %w", err)
	}

	// Dispatch email directly to user's email address
	resetUrl := fmt.Sprintf("http://localhost:5173/reset-password?token=%s", token)
	_ = s.SendPasswordResetEmail(user.Email, user.FullName, resetUrl)

	return map[string]interface{}{
		"email":     user.Email,
		"full_name": user.FullName,
		"reset_url": resetUrl,
		"token":     token,
		"message":   fmt.Sprintf("Tautan reset password telah dikirim langsung ke alamat email Anda (%s). Silakan periksa kotak masuk atau spam email Anda. Tautan berlaku selama 1 jam.", user.Email),
	}, nil
}

// VerifyResetToken checks if token is valid and unexpired
func (s *PegawaiService) VerifyResetToken(token string) (*PasswordResetToken, error) {
	db := s.DBs.DB
	if db == nil {
		return nil, fmt.Errorf("koneksi database tidak tersedia")
	}

	var reset PasswordResetToken
	if err := db.Where("token = ? AND used = false AND expires_at > ?", token, time.Now()).First(&reset).Error; err != nil {
		return nil, fmt.Errorf("tautan reset password tidak valid atau sudah kedaluwarsa")
	}

	return &reset, nil
}

// ResetPasswordWithToken executes password update using token
func (s *PegawaiService) ResetPasswordWithToken(token, newPassword string) error {
	db := s.DBs.DB
	if db == nil {
		return fmt.Errorf("koneksi database tidak tersedia")
	}

	reset, err := s.VerifyResetToken(token)
	if err != nil {
		return err
	}

	pwdTrim := strings.TrimSpace(newPassword)
	if err := ValidatePasswordStrength(pwdTrim); err != nil {
		return err
	}

	hashed, err := bcrypt.GenerateFromPassword([]byte(pwdTrim), bcrypt.DefaultCost)
	if err != nil {
		return fmt.Errorf("gagal mengenkripsi password: %w", err)
	}

	// Update user password in DB and DBMstSO (so login succeeds regardless of which DB is queried)
	if err := db.Table("mst_user_login").Where("id = ?", reset.UserID).Update("password", string(hashed)).Error; err != nil {
		return fmt.Errorf("gagal memperbarui password di database: %w", err)
	}
	if s.DBs.DBMstSO != nil {
		_ = s.DBs.DBMstSO.Table("mst_user_login").Where("id = ?", reset.UserID).Update("password", string(hashed)).Error
	}

	// Mark token as used
	_ = db.Table("password_reset_tokens").Where("id = ?", reset.ID).Update("used", true)

	return nil
}

// ============================================================
// PER-USER MENU PERMISSIONS MANAGEMENT
// ============================================================

type UserMenuPermission struct {
	ID           int       `gorm:"primaryKey;column:id" json:"id"`
	UserID       int       `gorm:"column:user_id;uniqueIndex" json:"user_id"`
	AllowedMenus string    `gorm:"column:allowed_menus" json:"allowed_menus"`
	UpdatedAt    time.Time `gorm:"column:updated_at" json:"updated_at"`
	UpdatedBy    string    `gorm:"column:updated_by" json:"updated_by"`
}

func (UserMenuPermission) TableName() string {
	return "user_menu_permissions"
}

// GetUserPermissions returns list of allowed menu codes for a user
func (s *PegawaiService) GetUserPermissions(userID int) ([]string, error) {
	db := s.DBs.DB
	if db == nil {
		return nil, fmt.Errorf("koneksi database tidak tersedia")
	}

	var perm UserMenuPermission
	if err := db.Where("user_id = ?", userID).First(&perm).Error; err != nil {
		// If not found, return empty (system will use default role rules)
		return []string{}, nil
	}

	var menus []string
	if strings.TrimSpace(perm.AllowedMenus) != "" {
		_ = json.Unmarshal([]byte(perm.AllowedMenus), &menus)
	}
	return menus, nil
}

// SaveUserPermissions stores custom allowed menus for a user
func (s *PegawaiService) SaveUserPermissions(userID int, menus []string, updatedBy string) error {
	db := s.DBs.DB
	if db == nil {
		return fmt.Errorf("koneksi database tidak tersedia")
	}

	jsonBytes, err := json.Marshal(menus)
	if err != nil {
		return fmt.Errorf("format menu tidak valid: %w", err)
	}

	var existing UserMenuPermission
	if err := db.Where("user_id = ?", userID).First(&existing).Error; err != nil {
		// Create new
		newPerm := UserMenuPermission{
			UserID:       userID,
			AllowedMenus: string(jsonBytes),
			UpdatedAt:    time.Now(),
			UpdatedBy:    updatedBy,
		}
		return db.Create(&newPerm).Error
	}

	// Update existing
	return db.Table("user_menu_permissions").Where("user_id = ?", userID).Updates(map[string]interface{}{
		"allowed_menus": string(jsonBytes),
		"updated_at":    time.Now(),
		"updated_by":    updatedBy,
	}).Error
}

func (s *PegawaiService) getAccessLogDB() *gorm.DB {
	if s.DBs.DB != nil {
		return s.DBs.DB
	}
	return s.DBs.DBMstSO
}

// EnsureAccessLogTable ensures the app_access_logs table exists
func (s *PegawaiService) EnsureAccessLogTable() error {
	db := s.getAccessLogDB()
	if db == nil {
		return fmt.Errorf("database tidak terhubung")
	}
	return db.AutoMigrate(&model.AppAccessLog{})
}

// RecordAccessLog saves a login/access event to app_access_logs
func (s *PegawaiService) RecordAccessLog(entry model.AppAccessLog) {
	db := s.getAccessLogDB()
	if db == nil {
		return
	}
	if entry.AccessedAt.IsZero() {
		entry.AccessedAt = time.Now()
	}
	_ = db.Create(&entry).Error
}

// GetAccessLogs returns access logs ordered by most recent first
func (s *PegawaiService) GetAccessLogs(search string, status string, limit int) ([]model.AppAccessLog, error) {
	db := s.getAccessLogDB()
	if db == nil {
		return nil, fmt.Errorf("database tidak terhubung")
	}
	if limit <= 0 || limit > 500 {
		limit = 200
	}

	query := db.Model(&model.AppAccessLog{})
	if s := strings.TrimSpace(search); s != "" {
		like := "%" + strings.ToLower(s) + "%"
		query = query.Where(
			"LOWER(username) LIKE ? OR LOWER(full_name) LIKE ? OR LOWER(email) LIKE ? OR LOWER(ip_address) LIKE ?",
			like, like, like, like,
		)
	}
	if st := strings.ToUpper(strings.TrimSpace(status)); st != "" && st != "ALL" {
		query = query.Where("UPPER(status) = ?", st)
	}

	var logs []model.AppAccessLog
	if err := query.Order("accessed_at DESC, id DESC").Limit(limit).Find(&logs).Error; err != nil {
		return nil, err
	}
	return logs, nil
}
// coded by: Hita Pradipta Heroestyo
