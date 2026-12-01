package service

import (
	"testing"

	"djp-backend/config"
	"djp-backend/pkg/jwt"
)

func TestAuthLoginAndJWT(t *testing.T) {
	config.ConnectDB()
	svc := NewPegawaiService(config.DBs)

	// 1. Superadmin login with new password
	resSuper, err := svc.Login("superadmin", "SdM1212Jaya")
	if err != nil {
		t.Fatalf("Superadmin login failed with new password: %v", err)
	}
	t.Logf("Superadmin logged in successfully, token: %s", resSuper.AccessToken[:25]+"...")

	// Verify token
	claims, err := jwt.ValidateToken(resSuper.AccessToken)
	if err != nil {
		t.Fatalf("Failed to validate superadmin token: %v", err)
	}
	if claims.Username != "superadmin" || claims.Role != "Super Admin" {
		t.Errorf("Unexpected claims: %+v", claims)
	}

	// 2. Superadmin login using email
	resSuperEmail, err := svc.Login("superadmin@smf-indonesia.co.id", "SdM1212Jaya")
	if err != nil {
		t.Fatalf("Superadmin login with email failed: %v", err)
	}
	t.Logf("Superadmin email login successful: %v", resSuperEmail.UserData["username"])

	// 3. Superadmin login with old password must fail
	_, errOld := svc.Login("superadmin", "H1t@09122003")
	if errOld == nil {
		t.Errorf("Superadmin login with old password should fail, but succeeded!")
	} else {
		t.Logf("Old password correctly rejected: %v", errOld)
	}

	// 4. Employee login test (test achmadsyah)
	var achmadPass string
	err = config.DBs.DBMstSO.Raw("SELECT password FROM mst_user_login WHERE username = 'achmadsyah'").Scan(&achmadPass).Error
	if err != nil || achmadPass == "" {
		t.Fatalf("Failed to find achmadsyah in DB: %v", err)
	}

	// Test login with username
	resEmp, err := svc.Login("achmadsyah", achmadPass)
	if err != nil {
		t.Fatalf("Employee login with username failed: %v", err)
	}
	t.Logf("Employee logged in by username: %+v", resEmp.UserData["name"])

	// Test login with email
	resEmpEmail, err := svc.Login("achmadsyah@smf-indonesia.co.id", achmadPass)
	if err != nil {
		t.Fatalf("Employee login with email failed: %v", err)
	}
	t.Logf("Employee logged in by email: %+v", resEmpEmail.UserData["name"])

	// Validate employee JWT
	empClaims, err := jwt.ValidateToken(resEmp.AccessToken)
	if err != nil {
		t.Fatalf("Failed to validate employee token: %v", err)
	}
	if empClaims.Username != "achmadsyah" || empClaims.Email != "achmadsyah@smf-indonesia.co.id" {
		t.Errorf("Unexpected employee claims: %+v", empClaims)
	}
	t.Logf("Employee claims valid: UserID=%d, Role=%s, Email=%s", empClaims.UserID, empClaims.Role, empClaims.Email)
}
// coded by: Hita Pradipta Heroestyo
