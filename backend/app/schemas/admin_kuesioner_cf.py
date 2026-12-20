from pydantic import BaseModel, ConfigDict, Field, model_validator


# --- Kuesioner Sugeno (PHQ & PSS-10) ---
class KuesionerCreate(BaseModel):
    variabel_id: int
    nomor_urut: int = Field(..., ge=1)
    pertanyaan: str = Field(..., min_length=5)
    skor_min: int = Field(default=0, ge=0)
    skor_max: int = Field(..., ge=1)
    is_reverse: bool = False

    @model_validator(mode="after")
    def cek_rentang_skor(self) -> "KuesionerCreate":
        if self.skor_min >= self.skor_max:
            raise ValueError("skor_min harus lebih kecil dari skor_max.")
        return self


class KuesionerUpdate(BaseModel):
    nomor_urut: int | None = Field(default=None, ge=1)
    pertanyaan: str | None = Field(default=None, min_length=5)
    skor_min: int | None = Field(default=None, ge=0)
    skor_max: int | None = Field(default=None, ge=1)
    is_reverse: bool | None = None


class KuesionerResponse(BaseModel):
    id: int
    variabel_id: int
    kode_variabel: str | None = None
    nomor_urut: int
    pertanyaan: str
    skor_min: int
    skor_max: int
    is_reverse: bool


# --- Gejala Certainty Factor ---
class GejalaCFCreate(BaseModel):
    kode_gejala: str = Field(..., min_length=1, max_length=10)
    kategori_pemicu: str = Field(..., min_length=2, max_length=80)
    nama_gejala: str = Field(..., min_length=3)
    cf_pakar: float = Field(..., ge=0.0, le=1.0)


class GejalaCFUpdate(BaseModel):
    kode_gejala: str | None = Field(default=None, min_length=1, max_length=10)
    kategori_pemicu: str | None = Field(default=None, min_length=2, max_length=80)
    nama_gejala: str | None = Field(default=None, min_length=3)
    cf_pakar: float | None = Field(default=None, ge=0.0, le=1.0)


class GejalaCFResponse(BaseModel):
    id: int
    kode_gejala: str
    kategori_pemicu: str
    nama_gejala: str
    cf_pakar: float

    model_config = ConfigDict(from_attributes=True)