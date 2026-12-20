import 'api_service.dart';

/// Service untuk seluruh fitur skrining karyawan (form, submit hybrid, & riwayat).
class SkriningService {
  static const List<String> _namaBulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Ambil semua soal PHQ, PSS-10, gejala CF, dan rentang input dari backend.
  static Future<Map<String, dynamic>> getFormSkrining() async {
    final data = await ApiService.get('/api/v1/karyawan/skrining/form');
    return Map<String, dynamic>.from(data as Map);
  }

  /// Kirim jawaban ke POST /api/v1/karyawan/skrining untuk dihitung Fuzzy Sugeno + CF.
  static Future<Map<String, dynamic>> submitSkrining({
    required double durasiTidur,
    required double jamKerja,
    required List<Map<String, dynamic>> jawabanKuesioner,
    required List<Map<String, dynamic>> jawabanCf,
  }) async {
    final data = await ApiService.post('/api/v1/karyawan/skrining', {
      'durasi_tidur': durasiTidur,
      'jam_kerja': jamKerja,
      'jawaban_kuesioner': jawabanKuesioner,
      'jawaban_cf': jawabanCf,
    });
    return Map<String, dynamic>.from(data as Map);
  }

  /// Ambil daftar riwayat skrining milik user yang sedang login.
  static Future<List<Map<String, dynamic>>> getRiwayatSaya() async {
    final data = await ApiService.get('/api/v1/karyawan/skrining/riwayat');
    return (data as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  /// Ambil detail 1 riwayat beserta rincian jawabannya.
  static Future<Map<String, dynamic>> getDetailRiwayat(int skriningId) async {
    final data = await ApiService.get(
      '/api/v1/karyawan/skrining/riwayat/$skriningId',
    );
    return Map<String, dynamic>.from(data as Map);
  }

  /// Konversi aman detail_cf_kategori dari JSON (int/double) menjadi Map
  static Map<String, double> parseDetailCf(dynamic raw) {
    if (raw is! Map) return {};
    final hasil = <String, double>{};
    raw.forEach((key, value) {
      if (value is num) {
        hasil[key.toString()] = value.toDouble();
      }
    });
    return hasil;
  }

  /// Ubah ISO date "2026-12-19T13:48:46" menjadi "19 Des 2026".
  static String formatTanggal(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '-';
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return isoDate;
    final tgl = dt.day.toString().padLeft(2, '0');
    final bln = _namaBulan[dt.month - 1];
    return '$tgl $bln ${dt.year}';
  }

  /// Ubah ISO date "2026-12-19T13:48:46" menjadi "13:48".
  static String formatWaktu(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '-';
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return '-';
    final jam = dt.hour.toString().padLeft(2, '0');
    final menit = dt.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }
}
