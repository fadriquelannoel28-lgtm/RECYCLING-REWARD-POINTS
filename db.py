import os
import json
import sqlite3
import shutil
import threading
from datetime import datetime
from flask import session
from werkzeug.security import generate_password_hash
from werkzeug.exceptions import HTTPException

class PaymentRequired(HTTPException):
    code = 402
    description = 'Looks like you got to another page, or no connection.'

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
_SYNC_LOCK = threading.Lock()
_SYNC_PENDING = False

if os.environ.get('VERCEL'):
    DB_PATH = '/tmp/ecocoins.db'
    JSON_PATH = '/tmp/ecocoins_data.json'
    SEED_DB = os.path.join(BASE_DIR, 'database', 'ecocoins.db')
    if not os.path.exists(DB_PATH) and os.path.exists(SEED_DB):
        shutil.copy2(SEED_DB, DB_PATH)
else:
    DB_PATH = os.path.join(BASE_DIR, 'database', 'ecocoins.db')
    JSON_PATH = os.path.join(BASE_DIR, 'data', 'ecocoins_data.json')

def get_db():
    conn = sqlite3.connect(DB_PATH, timeout=30.0, check_same_thread=False)
    conn.row_factory = sqlite3.Row
    conn.execute('PRAGMA busy_timeout = 15000')
    conn.execute('PRAGMA synchronous = NORMAL')
    conn.execute('PRAGMA temp_store = MEMORY')
    conn.execute('PRAGMA cache_size = -16000')
    return conn

def _write_json_snapshot():
    global _SYNC_PENDING
    with _SYNC_LOCK:
        _SYNC_PENDING = False
        conn = None
        try:
            conn = get_db()
            cur = conn.cursor()
            users = []
            for r in cur.execute("SELECT * FROM users").fetchall():
                u = dict(r)
                for img_col in ('id_image', 'id_back_image', 'profile_image', 'face_image'):
                    val = u.get(img_col)
                    if isinstance(val, str) and val.startswith('data:image') and len(val) > 512:
                        u[img_col] = '[inline-image]'
                users.append(u)
            materials = [dict(r) for r in cur.execute("SELECT * FROM materials").fetchall()]
            txs = [dict(r) for r in cur.execute("SELECT * FROM transactions").fetchall()]
            rewards = [dict(r) for r in cur.execute("SELECT * FROM rewards").fetchall()]
            redemptions = [dict(r) for r in cur.execute("SELECT * FROM redemptions").fetchall()]
            stations = []
            try:
                stations = [dict(r) for r in cur.execute("SELECT * FROM stations").fetchall()]
            except Exception:
                pass
            payload = {
                "users": users,
                "materials": materials,
                "transactions": txs,
                "rewards": rewards,
                "redemptions": redemptions,
                "stations": stations
            }
            os.makedirs(os.path.dirname(JSON_PATH), exist_ok=True)
            tmp_path = JSON_PATH + '.tmp'
            with open(tmp_path, 'w', encoding='utf-8') as f:
                json.dump(payload, f, separators=(',', ':'))
            os.replace(tmp_path, JSON_PATH)
        except Exception:
            pass
        finally:
            if conn:
                try:
                    conn.close()
                except Exception:
                    pass

def sync_to_json(blocking=False):
    if os.environ.get('VERCEL'):
        return
    if blocking:
        _write_json_snapshot()
        return
    global _SYNC_PENDING
    if _SYNC_PENDING:
        return
    _SYNC_PENDING = True
    t = threading.Thread(target=_write_json_snapshot, daemon=True)
    t.start()

def init_db():
    os.makedirs(os.path.dirname(DB_PATH), exist_ok=True)
    conn = get_db()
    cur = conn.cursor()

    cur.execute('''CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT DEFAULT 'resident',
        qr_code TEXT NOT NULL UNIQUE,
        points INTEGER DEFAULT 0,
        status TEXT DEFAULT 'active',
        created_at TEXT
    )''')

    try:
        cur.execute("ALTER TABLE users ADD COLUMN status TEXT DEFAULT 'active'")
        conn.commit()
    except Exception:
        pass

    try:
        cur.execute("ALTER TABLE users ADD COLUMN station_name TEXT DEFAULT 'Barangay Pinagkawitan, Lipa City'")
        conn.commit()
    except Exception:
        pass

    try:
        cur.execute("ALTER TABLE users ADD COLUMN claim_timeout_until TEXT DEFAULT NULL")
        conn.commit()
    except Exception:
        pass

    try:
        cur.execute("ALTER TABLE users ADD COLUMN cancel_count INTEGER DEFAULT 0")
        conn.commit()
    except Exception:
        pass

    verification_columns = [
        ("is_verified", "INTEGER DEFAULT 0"),
        ("verification_status", "TEXT DEFAULT 'unverified'"),
        ("first_name", "TEXT DEFAULT ''"),
        ("middle_name", "TEXT DEFAULT ''"),
        ("last_name", "TEXT DEFAULT ''"),
        ("birthday", "TEXT DEFAULT ''"),
        ("gender", "TEXT DEFAULT ''"),
        ("contact_number", "TEXT DEFAULT ''"),
        ("address", "TEXT DEFAULT ''"),
        ("province", "TEXT DEFAULT ''"),
        ("city", "TEXT DEFAULT ''"),
        ("barangay", "TEXT DEFAULT ''"),
        ("zip_code", "TEXT DEFAULT ''"),
        ("id_type", "TEXT DEFAULT ''"),
        ("id_image", "TEXT DEFAULT NULL"),
        ("id_back_image", "TEXT DEFAULT NULL"),
        ("profile_image", "TEXT DEFAULT NULL"),
        ("face_image", "TEXT DEFAULT NULL"),
        ("face_descriptor", "TEXT DEFAULT NULL"),
        ("verified_at", "TEXT DEFAULT NULL"),
        ("verification_notes", "TEXT DEFAULT ''"),
        ("verify_cooldown_until", "TEXT DEFAULT NULL"),
        ("failed_login_attempts", "INTEGER DEFAULT 0"),
        ("lockout_until", "TEXT DEFAULT NULL"),
        ("last_login_at", "TEXT DEFAULT NULL")
    ]
    for col_name, col_def in verification_columns:
        try:
            cur.execute(f"ALTER TABLE users ADD COLUMN {col_name} {col_def}")
            conn.commit()
        except Exception:
            pass

    cur.execute('''CREATE TABLE IF NOT EXISTS login_attempts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL,
        ip_address TEXT NOT NULL,
        success INTEGER DEFAULT 0,
        reason TEXT DEFAULT '',
        created_at TEXT NOT NULL
    )''')

    cur.execute('''CREATE TABLE IF NOT EXISTS materials (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        points_per_unit INTEGER NOT NULL,
        unit TEXT DEFAULT 'piece',
        status TEXT DEFAULT 'active'
    )''')

    cur.execute('''CREATE TABLE IF NOT EXISTS transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        material_id INTEGER,
        material_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        points_earned INTEGER NOT NULL,
        receipt_no TEXT NOT NULL,
        created_at TEXT
    )''')

    cur.execute('''CREATE TABLE IF NOT EXISTS rewards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        points_required INTEGER NOT NULL,
        stock INTEGER DEFAULT 50,
        partner_name TEXT DEFAULT '',
        status TEXT DEFAULT 'available'
    )''')

    cur.execute('''CREATE TABLE IF NOT EXISTS redemptions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        reward_id INTEGER NOT NULL,
        reward_title TEXT NOT NULL,
        points_spent INTEGER NOT NULL,
        redemption_code TEXT NOT NULL,
        status TEXT DEFAULT 'claimed',
        created_at TEXT
    )''')

    cur.execute('''CREATE TABLE IF NOT EXISTS stations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        station_code TEXT NOT NULL UNIQUE,
        station_name TEXT NOT NULL,
        location TEXT NOT NULL,
        barangay TEXT NOT NULL,
        city TEXT NOT NULL,
        assigned_staff TEXT DEFAULT '',
        status TEXT DEFAULT 'active',
        created_at TEXT
    )''')

    cur.execute('''CREATE TABLE IF NOT EXISTS audit_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        created_at TEXT NOT NULL,
        action_type TEXT NOT NULL,
        status TEXT NOT NULL,
        reference TEXT,
        subject TEXT,
        details TEXT,
        actor TEXT
    )''')

    conn.commit()

    try:
        stn_count = cur.execute("SELECT COUNT(*) FROM stations").fetchone()[0]
        if stn_count == 0:
            cur.execute(
                "INSERT INTO stations (station_code, station_name, location, barangay, city, assigned_staff, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
                ("STN-LP-01", "Pinagkawitan Collection Hub", "Barangay Pinagkawitan, Lipa City", "Pinagkawitan", "Lipa City", "Barangay Staff", "active", "2026-10-02 08:00:00")
            )
            conn.commit()
    except Exception:
        pass

    user_count = cur.execute("SELECT COUNT(*) FROM users").fetchone()[0]
    if user_count == 0:
        default_users = [
            ("Admin Officer", "admin@ecocoins.ph", generate_password_hash("Admin123!"), "admin", "ECO-ADM-0001", 0, "active", "2026-10-01 08:00:00"),
            ("Barangay Staff", "staff@ecocoins.ph", generate_password_hash("Staff123!"), "staff", "ECO-STF-0001", 0, "active", "2026-10-02 08:00:00")
        ]
        cur.executemany("INSERT INTO users (full_name, email, password, role, qr_code, points, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)", default_users)

        default_materials = [
            ("Plastic Bottle", "Plastic", 5, "piece", "active"),
            ("Can", "Metal", 8, "piece", "active"),
            ("Glass Bottle", "Glass", 10, "piece", "active"),
            ("Cardboard / Paper", "Paper", 4, "kg", "active")
        ]
        cur.executemany("INSERT INTO materials (name, category, points_per_unit, unit, status) VALUES (?, ?, ?, ?, ?)", default_materials)
        conn.commit()
    else:
        staff_exists = cur.execute("SELECT id FROM users WHERE email = 'staff@ecocoins.ph'").fetchone()
        if not staff_exists:
            cur.execute(
                "INSERT INTO users (full_name, email, password, role, qr_code, points, status, created_at) VALUES (?, ?, ?, ?, ?, ?, 'active', ?)",
                ("Barangay Staff", "staff@ecocoins.ph", generate_password_hash("staff123"), "staff", "ECO-STF-0001", 0, "2026-10-02 08:00:00")
            )
            conn.commit()

    cur.execute("DELETE FROM users WHERE email = 'applicant@ecocoins.ph'")
    conn.commit()

    rice_check = cur.execute("SELECT COUNT(*) FROM rewards WHERE title LIKE '%Bigas%' OR title LIKE '%Delata%'").fetchone()[0]
    if rice_check == 0:
        cur.execute("DELETE FROM rewards")
        local_rewards = [
            ("1kg Sinandomeng Rice (Bigas)", "Food Staples", 300, 80, "Barangay Food Bank", "available"),
            ("5kg Dinorado Rice (Bigas)", "Food Staples", 1400, 40, "Barangay Food Bank", "available"),
            ("Delata Pack (2 Sardinas + 1 Corned Beef)", "Canned Goods", 250, 75, "Barangay Relief Hub", "available"),
            ("EcoCoins Heavy-Duty Payong (Umbrella)", "Merchandise", 450, 50, "Barangay Green Store", "available"),
            ("Eco Tote Bag (Reusable)", "Merchandise", 200, 100, "Barangay Green Store", "available"),
            ("Noodles & Coffee Bundle (3 Noodles + 3 Coffee)", "Food Staples", 180, 90, "Barangay Food Bank", "available"),
            ("Family Hygiene Kit (Bath Soap, Detergent, Toothpaste)", "Household", 350, 60, "Barangay Health Center", "available"),
            ("Stainless Water Tumbler (500ml)", "Merchandise", 500, 45, "Barangay Green Store", "available")
        ]
        cur.executemany("INSERT INTO rewards (title, category, points_required, stock, partner_name, status) VALUES (?, ?, ?, ?, ?, ?)", local_rewards)
        conn.commit()

    try:
        cur.execute("PRAGMA journal_mode = WAL")
    except Exception:
        pass
    for idx_sql in (
        "CREATE INDEX IF NOT EXISTS idx_tx_user_created ON transactions(user_id, created_at)",
        "CREATE INDEX IF NOT EXISTS idx_tx_created ON transactions(created_at)",
        "CREATE INDEX IF NOT EXISTS idx_redemptions_user_created ON redemptions(user_id, created_at)",
        "CREATE INDEX IF NOT EXISTS idx_redemptions_status ON redemptions(status)",
        "CREATE INDEX IF NOT EXISTS idx_users_role_verif ON users(role, verification_status)",
        "CREATE INDEX IF NOT EXISTS idx_audit_logs_created ON audit_logs(created_at)"
    ):
        try:
            cur.execute(idx_sql)
        except Exception:
            pass
    conn.commit()
    conn.close()
    sync_to_json()

def get_current_user():
    user_id = session.get('user_id')
    if not user_id:
        return None
    conn = get_db()
    cur = conn.cursor()
    row = cur.execute("SELECT * FROM users WHERE id = ?", (user_id,)).fetchone()
    conn.close()
    if not row:
        return None
    user_dict = dict(row)
    if user_dict.get('role') == 'resident':
        has_face = bool(user_dict.get('face_image')) or bool(user_dict.get('face_descriptor'))
        v_status = (user_dict.get('verification_status') or 'unverified').lower()
        if v_status == 'verified' and int(user_dict.get('is_verified') or 0) == 1 and has_face:
            user_dict['is_verified'] = 1
            user_dict['verification_status'] = 'verified'
        elif v_status == 'pending' and has_face:
            user_dict['is_verified'] = 0
            user_dict['verification_status'] = 'pending'
        else:
            user_dict['is_verified'] = 0
            user_dict['verification_status'] = 'unverified'
    return user_dict
