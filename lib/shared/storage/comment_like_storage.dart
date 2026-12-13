import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/shared/token/token_storage.dart';

/// ❤ дар зери шарҳ. Сервер like-и шарҳро надорад, бинобар ин ман кадом шарҳҳоро
/// like кардам — дар дастгоҳ нигоҳ дошта мешавад (барои ҳар корбар алоҳида).
class CommentLikeStorage {
  CommentLikeStorage._();

  static const int _limit = 1000;
  static Set<int>? _cache;

  static String get _key => 'comment_likes.${TokenStorage.userId}';

  static Future<Set<int>> load() async {
    final cached = _cache;
    if (cached != null) return cached;
    try {
      final prefs = await SharedPreferences.getInstance();
      return _cache = {
        for (final s in prefs.getStringList(_key) ?? const <String>[])
          ?int.tryParse(s),
      };
    } catch (_) {
      return _cache = {};
    }
  }

  static bool has(int commentId) => _cache?.contains(commentId) ?? false;

  /// Ҳолати нав: `true` — like шуд.
  static Future<bool> toggle(int commentId) async {
    final set = await load();
    final liked = set.add(commentId);
    if (!liked) set.remove(commentId);
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = set.map((e) => '$e').toList();
      final start = list.length > _limit ? list.length - _limit : 0;
      await prefs.setStringList(_key, list.sublist(start));
    } catch (_) {
      // Нигоҳ дошта нашуд — дар ҳамин сессия кор мекунад.
    }
    return liked;
  }

  /// Барои тестҳо.
  static void resetForTest() => _cache = null;
}
