import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';

class AuthState extends ChangeNotifier {
  AuthState(this.api);

  static const _tokenKey = 'jwt_token';

  final ApiService api;

  String? _token;
  bool _loading = true;

  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  bool get loading => _loading;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    api.setToken(_token);
    _loading = false;
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    Map<String, dynamic> body;
    try {
      body = await api.login(username, password);
    } on ApiException catch (e) {
      throw Exception('${e.message} (HTTP ${e.statusCode})');
    } catch (e) {
      throw Exception('Network error: $e');
    }
    if (body['mfa_required'] == true) {
      throw Exception('MFA account: sign in with the web dashboard');
    }
    final token = body['token'] as String? ?? '';
    if (token.isEmpty) throw Exception('Login failed: no token returned');

    _token = token;
    api.setToken(token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    api.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    notifyListeners();
  }
}
