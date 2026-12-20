from datetime import date, datetime, time
from typing import Literal

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import desc, or_
from sqlalchemy.orm import Session

from app.auth_helper import require_admin
from app.database import get_db
from app.models.fuzzy import KuesionerSugeno
from app.models.gejala_cf import GejalaCF
from app.models.skrining import DetailJawabanSkrining, RiwayatSkrining
from app.models.user import User
from app.schemas.admin_riwayat import (
    DetailJawabanResponse,
    KaryawanBrief,
    RiwayatDetailResponse,
    RiwayatItemResponse,
)

router = APIRouter(
    prefix="/api/v1/admin/riwayat",
    tags=["Admin - Riwayat Karyawan"],
    dependencies=[Depends(require_admin)],
)


def _format_riwayat(riwayat: RiwayatSkrining, user: User) -> RiwayatItemResponse:
    """Helper kecil untuk ubah data DB menjadi format JSON RiwayatItemResponse."""
    return RiwayatItemResponse(
        id=int(riwayat.id),
        user_id=int(riwayat.user_id),
        karyawan=KaryawanBrief.model_validate(user),
        skor_phq=float(riwayat.skor_phq),
        durasi_tidur=float(riwayat.durasi_tidur),
        skor_pss10=float(riwayat.skor_pss10),
        jam_kerja=float(riwayat.jam_kerja),
        skor_sugeno=float(riwayat.skor_sugeno),
        kategori_stres=str(riwayat.kategori_stres),
        cf_total=float(riwayat.cf_total),
        pemicu_dominan=str(riwayat.pemicu_dominan),
        cf_pemicu_dominan=float(riwayat.cf_pemicu_dominan),
        detail_cf_kategori=riwayat.detail_cf_kategori or {},
        created_at=riwayat.created_at,
    )


@router.get("", response_model=list[RiwayatItemResponse])
def get_semua_riwayat(
    user_id: int | None = Query(default=None, description="Filter ID karyawan"),
    divisi: str | None = Query(default=None, description="Filter divisi karyawan"),
    kategori_stres: Literal["Normal", "Ringan", "Sedang", "Berat"] | None = Query(
        default=None, description="Filter kategori stres"
    ),
    search: str | None = Query(default=None, description="Cari nama atau email karyawan"),
    date_from: date | None = Query(default=None, description="Dari tanggal (YYYY-MM-DD)"),
    date_to: date | None = Query(default=None, description="Sampai tanggal (YYYY-MM-DD)"),
    db: Session = Depends(get_db),
):
    """Ambil seluruh riwayat skrining karyawan (terbaru di atas)."""
    query = db.query(RiwayatSkrining, User).join(
        User, RiwayatSkrining.user_id == User.id
    )

    if user_id is not None:
        query = query.filter(RiwayatSkrining.user_id == user_id)
    if divisi:
        query = query.filter(User.divisi == divisi)
    if kategori_stres:
        query = query.filter(RiwayatSkrining.kategori_stres == kategori_stres)
    if search:
        pola = f"%{search.strip()}%"
        query = query.filter(or_(User.nama.ilike(pola), User.email.ilike(pola)))
    if date_from is not None:
        query = query.filter(
            RiwayatSkrining.created_at >= datetime.combine(date_from, time.min)
        )
    if date_to is not None:
        query = query.filter(
            RiwayatSkrining.created_at <= datetime.combine(date_to, time.max)
        )

    hasil = query.order_by(desc(RiwayatSkrining.created_at), desc(RiwayatSkrining.id)).all()
    return [_format_riwayat(riwayat, user) for riwayat, user in hasil]


@router.get("/{skrining_id}", response_model=RiwayatDetailResponse)
def get_detail_riwayat(skrining_id: int, db: Session = Depends(get_db)):
    """Ambil detail 1 riwayat skrining lengkap dengan 26 rincian jawaban."""
    data = (
        db.query(RiwayatSkrining, User)
        .join(User, RiwayatSkrining.user_id == User.id)
        .filter(RiwayatSkrining.id == skrining_id)
        .first()
    )
    if not data:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Riwayat skrining tidak ditemukan.",
        )

    riwayat, user = data

    # Ambil rincian jawaban + teks soal kuesioner & gejala CF (LEFT JOIN)
    detail_rows = (
        db.query(DetailJawabanSkrining, KuesionerSugeno, GejalaCF)
        .outerjoin(
            KuesionerSugeno,
            DetailJawabanSkrining.kuesioner_id == KuesionerSugeno.id,
        )
        .outerjoin(
            GejalaCF,
            DetailJawabanSkrining.gejala_cf_id == GejalaCF.id,
        )
        .filter(DetailJawabanSkrining.skrining_id == skrining_id)
        .order_by(DetailJawabanSkrining.id.asc())
        .all()
    )

    daftar_jawaban: list[DetailJawabanResponse] = []
    for detail, kuesioner, gejala in detail_rows:
        if kuesioner is not None:
            daftar_jawaban.append(
                DetailJawabanResponse(
                    id=int(detail.id),
                    jenis_input=str(detail.jenis_input),
                    kode_item=f"{detail.jenis_input}-{kuesioner.nomor_urut}",
                    teks_item=str(kuesioner.pertanyaan),
                    is_reverse=bool(kuesioner.is_reverse),
                    nilai_asli=float(detail.nilai_asli),
                    nilai_olah=float(detail.nilai_olah),
                )
            )
        elif gejala is not None:
            daftar_jawaban.append(
                DetailJawabanResponse(
                    id=int(detail.id),
                    jenis_input=str(detail.jenis_input),
                    kode_item=str(gejala.kode_gejala),
                    teks_item=str(gejala.nama_gejala),
                    kategori_pemicu=str(gejala.kategori_pemicu),
                    cf_pakar=float(gejala.cf_pakar),
                    nilai_asli=float(detail.nilai_asli),
                    nilai_olah=float(detail.nilai_olah),
                )
            )

    ringkasan = _format_riwayat(riwayat, user)
    return RiwayatDetailResponse(
        **ringkasan.model_dump(),
        detail_jawaban=daftar_jawaban,
    )


@router.delete("/{skrining_id}")
def hapus_riwayat(skrining_id: int, db: Session = Depends(get_db)):
    """Hapus 1 data riwayat skrining (detail jawabannya ikut terhapus otomatis via CASCADE)."""
    riwayat = db.query(RiwayatSkrining).filter(RiwayatSkrining.id == skrining_id).first()
    if not riwayat:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Riwayat skrining tidak ditemukan.",
        )

    db.delete(riwayat)
    db.commit()
    return {"message": f"Riwayat skrining id={skrining_id} berhasil dihapus."}