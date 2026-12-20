from pydantic import BaseModel, Field


class UpdateProfileRequest(BaseModel):
    nama: str | None = Field(default=None, min_length=2, max_length=100)
    jabatan: str | None = Field(default=None, max_length=80)
    divisi: str | None = Field(default=None, max_length=80)


class ChangePasswordRequest(BaseModel):
    password_lama: str = Field(..., min_length=1)
    password_baru: str = Field(..., min_length=6, max_length=100)