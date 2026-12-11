import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Нигоҳ доштани JWT token. Пас аз login — [save], барои logout — [clear].
class TokenStorage {
  TokenStorage._();

  static const String _key = 'auth_token';
  static String? _token;

  static String? get token => _token;

  static bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  /// Дар `main()` пеш аз `runApp` даъват мешавад.
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_key);
  }

  static Future<void> save(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, token);
  }

  static Future<void> clear() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  /// Маълумоти дохили token (payload). Барои дидан: jwt.io.
  static Map<String, dynamic> get claims {
    final parts = (_token ?? '').split('.');
    if (parts.length != 3) return const {};
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final decoded = jsonDecode(payload);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }

  /// Id-и корбари ҳозира (барои `UserId`, `get-user-stories/{userId}` ва ғ.).
  static String get userId => _claim(const [
    'sid',
    'nameid',
    'sub',
    'userId',
    'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier',
  ]);

  static String get userName => _claim(const [
    'name',
    'unique_name',
    'userName',
    'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name',
  ]);

  static String _claim(List<String> keys) {
    final map = claims;
    for (final key in keys) {
      final value = map[key];
      if (value != null && value.toString().isNotEmpty) return value.toString();
    }
    return '';
  }
}
