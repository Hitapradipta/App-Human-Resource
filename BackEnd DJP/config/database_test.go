package config

import (
	"testing"
)

func TestConnectDB(t *testing.T) {
	ConnectDB()
	if DBs == nil || DBs.DB == nil {
		t.Fatal("DBs is nil")
	}

	var count int64
	if err := DBs.DBActivity.Table("aktivita_pekerjaan").Count(&count).Error; err != nil {
		t.Fatalf("Failed to query aktivita_pekerjaan: %v", err)
	}
	if count == 0 {
		t.Errorf("Expected count > 0, got %d", count)
	}
	t.Logf("aktivita_pekerjaan count: %d", count)
}
// coded by: Hita Pradipta Heroestyo
