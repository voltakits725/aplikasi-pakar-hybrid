from datetime import datetime
from typing import Any

from pydantic import BaseModel, ConfigDict

class KaryawanBrief(BaseModel):
    id: int
    nama: str 
    email: str
    jabatan: str | None = None
    divisi: str | None = None

    model_config = ConfigDict(from_attributes=True)

class RiwayatItemResponse(BaseModel):
    id: int
    user_id: int
    karyawan: KaryawanBrief
    skor_phq: float
    durasi_tidur: float
    skor_pss10: float
    jam_kerja: float
    skor_sugeno: float
    kategori_stres: str
    cf_total: float
    pemicu_dominan: str
    cf_pemicu_dominan: float
    detail_cf_kategori: dict[str, Any]
    created_at: datetime

class DetailJawabanResponse(BaseModel):
    id: int
    jenis_input: str
    kode_item: str | None = None
    teks_item: str | None = None
    kategori_pemicu: str | None = None
    is_reverse: bool | None = None
    cf_pakar: float | None = None
    nilai_asli: float
    nilai_olah: float


class RiwayatDetailResponse(RiwayatItemResponse):
    detail_jawaban: list[DetailJawabanResponse]