import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Story-ҳое, ки ман like кардам. Сервер дар ҷавоби story намегӯяд, ки ман
/// like кардаам ё не (танҳо шумора) — бинобар ин дар дастгоҳ нигоҳ медорем,
/// то ❤ баъд аз бозгашт ҳам сурх монад. Барои ҳар корбар алоҳида.
class StoryLikeStorage {
  StoryLikeStorage._();

  static String get _key => 'story_likes.${TokenStorage.userId}';

  /// Хотира дастрас набошад — рӯйхати холӣ (story бе он ҳам кор мекунад).
  static Future<Set<int>> ids() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_key);
      return {for (final s in list ?? const <String>[]) ?int.tryParse(s)};
    } catch (_) {
      return {};
    }
  }

  static Future<void> save(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, [for (final id in ids) '$id']);
  }
}
