package controller

import (
	"encoding/json"
	"net/http"
	"strconv"

	"djp-backend/internal/service"
	"djp-backend/pkg/response"
)

// ============================================================
// Realisasi Training Controller
// ============================================================

// GetRealisasiTrainingList handles GET /api/realisasi-training/list
func (c *PegawaiController) GetRealisasiTrainingList(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	yearStr := r.URL.Query().Get("year")
	year, _ := strconv.Atoi(yearStr)
	search := r.URL.Query().Get("search")
	unitKerja := r.URL.Query().Get("unit_kerja")
	jenisPelatihan := r.URL.Query().Get("jenis_pelatihan")
	page, _ := strconv.Atoi(r.URL.Query().Get("page"))
	limit, _ := strconv.Atoi(r.URL.Query().Get("limit"))

	res, err := c.service.GetRealisasiTrainingList(year, search, unitKerja, jenisPelatihan, page, limit)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil data realisasi training: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil data realisasi training", res))
}

// GetRealisasiTrainingYears handles GET /api/realisasi-training/years
func (c *PegawaiController) GetRealisasiTrainingYears(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	years, err := c.service.GetRealisasiTrainingYears()
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil tahun: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("OK", years))
}

// GetRealisasiTrainingSummary handles GET /api/realisasi-training/summary?year=...
func (c *PegawaiController) GetRealisasiTrainingSummary(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	year, _ := strconv.Atoi(r.URL.Query().Get("year"))
	res, err := c.service.GetRealisasiTrainingSummary(year)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil summary: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("OK", res))
}

// CreateRealisasiTraining handles POST /api/realisasi-training/create
func (c *PegawaiController) CreateRealisasiTraining(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var body map[string]interface{}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	rec, err := service.ParseRealisasiFromMap(body)
	if err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Data tidak valid: " + err.Error()))
		return
	}

	result, err := c.service.CreateRealisasiTraining(rec)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menyimpan: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("Berhasil menyimpan realisasi training", result))
}

// UpdateRealisasiTraining handles PUT /api/realisasi-training/update
func (c *PegawaiController) UpdateRealisasiTraining(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var body map[string]interface{}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	rec, err := service.ParseRealisasiFromMap(body)
	if err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Data tidak valid: " + err.Error()))
		return
	}

	result, err := c.service.UpdateRealisasiTraining(rec)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal memperbarui: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("Berhasil memperbarui realisasi training", result))
}

// DeleteRealisasiTraining handles DELETE /api/realisasi-training/delete?id=...
func (c *PegawaiController) DeleteRealisasiTraining(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	if id <= 0 {
		var body struct {
			ID int `json:"id"`
		}
		json.NewDecoder(r.Body).Decode(&body)
		id = body.ID
	}

	if id <= 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID tidak valid"))
		return
	}

	if err := c.service.DeleteRealisasiTraining(id); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menghapus: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("Berhasil menghapus realisasi training", nil))
}
// coded by: Hita Pradipta Heroestyo

// GetPlafonTrainingList handles GET /api/realisasi-training/plafon
func (c *PegawaiController) GetPlafonTrainingList(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == "OPTIONS" {
		w.WriteHeader(http.StatusOK)
		return
	}
	list, err := c.service.GetPlafonTrainingList()
	if err != nil {
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(map[string]interface{}{"success": false, "message": err.Error()})
		return
	}
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(map[string]interface{}{"success": true, "data": list})
}

// GetAsesmenActualByEmployee handles GET /api/asesmen-kompetensi/by-employee?nama=...
func (c *PegawaiController) GetAsesmenActualByEmployee(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == "OPTIONS" {
		w.WriteHeader(http.StatusOK)
		return
	}
	nama := r.URL.Query().Get("nama")
	list, err := c.service.GetAsesmenActualByEmployee(nama)
	if err != nil {
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(map[string]interface{}{"success": false, "message": err.Error()})
		return
	}
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(map[string]interface{}{"success": true, "data": list})
}
