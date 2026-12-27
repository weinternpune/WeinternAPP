import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message, [this.status]);
  final String message;
  final int? status;
  @override
  String toString() => message;
}

/// [audience] is "student" or "mentor". The backend refuses the login if the
/// account's role does not belong to this app (role-based access).
class ApiClient {
  ApiClient({required this.baseUrl, required this.audience});
  final String baseUrl;
  final String audience;
  final _store = const FlutterSecureStorage();
  static const _tokenKey = 'token';

  Future<Map<String, String>> _headers() async {
    final t = await _store.read(key: _tokenKey);
    return {'Content-Type': 'application/json', if (t != null) 'Authorization': 'Bearer $t'};
  }

  Future<dynamic> _send(String method, String path, [Object? body]) async {
    final req = http.Request(method, Uri.parse('$baseUrl$path'))..headers.addAll(await _headers());
    if (body != null) req.body = jsonEncode(body);
    try {
      final res = await http.Response.fromStream(await req.send().timeout(const Duration(seconds: 20)));
      final data = res.body.isEmpty ? null : jsonDecode(res.body);
      if (res.statusCode >= 400) {
        throw ApiException((data is Map ? data['error'] : null) ?? 'Request failed', res.statusCode);
      }
      return data;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Cannot reach the server. Check your connection.');
    }
  }

  Future<dynamic> get(String path) => _send('GET', path);
  Future<dynamic> post(String path, [Object? body]) => _send('POST', path, body ?? {});
  Future<dynamic> patch(String path, Object body) => _send('PATCH', path, body);

  Future<Map<String, dynamic>> login(String email, String password) async {
    final r = await _send('POST', '/auth/login', {'email': email, 'password': password, 'app': audience});
    await _store.write(key: _tokenKey, value: r['token'] as String);
    return Map<String, dynamic>.from(r['user'] as Map);
  }

  Future<Map<String, dynamic>> me() async => Map<String, dynamic>.from(await get('/auth/me') as Map);
  Future<void> clearToken() => _store.delete(key: _tokenKey);
  Future<void> saveToken(String t) => _store.write(key: _tokenKey, value: t);
}
