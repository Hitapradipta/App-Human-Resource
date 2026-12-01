package model

import "time"

// RealisasiTraining represents the realisasi_training table
type RealisasiTraining struct {
	ID                        int        `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	NomorIndukPegawai         string     `gorm:"column:nomor_induk_pegawai" json:"nomor_induk_pegawai"`
	NamaKaryawan              string     `gorm:"column:nama_karyawan" json:"nama_karyawan"`
	FungsiKerja               string     `gorm:"column:fungsi_kerja" json:"fungsi_kerja"`
	Jabatan                   string     `gorm:"column:jabatan" json:"jabatan"`
	UnitKerja                 string     `gorm:"column:unit_kerja" json:"unit_kerja"`
	JudulPelatihan            string     `gorm:"column:judul_pelatihan" json:"judul_pelatihan"`
	Mulai                     *time.Time `gorm:"column:mulai" json:"mulai"`
	Selesai                   *time.Time `gorm:"column:selesai" json:"selesai"`
	Metode                    string     `gorm:"column:metode" json:"metode"`
	Penyelenggara             string     `gorm:"column:penyelenggara" json:"penyelenggara"`
	JenisPelatihan            string     `gorm:"column:jenis_pelatihan" json:"jenis_pelatihan"`
	KompetensiUtama           string     `gorm:"column:kompetensi_utama" json:"kompetensi_utama"`
	KodeFungsiKerja           string     `gorm:"column:kode_fungsi_kerja" json:"kode_fungsi_kerja"`
	ClusterKompetensi         string     `gorm:"column:cluster_kompetensi" json:"cluster_kompetensi"`
	Kehadiran                 string     `gorm:"column:kehadiran" json:"kehadiran"`
	BiayaAkomodasi            float64    `gorm:"column:biaya_akomodasi" json:"biaya_akomodasi"`
	BiayaKonsumsi             float64    `gorm:"column:biaya_konsumsi" json:"biaya_konsumsi"`
	BiayaTransportasi         float64    `gorm:"column:biaya_transportasi" json:"biaya_transportasi"`
	UangSaku                  float64    `gorm:"column:uang_saku" json:"uang_saku"`
	BiayaTraining             float64    `gorm:"column:biaya_training" json:"biaya_training"`
	BiayaLainlain             float64    `gorm:"column:biaya_lainlain" json:"biaya_lainlain"`
	Total                     float64    `gorm:"column:total" json:"total"`
	TahunAnggaran             int        `gorm:"column:tahun_anggaran" json:"tahun_anggaran"`
	JenisKelamin              string     `gorm:"column:jenis_kelamin" json:"jenis_kelamin"`
	Direktorat                string     `gorm:"column:direktorat" json:"direktorat"`
	PreTest                   float64    `gorm:"column:pre_test" json:"pre_test"`
	PostTest                  float64    `gorm:"column:post_test" json:"post_test"`
	LulusTidakLulus           string     `gorm:"column:lulus_tidak_lulus" json:"lulus_tidak_lulus"`
	NilaiEvaluasiPelaksanaan  float64    `gorm:"column:nilai_evaluasi_pelaksanaan" json:"nilai_evaluasi_pelaksanaan"`
	StatusPelatihan           string     `gorm:"column:status_pelatihan" json:"status_pelatihan"`
	StatusPembayaran          string     `gorm:"column:status_pembayaran" json:"status_pembayaran"`
	JamMulai                  string     `gorm:"column:jam_mulai" json:"jam_mulai"`
	JamSelesai                string     `gorm:"column:jam_selesai" json:"jam_selesai"`
	JumlahHari                int        `gorm:"column:jumlah_hari" json:"jumlah_hari"`
	DurasiJam                 float64    `gorm:"column:durasi_jam" json:"durasi_jam"`
	ArahanDireksi             string     `gorm:"column:arahan_direksi" json:"arahan_direksi"`
	NIP                       string     `gorm:"column:nip" json:"nip"`
	CreatedAt                 time.Time  `gorm:"column:created_at;autoCreateTime" json:"created_at"`
	UpdatedAt                 time.Time  `gorm:"column:updated_at;autoUpdateTime" json:"updated_at"`
}

func (RealisasiTraining) TableName() string {
	return "realisasi_training"
}
// coded by: Hita Pradipta Heroestyo
