import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Like-и шарҳҳо. Сервер барои ин endpoint надорад, бинобар ин дар дастгоҳ
/// нигоҳ дошта мешаванд — барои ҳар корбар алоҳида.
class CommentLikeStorage {
  String get _key => 'reels.commentLikes.${TokenStorage.userId}';

  Future<Set<int>> likedIds() async {
    final list = (await SharedPreferences.getInstance()).getStringList(_key);
    return {for (final s in list ?? const <String>[]) ?int.tryParse(s)};
  }

  Future<void> setLiked(int commentId, bool liked) async {
    final ids = await likedIds();
    liked ? ids.add(commentId) : ids.remove(commentId);
    await (await SharedPreferences.getInstance()).setStringList(_key, [
      for (final id in ids) '$id',
    ]);
  }
}
