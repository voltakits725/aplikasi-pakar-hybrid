from decimal import Decimal
from typing import Any

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.auth_helper import get_current_user
from app.database import get_db
from app.engines.certainty_factor import GejalaCFInput, hitung_certainty_factor
from app.engines.fuzzy_sugeno import AturanInput, HimpunanInput, hitung_fuzzy_sugeno
from app.models.fuzzy import AturanFuzzy, HimpunanFuzzy, KuesionerSugeno, VariabelFuzzy
from app.models.gejala_cf import GejalaCF
from app.models.skrining import DetailJawabanSkrining, RiwayatSkrining
from app.models.user import User
from app.schemas.karyawan_skrining import (
    AturanAktifResponse,
    FormSkriningResponse,
    GejalaCFForm,
    HasilSkriningResponse,
    RentangInputNumerik,
    SkalaPilihanItem,
    SoalKuesionerForm,
    SubmitSkriningRequest,
    TraceSugenoResponse,
    DetailJawabanPribadiItem,
    RiwayatPribadiDetailResponse,
    RiwayatPribadiItem,
)

router = APIRouter(
    prefix="/api/v1/karyawan/skrining",
    tags=["Karyawan - Skrining Stres"],
)

SKALA_PHQ = [
    SkalaPilihanItem(nilai=0, label="Tidak pernah"),
    SkalaPilihanItem(nilai=1, label="Beberapa hari"),
    SkalaPilihanItem(nilai=2, label="Lebih dari separuh waktu"),
    SkalaPilihanItem(nilai=3, label="Hampir setiap hari"),
]

SKALA_PSS10 = [
    SkalaPilihanItem(nilai=0, label="Tidak pernah"),
    SkalaPilihanItem(nilai=1, label="Hampir tidak pernah"),
    SkalaPilihanItem(nilai=2, label="Kadang-kadang"),
    SkalaPilihanItem(nilai=3, label="Cukup sering"),
    SkalaPilihanItem(nilai=4, label="Sangat sering"),
]

SKALA_CF_USER = [
    SkalaPilihanItem(nilai=0.0, label="Tidak Yakin"),
    SkalaPilihanItem(nilai=0.2, label="Kurang Yakin"),
    SkalaPilihanItem(nilai=0.4, label="Cukup Yakin"),
    SkalaPilihanItem(nilai=0.6, label="Yakin"),
    SkalaPilihanItem(nilai=0.8, label="Sangat Yakin"),
    SkalaPilihanItem(nilai=1.0, label="Pasti"),
]


def _buat_saran(kategori_stres: str, pemicu_dominan: str) -> list[str]:
    """Susun saran penanganan berdasarkan kategori stres & pemicu dominan."""
    saran_kategori: dict[str, str] = {
        "Normal": "Kondisi mental kerja Anda tergolong baik. Pertahankan pola tidur dan ritme kerja saat ini.",
        "Ringan": "Terdeteksi gejala stres ringan. Ambil jeda istirahat singkat secara berkala dan jaga durasi tidur minimal 7 jam.",
        "Sedang": "Tingkat stres berada pada kategori sedang. Evaluasi kembali beban kerja harian dan komunikasikan prioritas tugas dengan atasan.",
        "Berat": "Terdeteksi tingkat stres berat. Disarankan segera berdiskusi dengan atasan/HRD serta berkonsultasi dengan tenaga profesional atau psikolog.",
    }
    saran_pemicu: dict[str, str] = {
        "Beban Tugas & Deadline": "Pemicu utama berasal dari beban tugas & deadline. Buat daftar prioritas harian dan negosiasikan tenggat waktu yang realistis.",
        "Komunikasi & Arahan Atasan": "Pemicu utama berasal dari komunikasi & arahan atasan. Lakukan sesi sinkronisasi rutin agar ekspektasi dan umpan balik kerja lebih jelas.",
        "Lingkungan & Jadwal Kerja": "Pemicu utama berasal dari lingkungan & jadwal kerja. Susun jadwal blok waktu fokus (time-blocking) dan minimalkan gangguan di area kerja.",
    }

    daftar_saran = [saran_kategori.get(kategori_stres, "Tetap pantau kesehatan mental kerja Anda.")]
    if pemicu_dominan in saran_pemicu:
        daftar_saran.append(saran_pemicu[pemicu_dominan])
    return daftar_saran


@router.get("/form", response_model=FormSkriningResponse)
def get_form_skrining(
    db: Session = Depends(get_db),
    _: User = Depends(get_current_user),
):
    """Ambil seluruh pertanyaan PHQ, PSS-10, gejala CF, dan batas input untuk form Flutter."""
    rows_kuesioner = (
        db.query(KuesionerSugeno, VariabelFuzzy)
        .join(VariabelFuzzy, KuesionerSugeno.variabel_id == VariabelFuzzy.id)
        .order_by(KuesionerSugeno.variabel_id.asc(), KuesionerSugeno.nomor_urut.asc())
        .all()
    )

    kuesioner_phq: list[SoalKuesionerForm] = []
    kuesioner_pss10: list[SoalKuesionerForm] = []
    for soal, variabel in rows_kuesioner:
        item = SoalKuesionerForm(
            id=soal.id,
            nomor_urut=soal.nomor_urut,
            pertanyaan=soal.pertanyaan,
            skor_min=soal.skor_min,
            skor_max=soal.skor_max,
        )
        if variabel.kode_variabel == "PHQ":
            kuesioner_phq.append(item)
        elif variabel.kode_variabel == "PSS10":
            kuesioner_pss10.append(item)

    variabel_numerik = (
        db.query(VariabelFuzzy)
        .filter(VariabelFuzzy.kode_variabel.in_(["TIDUR", "JAM_KERJA"]))
        .order_by(VariabelFuzzy.id.asc())
        .all()
    )
    input_numerik = [
        RentangInputNumerik(
            kode_variabel=v.kode_variabel,
            nama_variabel=v.nama_variabel,
            satuan=v.satuan,
            min_nilai=float(v.semesta_min),
            max_nilai=float(v.semesta_max),
        )
        for v in variabel_numerik
    ]

    gejala_rows = db.query(GejalaCF).order_by(GejalaCF.id.asc()).all()
    gejala_cf = [
        GejalaCFForm(
            id=g.id,
            kode_gejala=g.kode_gejala,
            kategori_pemicu=g.kategori_pemicu,
            nama_gejala=g.nama_gejala,
        )
        for g in gejala_rows
    ]

    return FormSkriningResponse(
        kuesioner_phq=kuesioner_phq,
        skala_phq=SKALA_PHQ,
        kuesioner_pss10=kuesioner_pss10,
        skala_pss10=SKALA_PSS10,
        input_numerik=input_numerik,
        gejala_cf=gejala_cf,
        skala_cf_user=SKALA_CF_USER,
    )


@router.post("", response_model=HasilSkriningResponse, status_code=status.HTTP_201_CREATED)
def submit_skrining(
    payload: SubmitSkriningRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Proses skrining hybrid (Fuzzy Sugeno Orde-0 + Certainty Factor) dan simpan ke DB."""
    # 1. Validasi rentang durasi tidur & jam kerja sesuai tabel variabel_fuzzy
    variabel_map = {
        v.kode_variabel: v for v in db.query(VariabelFuzzy).all()
    }
    if "TIDUR" in variabel_map:
        v_tidur = variabel_map["TIDUR"]
        if not (float(v_tidur.semesta_min) <= payload.durasi_tidur <= float(v_tidur.semesta_max)):
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
                detail=f"durasi_tidur harus antara {float(v_tidur.semesta_min)} s.d. {float(v_tidur.semesta_max)} jam.",
            )
    if "JAM_KERJA" in variabel_map:
        v_kerja = variabel_map["JAM_KERJA"]
        if not (float(v_kerja.semesta_min) <= payload.jam_kerja <= float(v_kerja.semesta_max)):
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
                detail=f"jam_kerja harus antara {float(v_kerja.semesta_min)} s.d. {float(v_kerja.semesta_max)} jam.",
            )

    # 2. Validasi & olah jawaban kuesioner PHQ & PSS-10 (termasuk reverse scoring)
    jawaban_k_map: dict[int, int] = {}
    for item in payload.jawaban_kuesioner:
        if item.kuesioner_id in jawaban_k_map:
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
                detail=f"Duplikat jawaban untuk kuesioner_id={item.kuesioner_id}.",
            )
        jawaban_k_map[item.kuesioner_id] = item.skor

    rows_kuesioner = (
        db.query(KuesionerSugeno, VariabelFuzzy)
        .join(VariabelFuzzy, KuesionerSugeno.variabel_id == VariabelFuzzy.id)
        .order_by(KuesionerSugeno.id.asc())
        .all()
    )

    skor_phq = 0.0
    skor_pss10 = 0.0
    detail_kuesioner_db: list[DetailJawabanSkrining] = []

    for soal, variabel in rows_kuesioner:
        if soal.id not in jawaban_k_map:
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
                detail=f"Jawaban untuk kuesioner_id={soal.id} ({variabel.kode_variabel} no.{soal.nomor_urut}) wajib diisi.",
            )
        nilai_asli = jawaban_k_map[soal.id]
        if not (soal.skor_min <= nilai_asli <= soal.skor_max):
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
                detail=f"Skor kuesioner_id={soal.id} harus antara {soal.skor_min} s.d. {soal.skor_max}.",
            )

        # Reverse scoring otomatis untuk item positif PSS-10 (4 - skor)
        nilai_olah = (soal.skor_max - nilai_asli) if soal.is_reverse else nilai_asli

        if variabel.kode_variabel == "PHQ":
            skor_phq += float(nilai_olah)
        elif variabel.kode_variabel == "PSS10":
            skor_pss10 += float(nilai_olah)

        detail_kuesioner_db.append(
            DetailJawabanSkrining(
                jenis_input=variabel.kode_variabel,
                kuesioner_id=soal.id,
                gejala_cf_id=None,
                nilai_asli=Decimal(str(nilai_asli)),
                nilai_olah=Decimal(str(nilai_olah)),
            )
        )

    # 3. Validasi & hitung Jalur 2 — Certainty Factor Paralel
    jawaban_cf_map: dict[int, float] = {}
    for item in payload.jawaban_cf:
        if item.gejala_cf_id in jawaban_cf_map:
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
                detail=f"Duplikat jawaban untuk gejala_cf_id={item.gejala_cf_id}.",
            )
        jawaban_cf_map[item.gejala_cf_id] = item.cf_user

    gejala_rows = db.query(GejalaCF).order_by(GejalaCF.id.asc()).all()
    input_cf: list[GejalaCFInput] = []
    for g in gejala_rows:
        if g.id not in jawaban_cf_map:
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
                detail=f"Jawaban untuk gejala_cf_id={g.id} ({g.kode_gejala}) wajib diisi.",
            )
        input_cf.append(
            GejalaCFInput(
                gejala_id=g.id,
                kode_gejala=g.kode_gejala,
                kategori_pemicu=g.kategori_pemicu,
                nama_gejala=g.nama_gejala,
                cf_pakar=float(g.cf_pakar),
                cf_user=jawaban_cf_map[g.id],
            )
        )

    hasil_cf = hitung_certainty_factor(input_cf)

    # 4. Hitung Jalur 1 — Fuzzy Sugeno Orde-0 (baca himpunan & 36 aturan langsung dari MySQL)
    rows_himpunan = (
        db.query(HimpunanFuzzy, VariabelFuzzy)
        .join(VariabelFuzzy, HimpunanFuzzy.variabel_id == VariabelFuzzy.id)
        .order_by(HimpunanFuzzy.id.asc())
        .all()
    )
    daftar_himpunan = [
        HimpunanInput(
            id=h.id,
            kode_variabel=v.kode_variabel,
            nama_himpunan=h.nama_himpunan,
            bentuk_kurva=h.bentuk_kurva,
            titik_a=float(h.titik_a),
            titik_b=float(h.titik_b),
            titik_c=float(h.titik_c),
            titik_d=float(h.titik_d) if h.titik_d is not None else None,
        )
        for h, v in rows_himpunan
    ]

    rows_aturan = db.query(AturanFuzzy).order_by(AturanFuzzy.id.asc()).all()
    daftar_aturan = [
        AturanInput(
            kode_aturan=r.kode_aturan,
            phq_himpunan_id=r.phq_himpunan_id,
            tidur_himpunan_id=r.tidur_himpunan_id,
            pss10_himpunan_id=r.pss10_himpunan_id,
            kerja_himpunan_id=r.kerja_himpunan_id,
            kategori_output=r.kategori_output,
            nilai_singleton=float(r.nilai_singleton),
        )
        for r in rows_aturan
    ]

    hasil_sugeno = hitung_fuzzy_sugeno(
        skor_phq=skor_phq,
        durasi_tidur=payload.durasi_tidur,
        skor_pss10=skor_pss10,
        jam_kerja=payload.jam_kerja,
        daftar_himpunan=daftar_himpunan,
        daftar_aturan=daftar_aturan,
    )

    # 5. Simpan atomic ke riwayat_skrining + 26 baris detail_jawaban_skrining
    detail_cf_json: dict[str, Any] = dict(hasil_cf.detail_cf_kategori)
    riwayat = RiwayatSkrining(
        user_id=current_user.id,
        skor_phq=Decimal(str(skor_phq)),
        durasi_tidur=Decimal(str(payload.durasi_tidur)),
        skor_pss10=Decimal(str(skor_pss10)),
        jam_kerja=Decimal(str(payload.jam_kerja)),
        skor_sugeno=Decimal(str(hasil_sugeno.skor_sugeno)),
        kategori_stres=hasil_sugeno.kategori_stres,
        cf_total=Decimal(str(hasil_cf.cf_total)),
        pemicu_dominan=hasil_cf.pemicu_dominan,
        cf_pemicu_dominan=Decimal(str(hasil_cf.cf_pemicu_dominan)),
        detail_cf_kategori=detail_cf_json,
    )
    db.add(riwayat)
    db.flush()  # Dapatkan riwayat.id tanpa commit dulu

    for d in detail_kuesioner_db:
        d.skrining_id = riwayat.id
        db.add(d)

    for g in hasil_cf.rincian_gejala:
        db.add(
            DetailJawabanSkrining(
                skrining_id=riwayat.id,
                jenis_input="CF",
                kuesioner_id=None,
                gejala_cf_id=g.gejala_id,
                nilai_asli=Decimal(str(g.cf_user)),
                nilai_olah=Decimal(str(g.cf_gejala)),
            )
        )

    db.commit()
    db.refresh(riwayat)

    return HasilSkriningResponse(
        id=riwayat.id,
        skor_phq=float(riwayat.skor_phq),
        durasi_tidur=float(riwayat.durasi_tidur),
        skor_pss10=float(riwayat.skor_pss10),
        jam_kerja=float(riwayat.jam_kerja),
        skor_sugeno=float(riwayat.skor_sugeno),
        kategori_stres=riwayat.kategori_stres,
        cf_total=float(riwayat.cf_total),
        pemicu_dominan=riwayat.pemicu_dominan,
        cf_pemicu_dominan=float(riwayat.cf_pemicu_dominan),
        detail_cf_kategori=hasil_cf.detail_cf_kategori,
        saran_penanganan=_buat_saran(riwayat.kategori_stres, riwayat.pemicu_dominan),
        trace_sugeno=TraceSugenoResponse(
            derajat_keanggotaan=hasil_sugeno.derajat_keanggotaan,
            total_alpha=hasil_sugeno.total_alpha,
            total_alpha_z=hasil_sugeno.total_alpha_z,
            aturan_aktif=[
                AturanAktifResponse(
                    kode_aturan=a.kode_aturan,
                    alpha=a.alpha,
                    kategori_output=a.kategori_output,
                    nilai_singleton=a.nilai_singleton,
                    alpha_kali_z=a.alpha_kali_z,
                )
                for a in hasil_sugeno.aturan_aktif
            ],
        ),
        created_at=riwayat.created_at,
    )

@router.get("/riwayat", response_model=list[RiwayatPribadiItem])
def get_riwayat_saya(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Ambil daftar riwayat skrining milik karyawan yang sedang login saja."""
    rows = (
        db.query(RiwayatSkrining)
        .filter(RiwayatSkrining.user_id == current_user.id)
        .order_by(RiwayatSkrining.created_at.desc(), RiwayatSkrining.id.desc())
        .all()
    )

    return [
        RiwayatPribadiItem(
            id=r.id,
            skor_phq=float(r.skor_phq),
            durasi_tidur=float(r.durasi_tidur),
            skor_pss10=float(r.skor_pss10),
            jam_kerja=float(r.jam_kerja),
            skor_sugeno=float(r.skor_sugeno),
            kategori_stres=r.kategori_stres,
            cf_total=float(r.cf_total),
            pemicu_dominan=r.pemicu_dominan,
            cf_pemicu_dominan=float(r.cf_pemicu_dominan),
            detail_cf_kategori=r.detail_cf_kategori or {},
            saran_penanganan=_buat_saran(r.kategori_stres, r.pemicu_dominan),
            created_at=r.created_at,
        )
        for r in rows
    ]


@router.get("/riwayat/{skrining_id}", response_model=RiwayatPribadiDetailResponse)
def get_detail_riwayat_saya(
    skrining_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Ambil detail 1 riwayat skrining milik sendiri + 26 rincian jawaban."""
    r = (
        db.query(RiwayatSkrining)
        .filter(
            RiwayatSkrining.id == skrining_id,
            RiwayatSkrining.user_id == current_user.id,
        )
        .first()
    )
    if not r:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Riwayat skrining tidak ditemukan.",
        )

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
        .filter(DetailJawabanSkrining.skrining_id == r.id)
        .order_by(DetailJawabanSkrining.id.asc())
        .all()
    )

    daftar_jawaban: list[DetailJawabanPribadiItem] = []
    for detail, kuesioner, gejala in detail_rows:
        if kuesioner is not None:
            daftar_jawaban.append(
                DetailJawabanPribadiItem(
                    id=detail.id,
                    jenis_input=detail.jenis_input,
                    kode_item=f"{detail.jenis_input}-{kuesioner.nomor_urut}",
                    teks_item=kuesioner.pertanyaan,
                    is_reverse=kuesioner.is_reverse,
                    nilai_asli=float(detail.nilai_asli),
                    nilai_olah=float(detail.nilai_olah),
                )
            )
        elif gejala is not None:
            daftar_jawaban.append(
                DetailJawabanPribadiItem(
                    id=detail.id,
                    jenis_input=detail.jenis_input,
                    kode_item=gejala.kode_gejala,
                    teks_item=gejala.nama_gejala,
                    kategori_pemicu=gejala.kategori_pemicu,
                    cf_pakar=float(gejala.cf_pakar),
                    nilai_asli=float(detail.nilai_asli),
                    nilai_olah=float(detail.nilai_olah),
                )
            )

    return RiwayatPribadiDetailResponse(
        id=r.id,
        skor_phq=float(r.skor_phq),
        durasi_tidur=float(r.durasi_tidur),
        skor_pss10=float(r.skor_pss10),
        jam_kerja=float(r.jam_kerja),
        skor_sugeno=float(r.skor_sugeno),
        kategori_stres=r.kategori_stres,
        cf_total=float(r.cf_total),
        pemicu_dominan=r.pemicu_dominan,
        cf_pemicu_dominan=float(r.cf_pemicu_dominan),
        detail_cf_kategori=r.detail_cf_kategori or {},
        saran_penanganan=_buat_saran(r.kategori_stres, r.pemicu_dominan),
        created_at=r.created_at,
        detail_jawaban=daftar_jawaban,
    )