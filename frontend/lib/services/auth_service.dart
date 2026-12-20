import 'api_service.dart';

/// Service khusus fitur Auth: login, register, cek sesi (/me), dan logout.
class AuthService {
  /// Login ke POST /api/v1/auth/login, lalu simpan token JWT & data user.
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final data = await ApiService.post(
      '/api/v1/auth/login',
      {
        'email': email.trim(),
        'password': password,
      },
      withAuth: false,
    );

    final token = data['access_token'] as String;
    final user = Map<String, dynamic>.from(data['user'] as Map);

    await ApiService.saveSession(token, user);
    return user;
  }

  /// Daftar akun baru ke POST /api/v1/auth/register, lalu langsung login otomatis.
  static Future<Map<String, dynamic>> register({
    required String nama,
    required String email,
    required String password,
    String? jabatan,
    String? divisi,
  }) async {
    await ApiService.post(
      '/api/v1/auth/register',
      {
        'nama': nama.trim(),
        'email': email.trim(),
        'password': password,
        'jabatan': jabatan,
        'divisi': divisi,
      },
      withAuth: false,
    );

    // Setelah berhasil daftar, langsung login agar dapat token JWT
    return login(email: email, password: password);
  }

  /// Cek apakah masih ada token yang valid lewat GET /api/v1/auth/me.
  /// Mengembalikan null jika belum login atau token sudah kedaluwarsa.
  static Future<Map<String, dynamic>?> checkSession() async {
    final token = await ApiService.getToken();
    if (token == null || token.isEmpty) return null;

    try {
      final data = await ApiService.get('/api/v1/auth/me');
      final user = Map<String, dynamic>.from(data as Map);
      await ApiService.saveUser(user);
      return user;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await ApiService.clearSession();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Hapus token & sesi user dari penyimpanan lokal.
  static Future<void> logout() async {
    await ApiService.clearSession();
  }
}
