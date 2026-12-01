package config

import (
	"fmt"
	"log"
	"os"

	"gorm.io/driver/postgres"
	"gorm.io/gorm"
)

type DBManager struct {
	DB            *gorm.DB
	DBMstSO       *gorm.DB
	DBActivity    *gorm.DB
	DBCertificate *gorm.DB
	DBSg          *gorm.DB
	DBExperience  *gorm.DB
	DBHubExternal *gorm.DB
	DBHubInternal *gorm.DB
	DBJobTitle    *gorm.DB
	DBLingkungan  *gorm.DB
	DBTju         *gorm.DB
}

var DBs *DBManager

func connectSingleDB(dbName string) *gorm.DB {
	host := os.Getenv("DB_HOST")
	if host == "" {
		host = "localhost"
	}
	port := os.Getenv("DB_PORT")
	if port == "" {
		port = "5432"
	}
	user := os.Getenv("DB_USER")
	if user == "" {
		user = "postgres"
	}
	password := os.Getenv("DB_PASSWORD")
	if password == "" {
		password = "H1t@09122003"
	}

	dsn := fmt.Sprintf(
		"host=%s user=%s password=%s dbname=%s port=%s sslmode=disable",
		host,
		user,
		password,
		dbName,
		port,
	)
	db, err := gorm.Open(postgres.Open(dsn), &gorm.Config{})
	if err != nil {
		log.Fatalf("Gagal terhubung ke database %s: %v", dbName, err)
	}
	return db
}

func ConnectDB() {
	dbName := os.Getenv("DB_NAME")
	if dbName == "" {
		dbName = "djp_db"
	}

	unifiedDB := connectSingleDB(dbName)

	dbMstSoName := os.Getenv("DB_MST_SO_NAME")
	if dbMstSoName == "" {
		dbMstSoName = "mst_so"
	}
	mstSoDB := connectSingleDB(dbMstSoName)

	DBs = &DBManager{
		DB:            unifiedDB,
		DBMstSO:       mstSoDB,
		DBActivity:    unifiedDB,
		DBCertificate: unifiedDB,
		DBSg:          unifiedDB,
		DBExperience:  unifiedDB,
		DBHubExternal: unifiedDB,
		DBHubInternal: unifiedDB,
		DBJobTitle:    unifiedDB,
		DBLingkungan:  unifiedDB,
		DBTju:         unifiedDB,
	}

	fmt.Printf("🚀 Berhasil terhubung ke Database Utama (%s) dan Database SO (%s)!\n", dbName, dbMstSoName)
}
// coded by: Hita Pradipta Heroestyo
