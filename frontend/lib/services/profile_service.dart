import 'api_service.dart';

/// Service untuk membaca/mengedit profil user yang login & ganti password.
class ProfileService {
  /// Ambil profil terbaru dari GET /api/v1/auth/me dan perbarui cache lokal.
  static Future<Map<String, dynamic>> getProfile() async {
    final data = await ApiService.get('/api/v1/auth/me');
    final user = Map<String, dynamic>.from(data as Map);
    await ApiService.saveUser(user);
    return user;
  }

  /// Update nama, jabatan, dan divisi ke PATCH /api/v1/karyawan/profile.
  static Future<Map<String, dynamic>> updateProfile({
    required String nama,
    String? jabatan,
    String? divisi,
  }) async {
    final data = await ApiService.patch('/api/v1/karyawan/profile', {
      'nama': nama.trim(),
      'jabatan': jabatan?.trim() ?? '',
      'divisi': divisi?.trim() ?? '',
    });
    final user = Map<String, dynamic>.from(data as Map);
    await ApiService.saveUser(user);
    return user;
  }

  /// Ganti password sendiri ke PUT /api/v1/karyawan/profile/password.
  static Future<void> changePassword({
    required String passwordLama,
    required String passwordBaru,
  }) async {
    await ApiService.put('/api/v1/karyawan/profile/password', {
      'password_lama': passwordLama,
      'password_baru': passwordBaru,
    });
  }

  /// Ambil 2 huruf inisial dari nama lengkap (misal "Budi Santoso" -> "BS").
  static String getInitials(String nama) {
    final parts = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final first = parts.first;
      return first.length >= 2
          ? first.substring(0, 2).toUpperCase()
          : first.toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
