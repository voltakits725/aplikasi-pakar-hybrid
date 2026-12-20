from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, model_validator

BentukKurva = Literal["bahu_kiri", "segitiga", "trapesium", "bahu_kanan"]
KategoriStres = Literal["Normal", "Ringan", "Sedang", "Berat"]


# --- Himpunan Fuzzy ---
class HimpunanFuzzyCreate(BaseModel):
    variabel_id: int
    nama_himpunan: str = Field(..., min_length=1, max_length=30)
    bentuk_kurva: BentukKurva
    titik_a: float
    titik_b: float
    titik_c: float
    titik_d: float | None = None

    @model_validator(mode="after")
    def cek_titik_kurva(self) -> "HimpunanFuzzyCreate":
        if not (self.titik_a <= self.titik_b <= self.titik_c):
            raise ValueError("Urutan titik harus memenuhi titik_a <= titik_b <= titik_c.")
        if self.bentuk_kurva == "segitiga":
            self.titik_d = None
        else:
            if self.titik_d is None:
                raise ValueError(f"titik_d wajib diisi untuk kurva '{self.bentuk_kurva}'.")
            if self.titik_c > self.titik_d:
                raise ValueError("Urutan titik harus memenuhi titik_c <= titik_d.")
        return self


class HimpunanFuzzyUpdate(BaseModel):
    nama_himpunan: str | None = Field(default=None, min_length=1, max_length=30)
    bentuk_kurva: BentukKurva | None = None
    titik_a: float | None = None
    titik_b: float | None = None
    titik_c: float | None = None
    titik_d: float | None = None


class HimpunanFuzzyResponse(BaseModel):
    id: int
    variabel_id: int
    nama_himpunan: str
    bentuk_kurva: str
    titik_a: float
    titik_b: float
    titik_c: float
    titik_d: float | None = None

    model_config = ConfigDict(from_attributes=True)


# --- Variabel Fuzzy ---
class VariabelFuzzyUpdate(BaseModel):
    nama_variabel: str | None = Field(default=None, min_length=2, max_length=100)
    satuan: str | None = Field(default=None, min_length=1, max_length=30)
    semesta_min: float | None = None
    semesta_max: float | None = None
    sumber_rujukan: str | None = Field(default=None, max_length=150)


class VariabelFuzzyResponse(BaseModel):
    id: int
    kode_variabel: str
    nama_variabel: str
    satuan: str
    semesta_min: float
    semesta_max: float
    sumber_rujukan: str | None = None
    himpunan_list: list[HimpunanFuzzyResponse] = []


# --- Aturan Fuzzy ---
class AturanFuzzyCreate(BaseModel):
    kode_aturan: str = Field(..., min_length=1, max_length=10)
    phq_himpunan_id: int
    tidur_himpunan_id: int
    pss10_himpunan_id: int
    kerja_himpunan_id: int
    kategori_output: KategoriStres
    nilai_singleton: float = Field(..., ge=0.0, le=100.0)


class AturanFuzzyUpdate(BaseModel):
    kode_aturan: str | None = Field(default=None, min_length=1, max_length=10)
    phq_himpunan_id: int | None = None
    tidur_himpunan_id: int | None = None
    pss10_himpunan_id: int | None = None
    kerja_himpunan_id: int | None = None
    kategori_output: KategoriStres | None = None
    nilai_singleton: float | None = Field(default=None, ge=0.0, le=100.0)


class AturanFuzzyResponse(BaseModel):
    id: int
    kode_aturan: str
    phq_himpunan_id: int
    phq_nama: str
    tidur_himpunan_id: int
    tidur_nama: str
    pss10_himpunan_id: int
    pss10_nama: str
    kerja_himpunan_id: int
    kerja_nama: str
    kategori_output: str
    nilai_singleton: float