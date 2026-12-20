from datetime import datetime
from typing import Any

from pydantic import BaseModel, Field


# =============================================================================
# Response untuk GET /api/v1/karyawan/skrining/form
# =============================================================================
class SkalaPilihanItem(BaseModel):
    nilai: float
    label: str


class SoalKuesionerForm(BaseModel):
    id: int
    nomor_urut: int
    pertanyaan: str
    skor_min: int
    skor_max: int


class GejalaCFForm(BaseModel):
    id: int
    kode_gejala: str
    kategori_pemicu: str
    nama_gejala: str


class RentangInputNumerik(BaseModel):
    kode_variabel: str
    nama_variabel: str
    satuan: str
    min_nilai: float
    max_nilai: float


class FormSkriningResponse(BaseModel):
    kuesioner_phq: list[SoalKuesionerForm]
    skala_phq: list[SkalaPilihanItem]
    kuesioner_pss10: list[SoalKuesionerForm]
    skala_pss10: list[SkalaPilihanItem]
    input_numerik: list[RentangInputNumerik]
    gejala_cf: list[GejalaCFForm]
    skala_cf_user: list[SkalaPilihanItem]


# =============================================================================
# Request & Response untuk POST /api/v1/karyawan/skrining
# =============================================================================
class JawabanKuesionerInput(BaseModel):
    kuesioner_id: int
    skor: int = Field(..., ge=0)


class JawabanCFInput(BaseModel):
    gejala_cf_id: int
    cf_user: float = Field(..., ge=0.0, le=1.0)


class SubmitSkriningRequest(BaseModel):
    durasi_tidur: float = Field(..., ge=0.0)
    jam_kerja: float = Field(..., ge=0.0)
    jawaban_kuesioner: list[JawabanKuesionerInput] = Field(..., min_length=1)
    jawaban_cf: list[JawabanCFInput] = Field(..., min_length=1)


class AturanAktifResponse(BaseModel):
    kode_aturan: str
    alpha: float
    kategori_output: str
    nilai_singleton: float
    alpha_kali_z: float


class TraceSugenoResponse(BaseModel):
    derajat_keanggotaan: dict[str, dict[str, float]]
    total_alpha: float
    total_alpha_z: float
    aturan_aktif: list[AturanAktifResponse]


class HasilSkriningResponse(BaseModel):
    id: int
    skor_phq: float
    durasi_tidur: float
    skor_pss10: float
    jam_kerja: float
    skor_sugeno: float
    kategori_stres: str
    cf_total: float
    pemicu_dominan: str
    cf_pemicu_dominan: float
    detail_cf_kategori: dict[str, float]
    saran_penanganan: list[str]
    trace_sugeno: TraceSugenoResponse
    created_at: datetime

# =============================================================================
# Response untuk GET /riwayat & GET /riwayat/{skrining_id}
# =============================================================================
class RiwayatPribadiItem(BaseModel):
    id: int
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
    saran_penanganan: list[str]
    created_at: datetime


class DetailJawabanPribadiItem(BaseModel):
    id: int
    jenis_input: str
    kode_item: str | None = None
    teks_item: str | None = None
    kategori_pemicu: str | None = None
    is_reverse: bool | None = None
    cf_pakar: float | None = None
    nilai_asli: float
    nilai_olah: float


class RiwayatPribadiDetailResponse(RiwayatPribadiItem):
    detail_jawaban: list[DetailJawabanPribadiItem]