from typing import Literal

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import or_
from sqlalchemy.orm import Session

from app.auth_helper import hash_password, require_admin
from app.database import get_db
from app.models.skrining import RiwayatSkrining
from app.models.user import User
from app.schemas.admin_karyawan import (
    AdminUserCreate,
    AdminUserUpdate,
    DashboardResponse,
    KaryawanMonitoringResponse,
    RekapDivisiItem,
    SkriningTerakhir,
)
from app.schemas.auth import UserResponse

router = APIRouter(
    prefix="/api/v1/admin",
    tags=["Admin - Dashboard & Karyawan"],
    dependencies=[Depends(require_admin)],
)


@router.get("/dashboard", response_model=DashboardResponse)
def get_dashboard(db: Session = Depends(get_db)):
    """Rekap statistik stres karyawan untuk halaman Dashboard HRD."""
    total_karyawan = db.query(User).filter(User.role == "karyawan").count()

    data_riwayat = (
        db.query(RiwayatSkrining, User)
        .join(User, RiwayatSkrining.user_id == User.id)
        .all()
    )
    total_skrining = len(data_riwayat)

    distribusi_kategori: dict[str, int] = {
        "Normal": 0,
        "Ringan": 0,
        "Sedang": 0,
        "Berat": 0,
    }
    distribusi_pemicu: dict[str, int] = {}
    divisi_total: dict[str, int] = {}
    divisi_sum_sugeno: dict[str, float] = {}
    divisi_berat: dict[str, int] = {}

    total_sugeno = 0.0
    total_cf = 0.0

    for riwayat, user in data_riwayat:
        skor_sugeno = float(riwayat.skor_sugeno)
        cf_total = float(riwayat.cf_total)
        kategori = riwayat.kategori_stres
        pemicu = riwayat.pemicu_dominan
        nama_divisi = user.divisi if user.divisi else "Tanpa Divisi"

        total_sugeno += skor_sugeno
        total_cf += cf_total

        if kategori in distribusi_kategori:
            distribusi_kategori[kategori] += 1

        distribusi_pemicu[pemicu] = distribusi_pemicu.get(pemicu, 0) + 1

        divisi_total[nama_divisi] = divisi_total.get(nama_divisi, 0) + 1
        divisi_sum_sugeno[nama_divisi] = (
            divisi_sum_sugeno.get(nama_divisi, 0.0) + skor_sugeno
        )
        if kategori == "Berat":
            divisi_berat[nama_divisi] = divisi_berat.get(nama_divisi, 0) + 1

    # Urutkan pemicu dominan dari yang paling sering muncul
    pemicu_terurut = dict(
        sorted(distribusi_pemicu.items(), key=lambda item: item[1], reverse=True)
    )

    rekap_per_divisi = [
        RekapDivisiItem(
            divisi=nama_div,
            total_skrining=divisi_total[nama_div],
            rata_rata_sugeno=round(
                divisi_sum_sugeno[nama_div] / divisi_total[nama_div], 2
            ),
            jumlah_berat=divisi_berat.get(nama_div, 0),
        )
        for nama_div in sorted(divisi_total.keys())
    ]

    return DashboardResponse(
        total_karyawan=total_karyawan,
        total_skrining=total_skrining,
        rata_rata_skor_sugeno=round(total_sugeno / total_skrining, 2) if total_skrining else 0.0,
        rata_rata_cf_total=round(total_cf / total_skrining, 2) if total_skrining else 0.0,
        distribusi_kategori=distribusi_kategori,
        distribusi_pemicu_dominan=pemicu_terurut,
        rekap_per_divisi=rekap_per_divisi,
    )


@router.get("/karyawan", response_model=list[KaryawanMonitoringResponse])
def get_daftar_karyawan(
    search: str | None = Query(default=None, description="Cari nama, email, atau jabatan"),
    divisi: str | None = Query(default=None, description="Filter divisi"),
    role: Literal["karyawan", "admin"] | None = Query(
        default="karyawan", description="Filter role (kosongkan untuk semua)"
    ),
    db: Session = Depends(get_db),
):
    """Daftar karyawan beserta status hasil skrining terakhirnya."""
    query = db.query(User)

    if role:
        query = query.filter(User.role == role)
    if divisi:
        query = query.filter(User.divisi == divisi)
    if search:
        pola = f"%{search.strip()}%"
        query = query.filter(
            or_(
                User.nama.ilike(pola),
                User.email.ilike(pola),
                User.jabatan.ilike(pola),
            )
        )

    users = query.order_by(User.nama.asc()).all()
    hasil: list[KaryawanMonitoringResponse] = []

    for u in users:
        riwayat_user = (
            db.query(RiwayatSkrining)
            .filter(RiwayatSkrining.user_id == u.id)
            .order_by(RiwayatSkrining.created_at.desc(), RiwayatSkrining.id.desc())
            .all()
        )
        terakhir = riwayat_user[0] if riwayat_user else None

        hasil.append(
            KaryawanMonitoringResponse(
                id=u.id,
                nama=u.nama,
                email=u.email,
                jabatan=u.jabatan,
                divisi=u.divisi,
                role=u.role,
                created_at=u.created_at,
                total_skrining=len(riwayat_user),
                skrining_terakhir=(
                    SkriningTerakhir(
                        id=terakhir.id,
                        skor_sugeno=float(terakhir.skor_sugeno),
                        kategori_stres=terakhir.kategori_stres,
                        cf_total=float(terakhir.cf_total),
                        pemicu_dominan=terakhir.pemicu_dominan,
                        cf_pemicu_dominan=float(terakhir.cf_pemicu_dominan),
                        created_at=terakhir.created_at,
                    )
                    if terakhir
                    else None
                ),
            )
        )

    return hasil


@router.post("/users", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
def tambah_user(payload: AdminUserCreate, db: Session = Depends(get_db)):
    """Admin menambah akun karyawan atau admin baru."""
    email = payload.email.strip().lower()
    if db.query(User).filter(User.email == email).first():
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Email sudah digunakan oleh akun lain.",
        )

    user_baru = User(
        nama=payload.nama.strip(),
        email=email,
        password_hash=hash_password(payload.password),
        jabatan=payload.jabatan,
        divisi=payload.divisi,
        role=payload.role,
    )
    db.add(user_baru)
    db.commit()
    db.refresh(user_baru)
    return user_baru


@router.patch("/users/{user_id}", response_model=UserResponse)
def edit_user(user_id: int, payload: AdminUserUpdate, db: Session = Depends(get_db)):
    """Admin mengedit data user (nama, jabatan, divisi, role, atau reset password)."""
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User tidak ditemukan.",
        )

    if payload.email is not None:
        email_baru = payload.email.strip().lower()
        bentrok = (
            db.query(User)
            .filter(User.email == email_baru, User.id != user_id)
            .first()
        )
        if bentrok:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="Email sudah digunakan oleh akun lain.",
            )
        user.email = email_baru

    if payload.nama is not None:
        user.nama = payload.nama.strip()
    if payload.password is not None:
        user.password_hash = hash_password(payload.password)
    if payload.jabatan is not None:
        user.jabatan = payload.jabatan
    if payload.divisi is not None:
        user.divisi = payload.divisi
    if payload.role is not None:
        user.role = payload.role

    db.commit()
    db.refresh(user)
    return user


@router.delete("/users/{user_id}")
def hapus_user(
    user_id: int,
    db: Session = Depends(get_db),
    current_admin: User = Depends(require_admin),
):
    """Admin menghapus akun user (tidak bisa menghapus akun sendiri)."""
    if user_id == current_admin.id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Admin tidak boleh menghapus akunnya sendiri.",
        )

    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User tidak ditemukan.",
        )

    db.delete(user)
    db.commit()
    return {"message": f"User id={user_id} berhasil dihapus."}