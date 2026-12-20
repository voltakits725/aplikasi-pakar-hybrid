import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Error khusus dari API supaya pesan dari FastAPI gampang ditampilkan di SnackBar.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

/// Pusat koneksi HTTP dan penyimpanan sesi login (JWT token + data user).
class ApiService {
  // URL ngrok (untuk APK release & akses dari internet)
  // Kalau mau test lokal Chrome/Windows, ganti jadi: http://127.0.0.1:8000
  static const String baseUrl =
      'https://unsliced-sandbag-qualify.ngrok-free.dev';

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';
  static const Duration _timeout = Duration(seconds: 15);

  // ===========================================================================
  // 1. Kelola Sesi Login (Simpan / Baca / Hapus Token JWT & Profil User)
  // ===========================================================================
  static Future<void> saveSession(
    String token,
    Map<String, dynamic> user,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user));
  }

  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<Map<String, dynamic>?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  // ===========================================================================
  // 2. Helper Request HTTP (GET, POST, PUT, PATCH, DELETE)
  // ===========================================================================
  static Future<Map<String, String>> _buildHeaders({
    required bool withAuth,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };

    if (withAuth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  static Uri _buildUri(String path, [Map<String, String>? queryParams]) {
    final uri = Uri.parse('$baseUrl$path');
    if (queryParams == null || queryParams.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParams);
  }

  static Future<dynamic> get(
    String path, {
    Map<String, String>? queryParams,
    bool withAuth = true,
  }) async {
    return _sendRequest(() async {
      final headers = await _buildHeaders(withAuth: withAuth);
      return http
          .get(_buildUri(path, queryParams), headers: headers)
          .timeout(_timeout);
    });
  }

  static Future<dynamic> post(
    String path,
    Map<String, dynamic> body, {
    bool withAuth = true,
  }) async {
    return _sendRequest(() async {
      final headers = await _buildHeaders(withAuth: withAuth);
      return http
          .post(_buildUri(path), headers: headers, body: jsonEncode(body))
          .timeout(_timeout);
    });
  }

  static Future<dynamic> put(
    String path,
    Map<String, dynamic> body, {
    bool withAuth = true,
  }) async {
    return _sendRequest(() async {
      final headers = await _buildHeaders(withAuth: withAuth);
      return http
          .put(_buildUri(path), headers: headers, body: jsonEncode(body))
          .timeout(_timeout);
    });
  }

  static Future<dynamic> patch(
    String path,
    Map<String, dynamic> body, {
    bool withAuth = true,
  }) async {
    return _sendRequest(() async {
      final headers = await _buildHeaders(withAuth: withAuth);
      return http
          .patch(_buildUri(path), headers: headers, body: jsonEncode(body))
          .timeout(_timeout);
    });
  }

  static Future<dynamic> delete(
    String path, {
    bool withAuth = true,
  }) async {
    return _sendRequest(() async {
      final headers = await _buildHeaders(withAuth: withAuth);
      return http.delete(_buildUri(path), headers: headers).timeout(_timeout);
    });
  }

  // ===========================================================================
  // 3. Olah Response & Tangkap Error Jaringan / FastAPI
  // ===========================================================================
  static Future<dynamic> _sendRequest(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      final response = await requestFn();
      return _handleResponse(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        408,
        'Koneksi ke server terlalu lama. Coba lagi.',
      );
    } catch (_) {
      throw ApiException(
        0,
        'Tidak dapat terhubung ke server. Pastikan backend FastAPI sudah berjalan.',
      );
    }
  }

  static dynamic _handleResponse(http.Response response) {
    final bodyText = utf8.decode(response.bodyBytes);
    dynamic decoded;
    if (bodyText.isNotEmpty) {
      try {
        decoded = jsonDecode(bodyText);
      } catch (_) {
        decoded = bodyText;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    // Ambil pesan error dari field "detail" bawaan FastAPI
    String message = 'Terjadi kesalahan (kode ${response.statusCode}).';
    if (decoded is Map && decoded['detail'] != null) {
      final detail = decoded['detail'];
      if (detail is String) {
        message = detail;
      } else if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] != null) {
          message = first['msg'].toString();
        }
      }
    }

    throw ApiException(response.statusCode, message);
  }
}
