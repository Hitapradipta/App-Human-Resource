package controller

import (
	"encoding/json"
	"net/http"
	"strconv"

	"djp-backend/internal/model"
	"djp-backend/pkg/response"
)

// ============================================================
// SHL Assessment Controller
// ============================================================

// GetShlList handles GET /api/shl/list
func (c *PegawaiController) GetShlList(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	yearStr := r.URL.Query().Get("year")
	year, _ := strconv.Atoi(yearStr)
	search := r.URL.Query().Get("search")
	page, _ := strconv.Atoi(r.URL.Query().Get("page"))
	limit, _ := strconv.Atoi(r.URL.Query().Get("limit"))

	res, err := c.service.GetShlList(year, search, page, limit)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil data SHL: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil data SHL", res))
}

// GetShlDetail handles GET /api/shl/detail?id=...
func (c *PegawaiController) GetShlDetail(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	if id <= 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID tidak valid"))
		return
	}

	item, err := c.service.GetShlDetail(id)
	if err != nil {
		w.WriteHeader(http.StatusNotFound)
		json.NewEncoder(w).Encode(response.Error("Data SHL tidak ditemukan: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("OK", item))
}

// GetShlByEmployee handles GET /api/shl/by-employee?name=...
func (c *PegawaiController) GetShlByEmployee(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	name := r.URL.Query().Get("name")
	if name == "" {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Parameter name wajib diisi"))
		return
	}

	list, err := c.service.GetShlByEmployee(name)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mencari data SHL pegawai: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("OK", list))
}

// GetShlYears handles GET /api/shl/years
func (c *PegawaiController) GetShlYears(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	years, err := c.service.GetShlYears()
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil tahun SHL: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("OK", years))
}

// CreateShl handles POST /api/shl/create
func (c *PegawaiController) CreateShl(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var item model.ShlAssessment
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	res, err := c.service.CreateShl(&item)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menyimpan SHL: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("Berhasil menyimpan data SHL", res))
}

// UpdateShl handles PUT /api/shl/update
func (c *PegawaiController) UpdateShl(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var item model.ShlAssessment
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	res, err := c.service.UpdateShl(&item)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal memperbarui SHL: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("Berhasil memperbarui data SHL", res))
}

// DeleteShl handles DELETE /api/shl/delete?id=...
func (c *PegawaiController) DeleteShl(w http.ResponseWriter, r *http.Request) {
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

	if err := c.service.DeleteShl(id); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menghapus SHL: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("Berhasil menghapus data SHL", nil))
}
// coded by: Hita Pradipta Heroestyo
