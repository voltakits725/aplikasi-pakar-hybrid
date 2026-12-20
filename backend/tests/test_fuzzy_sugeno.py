from app.engines.fuzzy_sugeno import AturanInput, HimpunanInput, hitung_fuzzy_sugeno


def _data_himpunan_db() -> list[HimpunanInput]:
    """10 himpunan fuzzy persis sesuai tabel himpunan_fuzzy di SQL dump."""
    return [
        HimpunanInput(1, "PHQ", "Rendah", "bahu_kiri", 0, 0, 10, 15),
        HimpunanInput(2, "PHQ", "Sedang", "segitiga", 10, 15, 25, None),
        HimpunanInput(3, "PHQ", "Tinggi", "bahu_kanan", 15, 25, 30, 30),
        HimpunanInput(4, "TIDUR", "Kurang", "bahu_kiri", 0, 0, 5, 7),
        HimpunanInput(5, "TIDUR", "Cukup", "bahu_kanan", 5, 7, 12, 12),
        HimpunanInput(6, "PSS10", "Rendah", "bahu_kiri", 0, 0, 11, 16),
        HimpunanInput(7, "PSS10", "Sedang", "trapesium", 11, 16, 24, 30),
        HimpunanInput(8, "PSS10", "Tinggi", "bahu_kanan", 24, 30, 40, 40),
        HimpunanInput(9, "JAM_KERJA", "Normal", "bahu_kiri", 0, 0, 7, 9),
        HimpunanInput(10, "JAM_KERJA", "Berat", "bahu_kanan", 7, 9, 16, 16),
    ]


def _data_36_aturan_db() -> list[AturanInput]:
    """36 aturan fuzzy persis sesuai tabel aturan_fuzzy di SQL dump."""
    raw = [
        ("R1", 1, 5, 6, 9, "Normal", 15.0),
        ("R2", 1, 5, 6, 10, "Normal", 15.0),
        ("R3", 1, 5, 7, 9, "Normal", 15.0),
        ("R4", 1, 5, 7, 10, "Ringan", 40.0),
        ("R5", 1, 5, 8, 9, "Ringan", 40.0),
        ("R6", 1, 5, 8, 10, "Sedang", 65.0),
        ("R7", 1, 4, 6, 9, "Normal", 15.0),
        ("R8", 1, 4, 6, 10, "Ringan", 40.0),
        ("R9", 1, 4, 7, 9, "Ringan", 40.0),
        ("R10", 1, 4, 7, 10, "Sedang", 65.0),
        ("R11", 1, 4, 8, 9, "Sedang", 65.0),
        ("R12", 1, 4, 8, 10, "Sedang", 65.0),
        ("R13", 2, 5, 6, 9, "Normal", 15.0),
        ("R14", 2, 5, 6, 10, "Ringan", 40.0),
        ("R15", 2, 5, 7, 9, "Ringan", 40.0),
        ("R16", 2, 5, 7, 10, "Ringan", 40.0),
        ("R17", 2, 5, 8, 9, "Sedang", 65.0),
        ("R18", 2, 5, 8, 10, "Berat", 90.0),
        ("R19", 2, 4, 6, 9, "Ringan", 40.0),
        ("R20", 2, 4, 6, 10, "Sedang", 65.0),
        ("R21", 2, 4, 7, 9, "Sedang", 65.0),
        ("R22", 2, 4, 7, 10, "Sedang", 65.0),
        ("R23", 2, 4, 8, 9, "Sedang", 65.0),
        ("R24", 2, 4, 8, 10, "Berat", 90.0),
        ("R25", 3, 5, 6, 9, "Ringan", 40.0),
        ("R26", 3, 5, 6, 10, "Sedang", 65.0),
        ("R27", 3, 5, 7, 9, "Sedang", 65.0),
        ("R28", 3, 5, 7, 10, "Sedang", 65.0),
        ("R29", 3, 5, 8, 9, "Berat", 90.0),
        ("R30", 3, 5, 8, 10, "Berat", 90.0),
        ("R31", 3, 4, 6, 9, "Sedang", 65.0),
        ("R32", 3, 4, 6, 10, "Sedang", 65.0),
        ("R33", 3, 4, 7, 9, "Berat", 90.0),
        ("R34", 3, 4, 7, 10, "Berat", 90.0),
        ("R35", 3, 4, 8, 9, "Berat", 90.0),
        ("R36", 3, 4, 8, 10, "Berat", 90.0),
    ]
    return [AturanInput(*row) for row in raw]


def test_studi_kasus_budi_fuzzy_sugeno():
    hasil = hitung_fuzzy_sugeno(
        skor_phq=17.0,
        durasi_tidur=5.5,
        skor_pss10=26.0,
        jam_kerja=10.0,
        daftar_himpunan=_data_himpunan_db(),
        daftar_aturan=_data_36_aturan_db(),
    )

    # Cek derajat keanggotaan Budi
    assert hasil.derajat_keanggotaan["PHQ"] == {"Rendah": 0.0, "Sedang": 0.8, "Tinggi": 0.2}
    assert hasil.derajat_keanggotaan["TIDUR"] == {"Kurang": 0.75, "Cukup": 0.25}
    assert hasil.derajat_keanggotaan["JAM_KERJA"] == {"Normal": 0.0, "Berat": 1.0}

    # Cek 8 aturan aktif Budi
    kode_aktif = [a.kode_aturan for a in hasil.aturan_aktif]
    assert kode_aktif == ["R16", "R18", "R22", "R24", "R28", "R30", "R34", "R36"]

    # Cek hasil akhir (presisi penuh -> 172.8333 / 2.30 = 75.14)
    assert hasil.total_alpha == 2.3
    assert hasil.skor_sugeno == 75.14
    assert hasil.kategori_stres == "Berat"