package model

import "time"

type PlafonTraining struct {
	ID            int       `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	Divisi        string    `gorm:"column:divisi" json:"divisi"`
	IDDivisi      string    `gorm:"column:id_divisi" json:"id_divisi"`
	Plafond       float64   `gorm:"column:plafond" json:"plafond"`
	TahunAnggaran int       `gorm:"column:tahun_anggaran" json:"tahun_anggaran"`
	CreatedAt     time.Time `gorm:"column:created_at;autoCreateTime" json:"created_at"`
	UpdatedAt     time.Time `gorm:"column:updated_at;autoUpdateTime" json:"updated_at"`
}

func (PlafonTraining) TableName() string {
	return "plafon_training"
}
