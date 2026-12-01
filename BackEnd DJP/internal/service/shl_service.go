package service

import (
	"djp-backend/internal/model"
	"math"
	"strings"
	"time"
)

// ============================================================
// SHL Assessment Service
// ============================================================

// EnsureShlTable auto-migrates the shl_assessment table
func (s *PegawaiService) EnsureShlTable() error {
	return s.DBs.DB.AutoMigrate(&model.ShlAssessment{})
}

// GetShlList retrieves paginated SHL assessment records with filters
func (s *PegawaiService) GetShlList(year int, search string, page, limit int) (map[string]interface{}, error) {
	db := s.DBs.DB
	query := db.Model(&model.ShlAssessment{})

	if year > 0 {
		query = query.Where("tahun = ?", year)
	}
	if search != "" {
		q := "%" + strings.ToLower(search) + "%"
		query = query.Where("LOWER(nama_pegawai) LIKE ? OR LOWER(nip) LIKE ?", q, q)
	}

	var total int64
	if err := query.Count(&total).Error; err != nil {
		return nil, err
	}

	if limit <= 0 {
		limit = 10
	}
	if page <= 0 {
		page = 1
	}
	offset := (page - 1) * limit

	var list []model.ShlAssessment
	if err := query.Order("tahun DESC, tanggal DESC, nama_pegawai ASC").
		Offset(offset).
		Limit(limit).
		Find(&list).Error; err != nil {
		return nil, err
	}

	totalPages := int(math.Ceil(float64(total) / float64(limit)))

	return map[string]interface{}{
		"data":        list,
		"total":       total,
		"page":        page,
		"limit":       limit,
		"total_pages": totalPages,
	}, nil
}

// GetShlDetail retrieves single SHL record by ID
func (s *PegawaiService) GetShlDetail(id int) (*model.ShlAssessment, error) {
	var item model.ShlAssessment
	if err := s.DBs.DB.First(&item, id).Error; err != nil {
		return nil, err
	}
	return &item, nil
}

// GetShlByEmployee retrieves all SHL records for an employee by name
func (s *PegawaiService) GetShlByEmployee(name string) ([]model.ShlAssessment, error) {
	var list []model.ShlAssessment
	q := "%" + strings.ToLower(strings.TrimSpace(name)) + "%"
	err := s.DBs.DB.Where("LOWER(nama_pegawai) LIKE ?", q).
		Order("tahun DESC, tanggal DESC").
		Find(&list).Error
	return list, err
}

// GetShlYears retrieves distinct assessment years
func (s *PegawaiService) GetShlYears() ([]int, error) {
	var years []int
	err := s.DBs.DB.Model(&model.ShlAssessment{}).
		Distinct("tahun").
		Order("tahun DESC").
		Pluck("tahun", &years).Error
	return years, err
}

// CreateShl inserts a new SHL record
func (s *PegawaiService) CreateShl(item *model.ShlAssessment) (*model.ShlAssessment, error) {
	item.CreatedAt = time.Now()
	item.UpdatedAt = time.Now()
	if err := s.DBs.DB.Create(item).Error; err != nil {
		return nil, err
	}
	return item, nil
}

// UpdateShl updates an existing SHL record
func (s *PegawaiService) UpdateShl(item *model.ShlAssessment) (*model.ShlAssessment, error) {
	item.UpdatedAt = time.Now()
	if err := s.DBs.DB.Save(item).Error; err != nil {
		return nil, err
	}
	return item, nil
}

// DeleteShl deletes an SHL record by ID
func (s *PegawaiService) DeleteShl(id int) error {
	return s.DBs.DB.Delete(&model.ShlAssessment{}, id).Error
}
// coded by: Hita Pradipta Heroestyo
