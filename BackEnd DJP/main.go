package main

import (
	"fmt"
	"log"
	"net/http"
	"os"
	"path/filepath"

	"djp-backend/config"
	"djp-backend/internal/controller"
	"djp-backend/internal/service"

	"github.com/joho/godotenv"
)

func main() {
	_ = godotenv.Load()
	config.ConnectDB()

	pegawaiService := service.NewPegawaiService(config.DBs)
	_ = pegawaiService.InitDJPDokumen()
	pegawaiController := controller.NewPegawaiController(pegawaiService)

	mux := http.NewServeMux()

	// Authentication APIs
	mux.HandleFunc("/api/auth/login", pegawaiController.Login)
	mux.HandleFunc("/auth/login", pegawaiController.Login)
	mux.HandleFunc("/api/auth/verify", pegawaiController.VerifyToken)
	mux.HandleFunc("/api/auth/me", pegawaiController.VerifyToken)

	// Pegawai & Distinct Job Profile APIs
	mux.HandleFunc("/api/pegawai/list", pegawaiController.GetJobTitles)
	mux.HandleFunc("/api/job-titles", pegawaiController.GetJobTitles)
	mux.HandleFunc("/api/pegawai/preview", pegawaiController.GetDJPDetail)
	mux.HandleFunc("/api/pegawai/detail", pegawaiController.GetDJPDetail)
	mux.HandleFunc("/api/pegawai/update", pegawaiController.UpdateDJPDetail)
	mux.HandleFunc("/api/pegawai/", pegawaiController.GetDJPDetail)

	// DJP Versioning, History & Approval APIs
	mux.HandleFunc("/api/djp/list", pegawaiController.GetJobTitles)
	mux.HandleFunc("/api/djp/detail", pegawaiController.GetDJPDetail)
	mux.HandleFunc("/api/djp/create", pegawaiController.CreateDJP)
	mux.HandleFunc("/api/djp/adjust", pegawaiController.AdjustDJP)
	mux.HandleFunc("/api/djp/history", pegawaiController.GetDJPHistory)
	mux.HandleFunc("/api/djp/approve", pegawaiController.ApproveDJP)
	mux.HandleFunc("/api/djp/pending-approvals", pegawaiController.GetPendingDJPApprovals)
	mux.HandleFunc("/api/djp/delete", pegawaiController.DeleteDJP)

	// Tanggung Jawab Utama (TJU) APIs (Table: tju_import_staging)
	mux.HandleFunc("/api/tju/list", pegawaiController.GetTJUList)
	mux.HandleFunc("/api/tju/job-titles", pegawaiController.GetTJUJobTitles)
	mux.HandleFunc("/api/tju/create", pegawaiController.CreateTJU)
	mux.HandleFunc("/api/tju/update", pegawaiController.UpdateTJU)
	mux.HandleFunc("/api/tju/delete", pegawaiController.DeleteTJU)

	// Struktur Organisasi APIs (Table: mst_so)
	mux.HandleFunc("/api/so/tree", pegawaiController.GetSOTree)
	mux.HandleFunc("/api/so/list", pegawaiController.GetSOList)
	mux.HandleFunc("/api/so/create", pegawaiController.CreateSO)
	mux.HandleFunc("/api/so/update", pegawaiController.UpdateSO)
	mux.HandleFunc("/api/so/delete", pegawaiController.DeleteSO)
	mux.HandleFunc("/api/so/generate-from-skd", pegawaiController.GenerateSOFromSKD)
	mux.HandleFunc("/api/so/delete-year", pegawaiController.DeleteYearSO)

	// SKD Organisasi APIs (Table: skd_organisasi)
	mux.HandleFunc("/api/skd/list", pegawaiController.GetSKDList)
	mux.HandleFunc("/api/skd/detail", pegawaiController.GetSKDDetail)
	mux.HandleFunc("/api/skd/parse-pdf", pegawaiController.ParseSKDPDF)

	// Aktivitas Pekerjaan APIs (Table: aktivita_pekerjaan)
	mux.HandleFunc("/api/aktivitas/list", pegawaiController.GetAktivitasList)
	mux.HandleFunc("/api/aktivitas/job-titles", pegawaiController.GetAktivitasJobTitles)
	mux.HandleFunc("/api/aktivitas/tju-list", pegawaiController.GetAktivitasTJUList)
	mux.HandleFunc("/api/aktivitas/create", pegawaiController.CreateAktivitas)
	mux.HandleFunc("/api/aktivitas/update", pegawaiController.UpdateAktivitas)
	mux.HandleFunc("/api/aktivitas/delete", pegawaiController.DeleteAktivitas)

	// Output APIs (Table: mst_output)
	mux.HandleFunc("/api/output/list", pegawaiController.GetOutputList)
	mux.HandleFunc("/api/output/create", pegawaiController.CreateOutput)
	mux.HandleFunc("/api/output/update", pegawaiController.UpdateOutput)
	mux.HandleFunc("/api/output/delete", pegawaiController.DeleteOutput)

	// Kompetensi (Table: mst_kompetensi) APIs
	mux.HandleFunc("/api/kompetensi/list", pegawaiController.GetKompetensiList)
	mux.HandleFunc("/api/kompetensi/categories", pegawaiController.GetKompetensiCategories)
	mux.HandleFunc("/api/kompetensi/create", pegawaiController.CreateKompetensi)
	mux.HandleFunc("/api/kompetensi/update", pegawaiController.UpdateKompetensi)
	mux.HandleFunc("/api/kompetensi/delete", pegawaiController.DeleteKompetensi)
	mux.HandleFunc("/api/competency/master", pegawaiController.GetMasterKompetensi)
	mux.HandleFunc("/api/competency/by-job", pegawaiController.GetJobKompetensi)

	// Sertifikat (Table: sertifikat) APIs
	mux.HandleFunc("/api/sertifikat/list", pegawaiController.GetSertifikatList)
	mux.HandleFunc("/api/sertifikat/create", pegawaiController.CreateSertifikat)
	mux.HandleFunc("/api/sertifikat/update", pegawaiController.UpdateSertifikat)
	mux.HandleFunc("/api/sertifikat/delete", pegawaiController.DeleteSertifikat)

	// People Report APIs
	mux.HandleFunc("/api/people-report/list", pegawaiController.GetPeopleReportList)
	mux.HandleFunc("/api/people-report/detail", pegawaiController.GetPeopleReportDetail)
	mux.HandleFunc("/api/people-report/create", pegawaiController.CreatePeopleReport)
	mux.HandleFunc("/api/people-report/update", pegawaiController.UpdatePeopleReport)
	mux.HandleFunc("/api/people-report/delete", pegawaiController.DeletePeopleReport)
	mux.HandleFunc("/api/people-report/kompetensi-target", pegawaiController.GetJabatanKompetensiTarget)

	// Realisasi Training APIs
	_ = pegawaiService.EnsureRealisasiTrainingTable()
	mux.HandleFunc("/api/realisasi-training/list", pegawaiController.GetRealisasiTrainingList)
	mux.HandleFunc("/api/realisasi-training/plafon", pegawaiController.GetPlafonTrainingList)
	mux.HandleFunc("/api/asesmen-kompetensi/by-employee", pegawaiController.GetAsesmenActualByEmployee)
	mux.HandleFunc("/api/realisasi-training/years", pegawaiController.GetRealisasiTrainingYears)
	mux.HandleFunc("/api/realisasi-training/summary", pegawaiController.GetRealisasiTrainingSummary)
	mux.HandleFunc("/api/realisasi-training/create", pegawaiController.CreateRealisasiTraining)
	mux.HandleFunc("/api/realisasi-training/update", pegawaiController.UpdateRealisasiTraining)
	mux.HandleFunc("/api/realisasi-training/delete", pegawaiController.DeleteRealisasiTraining)

	// SHL Assessment APIs
	_ = pegawaiService.EnsureShlTable()
	mux.HandleFunc("/api/shl/list", pegawaiController.GetShlList)
	mux.HandleFunc("/api/shl/detail", pegawaiController.GetShlDetail)
	mux.HandleFunc("/api/shl/by-employee", pegawaiController.GetShlByEmployee)
	mux.HandleFunc("/api/shl/years", pegawaiController.GetShlYears)
	mux.HandleFunc("/api/shl/create", pegawaiController.CreateShl)
	mux.HandleFunc("/api/shl/update", pegawaiController.UpdateShl)
	mux.HandleFunc("/api/shl/delete", pegawaiController.DeleteShl)

	// Admin User Access & Security APIs
	_ = pegawaiService.EnsureAccessLogTable()
	mux.HandleFunc("/api/admin/access-logs", pegawaiController.GetAccessLogs)
	mux.HandleFunc("/api/admin/users", pegawaiController.GetAdminUsers)
	mux.HandleFunc("/api/admin/users/status", pegawaiController.ToggleUserStatus)
	mux.HandleFunc("/api/admin/users/reset-password", pegawaiController.AdminResetPassword)
	mux.HandleFunc("/api/admin/users/permissions", func(w http.ResponseWriter, r *http.Request) {
		if r.Method == http.MethodPost {
			pegawaiController.SaveUserPermissions(w, r)
		} else {
			pegawaiController.GetUserPermissions(w, r)
		}
	})
	mux.HandleFunc("/api/auth/forgot-password", pegawaiController.ForgotPassword)
	mux.HandleFunc("/api/auth/request-reset", pegawaiController.RequestPasswordReset)
	mux.HandleFunc("/api/auth/verify-reset-token", pegawaiController.VerifyResetToken)
	mux.HandleFunc("/api/auth/reset-password-token", pegawaiController.ResetPasswordWithToken)

	// Static SKD PDF Handler
	skdUploadDir := filepath.Join(".", "uploads", "skd")
	os.MkdirAll(skdUploadDir, os.ModePerm)
	mux.Handle("/skd/", http.StripPrefix("/skd/", http.FileServer(http.Dir(skdUploadDir))))

	// Health Check
	mux.HandleFunc("/api/health", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		w.Header().Set("Access-Control-Allow-Origin", "*")
		w.Write([]byte(`{"status":"ok","databases":["djp_db","mst_so"],"message":"DJP Backend connected successfully to djp_db and mst_so"}`))
	})

	port := os.Getenv("PORT")
	if port == "" {
		port = "8088"
	}

	fmt.Printf("🚀 Server DJP Backend berjalan di http://localhost:%s\n", port)
	if err := http.ListenAndServe(":"+port, mux); err != nil {
		log.Fatalf("Server gagal dijalankan: %v", err)
	}
}
// coded by: Hita Pradipta Heroestyo
