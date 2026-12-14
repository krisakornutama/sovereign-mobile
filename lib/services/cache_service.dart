import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Small on-device cache, so screens can still show the last data offline.
class CacheService {
  CacheService._();

  static final CacheService instance = CacheService._();

  static const offlineMessage = 'Offline: showing saved data';
  static const _prefix = 'cache_';

  Future<void> put(String key, Object? value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(key), jsonEncode(value));
  }

  Future<dynamic> get(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(key));
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  /// Fetches fresh data and caches it. When the fetch fails it returns the
  /// saved copy with [offlineMessage], or the error when nothing is saved.
  Future<({T? value, String? message})> refresh<T>(
    String key,
    Future<T> Function() fetch,
  ) async {
    try {
      final value = await fetch();
      await put(key, value);
      return (value: value, message: null);
    } catch (e) {
      final cached = await get(key);
      if (cached != null && cached is T) {
        return (value: cached, message: offlineMessage);
      }
      return (value: null, message: e.toString());
    }
  }

  String _key(String key) => '$_prefix$key';
}
