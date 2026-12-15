import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'access_token';
  static const _requestTimeout = Duration(seconds: 15);
  static const _sessionTimeout = Duration(seconds: 8);

  static String _sha256(String input) =>
      sha256.convert(utf8.encode(input)).toString();

  // ── Appelé par login_screen.dart ───────────────────────────────
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final client = await createApiClient();
    try {
      final resp = await client
          .post(
            Uri.parse('$apiBaseUrl/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'password': _sha256(password),
            }),
          )
          .timeout(_requestTimeout);
      if (resp.statusCode != 200) {
        throw Exception('Identifiants incorrects');
      }
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      await _storage.write(key: _tokenKey, value: data['access_token']);
      return data;
    } finally {
      client.close();
    }
  }

  // ── Appelé par register_screen.dart ────────────────────────────
  static Future<Map<String, dynamic>> register({
    required String username,
    required String password,
  }) async {
    final client = await createApiClient();
    try {
      final resp = await client
          .post(
            Uri.parse('$apiBaseUrl/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'password': _sha256(password),
            }),
          )
          .timeout(_requestTimeout);
      if (resp.statusCode == 409) {
        throw Exception('Nom d’utilisateur déjà utilisé');
      }
      if (resp.statusCode != 201) {
        throw Exception('Inscription impossible (${resp.statusCode})');
      }
      return jsonDecode(resp.body) as Map<String, dynamic>;
    } finally {
      client.close();
    }
  }

  // ── Appelé par home_screen.dart et login_screen.dart ───────────
  static Future<Map<String, dynamic>?> validateSession() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.isEmpty) return null;

    final client = await createApiClient();
    try {
      final resp = await client
          .get(
            Uri.parse('$apiBaseUrl/auth/me'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(_sessionTimeout);
      if (resp.statusCode == 200) {
        return jsonDecode(resp.body) as Map<String, dynamic>;
      }
      if (resp.statusCode == 401) {
        await _storage.delete(key: _tokenKey);
        return null;
      }
      return null;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  // ── Appelé par home_screen.dart ────────────────────────────────
  static Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  // ── Appelé par home_screen.dart ────────────────────────────────
  static Future<void> logout() async {
    final token = await _storage.read(key: _tokenKey);
    if (token != null && token.isNotEmpty) {
      final client = await createApiClient();
      try {
        await client
            .post(
              Uri.parse('$apiBaseUrl/auth/logout'),
              headers: {'Authorization': 'Bearer $token'},
            )
            .timeout(_sessionTimeout);
      } catch (_) {
        // ignore les erreurs réseau au logout
      } finally {
        client.close();
      }
    }
    await _storage.delete(key: _tokenKey);
  }
}