import 'api_service.dart';

/// Service khusus seluruh endpoint Admin (/api/v1/admin/*).
class AdminService {
  /// Ambil statistik dashboard HRD dari GET /api/v1/admin/dashboard.
  static Future<Map<String, dynamic>> getDashboard() async {
    final data = await ApiService.get('/api/v1/admin/dashboard');
    return Map<String, dynamic>.from(data as Map);
  }

  /// Ambil daftar user berdasarkan role ('karyawan' atau 'admin').
  static Future<List<Map<String, dynamic>>> getUsersByRole(String role) async {
    final data = await ApiService.get(
      '/api/v1/admin/karyawan',
      queryParams: {'role': role},
    );
    return (data as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  /// Ambil seluruh user (gabungan karyawan + admin), urut abjad nama.
  static Future<List<Map<String, dynamic>>> getAllUsers() async {
    final karyawan = await getUsersByRole('karyawan');
    final admins = await getUsersByRole('admin');
    final semua = [...karyawan, ...admins];
    semua.sort(
      (a, b) => (a['nama'] as String)
          .toLowerCase()
          .compareTo((b['nama'] as String).toLowerCase()),
    );
    return semua;
  }

  /// Admin tambah akun baru lewat POST /api/v1/admin/users.
  static Future<Map<String, dynamic>> createUser({
    required String nama,
    required String email,
    required String password,
    String? jabatan,
    String? divisi,
    required String role,
  }) async {
    final data = await ApiService.post('/api/v1/admin/users', {
      'nama': nama.trim(),
      'email': email.trim(),
      'password': password,
      'jabatan': (jabatan != null && jabatan.trim().isNotEmpty)
          ? jabatan.trim()
          : null,
      'divisi': (divisi != null && divisi.trim().isNotEmpty)
          ? divisi.trim()
          : null,
      'role': role,
    });
    return Map<String, dynamic>.from(data as Map);
  }

  /// Admin edit user atau reset password lewat PATCH /api/v1/admin/users/{id}.
  static Future<Map<String, dynamic>> updateUser(
    int userId,
    Map<String, dynamic> body,
  ) async {
    final data = await ApiService.patch('/api/v1/admin/users/$userId', body);
    return Map<String, dynamic>.from(data as Map);
  }

  /// Admin hapus user lewat DELETE /api/v1/admin/users/{id}.
  static Future<void> deleteUser(int userId) async {
    await ApiService.delete('/api/v1/admin/users/$userId');
  }

  /// Ambil seluruh riwayat skrining karyawan lewat GET /api/v1/admin/riwayat.
  static Future<List<Map<String, dynamic>>> getRiwayat({
    String? kategoriStres,
    String? search,
  }) async {
    final params = <String, String>{};
    if (kategoriStres != null &&
        kategoriStres.isNotEmpty &&
        kategoriStres != 'Semua') {
      params['kategori_stres'] = kategoriStres;
    }
    if (search != null && search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }

    final data = await ApiService.get(
      '/api/v1/admin/riwayat',
      queryParams: params.isEmpty ? null : params,
    );
    return (data as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  /// Ambil detail 1 riwayat beserta 26 rincian jawaban lewat GET /api/v1/admin/riwayat/{id}.
  static Future<Map<String, dynamic>> getDetailRiwayat(int skriningId) async {
    final data = await ApiService.get('/api/v1/admin/riwayat/$skriningId');
    return Map<String, dynamic>.from(data as Map);
  }

  /// Hapus 1 riwayat skrining lewat DELETE /api/v1/admin/riwayat/{id}.
  static Future<void> deleteRiwayat(int skriningId) async {
    await ApiService.delete('/api/v1/admin/riwayat/$skriningId');
  }
}
