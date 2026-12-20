"""Ubah password_hash dummy dari SQL dump menjadi hash bcrypt asli.

Jalankan dari folder backend/:
    python scripts/reset_dummy_passwords.py
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app.auth_helper import hash_password
from app.database import SessionLocal
from app.models.user import User

AKUN_DEFAULT = {
    "admin@perusahaan.co.id": "admin123",
    "budi.santoso@perusahaan.co.id": "budi123",
}


def main():
    db = SessionLocal()
    try:
        for email, password_baru in AKUN_DEFAULT.items():
            user = db.query(User).filter(User.email == email).first()
            if not user:
                print(f"[SKIP] Tidak ditemukan: {email}")
                continue
            user.password_hash = hash_password(password_baru)
            print(f"[OK] Password direset: {email} -> {password_baru}")
        db.commit()
    finally:
        db.close()


if __name__ == "__main__":
    main()
