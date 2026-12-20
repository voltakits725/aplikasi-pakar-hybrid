from dataclasses import dataclass


@dataclass
class GejalaCFInput:
    """Representasi 1 gejala dari tabel gejala_cf + pilihan CF dari karyawan."""

    gejala_id: int
    kode_gejala: str
    kategori_pemicu: str
    nama_gejala: str
    cf_pakar: float
    cf_user: float


@dataclass
class HasilGejalaCF:
    """Hasil CF per gejala tunggal (dipakai untuk simpan ke detail_jawaban_skrining)."""

    gejala_id: int
    kode_gejala: str
    kategori_pemicu: str
    nama_gejala: str
    cf_pakar: float
    cf_user: float       # nilai_asli
    cf_gejala: float     # nilai_olah = cf_pakar * cf_user


@dataclass
class HasilCF:
    cf_total: float                      # persen (0.0 - 100.0)
    pemicu_dominan: str
    cf_pemicu_dominan: float             # persen (0.0 - 100.0)
    detail_cf_kategori: dict[str, float] # {kategori_pemicu: persen}
    rincian_gejala: list[HasilGejalaCF]


def gabung_cf(daftar_cf: list[float]) -> float:
    """Rumus CF Combine berantai: CF_combine = CF_lama + CF_baru * (1 - CF_lama)."""
    cf_hasil = 0.0
    for cf in daftar_cf:
        cf_hasil = cf_hasil + cf * (1.0 - cf_hasil)
    return cf_hasil


def hitung_certainty_factor(daftar_gejala: list[GejalaCFInput]) -> HasilCF:
    """Jalankan perhitungan Certainty Factor Paralel (Slide 13)."""
    rincian_gejala: list[HasilGejalaCF] = []
    kelompok_kategori: dict[str, list[float]] = {}
    semua_cf_gejala: list[float] = []

    # 1. Hitung CF gejala tunggal: CF_gejala = CF_pakar * CF_user
    for item in daftar_gejala:
        cf_gejala = item.cf_pakar * item.cf_user
        semua_cf_gejala.append(cf_gejala)

        if item.kategori_pemicu not in kelompok_kategori:
            kelompok_kategori[item.kategori_pemicu] = []
        kelompok_kategori[item.kategori_pemicu].append(cf_gejala)

        rincian_gejala.append(
            HasilGejalaCF(
                gejala_id=item.gejala_id,
                kode_gejala=item.kode_gejala,
                kategori_pemicu=item.kategori_pemicu,
                nama_gejala=item.nama_gejala,
                cf_pakar=item.cf_pakar,
                cf_user=item.cf_user,
                cf_gejala=round(cf_gejala, 4),
            )
        )

    # 2. Gabungkan CF per kategori pemicu -> ubah ke persen (0 - 100)
    detail_cf_kategori: dict[str, float] = {}
    for kategori, nilai_list in kelompok_kategori.items():
        cf_kat = gabung_cf(nilai_list)
        detail_cf_kategori[kategori] = round(cf_kat * 100.0, 2)

    # 3. Tentukan pemicu dominan (kategori dengan CF tertinggi)
    if detail_cf_kategori:
        pemicu_tertinggi, nilai_tertinggi = max(
            detail_cf_kategori.items(), key=lambda item: item[1]
        )
        if nilai_tertinggi > 0.0:
            pemicu_dominan = pemicu_tertinggi
            cf_pemicu_dominan = nilai_tertinggi
        else:
            pemicu_dominan = "Tidak Ada Pemicu Dominan"
            cf_pemicu_dominan = 0.0
    else:
        pemicu_dominan = "Tidak Ada Pemicu Dominan"
        cf_pemicu_dominan = 0.0

    # 4. Gabungkan seluruh gejala menjadi CF Total Gabungan -> ubah ke persen
    cf_total = round(gabung_cf(semua_cf_gejala) * 100.0, 2)

    return HasilCF(
        cf_total=cf_total,
        pemicu_dominan=pemicu_dominan,
        cf_pemicu_dominan=cf_pemicu_dominan,
        detail_cf_kategori=detail_cf_kategori,
        rincian_gejala=rincian_gejala,
    )