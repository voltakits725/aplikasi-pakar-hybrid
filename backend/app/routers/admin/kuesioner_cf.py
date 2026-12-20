from decimal import Decimal

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.auth_helper import require_admin
from app.database import get_db
from app.models.fuzzy import KuesionerSugeno, VariabelFuzzy
from app.models.gejala_cf import GejalaCF
from app.schemas.admin_kuesioner_cf import (
    GejalaCFCreate,
    GejalaCFResponse,
    GejalaCFUpdate,
    KuesionerCreate,
    KuesionerResponse,
    KuesionerUpdate,
)

router = APIRouter(
    prefix="/api/v1/admin",
    tags=["Admin - Kuesioner & Gejala CF"],
    dependencies=[Depends(require_admin)],
)


def _format_kuesioner(item: KuesionerSugeno, kode_variabel: str | None) -> KuesionerResponse:
    return KuesionerResponse(
        id=item.id,
        variabel_id=item.variabel_id,
        kode_variabel=kode_variabel,
        nomor_urut=item.nomor_urut,
        pertanyaan=item.pertanyaan,
        skor_min=item.skor_min,
        skor_max=item.skor_max,
        is_reverse=item.is_reverse,
    )


# =============================================================================
# 1. Kuesioner Sugeno (PHQ & PSS-10)
# =============================================================================
@router.get("/kuesioner", response_model=list[KuesionerResponse])
def get_kuesioner(
    variabel_id: int | None = Query(default=None, description="Filter ID variabel"),
    kode_variabel: str | None = Query(default=None, description="Contoh: PHQ atau PSS10"),
    db: Session = Depends(get_db),
):
    query = db.query(KuesionerSugeno, VariabelFuzzy).join(
        VariabelFuzzy, KuesionerSugeno.variabel_id == VariabelFuzzy.id
    )
    if variabel_id is not None:
        query = query.filter(KuesionerSugeno.variabel_id == variabel_id)
    if kode_variabel:
        query = query.filter(
            VariabelFuzzy.kode_variabel == kode_variabel.strip().upper()
        )

    rows = query.order_by(
        KuesionerSugeno.variabel_id.asc(),
        KuesionerSugeno.nomor_urut.asc(),
    ).all()
    return [_format_kuesioner(k, v.kode_variabel) for k, v in rows]


@router.post(
    "/kuesioner",
    response_model=KuesionerResponse,
    status_code=status.HTTP_201_CREATED,
)
def tambah_kuesioner(payload: KuesionerCreate, db: Session = Depends(get_db)):
    variabel = db.query(VariabelFuzzy).filter(VariabelFuzzy.id == payload.variabel_id).first()
    if not variabel:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Variabel fuzzy tidak ditemukan.",
        )

    item = KuesionerSugeno(
        variabel_id=payload.variabel_id,
        nomor_urut=payload.nomor_urut,
        pertanyaan=payload.pertanyaan.strip(),
        skor_min=payload.skor_min,
        skor_max=payload.skor_max,
        is_reverse=payload.is_reverse,
    )
    db.add(item)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Nomor urut pertanyaan sudah ada pada variabel tersebut.",
        )
    db.refresh(item)
    return _format_kuesioner(item, variabel.kode_variabel)


@router.put("/kuesioner/{kuesioner_id}", response_model=KuesionerResponse)
def edit_kuesioner(
    kuesioner_id: int,
    payload: KuesionerUpdate,
    db: Session = Depends(get_db),
):
    data = (
        db.query(KuesionerSugeno, VariabelFuzzy)
        .join(VariabelFuzzy, KuesionerSugeno.variabel_id == VariabelFuzzy.id)
        .filter(KuesionerSugeno.id == kuesioner_id)
        .first()
    )
    if not data:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Pertanyaan kuesioner tidak ditemukan.",
        )

    item, variabel = data

    min_baru = payload.skor_min if payload.skor_min is not None else item.skor_min
    max_baru = payload.skor_max if payload.skor_max is not None else item.skor_max
    if min_baru >= max_baru:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
            detail="skor_min harus lebih kecil dari skor_max.",
        )

    if payload.nomor_urut is not None:
        item.nomor_urut = payload.nomor_urut
    if payload.pertanyaan is not None:
        item.pertanyaan = payload.pertanyaan.strip()
    item.skor_min = min_baru
    item.skor_max = max_baru
    if payload.is_reverse is not None:
        item.is_reverse = payload.is_reverse

    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Nomor urut pertanyaan sudah ada pada variabel tersebut.",
        )
    db.refresh(item)
    return _format_kuesioner(item, variabel.kode_variabel)


@router.delete("/kuesioner/{kuesioner_id}")
def hapus_kuesioner(kuesioner_id: int, db: Session = Depends(get_db)):
    item = db.query(KuesionerSugeno).filter(KuesionerSugeno.id == kuesioner_id).first()
    if not item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Pertanyaan kuesioner tidak ditemukan.",
        )
    db.delete(item)
    db.commit()
    return {"message": f"Kuesioner id={kuesioner_id} berhasil dihapus."}


# =============================================================================
# 2. Gejala Certainty Factor (CF)
# =============================================================================
@router.get("/gejala-cf", response_model=list[GejalaCFResponse])
def get_gejala_cf(
    kategori_pemicu: str | None = Query(default=None, description="Filter kategori pemicu"),
    db: Session = Depends(get_db),
):
    query = db.query(GejalaCF)
    if kategori_pemicu:
        query = query.filter(GejalaCF.kategori_pemicu == kategori_pemicu)
    return query.order_by(GejalaCF.id.asc()).all()


@router.post(
    "/gejala-cf",
    response_model=GejalaCFResponse,
    status_code=status.HTTP_201_CREATED,
)
def tambah_gejala_cf(payload: GejalaCFCreate, db: Session = Depends(get_db)):
    item = GejalaCF(
        kode_gejala=payload.kode_gejala.strip().upper(),
        kategori_pemicu=payload.kategori_pemicu.strip(),
        nama_gejala=payload.nama_gejala.strip(),
        cf_pakar=Decimal(str(payload.cf_pakar)),
    )
    db.add(item)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Kode gejala sudah digunakan.",
        )
    db.refresh(item)
    return item


@router.put("/gejala-cf/{gejala_id}", response_model=GejalaCFResponse)
def edit_gejala_cf(
    gejala_id: int,
    payload: GejalaCFUpdate,
    db: Session = Depends(get_db),
):
    item = db.query(GejalaCF).filter(GejalaCF.id == gejala_id).first()
    if not item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Gejala CF tidak ditemukan.",
        )

    if payload.kode_gejala is not None:
        item.kode_gejala = payload.kode_gejala.strip().upper()
    if payload.kategori_pemicu is not None:
        item.kategori_pemicu = payload.kategori_pemicu.strip()
    if payload.nama_gejala is not None:
        item.nama_gejala = payload.nama_gejala.strip()
    if payload.cf_pakar is not None:
        item.cf_pakar = Decimal(str(payload.cf_pakar))

    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Kode gejala sudah digunakan.",
        )
    db.refresh(item)
    return item


@router.delete("/gejala-cf/{gejala_id}")
def hapus_gejala_cf(gejala_id: int, db: Session = Depends(get_db)):
    item = db.query(GejalaCF).filter(GejalaCF.id == gejala_id).first()
    if not item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Gejala CF tidak ditemukan.",
        )
    db.delete(item)
    db.commit()
    return {"message": f"Gejala CF id={gejala_id} berhasil dihapus."}