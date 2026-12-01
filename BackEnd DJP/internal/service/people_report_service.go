package service

import (
	"fmt"
	"strings"

	"djp-backend/internal/model"
)

// GetPeopleReportList returns list of employees with pagination and filters
func (s *PegawaiService) GetPeopleReportList(search, divisi string, page, limit int) (*model.PeopleReportListResponseDTO, error) {
	db := s.DBs.DB
	if db == nil {
		return nil, fmt.Errorf("koneksi database tidak tersedia")
	}

	if page < 1 {
		page = 1
	}
	if limit < 1 {
		limit = 10
	}
	offset := (page - 1) * limit

	query := db.Model(&model.PeopleReport{}).Where("COALESCE(status, 'Aktif') = 'Aktif'")

	if strings.TrimSpace(search) != "" {
		sClean := "%" + strings.ToLower(strings.TrimSpace(search)) + "%"
		query = query.Where("LOWER(nama) LIKE ? OR LOWER(posisi) LIKE ? OR LOWER(nik) LIKE ?", sClean, sClean, sClean)
	}

	if strings.TrimSpace(divisi) != "" && !strings.EqualFold(divisi, "semua") {
		query = query.Where("LOWER(divisi) = ?", strings.ToLower(strings.TrimSpace(divisi)))
	}

	var total int64
	if err := query.Count(&total).Error; err != nil {
		return nil, fmt.Errorf("gagal menghitung total data people report: %w", err)
	}

	var items []model.PeopleReport
	if err := query.Order("id ASC").Limit(limit).Offset(offset).Find(&items).Error; err != nil {
		return nil, fmt.Errorf("gagal mengambil daftar people report: %w", err)
	}

	return &model.PeopleReportListResponseDTO{
		Items: items,
		Total: total,
		Page:  page,
		Limit: limit,
	}, nil
}

// GetPeopleReportDetail returns a complete profile of an employee with all child tables
func (s *PegawaiService) GetPeopleReportDetail(id int, nama string) (*model.PeopleReportDetailDTO, error) {
	db := s.DBs.DB
	if db == nil {
		return nil, fmt.Errorf("koneksi database tidak tersedia")
	}

	var pr model.PeopleReport
	query := db.Model(&model.PeopleReport{})

	if id > 0 {
		query = query.Where("id = ?", id)
	} else if strings.TrimSpace(nama) != "" {
		sClean := "%" + strings.ToLower(strings.TrimSpace(nama)) + "%"
		query = query.Where("LOWER(nama) LIKE ?", sClean)
	} else {
		return nil, fmt.Errorf("id atau nama pegawai harus disediakan")
	}

	if err := query.First(&pr).Error; err != nil {
		return nil, fmt.Errorf("pegawai tidak ditemukan: %w", err)
	}

	// Fetch child records
	var educations []model.PeopleReportEducation
	db.Where("people_report_id = ?", pr.ID).Order("urutan ASC").Find(&educations)

	var careers []model.PeopleReportCareer
	db.Where("people_report_id = ?", pr.ID).Order("urutan ASC").Find(&careers)

	var trainings []model.PeopleReportTraining
	db.Where("people_report_id = ?", pr.ID).Order("urutan ASC").Find(&trainings)

	var certifications []model.PeopleReportCertification
	db.Where("people_report_id = ?", pr.ID).Order("urutan ASC").Find(&certifications)

	var improvements []model.PeopleReportImprovement
	db.Where("people_report_id = ?", pr.ID).Order("urutan ASC").Find(&improvements)

	return &model.PeopleReportDetailDTO{
		PeopleReport:   pr,
		Educations:     educations,
		Careers:        careers,
		Trainings:      trainings,
		Certifications: certifications,
		Improvements:   improvements,
	}, nil
}

// GetJabatanKompetensiTarget fetches competency target matrix for a jabatan
func (s *PegawaiService) GetJabatanKompetensiTarget(jabatan string) ([]model.MstJabatanKompetensiTarget, error) {
	db := s.DBs.DB
	if db == nil {
		return nil, fmt.Errorf("koneksi database tidak tersedia")
	}

	var targets []model.MstJabatanKompetensiTarget
	q := db.Model(&model.MstJabatanKompetensiTarget{})
	trimmed := strings.TrimSpace(jabatan)
	if trimmed != "" {
		// First try exact or direct LIKE
		if err := q.Where("LOWER(nama_jabatan) LIKE LOWER(?)", "%"+trimmed+"%").Order("id_jabatan ASC, id ASC").Find(&targets).Error; err != nil {
			return nil, err
		}
		// If empty, try normalizing "dan" <-> "&"
		if len(targets) == 0 {
			var alt string
			if strings.Contains(strings.ToLower(trimmed), " dan ") {
				alt = strings.ReplaceAll(trimmed, " dan ", " & ")
				alt = strings.ReplaceAll(alt, " Dan ", " & ")
			} else if strings.Contains(trimmed, "&") {
				alt = strings.ReplaceAll(trimmed, "&", "dan")
			}
			if alt != "" {
				db.Model(&model.MstJabatanKompetensiTarget{}).Where("LOWER(nama_jabatan) LIKE LOWER(?)", "%"+strings.TrimSpace(alt)+"%").Order("id_jabatan ASC, id ASC").Find(&targets)
			}
		}
		// If still empty, try matching key parts (split words excluding common connectors)
		if len(targets) == 0 {
			words := strings.Fields(trimmed)
			var significantWords []string
			for _, w := range words {
				lw := strings.ToLower(w)
				if lw != "dan" && lw != "&" && lw != "di" && lw != "ke" && lw != "dari" && len(lw) > 2 {
					significantWords = append(significantWords, lw)
				}
			}
			if len(significantWords) >= 2 {
				subQ := db.Model(&model.MstJabatanKompetensiTarget{})
				for _, w := range significantWords {
					subQ = subQ.Where("LOWER(nama_jabatan) LIKE ?", "%"+w+"%")
				}
				subQ.Order("id_jabatan ASC, id ASC").Find(&targets)
			}
		}
		return targets, nil
	}
	if err := q.Order("id_jabatan ASC, id ASC").Find(&targets).Error; err != nil {
		return nil, err
	}
	return targets, nil
}

// CreatePeopleReport creates a new employee people report entry
func (s *PegawaiService) CreatePeopleReport(req *model.PeopleReportDetailDTO) (*model.PeopleReport, error) {
	db := s.DBs.DB
	if db == nil {
		return nil, fmt.Errorf("koneksi database tidak tersedia")
	}

	if strings.TrimSpace(req.Nama) == "" {
		return nil, fmt.Errorf("nama pegawai tidak boleh kosong")
	}

	item := req.PeopleReport
	if err := db.Create(&item).Error; err != nil {
		return nil, fmt.Errorf("gagal membuat data people report: %w", err)
	}

	// Insert child records
	for idx, edu := range req.Educations {
		edu.PeopleReportID = item.ID
		edu.Urutan = idx + 1
		db.Create(&edu)
	}
	for idx, car := range req.Careers {
		car.PeopleReportID = item.ID
		car.Urutan = idx + 1
		db.Create(&car)
	}
	for idx, tr := range req.Trainings {
		tr.PeopleReportID = &item.ID
		tr.Urutan = idx + 1
		db.Create(&tr)
	}
	for idx, cert := range req.Certifications {
		cert.PeopleReportID = &item.ID
		cert.Urutan = idx + 1
		db.Create(&cert)
	}
	for idx, imp := range req.Improvements {
		imp.PeopleReportID = item.ID
		imp.Urutan = idx + 1
		db.Create(&imp)
	}

	return &item, nil
}

// UpdatePeopleReport updates employee people report entry and syncs child records
func (s *PegawaiService) UpdatePeopleReport(req *model.PeopleReportDetailDTO) (*model.PeopleReport, error) {
	db := s.DBs.DB
	if db == nil {
		return nil, fmt.Errorf("koneksi database tidak tersedia")
	}

	if req.ID <= 0 {
		return nil, fmt.Errorf("id pegawai tidak valid")
	}

	var existing model.PeopleReport
	if err := db.Where("id = ?", req.ID).First(&existing).Error; err != nil {
		return nil, fmt.Errorf("data people report tidak ditemukan: %w", err)
	}

	if err := db.Model(&existing).Updates(&req.PeopleReport).Error; err != nil {
		return nil, fmt.Errorf("gagal memperbarui data people report: %w", err)
	}

	// If child records provided, replace them
	if len(req.Educations) > 0 {
		db.Where("people_report_id = ?", req.ID).Delete(&model.PeopleReportEducation{})
		for idx, edu := range req.Educations {
			edu.PeopleReportID = req.ID
			edu.Urutan = idx + 1
			db.Create(&edu)
		}
	}

	if len(req.Careers) > 0 {
		db.Where("people_report_id = ?", req.ID).Delete(&model.PeopleReportCareer{})
		for idx, car := range req.Careers {
			car.PeopleReportID = req.ID
			car.Urutan = idx + 1
			db.Create(&car)
		}
	}

	if len(req.Trainings) > 0 {
		db.Where("people_report_id = ?", req.ID).Delete(&model.PeopleReportTraining{})
		for idx, tr := range req.Trainings {
			tr.PeopleReportID = &req.ID
			tr.Urutan = idx + 1
			db.Create(&tr)
		}
	}

	if len(req.Certifications) > 0 {
		db.Where("people_report_id = ?", req.ID).Delete(&model.PeopleReportCertification{})
		for idx, cert := range req.Certifications {
			cert.PeopleReportID = &req.ID
			cert.Urutan = idx + 1
			db.Create(&cert)
		}
	}

	if len(req.Improvements) > 0 {
		db.Where("people_report_id = ?", req.ID).Delete(&model.PeopleReportImprovement{})
		for idx, imp := range req.Improvements {
			imp.PeopleReportID = req.ID
			imp.Urutan = idx + 1
			db.Create(&imp)
		}
	}

	return &existing, nil
}

// DeletePeopleReport deletes an employee record
func (s *PegawaiService) DeletePeopleReport(id int) error {
	db := s.DBs.DB
	if db == nil {
		return fmt.Errorf("koneksi database tidak tersedia")
	}

	return db.Where("id = ?", id).Delete(&model.PeopleReport{}).Error
}
// coded by: Hita Pradipta Heroestyo
