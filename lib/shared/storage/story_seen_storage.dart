import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Story-ҳое, ки ман дидам. Сервер намегӯяд, ки ман кадомашро дидаам —
/// бинобар ин дар дастгоҳ нигоҳ медорем, то баъд аз restart ҳам доира
/// хокистарӣ монад. Аз рӯи ҳар story: одам story-и нав гузорад — доираи ӯ
/// боз ранга мешавад (мисли Instagram). Барои ҳар аккаунт алоҳида.
class StorySeenStorage {
  StorySeenStorage._();

  static String get _key => 'story_seen.${TokenStorage.userId}';

  /// Ҳаддакс ҳамин қадар id (кӯҳнаҳо пок мешаванд).
  static const int _limit = 500;

  static Future<Set<int>> ids() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_key);
      return {for (final s in list ?? const <String>[]) ?int.tryParse(s)};
    } catch (_) {
      return {};
    }
  }

  static Future<void> add(int storyId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_key) ?? <String>[];
      final id = '$storyId';
      if (list.contains(id)) return;
      list.add(id);
      if (list.length > _limit) list.removeRange(0, list.length - _limit);
      await prefs.setStringList(_key, list);
    } catch (_) {
      // Нигоҳ дошта нашуд — танҳо доира ранга мемонад.
    }
  }
}
