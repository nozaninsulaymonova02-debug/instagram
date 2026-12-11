import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Нигоҳ доштани JWT token. Пас аз login — [save], барои logout — [clear].
class TokenStorage {
  TokenStorage._();

  static const String _key = 'auth_token';
  static const String _accountsKey = 'auth_accounts';
  static String? _token;

  /// Ҳамаи аккаунтҳое, ки дар ин телефон ворид шудаанд (token-ҳо).
  static List<String> _accounts = [];

  static String? get token => _token;

  static bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  /// Аккаунтҳои воридшуда: (userId, userName, token). Ҳозира — аввал.
  static List<({String userId, String userName, String token})> get accounts {
    final list = [
      for (final t in _accounts)
        (
          userId: _claimOf(t, _idKeys),
          userName: _claimOf(t, _nameKeys),
          token: t,
        ),
    ];
    list.sort(
      (a, b) => (b.token == _token ? 1 : 0) - (a.token == _token ? 1 : 0),
    );
    return list;
  }

  /// Дар `main()` пеш аз `runApp` даъват мешавад.
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_key);
    _accounts = prefs.getStringList(_accountsKey) ?? [];
    final t = _token;
    if (t != null && t.isNotEmpty && !_accounts.contains(t)) {
      _accounts.add(t);
    }
    // Token-ҳои мӯҳлаташон гузашта — сервер ба онҳо 401 медиҳад. Онҳоро хориҷ
    // мекунем, то барнома бо token-и кӯҳна «часпида» намонад.
    final before = _accounts.length;
    _accounts.removeWhere(isExpiredToken);
    if (_token != null && !_accounts.contains(_token)) {
      _token = _accounts.isEmpty ? null : _accounts.last;
    }
    if (_accounts.length != before) await _persist();
  }

  /// `true` — мӯҳлати token (`exp` дар JWT) гузаштааст.
  static bool isExpiredToken(String token) {
    final exp = _claimsOf(token)['exp'];
    final seconds = exp is num ? exp.toInt() : int.tryParse('$exp');
    if (seconds == null) return false;
    final expiry = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
    return DateTime.now().isAfter(expiry);
  }

  /// Пас аз login: аккаунт ҳозира мешавад ва ба рӯйхат илова мешавад.
  /// Агар ҳамин корбар аллакай бошад — token-и кӯҳнааш иваз мешавад
  /// (як аккаунт ду бор дар рӯйхат намеояд).
  static Future<void> save(String token) async {
    final id = _claimOf(token, _idKeys);
    _accounts
      ..removeWhere(
        (t) => t == token || (id.isNotEmpty && _claimOf(t, _idKeys) == id),
      )
      ..add(token);
    _token = token;
    await _persist();
  }

  /// Гузариш ба аккаунти дигари воридшуда.
  static Future<void> switchTo(String token) async {
    if (!_accounts.contains(token)) return;
    _token = token;
    await _persist();
  }

  /// Logout: аккаунти ҳозира аз рӯйхат хориҷ мешавад. Агар аккаунти дигар
  /// монда бошад, ба он мегузарем ва `true` бармегардад.
  static Future<bool> clear() async {
    _accounts.remove(_token);
    _token = _accounts.isEmpty ? null : _accounts.last;
    await _persist();
    return _token != null;
  }

  static Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final t = _token;
    if (t == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, t);
    }
    await prefs.setStringList(_accountsKey, _accounts);
  }

  /// Маълумоти дохили token (payload). Барои дидан: jwt.io.
  static Map<String, dynamic> get claims => _claimsOf(_token);

  static Map<String, dynamic> _claimsOf(String? token) {
    final parts = (token ?? '').split('.');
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
  static String get userId => _claimOf(_token, _idKeys);

  static String get userName => _claimOf(_token, _nameKeys);

  static const _idKeys = [
    'sid',
    'nameid',
    'sub',
    'userId',
    'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier',
  ];

  static const _nameKeys = [
    'name',
    'unique_name',
    'userName',
    'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name',
  ];

  static String _claimOf(String? token, List<String> keys) {
    final map = _claimsOf(token);
    for (final key in keys) {
      final value = map[key];
      if (value != null && value.toString().isNotEmpty) return value.toString();
    }
    return '';
  }
}
