from dataclasses import dataclass


@dataclass
class HimpunanInput:
    """Representasi 1 baris dari tabel himpunan_fuzzy."""

    id: int
    kode_variabel: str  # "PHQ", "TIDUR", "PSS10", "JAM_KERJA"
    nama_himpunan: str
    bentuk_kurva: str   # "bahu_kiri", "segitiga", "trapesium", "bahu_kanan"
    titik_a: float
    titik_b: float
    titik_c: float
    titik_d: float | None = None


@dataclass
class AturanInput:
    """Representasi 1 baris dari tabel aturan_fuzzy."""

    kode_aturan: str
    phq_himpunan_id: int
    tidur_himpunan_id: int
    pss10_himpunan_id: int
    kerja_himpunan_id: int
    kategori_output: str
    nilai_singleton: float


@dataclass
class AturanAktif:
    """Detail 1 aturan yang aktif (alpha > 0) untuk transparansi perhitungan."""

    kode_aturan: str
    alpha: float
    kategori_output: str
    nilai_singleton: float
    alpha_kali_z: float


@dataclass
class HasilSugeno:
    skor_sugeno: float
    kategori_stres: str
    total_alpha: float
    total_alpha_z: float
    derajat_keanggotaan: dict[str, dict[str, float]]
    aturan_aktif: list[AturanAktif]


def hitung_keanggotaan(x: float, h: HimpunanInput) -> float:
    """Tahap 1 — Fuzzifikasi: hitung derajat keanggotaan mu(x) antara 0.0 s.d. 1.0."""
    a, b, c, d = h.titik_a, h.titik_b, h.titik_c, h.titik_d

    if h.bentuk_kurva == "bahu_kiri":
        # [a, b, c, d]: datar=1 saat x <= c, turun linear c..d, lalu 0 saat x >= d
        if d is None:
            raise ValueError(f"titik_d wajib ada untuk kurva bahu_kiri ({h.nama_himpunan}).")
        if x <= c:
            return 1.0
        if x >= d:
            return 0.0
        return (d - x) / (d - c)

    if h.bentuk_kurva == "bahu_kanan":
        # [a, b, c, d]: 0 saat x <= a, naik linear a..b, datar=1 saat x >= b
        if x <= a:
            return 0.0
        if x >= b:
            return 1.0
        return (x - a) / (b - a)

    if h.bentuk_kurva == "segitiga":
        # [a, b, c]: naik a..b, puncak=1 di b, turun b..c, lainnya 0
        if x <= a or x >= c:
            return 0.0
        if x <= b:
            return (x - a) / (b - a) if b > a else 1.0
        return (c - x) / (c - b) if c > b else 1.0

    if h.bentuk_kurva == "trapesium":
        # [a, b, c, d]: naik a..b, datar=1 di b..c, turun c..d, lainnya 0
        if d is None:
            raise ValueError(f"titik_d wajib ada untuk kurva trapesium ({h.nama_himpunan}).")
        if x <= a or x >= d:
            return 0.0
        if b <= x <= c:
            return 1.0
        if x < b:
            return (x - a) / (b - a)
        return (d - x) / (d - c)

    raise ValueError(f"Bentuk kurva tidak dikenal: {h.bentuk_kurva}")


def tentukan_kategori_stres(skor_sugeno: float) -> str:
    """Mapping skor defuzzifikasi Z* (0-100) menjadi kategori stres (Slide 7)."""
    if skor_sugeno <= 25.0:
        return "Normal"
    if skor_sugeno <= 50.0:
        return "Ringan"
    if skor_sugeno <= 75.0:
        return "Sedang"
    return "Berat"


def hitung_fuzzy_sugeno(
    skor_phq: float,
    durasi_tidur: float,
    skor_pss10: float,
    jam_kerja: float,
    daftar_himpunan: list[HimpunanInput],
    daftar_aturan: list[AturanInput],
) -> HasilSugeno:
    """Jalankan seluruh proses Fuzzy Sugeno Orde-0: Fuzzifikasi -> Inferensi MIN -> Defuzzifikasi."""
    nilai_input: dict[str, float] = {
        "PHQ": skor_phq,
        "TIDUR": durasi_tidur,
        "PSS10": skor_pss10,
        "JAM_KERJA": jam_kerja,
    }

    # 1. Fuzzifikasi semua himpunan
    mu_by_id: dict[int, float] = {}
    derajat_keanggotaan: dict[str, dict[str, float]] = {
        "PHQ": {},
        "TIDUR": {},
        "PSS10": {},
        "JAM_KERJA": {},
    }

    for h in daftar_himpunan:
        if h.kode_variabel not in nilai_input:
            continue
        mu = hitung_keanggotaan(nilai_input[h.kode_variabel], h)
        mu_by_id[h.id] = mu
        derajat_keanggotaan[h.kode_variabel][h.nama_himpunan] = round(mu, 4)

    # 2. Inferensi (Operator MIN) pada seluruh aturan
    total_alpha = 0.0
    total_alpha_z = 0.0
    aturan_aktif: list[AturanAktif] = []

    for rule in daftar_aturan:
        mu_phq = mu_by_id.get(rule.phq_himpunan_id, 0.0)
        mu_tidur = mu_by_id.get(rule.tidur_himpunan_id, 0.0)
        mu_pss10 = mu_by_id.get(rule.pss10_himpunan_id, 0.0)
        mu_kerja = mu_by_id.get(rule.kerja_himpunan_id, 0.0)

        alpha = min(mu_phq, mu_tidur, mu_pss10, mu_kerja)
        alpha_kali_z = alpha * rule.nilai_singleton

        total_alpha += alpha
        total_alpha_z += alpha_kali_z

        if alpha > 0.0:
            aturan_aktif.append(
                AturanAktif(
                    kode_aturan=rule.kode_aturan,
                    alpha=round(alpha, 4),
                    kategori_output=rule.kategori_output,
                    nilai_singleton=rule.nilai_singleton,
                    alpha_kali_z=round(alpha_kali_z, 4),
                )
            )

    # 3. Defuzzifikasi (Weighted Average)
    skor_sugeno = round(total_alpha_z / total_alpha, 2) if total_alpha > 0.0 else 0.0
    kategori = tentukan_kategori_stres(skor_sugeno)

    return HasilSugeno(
        skor_sugeno=skor_sugeno,
        kategori_stres=kategori,
        total_alpha=round(total_alpha, 4),
        total_alpha_z=round(total_alpha_z, 4),
        derajat_keanggotaan=derajat_keanggotaan,
        aturan_aktif=aturan_aktif,
    )