package main

import (
	"fmt"
	"log"
	"strings"

	"golang.org/x/crypto/bcrypt"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"
)

type User struct {
	ID       int    `gorm:"primaryKey;column:id"`
	Username string `gorm:"column:username"`
	Password string `gorm:"column:password"`
}

func (User) TableName() string {
	return "mst_user_login"
}

func main() {
	dsn := "host=localhost port=5432 user=postgres password=H1t@09122003 dbname=djp_db sslmode=disable"
	db, err := gorm.Open(postgres.Open(dsn), &gorm.Config{})
	if err != nil {
		log.Fatalf("Failed to connect database: %v", err)
	}

	var users []User
	if err := db.Find(&users).Error; err != nil {
		log.Fatalf("Failed to find users: %v", err)
	}

	updatedCount := 0
	skippedCount := 0

	for _, u := range users {
		pwd := strings.TrimSpace(u.Password)
		// If already bcrypt hashed ($2a$, $2b$, $2y$)
		if strings.HasPrefix(pwd, "$2a$") || strings.HasPrefix(pwd, "$2b$") || strings.HasPrefix(pwd, "$2y$") {
			skippedCount++
			continue
		}

		if pwd == "" {
			pwd = "Smf#2026Default!"
		}

		hashed, err := bcrypt.GenerateFromPassword([]byte(pwd), 10)
		if err != nil {
			log.Printf("Failed to hash for user %s: %v", u.Username, err)
			continue
		}

		if err := db.Model(&User{}).Where("id = ?", u.ID).Update("password", string(hashed)).Error; err != nil {
			log.Printf("Failed to update user %s: %v", u.Username, err)
			continue
		}
		updatedCount++
	}

	fmt.Printf("Total users: %d | Successfully hashed with bcrypt: %d | Already bcrypt: %d\n", len(users), updatedCount, skippedCount)
}
// coded by: Hita Pradipta Heroestyo
