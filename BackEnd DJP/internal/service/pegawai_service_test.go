package service

import (
	"djp-backend/config"
	"testing"
)

func TestDJPService(t *testing.T) {
	config.ConnectDB()
	svc := NewPegawaiService(config.DBs)

	t.Run("TestMatchAllJobTitles", func(t *testing.T) {
		list, err := svc.GetAllJobTitles()
		if err != nil {
			t.Fatalf("Failed to fetch job titles: %v", err)
		}
		if len(list) != 96 {
			t.Errorf("Expected exactly 96 job titles (101 minus 5 hidden), got %d", len(list))
		}
		for _, item := range list {
			if item.JobTitle == "Direktorat Utama" ||
				item.JobTitle == "Direktorat Bisnis" ||
				item.JobTitle == "Direktorat Keuangan & Manajemen Risiko" ||
				item.JobTitle == "Deputi Direktur Pembiayaan dan Syariah" ||
				item.JobTitle == "Staf Karyawan Penugasan" {
				t.Errorf("Found hidden job title in list: %s", item.JobTitle)
			}
		}
		t.Logf("Total DJP list count: %d", len(list))
	})

	t.Run("TestNewlyImportedDJP", func(t *testing.T) {
		testCases := []struct {
			id       int
			title    string
			minTJU   int
			minActs  int
		}{
			{13, "Kepala Divisi Manajemen Kredit", 14, 80},
			{12, "Kepala Divisi Tresuri & Hubungan Investor", 7, 25},
			{38, "Staf Human Capital Business Partner", 15, 100},
			{39, "Staf Layanan SDM", 12, 40},
			{40, "Staf Kompensasi & Manfaat", 11, 100},
			{15, "Kepala Divisi Keuangan & Penyelesaian Transaksi", 6, 20},
			{51, "Staf Anggaran & Manajemen Keuangan", 15, 40},
			{52, "Staf Pengendalian Anggaran", 6, 18},
			{54, "Staf Kebijakan Akuntansi", 8, 55},
		}

		for _, tc := range testCases {
			djp, err := svc.GetDJPByID(tc.id)
			if err != nil {
				t.Fatalf("Failed to fetch DJP for ID %d (%s): %v", tc.id, tc.title, err)
			}
			if djp.JobTitle != tc.title {
				t.Errorf("ID %d expected title %s, got %s", tc.id, tc.title, djp.JobTitle)
			}
			if djp.MisiJabatan == "" {
				t.Errorf("%s has empty MisiJabatan", tc.title)
			}
			if len(djp.TJUList) < tc.minTJU {
				t.Errorf("%s expected at least %d TJU, got %d", tc.title, tc.minTJU, len(djp.TJUList))
			}
			if len(djp.AktivitasList) < tc.minActs {
				t.Errorf("%s expected at least %d Aktivitas, got %d", tc.title, tc.minActs, len(djp.AktivitasList))
			}
			t.Logf("SUCCESS [%s]: Code=%s, MisiLen=%d, TJUs=%d, Acts=%d, Atasan=%s",
				djp.JobTitle, djp.KodeDokumen, len(djp.MisiJabatan), len(djp.TJUList), len(djp.AktivitasList), djp.AtasanLangsung)
		}
	})
}
// coded by: Hita Pradipta Heroestyo
