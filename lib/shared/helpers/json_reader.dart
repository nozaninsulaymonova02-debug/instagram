/// Хондани бехатари JSON. Номи майдонҳо дар сервер гоҳ фарқ мекунанд
/// (`id` / `postId`), бинобар ин якчанд калидро ба навбат месанҷем.
class JsonReader {
  JsonReader._();

  /// Рӯйхат аз `data`. Ҳам `[...]` ва ҳам `{ "data": [...] }` (paged)-ро мефаҳмад.
  static List<Map<String, dynamic>> list(dynamic data) {
    final value = data is Map && data['data'] is List ? data['data'] : data;
    if (value is! List) return const [];
    return value.whereType<Map<String, dynamic>>().toList();
  }

  static Map<String, dynamic> map(dynamic data) =>
      data is Map<String, dynamic> ? data : const {};

  /// Аввалин калиди ПУР (холӣ, `null` ва "null" гузаронида мешаванд).
  /// Калидҳо бо баландӣ/пастии ҳарф ҳам меёбанд (`UserImage` = `userImage`).
  static String string(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final text = _text(json[key]);
      if (text.isNotEmpty) return text;
    }
    final lower = {for (final e in json.entries) e.key.toLowerCase(): e.value};
    for (final key in keys) {
      final text = _text(lower[key.toLowerCase()]);
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  static String _text(dynamic value) {
    if (value == null || value is Map || value is List) return '';
    final text = value.toString().trim();
    return text == 'null' || text == 'string' ? '' : text;
  }

  /// Расми профили корбар. Аввал калидҳои [keys], баъд ҳар калиди «корбарӣ»
  /// (`userPhoto`, `ownerImage`, `profileAvatar`...) ва дар охир объекти
  /// дохилӣ (`user: {...}`). Сервер дар ҳар endpoint номи дигар медиҳад.
  static String avatar(
    Map<String, dynamic> json, [
    List<String> keys = const [],
  ]) {
    const known = [
      'userImage',
      'userAvatar',
      'userPhoto',
      'avatar',
      'profileImage',
      'profilePhoto',
      'photo',
      'userProfileImage',
      'userImg',
      'imageUrl',
    ];
    final direct = string(json, [...keys, ...known]);
    if (direct.isNotEmpty) return direct;
    final looksLikeAvatar = RegExp(
      r'(user|owner|author|profile|sender|send|receive|from).*(image|photo|avatar|picture|img)',
      caseSensitive: false,
    );
    for (final e in json.entries) {
      if (looksLikeAvatar.hasMatch(e.key)) {
        final text = _text(e.value);
        if (text.isNotEmpty) return text;
      }
    }
    for (final e in json.entries) {
      final v = e.value;
      if (v is Map<String, dynamic> &&
          RegExp(
            r'user|owner|author|profile',
            caseSensitive: false,
          ).hasMatch(e.key)) {
        final nested = avatar(v, keys);
        if (nested.isNotEmpty) return nested;
      }
    }
    return '';
  }

  static int integer(Map<String, dynamic> json, List<String> keys) {
    final value = _first(json, keys);
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is List) return value.length;
    return int.tryParse('${value ?? ''}') ?? 0;
  }

  static bool boolean(Map<String, dynamic> json, List<String> keys) {
    final value = _first(json, keys);
    if (value is bool) return value;
    if (value is num) return value != 0;
    return '$value'.toLowerCase() == 'true';
  }

  static DateTime? date(Map<String, dynamic> json, List<String> keys) =>
      DateTime.tryParse(string(json, keys));

  /// Рӯйхати сатрҳо, масалан номи расмҳо: `["a.jpg"]` ё `[{"fileName": "a.jpg"}]`.
  static List<String> strings(Map<String, dynamic> json, List<String> keys) {
    final value = _first(json, keys);
    if (value is String) return [value];
    if (value is! List) return const [];
    return value
        .map(
          (item) => item is Map<String, dynamic>
              ? string(item, const [
                  'fileName',
                  'images',
                  'image',
                  'path',
                  'name',
                ])
              : '$item',
        )
        .where((s) => s.isNotEmpty)
        .toList();
  }

  static dynamic _first(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      if (json[key] != null) return json[key];
    }
    return null;
  }
}
