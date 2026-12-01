import csv
import sys
import subprocess
import os

# We will read data_pegawai_smf.csv
csv_path = r"C:\Users\Hita Pradipta\Documents\SMF Internship\2026\APP DJP\data_pegawai_smf.csv"

employees = []
with open(csv_path, mode='r', encoding='utf-8') as f:
    reader = csv.DictReader(f)
    for row in reader:
        employees.append({
            'no': row['No'].strip(),
            'jenjang': row['Namajabatan 1'].strip(),
            'nama': row['Nama'].strip(),
            'divisi': row['Divisi'].strip(),
            'fungsi_kerja': row['Fungsi Kerja'].strip(),
            'nik': row['NIK'].strip(),
        })

print(f"Total employees read from CSV: {len(employees)}")

# Helper to execute query via psql
def run_psql(db, sql):
    env = os.environ.copy()
    env["PGPASSWORD"] = "H1t@09122003"
    cmd = [r"C:\Program Files\PostgreSQL\18\bin\psql.exe", "-U", "postgres", "-d", db, "-t", "-A", "-c", sql]
    res = subprocess.run(cmd, env=env, capture_output=True, text=True)
    if res.returncode != 0:
        raise Exception(f"psql error: {res.stderr}")
    return res.stdout.strip()

# Fetch mst_so nodes for 2026 to map masterso
so_raw = run_psql("mst_so", "SELECT id, name, divisi FROM (SELECT id, name, '' as divisi FROM mst_so WHERE year = 2026) s;")
so_map = {}
for line in so_raw.splitlines():
    if '|' in line:
        parts = line.split('|')
        so_id = parts[0].strip()
        so_name = parts[1].strip().lower()
        so_map[so_name] = so_id

print(f"Found {len(so_map)} SO nodes for 2026 in mst_so")

# Fetch existing users in mst_user_login from mst_so
existing_users_raw = run_psql("mst_so", "SELECT id, LOWER(TRIM(full_name)), username, password, email FROM mst_user_login;")
existing_users = {}
for line in existing_users_raw.splitlines():
    if '|' in line:
        parts = line.split('|')
        uid = parts[0].strip()
        fname = parts[1].strip()
        uname = parts[2].strip()
        pwd = parts[3].strip()
        email = parts[4].strip()
        existing_users[fname] = {'id': uid, 'username': uname, 'password': pwd, 'email': email}

print(f"Found {len(existing_users)} existing users in mst_user_login")

# Generate SQL statements to update or insert users
sql_statements = []

def clean_username(name):
    # e.g. "Achmadsyah Abdurachman" -> "achmadsyah" or "achmadsyah.abdurachman"
    clean = ''.join(c.lower() if c.isalnum() or c == ' ' else '' for c in name)
    parts = clean.split()
    if len(parts) >= 2:
        return f"{parts[0]}.{parts[1]}"
    elif len(parts) == 1:
        return parts[0]
    return "user"

def escape_sql(val):
    if val is None:
        return "NULL"
    return "'" + str(val).replace("'", "''") + "'"

updated_count = 0
inserted_count = 0

for emp in employees:
    nama_lower = emp['nama'].lower()
    fungsi_lower = emp['fungsi_kerja'].lower()
    
    # Try to find matching masterso ID
    masterso_id = so_map.get(fungsi_lower)
    if not masterso_id:
        # try substring match
        for sname, sid in so_map.items():
            if sname in fungsi_lower or fungsi_lower in sname:
                masterso_id = sid
                break
    
    masterso_val = masterso_id if masterso_id else "NULL"
    
    # Role ID determination
    jenjang_lower = emp['jenjang'].lower()
    if "direktur" in jenjang_lower:
        role_id = 1 # Executive / Superadmin level
    elif "kepala divisi" in jenjang_lower:
        role_id = 3 # Approver (Kadiv)
    elif "kepala bagian" in jenjang_lower:
        role_id = 2 # Checker (Kabag) / Evaluator
    else:
        role_id = 4 # Staff / Maker
        
    if nama_lower in existing_users:
        u = existing_users[nama_lower]
        uid = u['id']
        sql = f"""UPDATE mst_user_login SET 
            nik = {escape_sql(emp['nik'])}, 
            job_title = {escape_sql(emp['fungsi_kerja'])}, 
            divisi = {escape_sql(emp['divisi'])}, 
            jenjang = {escape_sql(emp['jenjang'])},
            masterso = {masterso_val}
            WHERE id = {uid};"""
        sql_statements.append(sql)
        updated_count += 1
    else:
        # New user
        uname = clean_username(emp['nama'])
        # if username already exists, add nik suffix or part
        email = f"{uname}@smf-indonesia.co.id"
        pwd = "Smf#2026!"
        sql = f"""INSERT INTO mst_user_login (username, password, full_name, email, nik, job_title, divisi, jenjang, masterso, role_id, status)
            VALUES ({escape_sql(uname)}, {escape_sql(pwd)}, {escape_sql(emp['nama'])}, {escape_sql(email)}, {escape_sql(emp['nik'])}, {escape_sql(emp['fungsi_kerja'])}, {escape_sql(emp['divisi'])}, {escape_sql(emp['jenjang'])}, {masterso_val}, {role_id}, 'ACTIVE');"""
        sql_statements.append(sql)
        inserted_count += 1

print(f"Generated {updated_count} UPDATE statements and {inserted_count} INSERT statements.")

# Write SQL script to file
with open(r"C:\Users\Hita Pradipta\Documents\SMF Internship\2026\APP DJP\sync_users.sql", "w", encoding="utf-8") as f:
    f.write("BEGIN;\n")
    for s in sql_statements:
        f.write(s + "\n")
    f.write("COMMIT;\n")

print("sync_users.sql written successfully.")
