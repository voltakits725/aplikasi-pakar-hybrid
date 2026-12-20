from app.engines.certainty_factor import GejalaCFInput, hitung_certainty_factor


def test_studi_kasus_budi_certainty_factor():
    gejala_budi = [
        GejalaCFInput(1, "G1", "Beban Tugas & Deadline", "Tugas berlebihan", 1.0, 0.8),
        GejalaCFInput(2, "G2", "Beban Tugas & Deadline", "Dikejar waktu", 1.0, 0.6),
        GejalaCFInput(3, "G3", "Komunikasi & Arahan Atasan", "Atasan tdk beritahu tugas", 0.8, 0.2),
        GejalaCFInput(4, "G4", "Komunikasi & Arahan Atasan", "Umpan balik tdk sesuai", 0.8, 0.4),
        GejalaCFInput(5, "G5", "Lingkungan & Jadwal Kerja", "Tugas tidak terjadwal", 0.8, 0.4),
        GejalaCFInput(6, "G6", "Lingkungan & Jadwal Kerja", "Lingkungan bnyk gangguan", 0.8, 0.0),
    ]

    hasil = hitung_certainty_factor(gejala_budi)

    # Cek CF per gejala tunggal
    cf_gejala_list = [g.cf_gejala for g in hasil.rincian_gejala]
    assert cf_gejala_list == [0.8, 0.6, 0.16, 0.32, 0.32, 0.0]

    # Cek CF per kategori pemicu (%)
    assert hasil.detail_cf_kategori == {
        "Beban Tugas & Deadline": 92.0,
        "Komunikasi & Arahan Atasan": 42.88,
        "Lingkungan & Jadwal Kerja": 32.0,
    }

    # Cek pemicu dominan & CF total gabungan (rumus eksak -> 96.89%)
    assert hasil.pemicu_dominan == "Beban Tugas & Deadline"
    assert hasil.cf_pemicu_dominan == 92.0
    assert hasil.cf_total == 96.89


def test_semua_gejala_nol():
    gejala_nol = [
        GejalaCFInput(1, "G1", "Beban Tugas & Deadline", "Tugas berlebihan", 1.0, 0.0),
        GejalaCFInput(2, "G2", "Beban Tugas & Deadline", "Dikejar waktu", 1.0, 0.0),
    ]

    hasil = hitung_certainty_factor(gejala_nol)

    assert hasil.cf_total == 0.0
    assert hasil.pemicu_dominan == "Tidak Ada Pemicu Dominan"
    assert hasil.cf_pemicu_dominan == 0.0