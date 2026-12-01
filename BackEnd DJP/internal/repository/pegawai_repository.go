package repository

import (
	"djp-backend/config"
	"djp-backend/internal/model"

	"gorm.io/gorm"
)

type PegawaiRepository struct {
	db *gorm.DB
}

func NewPegawaiRepository(dbs *config.DBManager) *PegawaiRepository {
	return &PegawaiRepository{db: dbs.DB}
}

func (r *PegawaiRepository) GetAllJobTitles() ([]string, error) {
	var jobTitles []string
	hiddenPositions := []string{
		"Direktorat Utama",
		"Direktorat Bisnis",
		"Direktorat Keuangan & Manajemen Risiko",
		"Deputi Direktur Pembiayaan dan Syariah",
		"Staf Karyawan Penugasan",
	}
	err := r.db.Model(&model.JobMisi{}).
		Where("job_title NOT IN (?)", hiddenPositions).
		Pluck("job_title", &jobTitles).Error
	return jobTitles, err
}

func (r *PegawaiRepository) GetJobMisiByTitle(jobTitle string) (*model.JobMisi, error) {
	var item model.JobMisi
	err := r.db.Where("job_title = ?", jobTitle).First(&item).Error
	if err != nil {
		return nil, err
	}
	return &item, nil
}
// coded by: Hita Pradipta Heroestyo
