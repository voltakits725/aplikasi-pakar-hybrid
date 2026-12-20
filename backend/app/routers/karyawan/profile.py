from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.auth_helper import get_current_user, hash_password, verify_password
from app.database import get_db
from app.models.user import User
from app.schemas.auth import UserResponse
from app.schemas.karyawan_profile import ChangePasswordRequest, UpdateProfileRequest

router = APIRouter(
    prefix="/api/v1/karyawan/profile",
    tags=["Karyawan - Profil"],
)


@router.patch("", response_model=UserResponse)
def edit_profil_saya(
    payload: UpdateProfileRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Karyawan memperbarui nama, jabatan, atau divisi miliknya sendiri."""
    if payload.nama is not None:
        current_user.nama = payload.nama.strip()
    if payload.jabatan is not None:
        current_user.jabatan = payload.jabatan.strip() or None
    if payload.divisi is not None:
        current_user.divisi = payload.divisi.strip() or None

    db.commit()
    db.refresh(current_user)
    return current_user


@router.put("/password")
def ganti_password_saya(
    payload: ChangePasswordRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Karyawan mengganti password sendiri dengan verifikasi password lama."""
    if not verify_password(payload.password_lama, current_user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Password lama tidak sesuai.",
        )

    current_user.password_hash = hash_password(payload.password_baru)
    db.commit()
    return {"message": "Password berhasil diperbarui."}