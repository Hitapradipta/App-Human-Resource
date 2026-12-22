import csv
import json
import os
import sys
import urllib.error
import urllib.request

SUPABASE_URL = os.environ.get("SUPABASE_URL", "https://jwpdweooepknavjclcwd.supabase.co").rstrip("/")
SECRET_KEY = os.environ.get("SUPABASE_SECRET_KEY", "")
CSV_PATH = os.path.join(os.path.dirname(__file__), "user_credentials.csv")


def create_supabase_user(email: str, password: str, username: str, nama: str) -> tuple[bool, str]:
    url = f"{SUPABASE_URL}/auth/v1/admin/users"
    payload = {
        "email": email,
        "password": password,
        "email_confirm": True,
        "user_metadata": {
            "username": username,
            "nama": nama,
        },
    }
    data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        url,
        data=data,
        method="POST",
        headers={
            "Content-Type": "application/json",
            "apikey": SECRET_KEY,
            "Authorization": f"Bearer {SECRET_KEY}",
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=15) as resp:
            return True, f"OK ({resp.status})"
    except urllib.error.HTTPError as e:
        body = e.read().decode("utf-8", errors="ignore")
        return False, f"HTTP {e.code}: {body}"
    except Exception as e:
        return False, str(e)


def main():
    if not SECRET_KEY:
        print("Error: Set SUPABASE_SECRET_KEY environment variable terlebih dahulu.")
        sys.exit(1)

    if not os.path.exists(CSV_PATH):
        print(f"Error: File {CSV_PATH} tidak ditemukan.")
        sys.exit(1)

    success_count = 0
    skip_or_fail = 0

    with open(CSV_PATH, mode="r", encoding="utf-8-sig") as f:
        reader = csv.DictReader(f)
        for row in reader:
            email = (row.get("Email") or "").strip()
            password = (row.get("Pass") or "").strip()
            username = (row.get("Username") or "").strip()
            nama = (row.get("Nama") or "").strip()

            if not email or not password:
                continue

            ok, msg = create_supabase_user(email, password, username, nama)
            if ok:
                success_count += 1
                print(f"[OK] {email}")
            else:
                skip_or_fail += 1
                print(f"[SKIP/ERR] {email} -> {msg}")

    print(f"\nSelesai: {success_count} berhasil dibuat, {skip_or_fail} dilewati/gagal.")


if __name__ == "__main__":
    main()
