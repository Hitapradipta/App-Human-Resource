package controller

import (
	"encoding/json"
	"net/http"
	"strconv"

	"djp-backend/internal/model"
	"djp-backend/pkg/response"
)

// GetPeopleReportList handles GET /api/people-report/list?search=...&divisi=...&page=...&limit=...
func (c *PegawaiController) GetPeopleReportList(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	search := r.URL.Query().Get("search")
	divisi := r.URL.Query().Get("divisi")
	page, _ := strconv.Atoi(r.URL.Query().Get("page"))
	limit, _ := strconv.Atoi(r.URL.Query().Get("limit"))

	res, err := c.service.GetPeopleReportList(search, divisi, page, limit)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil data people report: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil data people report", res))
}

// GetPeopleReportDetail handles GET /api/people-report/detail?id=...&nama=...
func (c *PegawaiController) GetPeopleReportDetail(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	nama := r.URL.Query().Get("nama")

	res, err := c.service.GetPeopleReportDetail(id, nama)
	if err != nil {
		w.WriteHeader(http.StatusNotFound)
		json.NewEncoder(w).Encode(response.Error("Data pegawai tidak ditemukan: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil detail people report", res))
}

// CreatePeopleReport handles POST /api/people-report/create
func (c *PegawaiController) CreatePeopleReport(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var req model.PeopleReportDetailDTO
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	res, err := c.service.CreatePeopleReport(&req)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menyimpan data people report: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil membuat data people report", res))
}

// UpdatePeopleReport handles POST/PUT /api/people-report/update
func (c *PegawaiController) UpdatePeopleReport(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var req model.PeopleReportDetailDTO
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	res, err := c.service.UpdatePeopleReport(&req)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal memperbarui data people report: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil memperbarui data people report", res))
}

// DeletePeopleReport handles POST/DELETE /api/people-report/delete?id=...
func (c *PegawaiController) DeletePeopleReport(w http.ResponseWriter, r *http.Request) {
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
		json.NewEncoder(w).Encode(response.Error("ID pegawai tidak valid"))
		return
	}

	if err := c.service.DeletePeopleReport(id); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menghapus data people report: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil menghapus data people report", nil))
}

// GetJabatanKompetensiTarget handles GET /api/people-report/kompetensi-target?jabatan=...
func (c *PegawaiController) GetJabatanKompetensiTarget(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	jabatan := r.URL.Query().Get("jabatan")
	res, err := c.service.GetJabatanKompetensiTarget(jabatan)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil data kompetensi target: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil data target kompetensi jabatan", res))
}
// coded by: Hita Pradipta Heroestyo
