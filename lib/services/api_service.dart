import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => '$message (HTTP $statusCode)';
}

/// REST client for the Sovereign Origin core API.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? _token;

  void setToken(String? token) => _token = token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Uri _uri(String path) => Uri.parse('${AppConfig.api}$path');

  Future<Map<String, dynamic>> login(String username, String password) async {
    final body = await _post('/auth/login', body: {
      'username': username,
      'password': password,
    });
    return body is Map<String, dynamic> ? body : const {};
  }

  Future<Map<String, dynamic>> health() async {
    final body = await get('/health');
    return body is Map<String, dynamic> ? body : const {};
  }

  Future<List<dynamic>> alerts() => _list('/automation/alerts', 'alerts');
  Future<List<dynamic>> devices() => _list('/devices', 'devices');
  Future<List<dynamic>> telemetry() => _list('/telemetry', 'data');
  Future<List<dynamic>> crisisModes() => _list('/crisis/modes', 'modes');

  Future<dynamic> get(String path) async {
    final res = await _client.get(_uri(path), headers: _headers);
    return _unwrap(res);
  }

  Future<void> activateCrisis(String mode) =>
      _post('/crisis/modes/$mode/activate');

  Future<void> toggleRelay(String deviceId, bool on) =>
      _post('/relay/$deviceId', body: {'state': on});

  /// Accepts either a plain JSON list or a wrapper such as `{alerts: [...]}`.
  Future<List<dynamic>> _list(String path, String key) async {
    final body = await get(path);
    if (body is List) return body;
    if (body is Map) {
      return (body[key] as List?) ?? (body['data'] as List?) ?? const [];
    }
    return const [];
  }

  Future<dynamic> _post(String path, {Object? body}) async {
    final res = await _client.post(
      _uri(path),
      headers: _headers,
      body: body == null ? null : jsonEncode(body),
    );
    return _unwrap(res);
  }

  /// Decodes the body and turns HTTP errors into [ApiException].
  dynamic _unwrap(http.Response res) {
    dynamic body = const <String, dynamic>{};
    if (res.body.isNotEmpty) {
      try {
        body = jsonDecode(res.body);
      } catch (_) {
        body = {'raw': res.body};
      }
    }
    if (res.statusCode >= 400) {
      final message = body is Map
          ? (body['error']?.toString() ?? 'Request failed')
          : 'Request failed';
      throw ApiException(res.statusCode, message);
    }
    return body;
  }
}
