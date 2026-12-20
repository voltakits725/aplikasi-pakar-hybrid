import os
from collections.abc import Generator
from urllib.parse import quote_plus

from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, Session, sessionmaker

# Muat isi file .env
load_dotenv()

DB_HOST = os.getenv("DB_HOST", "127.0.0.1")
DB_PORT = os.getenv("DB_PORT", "3306")
DB_USER = os.getenv("DB_USER", "root")
DB_PASSWORD = os.getenv("DB_PASSWORD", "")
DB_NAME = os.getenv("DB_NAME", "db_stress_karyawan")

# Buat URL koneksi MySQL
if DB_PASSWORD:
    auth = f"{quote_plus(DB_USER)}:{quote_plus(DB_PASSWORD)}"
else:
    auth = quote_plus(DB_USER)

DATABASE_URL = f"mysql+pymysql://{auth}@{DB_HOST}:{DB_PORT}/{DB_NAME}?charset=utf8mb4"

# Engine & Session SQLAlchemy
engine = create_engine(DATABASE_URL, pool_pre_ping=True, pool_recycle=3600)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
class Base(DeclarativeBase):
    pass


def get_db() -> Generator[Session, None, None]:
    """Buka koneksi database per request, lalu tutup otomatis setelah selesai."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
