import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Як repost: id-и пост ва файлҳояш (барои grid-и профил).
class RepostEntry {
  const RepostEntry({required this.postId, required this.files});

  final int postId;
  final List<String> files;

  Map<String, dynamic> toJson() => {'postId': postId, 'files': files};

  factory RepostEntry.fromJson(Map<String, dynamic> json) => RepostEntry(
    postId: (json['postId'] as num?)?.toInt() ?? 0,
    files: [for (final f in (json['files'] as List? ?? const [])) '$f'],
  );
}

/// Repost-ҳо. Сервер барои repost endpoint надорад, бинобар ин дар
/// дастгоҳ нигоҳ дошта мешаванд — барои ҳар корбар алоҳида.
/// Reels менависад, Profile (таби 🔁) мехонад.
class RepostStorage {
  RepostStorage._();

  static String get _key => 'reposts.${TokenStorage.userId}';

  /// Навтарин аввал.
  static Future<List<RepostEntry>> all() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null || raw.isEmpty) return [];
      return [
        for (final j in jsonDecode(raw) as List)
          RepostEntry.fromJson(Map<String, dynamic>.from(j as Map)),
      ];
    } catch (_) {
      return [];
    }
  }

  static Future<Set<int>> ids() async => {
    for (final e in await all()) e.postId,
  };

  /// Ҳар пост танҳо як бор.
  static Future<void> add(RepostEntry entry) async {
    final list = (await all()).where((e) => e.postId != entry.postId).toList();
    await _save([entry, ...list]);
  }

  static Future<void> remove(int postId) async =>
      _save((await all()).where((e) => e.postId != postId).toList());

  static Future<void> _save(List<RepostEntry> list) async =>
      (await SharedPreferences.getInstance()).setString(
        _key,
        jsonEncode([for (final e in list) e.toJson()]),
      );
}
