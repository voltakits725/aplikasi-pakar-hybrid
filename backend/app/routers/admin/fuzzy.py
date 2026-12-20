from decimal import Decimal

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import or_
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.auth_helper import require_admin
from app.database import get_db
from app.models.fuzzy import AturanFuzzy, HimpunanFuzzy, VariabelFuzzy
from app.schemas.admin_fuzzy import (
    AturanFuzzyCreate,
    AturanFuzzyResponse,
    AturanFuzzyUpdate,
    HimpunanFuzzyCreate,
    HimpunanFuzzyResponse,
    HimpunanFuzzyUpdate,
    KategoriStres,
    VariabelFuzzyResponse,
    VariabelFuzzyUpdate,
)

router = APIRouter(
    prefix="/api/v1/admin",
    tags=["Admin - Basis Pengetahuan Fuzzy"],
    dependencies=[Depends(require_admin)],
)


def _ambil_map_himpunan(db: Session) -> dict[int, str]:
    """Ambil kamus {id_himpunan: nama_himpunan} agar aturan fuzzy mudah dibaca."""
    semua = db.query(HimpunanFuzzy).all()
    return {h.id: h.nama_himpunan for h in semua}


def _format_aturan(rule: AturanFuzzy, nama_map: dict[int, str]) -> AturanFuzzyResponse:
    return AturanFuzzyResponse(
        id=rule.id,
        kode_aturan=rule.kode_aturan,
        phq_himpunan_id=rule.phq_himpunan_id,
        phq_nama=nama_map.get(rule.phq_himpunan_id, ""),
        tidur_himpunan_id=rule.tidur_himpunan_id,
        tidur_nama=nama_map.get(rule.tidur_himpunan_id, ""),
        pss10_himpunan_id=rule.pss10_himpunan_id,
        pss10_nama=nama_map.get(rule.pss10_himpunan_id, ""),
        kerja_himpunan_id=rule.kerja_himpunan_id,
        kerja_nama=nama_map.get(rule.kerja_himpunan_id, ""),
        kategori_output=rule.kategori_output,
        nilai_singleton=float(rule.nilai_singleton),
    )


def _cek_himpunan_aturan(
    db: Session,
    phq_id: int,
    tidur_id: int,
    pss10_id: int,
    kerja_id: int,
) -> None:
    """Pastikan tiap ID himpunan ada di DB dan sesuai dengan variabelnya."""
    pasangan = [
        ("PHQ", phq_id, "phq_himpunan_id"),
        ("TIDUR", tidur_id, "tidur_himpunan_id"),
        ("PSS10", pss10_id, "pss10_himpunan_id"),
        ("JAM_KERJA", kerja_id, "kerja_himpunan_id"),
    ]
    for kode_wajib, himpunan_id, nama_field in pasangan:
        data = (
            db.query(HimpunanFuzzy, VariabelFuzzy)
            .join(VariabelFuzzy, HimpunanFuzzy.variabel_id == VariabelFuzzy.id)
            .filter(HimpunanFuzzy.id == himpunan_id)
            .first()
        )
        if not data:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"{nama_field}={himpunan_id} tidak ditemukan.",
            )
        _, variabel = data
        if variabel.kode_variabel != kode_wajib:
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
                detail=f"{nama_field}={himpunan_id} bukan milik variabel {kode_wajib}.",
            )


# =============================================================================
# 1. Variabel Fuzzy
# =============================================================================
@router.get("/variabel-fuzzy", response_model=list[VariabelFuzzyResponse])
def get_variabel_fuzzy(db: Session = Depends(get_db)):
    """Lihat semua variabel fuzzy beserta daftar himpunannya."""
    variabels = db.query(VariabelFuzzy).order_by(VariabelFuzzy.id.asc()).all()
    hasil: list[VariabelFuzzyResponse] = []

    for v in variabels:
        himpunan = (
            db.query(HimpunanFuzzy)
            .filter(HimpunanFuzzy.variabel_id == v.id)
            .order_by(HimpunanFuzzy.id.asc())
            .all()
        )
        hasil.append(
            VariabelFuzzyResponse(
                id=v.id,
                kode_variabel=v.kode_variabel,
                nama_variabel=v.nama_variabel,
                satuan=v.satuan,
                semesta_min=float(v.semesta_min),
                semesta_max=float(v.semesta_max),
                sumber_rujukan=v.sumber_rujukan,
                himpunan_list=[HimpunanFuzzyResponse.model_validate(h) for h in himpunan],
            )
        )
    return hasil


@router.put("/variabel-fuzzy/{variabel_id}", response_model=VariabelFuzzyResponse)
def edit_variabel_fuzzy(
    variabel_id: int,
    payload: VariabelFuzzyUpdate,
    db: Session = Depends(get_db),
):
    """Edit info atau semesta pembicaraan variabel fuzzy."""
    v = db.query(VariabelFuzzy).filter(VariabelFuzzy.id == variabel_id).first()
    if not v:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Variabel fuzzy tidak ditemukan.",
        )

    min_baru = payload.semesta_min if payload.semesta_min is not None else float(v.semesta_min)
    max_baru = payload.semesta_max if payload.semesta_max is not None else float(v.semesta_max)
    if min_baru >= max_baru:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
            detail="semesta_min harus lebih kecil dari semesta_max.",
        )

    if payload.nama_variabel is not None:
        v.nama_variabel = payload.nama_variabel.strip()
    if payload.satuan is not None:
        v.satuan = payload.satuan.strip()
    if payload.semesta_min is not None:
        v.semesta_min = Decimal(str(payload.semesta_min))
    if payload.semesta_max is not None:
        v.semesta_max = Decimal(str(payload.semesta_max))
    if payload.sumber_rujukan is not None:
        v.sumber_rujukan = payload.sumber_rujukan.strip() or None

    db.commit()
    db.refresh(v)

    himpunan = (
        db.query(HimpunanFuzzy)
        .filter(HimpunanFuzzy.variabel_id == v.id)
        .order_by(HimpunanFuzzy.id.asc())
        .all()
    )
    return VariabelFuzzyResponse(
        id=v.id,
        kode_variabel=v.kode_variabel,
        nama_variabel=v.nama_variabel,
        satuan=v.satuan,
        semesta_min=float(v.semesta_min),
        semesta_max=float(v.semesta_max),
        sumber_rujukan=v.sumber_rujukan,
        himpunan_list=[HimpunanFuzzyResponse.model_validate(h) for h in himpunan],
    )


# =============================================================================
# 2. Himpunan Fuzzy
# =============================================================================
@router.get("/himpunan-fuzzy", response_model=list[HimpunanFuzzyResponse])
def get_himpunan_fuzzy(
    variabel_id: int | None = Query(default=None, description="Filter berdasarkan ID variabel"),
    db: Session = Depends(get_db),
):
    query = db.query(HimpunanFuzzy)
    if variabel_id is not None:
        query = query.filter(HimpunanFuzzy.variabel_id == variabel_id)
    return query.order_by(HimpunanFuzzy.variabel_id.asc(), HimpunanFuzzy.id.asc()).all()


@router.post(
    "/himpunan-fuzzy",
    response_model=HimpunanFuzzyResponse,
    status_code=status.HTTP_201_CREATED,
)
def tambah_himpunan_fuzzy(payload: HimpunanFuzzyCreate, db: Session = Depends(get_db)):
    if not db.query(VariabelFuzzy).filter(VariabelFuzzy.id == payload.variabel_id).first():
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Variabel fuzzy tidak ditemukan.",
        )

    item = HimpunanFuzzy(
        variabel_id=payload.variabel_id,
        nama_himpunan=payload.nama_himpunan.strip(),
        bentuk_kurva=payload.bentuk_kurva,
        titik_a=Decimal(str(payload.titik_a)),
        titik_b=Decimal(str(payload.titik_b)),
        titik_c=Decimal(str(payload.titik_c)),
        titik_d=Decimal(str(payload.titik_d)) if payload.titik_d is not None else None,
    )
    db.add(item)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Nama himpunan sudah ada pada variabel tersebut.",
        )
    db.refresh(item)
    return item


@router.put("/himpunan-fuzzy/{himpunan_id}", response_model=HimpunanFuzzyResponse)
def edit_himpunan_fuzzy(
    himpunan_id: int,
    payload: HimpunanFuzzyUpdate,
    db: Session = Depends(get_db),
):
    item = db.query(HimpunanFuzzy).filter(HimpunanFuzzy.id == himpunan_id).first()
    if not item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Himpunan fuzzy tidak ditemukan.",
        )

    bentuk = payload.bentuk_kurva if payload.bentuk_kurva is not None else item.bentuk_kurva
    a = payload.titik_a if payload.titik_a is not None else float(item.titik_a)
    b = payload.titik_b if payload.titik_b is not None else float(item.titik_b)
    c = payload.titik_c if payload.titik_c is not None else float(item.titik_c)
    d = (
        payload.titik_d
        if "titik_d" in payload.model_fields_set
        else (float(item.titik_d) if item.titik_d is not None else None)
    )

    if not (a <= b <= c):
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
            detail="Urutan titik harus memenuhi titik_a <= titik_b <= titik_c.",
        )
    if bentuk == "segitiga":
        d = None
    else:
        if d is None:
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
                detail=f"titik_d wajib diisi untuk kurva '{bentuk}'.",
            )
        if c > d:
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
                detail="Urutan titik harus memenuhi titik_c <= titik_d.",
            )

    if payload.nama_himpunan is not None:
        item.nama_himpunan = payload.nama_himpunan.strip()
    item.bentuk_kurva = bentuk
    item.titik_a = Decimal(str(a))
    item.titik_b = Decimal(str(b))
    item.titik_c = Decimal(str(c))
    item.titik_d = Decimal(str(d)) if d is not None else None

    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Nama himpunan sudah ada pada variabel tersebut.",
        )
    db.refresh(item)
    return item


@router.delete("/himpunan-fuzzy/{himpunan_id}")
def hapus_himpunan_fuzzy(himpunan_id: int, db: Session = Depends(get_db)):
    item = db.query(HimpunanFuzzy).filter(HimpunanFuzzy.id == himpunan_id).first()
    if not item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Himpunan fuzzy tidak ditemukan.",
        )

    dipakai = (
        db.query(AturanFuzzy)
        .filter(
            or_(
                AturanFuzzy.phq_himpunan_id == himpunan_id,
                AturanFuzzy.tidur_himpunan_id == himpunan_id,
                AturanFuzzy.pss10_himpunan_id == himpunan_id,
                AturanFuzzy.kerja_himpunan_id == himpunan_id,
            )
        )
        .count()
    )
    if dipakai > 0:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=f"Himpunan masih dipakai oleh {dipakai} aturan fuzzy.",
        )

    db.delete(item)
    db.commit()
    return {"message": f"Himpunan fuzzy id={himpunan_id} berhasil dihapus."}


# =============================================================================
# 3. Aturan Fuzzy (Rule Base)
# =============================================================================
@router.get("/aturan-fuzzy", response_model=list[AturanFuzzyResponse])
def get_aturan_fuzzy(
    kategori_output: KategoriStres | None = Query(default=None, description="Filter kategori output"),
    db: Session = Depends(get_db),
):
    query = db.query(AturanFuzzy)
    if kategori_output:
        query = query.filter(AturanFuzzy.kategori_output == kategori_output)

    rules = query.order_by(AturanFuzzy.id.asc()).all()
    nama_map = _ambil_map_himpunan(db)
    return [_format_aturan(r, nama_map) for r in rules]


@router.post(
    "/aturan-fuzzy",
    response_model=AturanFuzzyResponse,
    status_code=status.HTTP_201_CREATED,
)
def tambah_aturan_fuzzy(payload: AturanFuzzyCreate, db: Session = Depends(get_db)):
    _cek_himpunan_aturan(
        db,
        phq_id=payload.phq_himpunan_id,
        tidur_id=payload.tidur_himpunan_id,
        pss10_id=payload.pss10_himpunan_id,
        kerja_id=payload.kerja_himpunan_id,
    )

    rule = AturanFuzzy(
        kode_aturan=payload.kode_aturan.strip().upper(),
        phq_himpunan_id=payload.phq_himpunan_id,
        tidur_himpunan_id=payload.tidur_himpunan_id,
        pss10_himpunan_id=payload.pss10_himpunan_id,
        kerja_himpunan_id=payload.kerja_himpunan_id,
        kategori_output=payload.kategori_output,
        nilai_singleton=Decimal(str(payload.nilai_singleton)),
    )
    db.add(rule)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Kode aturan sudah digunakan.",
        )
    db.refresh(rule)
    return _format_aturan(rule, _ambil_map_himpunan(db))


@router.put("/aturan-fuzzy/{aturan_id}", response_model=AturanFuzzyResponse)
def edit_aturan_fuzzy(
    aturan_id: int,
    payload: AturanFuzzyUpdate,
    db: Session = Depends(get_db),
):
    rule = db.query(AturanFuzzy).filter(AturanFuzzy.id == aturan_id).first()
    if not rule:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Aturan fuzzy tidak ditemukan.",
        )

    phq_id = payload.phq_himpunan_id if payload.phq_himpunan_id is not None else rule.phq_himpunan_id
    tidur_id = payload.tidur_himpunan_id if payload.tidur_himpunan_id is not None else rule.tidur_himpunan_id
    pss10_id = payload.pss10_himpunan_id if payload.pss10_himpunan_id is not None else rule.pss10_himpunan_id
    kerja_id = payload.kerja_himpunan_id if payload.kerja_himpunan_id is not None else rule.kerja_himpunan_id

    _cek_himpunan_aturan(db, phq_id, tidur_id, pss10_id, kerja_id)

    if payload.kode_aturan is not None:
        rule.kode_aturan = payload.kode_aturan.strip().upper()
    rule.phq_himpunan_id = phq_id
    rule.tidur_himpunan_id = tidur_id
    rule.pss10_himpunan_id = pss10_id
    rule.kerja_himpunan_id = kerja_id
    if payload.kategori_output is not None:
        rule.kategori_output = payload.kategori_output
    if payload.nilai_singleton is not None:
        rule.nilai_singleton = Decimal(str(payload.nilai_singleton))

    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Kode aturan sudah digunakan.",
        )
    db.refresh(rule)
    return _format_aturan(rule, _ambil_map_himpunan(db))


@router.delete("/aturan-fuzzy/{aturan_id}")
def hapus_aturan_fuzzy(aturan_id: int, db: Session = Depends(get_db)):
    rule = db.query(AturanFuzzy).filter(AturanFuzzy.id == aturan_id).first()
    if not rule:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Aturan fuzzy tidak ditemukan.",
        )
    db.delete(rule)
    db.commit()
    return {"message": f"Aturan fuzzy id={aturan_id} berhasil dihapus."}