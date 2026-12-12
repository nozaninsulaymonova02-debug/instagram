import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Постҳо ва reel-ҳое, ки ман like кардам. Сервер дар ҷавоби лента ва reels
/// на ҳамеша мегӯяд, ки ман like кардаам — бинобар ин дар дастгоҳ ҳам нигоҳ
/// медорем, то ❤ баъд аз бозгашт сурх монад. Барои ҳар корбар алоҳида.
/// Home ва Reels як хел постҳоро нишон медиҳанд, бинобар ин рӯйхат умумӣ аст.
class LikeStorage {
  LikeStorage._();

  static const int _limit = 1000;

  static String get _key => 'post_likes.${TokenStorage.userId}';

  /// Хотира дастрас набошад — рӯйхати холӣ (бе он ҳам кор мекунад).
  static Future<Set<int>> ids() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_key);
      return {for (final s in list ?? const <String>[]) ?int.tryParse(s)};
    } catch (_) {
      return {};
    }
  }

  static Future<void> set(int postId, bool liked) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = [...?prefs.getStringList(_key)]..remove('$postId');
      if (liked) list.add('$postId');
      final start = list.length > _limit ? list.length - _limit : 0;
      await prefs.setStringList(_key, list.sublist(start));
    } catch (_) {
      // Нигоҳ дошта нашуд — like дар сервер ҳаст, танҳо ❤ баъд хокистарӣ мешавад.
    }
  }
}
