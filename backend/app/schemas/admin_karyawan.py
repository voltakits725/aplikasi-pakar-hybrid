from datetime import datetime
from typing import Literal

from pydantic import BaseModel, EmailStr, Field


class RekapDivisiItem(BaseModel):
    divisi: str
    total_skrining: int
    rata_rata_sugeno: float
    jumlah_berat: int


class DashboardResponse(BaseModel):
    total_karyawan: int
    total_skrining: int
    rata_rata_skor_sugeno: float
    rata_rata_cf_total: float
    distribusi_kategori: dict[str, int]
    distribusi_pemicu_dominan: dict[str, int]
    rekap_per_divisi: list[RekapDivisiItem]


class SkriningTerakhir(BaseModel):
    id: int
    skor_sugeno: float
    kategori_stres: str
    cf_total: float
    pemicu_dominan: str
    cf_pemicu_dominan: float
    created_at: datetime


class KaryawanMonitoringResponse(BaseModel):
    id: int
    nama: str
    email: str
    jabatan: str | None = None
    divisi: str | None = None
    role: str
    created_at: datetime
    total_skrining: int
    skrining_terakhir: SkriningTerakhir | None = None


class AdminUserCreate(BaseModel):
    nama: str = Field(..., min_length=2, max_length=100)
    email: EmailStr
    password: str = Field(..., min_length=6, max_length=100)
    jabatan: str | None = None
    divisi: str | None = None
    role: Literal["karyawan", "admin"] = "karyawan"


class AdminUserUpdate(BaseModel):
    nama: str | None = Field(default=None, min_length=2, max_length=100)
    email: EmailStr | None = None
    password: str | None = Field(default=None, min_length=6, max_length=100)
    jabatan: str | None = None
    divisi: str | None = None
    role: Literal["karyawan", "admin"] | None = None