package service

import (
	"djp-backend/internal/model"
	"fmt"
	"math"
	"strings"
	"time"
)

// ============================================================
// Realisasi Training Service
// ============================================================

func (s *PegawaiService) GetRealisasiTrainingList(year int, search, unitKerja, jenisPelatihan string, page, limit int) (map[string]interface{}, error) {
	db := s.DBs.DB
	query := db.Model(&model.RealisasiTraining{})

	if year > 0 {
		query = query.Where("tahun_anggaran = ?", year)
	}
	if search != "" {
		q := "%" + strings.ToLower(search) + "%"
		query = query.Where("LOWER(nama_karyawan) LIKE ? OR LOWER(judul_pelatihan) LIKE ?", q, q)
	}
	if unitKerja != "" {
		query = query.Where("unit_kerja = ?", unitKerja)
	}
	if jenisPelatihan != "" {
		query = query.Where("jenis_pelatihan = ?", jenisPelatihan)
	}

	var total int64
	query.Count(&total)

	if page <= 0 {
		page = 1
	}
	if limit <= 0 {
		limit = 50
	}
	offset := (page - 1) * limit

	var list []model.RealisasiTraining
	if err := query.Order("tahun_anggaran DESC, id ASC").Limit(limit).Offset(offset).Find(&list).Error; err != nil {
		return nil, err
	}

	return map[string]interface{}{
		"data":        list,
		"total":       total,
		"page":        page,
		"limit":       limit,
		"total_pages": int(math.Ceil(float64(total) / float64(limit))),
	}, nil
}

func (s *PegawaiService) GetRealisasiTrainingYears() ([]int, error) {
	var years []int
	err := s.DBs.DB.Model(&model.RealisasiTraining{}).
		Select("DISTINCT tahun_anggaran").
		Where("tahun_anggaran > 0").
		Order("tahun_anggaran DESC").
		Pluck("tahun_anggaran", &years).Error
	return years, err
}

func (s *PegawaiService) GetRealisasiTrainingSummary(year int) (map[string]interface{}, error) {
	db := s.DBs.DB
	query := db.Model(&model.RealisasiTraining{})
	if year > 0 {
		query = query.Where("tahun_anggaran = ?", year)
	}

	type Summary struct {
		TotalPeserta        int64   `json:"total_peserta"`
		TotalRealisasi      float64 `json:"total_realisasi"`
		TotalBiayaTrainer   float64 `json:"total_biaya_trainer"`
		TotalBiayaKonsumsi  float64 `json:"total_biaya_konsumsi"`
		TotalBiayaAkomodasi float64 `json:"total_biaya_akomodasi"`
		TotalUangSaku       float64 `json:"total_uang_saku"`
		TotalBiayaTransport float64 `json:"total_biaya_transportasi"`
		TotalBiayaLainnya   float64 `json:"total_biaya_lainlain"`
		RataRataBiaya       float64 `json:"rata_rata_biaya"`
		AvgPostTest         float64 `json:"avg_post_test"`
		AvgEvaluasi         float64 `json:"avg_evaluasi"`
	}

	var sum Summary
	query.Select(`
		COUNT(*) as total_peserta,
		COALESCE(SUM(total),0) as total_realisasi,
		COALESCE(SUM(biaya_training),0) as total_biaya_trainer,
		COALESCE(SUM(biaya_konsumsi),0) as total_biaya_konsumsi,
		COALESCE(SUM(biaya_akomodasi),0) as total_biaya_akomodasi,
		COALESCE(SUM(uang_saku),0) as total_uang_saku,
		COALESCE(SUM(biaya_transportasi),0) as total_biaya_transportasi,
		COALESCE(SUM(biaya_lainlain),0) as total_biaya_lainlain,
		COALESCE(AVG(NULLIF(total,0)),0) as rata_rata_biaya,
		COALESCE(AVG(NULLIF(post_test,0)),0) as avg_post_test,
		COALESCE(AVG(NULLIF(nilai_evaluasi_pelaksanaan,0)),0) as avg_evaluasi
	`).Scan(&sum)

	return map[string]interface{}{
		"total_peserta":           sum.TotalPeserta,
		"total_realisasi":         sum.TotalRealisasi,
		"total_biaya_trainer":     sum.TotalBiayaTrainer,
		"total_biaya_konsumsi":    sum.TotalBiayaKonsumsi,
		"total_biaya_akomodasi":   sum.TotalBiayaAkomodasi,
		"total_uang_saku":         sum.TotalUangSaku,
		"total_biaya_transportasi": sum.TotalBiayaTransport,
		"total_biaya_lainlain":    sum.TotalBiayaLainnya,
		"rata_rata_biaya":         sum.RataRataBiaya,
		"avg_post_test":           sum.AvgPostTest,
		"avg_evaluasi":            sum.AvgEvaluasi,
	}, nil
}

func (s *PegawaiService) CreateRealisasiTraining(data *model.RealisasiTraining) (*model.RealisasiTraining, error) {
	if err := s.DBs.DB.Create(data).Error; err != nil {
		return nil, err
	}
	return data, nil
}

func (s *PegawaiService) UpdateRealisasiTraining(data *model.RealisasiTraining) (*model.RealisasiTraining, error) {
	if data.ID == 0 {
		return nil, fmt.Errorf("ID realisasi training tidak valid")
	}
	if err := s.DBs.DB.Save(data).Error; err != nil {
		return nil, err
	}
	return data, nil
}

func (s *PegawaiService) DeleteRealisasiTraining(id int) error {
	return s.DBs.DB.Delete(&model.RealisasiTraining{}, id).Error
}

func (s *PegawaiService) GetRealisasiTrainingByID(id int) (*model.RealisasiTraining, error) {
	var rec model.RealisasiTraining
	if err := s.DBs.DB.First(&rec, id).Error; err != nil {
		return nil, fmt.Errorf("data realisasi training tidak ditemukan: %v", err)
	}
	return &rec, nil
}

// EnsureRealisasiTrainingTable auto-migrates the table
func (s *PegawaiService) EnsureRealisasiTrainingTable() error {
	return s.DBs.DB.AutoMigrate(&model.RealisasiTraining{})
}

// parseFlexDate tries multiple date formats
func parseFlexDate(str string) (*time.Time, error) {
	if str == "" {
		return nil, nil
	}
	formats := []string{"2006-01-02", "02/01/2006", "01/02/2006", "2006-01-02T15:04:05Z07:00"}
	for _, f := range formats {
		if t, err := time.Parse(f, str); err == nil {
			return &t, nil
		}
	}
	return nil, fmt.Errorf("cannot parse date: %s", str)
}

// ParseRealisasiFromMap converts a map (from JSON body) to RealisasiTraining struct
func ParseRealisasiFromMap(body map[string]interface{}) (*model.RealisasiTraining, error) {
	rec := &model.RealisasiTraining{}
	if v, ok := body["id"]; ok {
		switch val := v.(type) {
		case float64:
			rec.ID = int(val)
		}
	}

	str := func(key string) string {
		if v, ok := body[key]; ok && v != nil {
			return fmt.Sprintf("%v", v)
		}
		return ""
	}
	flt := func(key string) float64 {
		if v, ok := body[key]; ok && v != nil {
			switch val := v.(type) {
			case float64:
				return val
			case int:
				return float64(val)
			}
		}
		return 0
	}
	integer := func(key string) int {
		if v, ok := body[key]; ok && v != nil {
			switch val := v.(type) {
			case float64:
				return int(val)
			case int:
				return val
			}
		}
		return 0
	}

	rec.NomorIndukPegawai = str("nomor_induk_pegawai")
	rec.NamaKaryawan = str("nama_karyawan")
	rec.FungsiKerja = str("fungsi_kerja")
	rec.Jabatan = str("jabatan")
	rec.UnitKerja = str("unit_kerja")
	rec.JudulPelatihan = str("judul_pelatihan")
	rec.Metode = str("metode")
	rec.Penyelenggara = str("penyelenggara")
	rec.JenisPelatihan = str("jenis_pelatihan")
	rec.KompetensiUtama = str("kompetensi_utama")
	rec.KodeFungsiKerja = str("kode_fungsi_kerja")
	rec.ClusterKompetensi = str("cluster_kompetensi")
	rec.Kehadiran = str("kehadiran")
	rec.JenisKelamin = str("jenis_kelamin")
	rec.Direktorat = str("direktorat")
	rec.LulusTidakLulus = str("lulus_tidak_lulus")
	rec.StatusPelatihan = str("status_pelatihan")
	rec.StatusPembayaran = str("status_pembayaran")
	rec.JamMulai = str("jam_mulai")
	rec.JamSelesai = str("jam_selesai")
	rec.ArahanDireksi = str("arahan_direksi")
	rec.NIP = str("nip")
	rec.BiayaAkomodasi = flt("biaya_akomodasi")
	rec.BiayaKonsumsi = flt("biaya_konsumsi")
	rec.BiayaTransportasi = flt("biaya_transportasi")
	rec.UangSaku = flt("uang_saku")
	rec.BiayaTraining = flt("biaya_training")
	rec.BiayaLainlain = flt("biaya_lainlain")
	rec.Total = flt("total")
	rec.PreTest = flt("pre_test")
	rec.PostTest = flt("post_test")
	rec.NilaiEvaluasiPelaksanaan = flt("nilai_evaluasi_pelaksanaan")
	rec.DurasiJam = flt("durasi_jam")
	rec.TahunAnggaran = integer("tahun_anggaran")
	rec.JumlahHari = integer("jumlah_hari")

	mulai, err := parseFlexDate(str("mulai"))
	if err == nil {
		rec.Mulai = mulai
	}
	selesai, err := parseFlexDate(str("selesai"))
	if err == nil {
		rec.Selesai = selesai
	}

	return rec, nil
}
// coded by: Hita Pradipta Heroestyo

func (s *PegawaiService) GetPlafonTrainingList() ([]model.PlafonTraining, error) {
	var list []model.PlafonTraining
	err := s.DBs.DB.Order("tahun_anggaran DESC, divisi ASC").Find(&list).Error
	return list, err
}

type AsesmenActualItem struct {
	KodeKompetensi string   `json:"kode_kompetensi"`
	NamaKompetensi string   `json:"nama_kompetensi"`
	LevelAktual    *float64 `json:"level_aktual"`
}

func (s *PegawaiService) GetAsesmenActualByEmployee(nama string) ([]AsesmenActualItem, error) {
	var list []AsesmenActualItem
	err := s.DBs.DB.Table("public.asesmen_kompetensi").
		Select("kode_kompetensi, nama_kompetensi, level_aktual").
		Where("LOWER(TRIM(nama_pegawai)) = LOWER(TRIM(?)) AND level_aktual IS NOT NULL", nama).
		Order("periode DESC").
		Scan(&list).Error
	return list, err
}
