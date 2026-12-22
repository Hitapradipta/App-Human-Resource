package controller

import (
	"encoding/json"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"strconv"
	"strings"

	"djp-backend/internal/model"
	"djp-backend/internal/service"
	"djp-backend/pkg/jwt"
	"djp-backend/pkg/response"
)

type PegawaiController struct {
	service *service.PegawaiService
}

func NewPegawaiController(service *service.PegawaiService) *PegawaiController {
	return &PegawaiController{service: service}
}

func enableCORS(w http.ResponseWriter) {
	w.Header().Set("Access-Control-Allow-Origin", "*")
	w.Header().Set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
	w.Header().Set("Access-Control-Allow-Headers", "Content-Type, Authorization, X-Requested-With")
	w.Header().Set("Content-Type", "application/json")
}

// GetJobTitles returns list of available Job Profiles with support for year, status and search filters
func (c *PegawaiController) GetJobTitles(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	yearStr := r.URL.Query().Get("year")
	status := r.URL.Query().Get("status")
	search := r.URL.Query().Get("search")
	year, _ := strconv.Atoi(yearStr)

	list, err := c.service.GetDJPList(year, status, search)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil daftar job title: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil daftar job title", list))
}

// GetDJPDetail handles fetching a single DJP document by ?id=... or ?job_title=... or path parameter
func (c *PegawaiController) GetDJPDetail(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	idStr := r.URL.Query().Get("id")
	jobTitle := r.URL.Query().Get("job_title")

	// Check if ID is in path: /api/pegawai/{id}
	if idStr == "" && jobTitle == "" {
		pathParts := strings.Split(strings.Trim(r.URL.Path, "/"), "/")
		if len(pathParts) >= 3 && pathParts[1] == "pegawai" {
			lastPart := pathParts[len(pathParts)-1]
			if lastPart != "preview" && lastPart != "detail" && lastPart != "list" && lastPart != "update" {
				idStr = lastPart
			}
		}
	}

	// Priority 1: Fetch by ID
	if idStr != "" {
		id, err := strconv.Atoi(idStr)
		if err == nil {
			detail, err := c.service.GetDJPByID(id)
			if err != nil {
				w.WriteHeader(http.StatusNotFound)
				json.NewEncoder(w).Encode(response.Error(err.Error()))
				return
			}
			json.NewEncoder(w).Encode(response.Success("Berhasil mengambil data DJP", detail))
			return
		}
	}

	// Priority 2: Fetch by JobTitle
	if jobTitle != "" {
		detail, err := c.service.GetDJPByJobTitle(jobTitle)
		if err != nil {
			w.WriteHeader(http.StatusNotFound)
			json.NewEncoder(w).Encode(response.Error(err.Error()))
			return
		}
		json.NewEncoder(w).Encode(response.Success("Berhasil mengambil data DJP", detail))
		return
	}

	// Default fallback: ID 1 (Staf Learning & Talent Development)
	detail, err := c.service.GetDJPByID(1)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal memuat dokumen default: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil data DJP default", detail))
}

// UpdateDJPDetail saves edited form data during preview
func (c *PegawaiController) UpdateDJPDetail(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var req model.DJPDetailDTO
	body, err := io.ReadAll(r.Body)
	if err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Gagal membaca request body"))
		return
	}

	if err := json.Unmarshal(body, &req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	if err := c.service.UpdateDJPDetail(&req); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menyimpan perubahan DJP: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Perubahan dokumen DJP berhasil disimpan!", req))
}

// Login authenticates super admin or other users from mst_user_login (supports username or email)
func (c *PegawaiController) Login(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var identifier string
	var password string

	// Attempt JSON decode
	var jsonReq model.LoginRequestDTO
	body, _ := io.ReadAll(r.Body)
	if len(body) > 0 {
		_ = json.Unmarshal(body, &jsonReq)
		identifier = jsonReq.Username
		if identifier == "" {
			identifier = jsonReq.Email
		}
		password = jsonReq.Password
	}

	// Form values fallback
	if identifier == "" {
		identifier = r.FormValue("username")
		if identifier == "" {
			identifier = r.FormValue("email")
		}
		password = r.FormValue("password")
	}

	if identifier == "" || password == "" {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Username/Email dan Password wajib diisi"))
		return
	}

	ipAddr := r.Header.Get("X-Forwarded-For")
	if ipAddr == "" {
		ipAddr = r.Header.Get("X-Real-IP")
	}
	if ipAddr == "" {
		ipAddr = r.RemoteAddr
	}
	userAgent := r.UserAgent()

	loginRes, err := c.service.Login(identifier, password)
	if err != nil {
		c.service.RecordAccessLog(model.AppAccessLog{
			Username:  identifier,
			IPAddress: ipAddr,
			UserAgent: userAgent,
			Status:    "FAILED",
		})
		w.WriteHeader(http.StatusUnauthorized)
		json.NewEncoder(w).Encode(response.Error("Login gagal: " + err.Error()))
		return
	}

	userID, _ := loginRes.UserData["id"].(int)
	username, _ := loginRes.UserData["username"].(string)
	fullName, _ := loginRes.UserData["name"].(string)
	email, _ := loginRes.UserData["email"].(string)
	roleName, _ := loginRes.UserData["role"].(string)
	divisi, _ := loginRes.UserData["divisi"].(string)
	c.service.RecordAccessLog(model.AppAccessLog{
		UserID:    userID,
		Username:  username,
		FullName:  fullName,
		Email:     email,
		RoleName:  roleName,
		Divisi:    divisi,
		IPAddress: ipAddr,
		UserAgent: userAgent,
		Status:    "SUCCESS",
	})

	w.WriteHeader(http.StatusOK)
	json.NewEncoder(w).Encode(loginRes)
}

// VerifyToken handles GET /api/auth/verify or /api/auth/me to check JWT validity
func (c *PegawaiController) VerifyToken(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	authHeader := r.Header.Get("Authorization")
	if authHeader == "" {
		w.WriteHeader(http.StatusUnauthorized)
		json.NewEncoder(w).Encode(response.Error("Authorization header tidak ditemukan"))
		return
	}

	parts := strings.Split(authHeader, " ")
	if len(parts) != 2 || parts[0] != "Bearer" {
		w.WriteHeader(http.StatusUnauthorized)
		json.NewEncoder(w).Encode(response.Error("Format token harus: Bearer <token>"))
		return
	}

	claims, err := jwt.ValidateToken(parts[1])
	if err != nil {
		w.WriteHeader(http.StatusUnauthorized)
		json.NewEncoder(w).Encode(response.Error("Token tidak valid: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Token valid", claims))
}

// GetFormPreview keeps backward compatibility
func (c *PegawaiController) GetFormPreview(w http.ResponseWriter, r *http.Request) {
	c.GetDJPDetail(w, r)
}

// GetTJUList handles GET /api/tju/list
func (c *PegawaiController) GetTJUList(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	page, _ := strconv.Atoi(r.URL.Query().Get("page"))
	if page < 1 {
		page = 1
	}
	limit, _ := strconv.Atoi(r.URL.Query().Get("limit"))
	if limit < 1 {
		limit = 10
	}
	search := r.URL.Query().Get("search")
	jobTitle := r.URL.Query().Get("job_title")

	res, err := c.service.GetTJUList(page, limit, search, jobTitle)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil data TJU: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil data TJU", res))
}

// GetTJUJobTitles handles GET /api/tju/job-titles
func (c *PegawaiController) GetTJUJobTitles(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	titles, err := c.service.GetTJUJobTitles()
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil daftar jabatan TJU: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil daftar jabatan TJU", titles))
}

// CreateTJU handles POST /api/tju/create
func (c *PegawaiController) CreateTJU(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var item model.TjuImportStaging
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	if err := c.service.CreateTJU(&item); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menambah data TJU: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Data TJU berhasil ditambahkan!", item))
}

// UpdateTJU handles PUT/POST /api/tju/update
func (c *PegawaiController) UpdateTJU(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var item model.TjuImportStaging
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	id := item.ID
	if id == 0 {
		idStr := r.URL.Query().Get("id")
		id, _ = strconv.Atoi(idStr)
	}

	if id == 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID TJU wajib disertakan untuk update"))
		return
	}

	if err := c.service.UpdateTJU(id, &item); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengubah data TJU: " + err.Error()))
		return
	}

	item.ID = id
	json.NewEncoder(w).Encode(response.Success("Data TJU berhasil diubah!", item))
}

// DeleteTJU handles DELETE/POST /api/tju/delete
func (c *PegawaiController) DeleteTJU(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	idStr := r.URL.Query().Get("id")
	if idStr == "" {
		var body struct {
			ID int `json:"id"`
		}
		_ = json.NewDecoder(r.Body).Decode(&body)
		if body.ID > 0 {
			idStr = strconv.Itoa(body.ID)
		}
	}

	id, err := strconv.Atoi(idStr)
	if err != nil || id <= 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID TJU tidak valid untuk penghapusan"))
		return
	}

	if err := c.service.DeleteTJU(id); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menghapus data TJU: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Data TJU berhasil dihapus!", map[string]int{"id": id}))
}

// GetSOTree handles GET /api/so/tree?year=...
func (c *PegawaiController) GetSOTree(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	year, _ := strconv.Atoi(r.URL.Query().Get("year"))
	tree, err := c.service.GetSOTree(year)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil struktur organisasi: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil struktur organisasi", tree))
}

// GetSOList handles GET /api/so/list?year=...
func (c *PegawaiController) GetSOList(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	year, _ := strconv.Atoi(r.URL.Query().Get("year"))
	list, err := c.service.GetSOList(year)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil daftar struktur organisasi: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil daftar struktur organisasi", list))
}

// CreateSO handles POST /api/so/create
func (c *PegawaiController) CreateSO(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var item model.MstSO
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	if err := c.service.CreateSO(&item); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menambah posisi struktur organisasi: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Posisi struktur organisasi berhasil ditambahkan!", item))
}

// UpdateSO handles POST/PUT /api/so/update
func (c *PegawaiController) UpdateSO(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	var item model.MstSO
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}
	if id == 0 && item.ID != 0 {
		id = item.ID
	}
	if id == 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID posisi tidak boleh kosong"))
		return
	}

	if err := c.service.UpdateSO(id, &item); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal memperbarui posisi struktur organisasi: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Posisi struktur organisasi berhasil diperbarui!", item))
}

// DeleteSO handles POST/DELETE /api/so/delete
func (c *PegawaiController) DeleteSO(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	if id == 0 {
		var req struct {
			ID int `json:"id"`
		}
		json.NewDecoder(r.Body).Decode(&req)
		id = req.ID
	}
	if id == 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID posisi tidak boleh kosong"))
		return
	}

	if err := c.service.DeleteSO(id); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menghapus posisi struktur organisasi: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Posisi struktur organisasi berhasil dihapus!", map[string]int{"id": id}))
}

// -------------------------------------------------------------
// AKTIVITAS PEKERJAAN CONTROLLER
// -------------------------------------------------------------

// GetAktivitasList handles GET /api/aktivitas/list
func (c *PegawaiController) GetAktivitasList(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	page, _ := strconv.Atoi(r.URL.Query().Get("page"))
	limit, _ := strconv.Atoi(r.URL.Query().Get("limit"))
	search := r.URL.Query().Get("search")
	jobTitle := r.URL.Query().Get("job_title")
	status := r.URL.Query().Get("status")

	res, err := c.service.GetAktivitasList(page, limit, search, jobTitle, status)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil data aktivitas: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil data aktivitas", res))
}

// GetAktivitasJobTitles handles GET /api/aktivitas/job-titles
func (c *PegawaiController) GetAktivitasJobTitles(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	titles, err := c.service.GetAktivitasJobTitles()
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil daftar jabatan aktivitas: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil daftar jabatan aktivitas", titles))
}

// GetAktivitasTJUList handles GET /api/aktivitas/tju-list
func (c *PegawaiController) GetAktivitasTJUList(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	jobTitle := r.URL.Query().Get("job_title")
	tjus, err := c.service.GetAktivitasTJUList(jobTitle)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil daftar TJU: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil daftar TJU", tjus))
}

// CreateAktivitas handles POST /api/aktivitas/create
func (c *PegawaiController) CreateAktivitas(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var item model.AktivitaPekerjaan
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	if err := c.service.CreateAktivitas(&item); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menambah aktivitas: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Aktivitas berhasil ditambahkan!", item))
}

// UpdateAktivitas handles POST/PUT /api/aktivitas/update
func (c *PegawaiController) UpdateAktivitas(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	var item model.AktivitaPekerjaan
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}
	if id == 0 && item.ID != 0 {
		id = item.ID
	}
	if id == 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID aktivitas tidak boleh kosong"))
		return
	}

	if err := c.service.UpdateAktivitas(id, &item); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal memperbarui aktivitas: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Aktivitas berhasil diperbarui!", item))
}

// DeleteAktivitas handles POST/DELETE /api/aktivitas/delete
func (c *PegawaiController) DeleteAktivitas(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	if id == 0 {
		var req struct {
			ID int `json:"id"`
		}
		json.NewDecoder(r.Body).Decode(&req)
		id = req.ID
	}
	if id == 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID aktivitas tidak boleh kosong"))
		return
	}

	if err := c.service.DeleteAktivitas(id); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menghapus aktivitas: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Aktivitas berhasil dihapus!", map[string]int{"id": id}))
}

// -------------------------------------------------------------
// OUTPUT (mst_output) CONTROLLER
// -------------------------------------------------------------

// GetOutputList handles GET /api/output/list
func (c *PegawaiController) GetOutputList(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	page, _ := strconv.Atoi(r.URL.Query().Get("page"))
	limit, _ := strconv.Atoi(r.URL.Query().Get("limit"))
	search := r.URL.Query().Get("search")
	tipeFungsi := r.URL.Query().Get("tipe_fungsi")

	res, err := c.service.GetOutputList(page, limit, search, tipeFungsi)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil data output: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil data output", res))
}

// CreateOutput handles POST /api/output/create
func (c *PegawaiController) CreateOutput(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var item model.MstOutput
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	if err := c.service.CreateOutput(&item); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menambah output: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Output berhasil ditambahkan!", item))
}

// UpdateOutput handles POST/PUT /api/output/update
func (c *PegawaiController) UpdateOutput(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	var item model.MstOutput
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}
	if id == 0 && item.ID != 0 {
		id = item.ID
	}
	if id == 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID output tidak boleh kosong"))
		return
	}

	if err := c.service.UpdateOutput(id, &item); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal memperbarui output: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Output berhasil diperbarui!", item))
}

// DeleteOutput handles POST/DELETE /api/output/delete
func (c *PegawaiController) DeleteOutput(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	if id == 0 {
		var req struct {
			ID int `json:"id"`
		}
		json.NewDecoder(r.Body).Decode(&req)
		id = req.ID
	}
	if id == 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID output tidak boleh kosong"))
		return
	}

	if err := c.service.DeleteOutput(id); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menghapus output: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Output berhasil dihapus!", map[string]int{"id": id}))
}

// -------------------------------------------------------------
// KOMPETENSI (mst_kompetensi) CONTROLLER
// -------------------------------------------------------------

// GetKompetensiList handles GET /api/kompetensi/list
func (c *PegawaiController) GetKompetensiList(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	page, _ := strconv.Atoi(r.URL.Query().Get("page"))
	limit, _ := strconv.Atoi(r.URL.Query().Get("limit"))
	search := r.URL.Query().Get("search")
	kategori := r.URL.Query().Get("kategori")

	res, err := c.service.GetKompetensiList(page, limit, search, kategori)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil master kompetensi: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil master kompetensi", res))
}

// GetKompetensiCategories handles GET /api/kompetensi/categories
func (c *PegawaiController) GetKompetensiCategories(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	cats, err := c.service.GetKompetensiCategories()
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil kategori kompetensi: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil kategori kompetensi", cats))
}

// CreateKompetensi handles POST /api/kompetensi/create
func (c *PegawaiController) CreateKompetensi(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var item model.MstKompetensi
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	if err := c.service.CreateKompetensi(&item); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menambah kompetensi: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Kompetensi berhasil ditambahkan!", item))
}

// UpdateKompetensi handles POST/PUT /api/kompetensi/update
func (c *PegawaiController) UpdateKompetensi(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	var item model.MstKompetensi
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}
	if id == 0 && item.ID != 0 {
		id = item.ID
	}
	if id == 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID kompetensi tidak boleh kosong"))
		return
	}

	if err := c.service.UpdateKompetensi(id, &item); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal memperbarui kompetensi: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Kompetensi berhasil diperbarui!", item))
}

// DeleteKompetensi handles POST/DELETE /api/kompetensi/delete
func (c *PegawaiController) DeleteKompetensi(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	if id == 0 {
		var req struct {
			ID int `json:"id"`
		}
		json.NewDecoder(r.Body).Decode(&req)
		id = req.ID
	}
	if id == 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID kompetensi tidak boleh kosong"))
		return
	}

	if err := c.service.DeleteKompetensi(id); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menghapus kompetensi: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Kompetensi berhasil dihapus!", map[string]int{"id": id}))
}

// -------------------------------------------------------------
// SERTIFIKAT (sertifikat) CONTROLLER
// -------------------------------------------------------------

// GetSertifikatList handles GET /api/sertifikat/list
func (c *PegawaiController) GetSertifikatList(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	page, _ := strconv.Atoi(r.URL.Query().Get("page"))
	limit, _ := strconv.Atoi(r.URL.Query().Get("limit"))
	search := r.URL.Query().Get("search")
	jobTitle := r.URL.Query().Get("job_title")

	res, err := c.service.GetSertifikatList(page, limit, search, jobTitle)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil data sertifikat: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil data sertifikat", res))
}

// CreateSertifikat handles POST /api/sertifikat/create
func (c *PegawaiController) CreateSertifikat(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var item model.Sertifikat
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	if err := c.service.CreateSertifikat(&item); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menambah sertifikat: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Sertifikat berhasil ditambahkan!", item))
}

// UpdateSertifikat handles POST/PUT /api/sertifikat/update
func (c *PegawaiController) UpdateSertifikat(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	var item model.Sertifikat
	if err := json.NewDecoder(r.Body).Decode(&item); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}
	if id == 0 && item.IDSert != 0 {
		id = item.IDSert
	}
	if id == 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID sertifikat tidak boleh kosong"))
		return
	}

	if err := c.service.UpdateSertifikat(id, &item); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal memperbarui sertifikat: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Sertifikat berhasil diperbarui!", item))
}

// DeleteSertifikat handles POST/DELETE /api/sertifikat/delete
func (c *PegawaiController) DeleteSertifikat(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	id, _ := strconv.Atoi(r.URL.Query().Get("id"))
	if id == 0 {
		var req struct {
			ID int `json:"id"`
		}
		json.NewDecoder(r.Body).Decode(&req)
		id = req.ID
	}
	if id == 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID sertifikat tidak boleh kosong"))
		return
	}

	if err := c.service.DeleteSertifikat(id); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menghapus sertifikat: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Sertifikat berhasil dihapus!", map[string]int{"id": id}))
}

// GetMasterKompetensi handles GET /api/competency/master
func (c *PegawaiController) GetMasterKompetensi(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	list, err := c.service.GetMasterKompetensi()
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil master kompetensi: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil master kompetensi", list))
}

// GetJobKompetensi handles GET /api/competency/by-job?job_title=...
func (c *PegawaiController) GetJobKompetensi(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	jobTitle := r.URL.Query().Get("job_title")
	list, err := c.service.GetJobKompetensi(jobTitle)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil kompetensi jabatan: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil kompetensi jabatan", list))
}

// -------------------------------------------------------------
// SKD ORGANISASI CONTROLLER
// -------------------------------------------------------------

// GetSKDList handles GET /api/skd/list
func (c *PegawaiController) GetSKDList(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	list, err := c.service.GetSKDList()
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil daftar SKD: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil daftar SKD", list))
}

// GetSKDDetail handles GET /api/skd/detail?year=...
func (c *PegawaiController) GetSKDDetail(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	year, _ := strconv.Atoi(r.URL.Query().Get("year"))
	if year == 0 {
		year = 2025
	}

	skd, err := c.service.GetSKDDetail(year)
	if err != nil {
		w.WriteHeader(http.StatusNotFound)
		json.NewEncoder(w).Encode(response.Error(err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil detail SKD", skd))
}

// ParseSKDPDF handles POST /api/skd/parse-pdf
func (c *PegawaiController) ParseSKDPDF(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	if err := r.ParseMultipartForm(32 << 20); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Gagal memproses file upload: " + err.Error()))
		return
	}

	file, header, err := r.FormFile("pdf")
	if err != nil {
		file, header, err = r.FormFile("file")
	}
	if err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("File SKD (PDF) wajib di-upload: " + err.Error()))
		return
	}
	defer file.Close()

	tempDir := filepath.Join(os.TempDir(), "skd_uploads")
	os.MkdirAll(tempDir, os.ModePerm)
	tempFile := filepath.Join(tempDir, header.Filename)

	dst, err := os.Create(tempFile)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menyimpan file sementara: " + err.Error()))
		return
	}

	if _, err := io.Copy(dst, file); err != nil {
		dst.Close()
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menyalin isi file: " + err.Error()))
		return
	}
	dst.Close()

	meta, err := c.service.ParseSKDPDF(tempFile)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal membaca dokumen SKD: " + err.Error()))
		return
	}

	meta.TempFilePath = tempFile
	meta.FileName = header.Filename
	json.NewEncoder(w).Encode(response.Success("Dokumen SKD berhasil dianalisis", meta))
}

// GenerateSOFromSKD handles POST /api/so/generate-from-skd
func (c *PegawaiController) GenerateSOFromSKD(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var req model.GenerateSORequestDTO

	contentType := r.Header.Get("Content-Type")
	if strings.Contains(contentType, "multipart/form-data") {
		r.ParseMultipartForm(32 << 20)
		year, _ := strconv.Atoi(r.FormValue("year"))
		baseYear, _ := strconv.Atoi(r.FormValue("baseline_year"))
		req = model.GenerateSORequestDTO{
			Year:             year,
			NomorSKD:         r.FormValue("nomor_skd"),
			Perihal:          r.FormValue("perihal"),
			TanggalPenetapan: r.FormValue("tanggal_penetapan"),
			TanggalBerlaku:   r.FormValue("tanggal_berlaku"),
			BaselineYear:     baseYear,
			TempFilePath:     r.FormValue("temp_file_path"),
		}

		file, header, err := r.FormFile("pdf")
		if err == nil {
			defer file.Close()
			tempDir := filepath.Join(os.TempDir(), "skd_uploads")
			os.MkdirAll(tempDir, os.ModePerm)
			tempFile := filepath.Join(tempDir, header.Filename)
			dst, err := os.Create(tempFile)
			if err == nil {
				io.Copy(dst, file)
				dst.Close()
				req.TempFilePath = tempFile
			}
		}
	} else {
		if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
			w.WriteHeader(http.StatusBadRequest)
			json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
			return
		}
	}

	if req.Year <= 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Tahun SO wajib diisi"))
		return
	}
	if req.BaselineYear <= 0 {
		req.BaselineYear = 2025
	}
	if req.TempFilePath == "" {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Dokumen PDF SKD wajib disediakan"))
		return
	}

	res, err := c.service.GenerateSOFromSKD(req)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal men-generate Struktur Organisasi: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Struktur Organisasi berhasil di-generate dari SKD!", res))
}

// DeleteYearSO handles POST/DELETE /api/so/delete-year
func (c *PegawaiController) DeleteYearSO(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	year, _ := strconv.Atoi(r.URL.Query().Get("year"))
	if year == 0 {
		var req struct {
			Year int `json:"year"`
		}
		json.NewDecoder(r.Body).Decode(&req)
		year = req.Year
	}

	if year <= 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Tahun SO wajib ditentukan"))
		return
	}

	if err := c.service.DeleteYearSO(year); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal menghapus SO tahun " + strconv.Itoa(year) + ": " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Struktur Organisasi tahun "+strconv.Itoa(year)+" berhasil dihapus", map[string]int{"year": year}))
}



// -------------------------------------------------------------
// DJP WORKFLOW, VERSIONING, HISTORY & APPROVALS CONTROLLERS
// -------------------------------------------------------------

// CreateDJP handles POST /api/djp/create
func (c *PegawaiController) CreateDJP(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	if r.Method != http.MethodPost {
		w.WriteHeader(http.StatusMethodNotAllowed)
		json.NewEncoder(w).Encode(response.Error("Method tidak diizinkan"))
		return
	}

	var req model.CreateDJPRequestDTO
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	result, err := c.service.CreateDJP(&req)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal membuat DJP baru: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Dokumen DJP baru berhasil disimpan", result))
}

// AdjustDJP handles POST /api/djp/adjust
func (c *PegawaiController) AdjustDJP(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	if r.Method != http.MethodPost {
		w.WriteHeader(http.StatusMethodNotAllowed)
		json.NewEncoder(w).Encode(response.Error("Method tidak diizinkan"))
		return
	}

	var req model.AdjustDJPRequestDTO
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	result, err := c.service.AdjustDJP(&req)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengajukan penyesuaian DJP: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Pengajuan penyesuaian DJP berhasil dikirim ke Kepala Bagian", result))
}

// GetDJPHistory handles GET /api/djp/history?job_title=...
func (c *PegawaiController) GetDJPHistory(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	jobTitle := r.URL.Query().Get("job_title")
	if jobTitle == "" {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Parameter job_title wajib diisi"))
		return
	}

	history, err := c.service.GetDJPHistory(jobTitle)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil histori DJP: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil histori DJP", history))
}

// ApproveDJP handles POST /api/djp/approve
func (c *PegawaiController) ApproveDJP(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	if r.Method != http.MethodPost {
		w.WriteHeader(http.StatusMethodNotAllowed)
		json.NewEncoder(w).Encode(response.Error("Method tidak diizinkan"))
		return
	}

	var req model.ApprovalActionDTO
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid: " + err.Error()))
		return
	}

	if err := c.service.ApproveDJP(req.DJPID, req.Action, req.Actor, req.Catatan); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal memproses persetujuan DJP: " + err.Error()))
		return
	}

	msg := "Persetujuan berhasil diproses"
	if req.Action == "approve_kadiv" {
		msg = "Dokumen DJP resmi disetujui Kadiv dan berstatus FIRM sebagai data acuan!"
	} else if req.Action == "approve_kabag" {
		msg = "Dokumen DJP disetujui Kabag dan diteruskan ke Kepala Divisi (Kadiv)!"
	} else if req.Action == "revision" {
		msg = "Dokumen DJP dikembalikan untuk revisi perbaikan."
	} else if req.Action == "reject" {
		msg = "Dokumen DJP ditolak."
	}

	json.NewEncoder(w).Encode(response.Success(msg, map[string]interface{}{
		"djp_id": req.DJPID,
		"action": req.Action,
	}))
}

// GetPendingDJPApprovals handles GET /api/djp/pending-approvals
func (c *PegawaiController) GetPendingDJPApprovals(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	divisi := r.URL.Query().Get("divisi")
	role := r.URL.Query().Get("role")
	jenjang := r.URL.Query().Get("jenjang")
	username := r.URL.Query().Get("username")

	list, err := c.service.GetPendingDJPApprovals(divisi, role, jenjang, username)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil daftar antrean persetujuan DJP: " + err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Berhasil mengambil daftar antrean persetujuan DJP", list))
}

// DeleteDJP handles DELETE or POST /api/djp/delete
func (c *PegawaiController) DeleteDJP(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	if r.Method != http.MethodDelete && r.Method != http.MethodPost {
		w.WriteHeader(http.StatusMethodNotAllowed)
		json.NewEncoder(w).Encode(response.Error("Method tidak diizinkan"))
		return
	}

	var req struct {
		ID         int    `json:"id"`
		UserRole   string `json:"user_role"`
		UserDivisi string `json:"user_divisi"`
	}

	idStr := r.URL.Query().Get("id")
	if idStr != "" {
		if idVal, err := strconv.Atoi(idStr); err == nil {
			req.ID = idVal
		}
		req.UserRole = r.URL.Query().Get("user_role")
		req.UserDivisi = r.URL.Query().Get("user_divisi")
	} else {
		_ = json.NewDecoder(r.Body).Decode(&req)
	}

	if req.ID <= 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID dokumen DJP tidak valid"))
		return
	}

	if err := c.service.DeleteDJP(req.ID, req.UserRole, req.UserDivisi); err != nil {
		w.WriteHeader(http.StatusForbidden)
		json.NewEncoder(w).Encode(response.Error(err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Dokumen DJP berhasil dihapus dari sistem", map[string]interface{}{
		"deleted_id": req.ID,
	}))
}

// ============================================================
// ADMIN USER ACCESS & SECURITY CONTROLLER
// ============================================================

// GetAdminUsers handles GET /api/admin/users
func (c *PegawaiController) GetAdminUsers(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	search := r.URL.Query().Get("search")
	status := r.URL.Query().Get("status")
	page, _ := strconv.Atoi(r.URL.Query().Get("page"))
	limit, _ := strconv.Atoi(r.URL.Query().Get("limit"))

	res, err := c.service.GetAdminUsers(search, status, page, limit)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error("Gagal mengambil data user: " + err.Error()))
		return
	}
	json.NewEncoder(w).Encode(response.Success("OK", res))
}

// ToggleUserStatus handles PUT /api/admin/users/status
func (c *PegawaiController) ToggleUserStatus(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var req struct {
		ID     int    `json:"id"`
		Status string `json:"status"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid"))
		return
	}

	if req.ID <= 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID user tidak valid"))
		return
	}

	if err := c.service.ToggleUserStatus(req.ID, req.Status); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error(err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Status login pengguna berhasil diperbarui", map[string]interface{}{
		"id":     req.ID,
		"status": req.Status,
	}))
}

// AdminResetPassword handles PUT /api/admin/users/reset-password
func (c *PegawaiController) AdminResetPassword(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var req struct {
		ID       int    `json:"id"`
		Password string `json:"password"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid"))
		return
	}

	if req.ID <= 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("ID user tidak valid"))
		return
	}

	if err := c.service.AdminSetPassword(req.ID, req.Password); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error(err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Password pengguna berhasil diubah oleh Admin", nil))
}

// ForgotPassword handles POST /api/auth/forgot-password (self-service reset)
func (c *PegawaiController) ForgotPassword(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var req struct {
		Identifier string `json:"identifier"`
		NewPassword string `json:"new_password"`
		ConfirmNip string `json:"confirm_nip"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid"))
		return
	}

	if strings.TrimSpace(req.Identifier) == "" || strings.TrimSpace(req.NewPassword) == "" {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Username/Email dan Password Baru wajib diisi"))
		return
	}

	if err := c.service.ResetUserPassword(req.Identifier, req.NewPassword, req.ConfirmNip); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error(err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Password berhasil diubah. Silakan login kembali dengan password baru Anda.", nil))
}

// RequestPasswordReset handles POST /api/auth/request-reset (generate email reset link)
func (c *PegawaiController) RequestPasswordReset(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var req struct {
		Email string `json:"email"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid"))
		return
	}

	res, err := c.service.RequestPasswordReset(req.Email)
	if err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error(err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Tautan reset password berhasil dibuat", res))
}

// VerifyResetToken handles GET /api/auth/verify-reset-token?token=...
func (c *PegawaiController) VerifyResetToken(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	token := r.URL.Query().Get("token")
	if token == "" {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Token reset wajib disertakan"))
		return
	}

	reset, err := c.service.VerifyResetToken(token)
	if err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error(err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Token valid", map[string]interface{}{
		"email":   reset.Email,
		"user_id": reset.UserID,
	}))
}

// ResetPasswordWithToken handles POST /api/auth/reset-password-token
func (c *PegawaiController) ResetPasswordWithToken(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var req struct {
		Token       string `json:"token"`
		NewPassword string `json:"new_password"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid"))
		return
	}

	if err := c.service.ResetPasswordWithToken(req.Token, req.NewPassword); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error(err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Password akun Anda telah berhasil diperbarui. Silakan login kembali dengan password baru Anda.", nil))
}

// GetUserPermissions handles GET /api/admin/users/permissions?user_id=...
func (c *PegawaiController) GetUserPermissions(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	userID, _ := strconv.Atoi(r.URL.Query().Get("user_id"))
	if userID <= 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("User ID tidak valid"))
		return
	}

	menus, err := c.service.GetUserPermissions(userID)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error(err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("OK", menus))
}

// SaveUserPermissions handles POST /api/admin/users/permissions
func (c *PegawaiController) SaveUserPermissions(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}

	var req struct {
		UserID       int      `json:"user_id"`
		AllowedMenus []string `json:"allowed_menus"`
		UpdatedBy    string   `json:"updated_by"`
	}
	if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("Format JSON tidak valid"))
		return
	}

	if req.UserID <= 0 {
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(response.Error("User ID tidak valid"))
		return
	}

	if err := c.service.SaveUserPermissions(req.UserID, req.AllowedMenus, req.UpdatedBy); err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error(err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Hak akses menu pegawai berhasil disimpan", nil))
}

// GetAccessLogs handles GET /api/admin/access-logs
func (c *PegawaiController) GetAccessLogs(w http.ResponseWriter, r *http.Request) {
	enableCORS(w)
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusOK)
		return
	}
	if r.Method != http.MethodGet {
		w.WriteHeader(http.StatusMethodNotAllowed)
		json.NewEncoder(w).Encode(response.Error("Method not allowed"))
		return
	}

	search := r.URL.Query().Get("search")
	status := r.URL.Query().Get("status")
	limit := 200
	if lStr := r.URL.Query().Get("limit"); lStr != "" {
		if parsed, err := strconv.Atoi(lStr); err == nil && parsed > 0 {
			limit = parsed
		}
	}

	logs, err := c.service.GetAccessLogs(search, status, limit)
	if err != nil {
		w.WriteHeader(http.StatusInternalServerError)
		json.NewEncoder(w).Encode(response.Error(err.Error()))
		return
	}

	json.NewEncoder(w).Encode(response.Success("Data log akses berhasil dimuat", logs))
}
// coded by: Hita Pradipta Heroestyo
