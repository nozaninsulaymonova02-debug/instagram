import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/api/api_exception.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/helpers/story_age.dart';

class ReelsService {
  final ApiClient _api = ApiClient.instance;

  /// GET /Post/get-reels
  Future<List<ReelModel>> getReels({int page = 1, int pageSize = 10}) async {
    final data = await _api.get(
      '/Post/get-reels',
      query: {'PageNumber': page, 'PageSize': pageSize},
    );
    return JsonReader.list(data).map(ReelModel.fromJson).toList();
  }

  /// GET /Post/get-post-by-id?id= — як пост (вақте аз Home кушода мешавад).
  Future<ReelModel> getPost(int id) async => ReelModel.fromJson(
    JsonReader.map(await _api.get('/Post/get-post-by-id', query: {'id': id})),
  );

  /// POST /Post/add-post — form-data: Content + видео дар майдони `Images`.
  /// Пости видеоӣ дар /Post/get-reels ҳамчун reel меояд.
  /// Видео калон аст — 20 сонияи оддӣ кам аст, бинобар ин то 5 дақиқа интизор.
  Future<void> addReel({required ApiFile video, String? content}) =>
      _api.multipart(
        'POST',
        '/Post/add-post',
        fields: {'Content': content},
        files: [video],
        timeout: const Duration(minutes: 5),
      );

  /// GET /Story/get-stories — кӣ story-и зинда дорад: userId → id-ҳои story.
  /// Ҷавоб ду шакл дорад: аз рӯи корбар (`stories: [...]`) ё рӯйхати ҳамвор.
  Future<Map<String, Set<int>>> getStoryRings() async {
    final rings = <String, Set<int>>{};
    void add(Map<String, dynamic> story, String fallbackUser) {
      final user = JsonReader.string(story, const ['userId']);
      final id = JsonReader.integer(story, const ['id', 'storyId']);
      final created = JsonReader.date(story, const ['createAt', 'createdAt']);
      if (!isStoryActive(created)) return;
      (rings[user.isNotEmpty ? user : fallbackUser] ??= {}).add(id);
    }

    for (final item in JsonReader.list(await _api.get('/Story/get-stories'))) {
      if (item['stories'] is List) {
        final user = JsonReader.string(item, const ['userId', 'id']);
        for (final s in JsonReader.list(item['stories'])) {
          add(s, user);
        }
      } else {
        add(item, '');
      }
    }
    return rings..remove('');
  }

  /// POST /Post/like-post?postId=
  Future<void> like(int postId) =>
      _api.post('/Post/like-post', query: {'postId': postId});

  /// POST /Post/view-post?postId=
  Future<void> view(int postId) =>
      _api.post('/Post/view-post', query: {'postId': postId});

  /// POST /Post/add-comment — JSON { comment, postId }
  Future<void> addComment(int postId, String comment) => _api.post(
    '/Post/add-comment',
    body: {'comment': comment, 'postId': postId},
  );

  /// POST /Post/add-post-favorite — JSON { postId }
  Future<void> addFavorite(int postId) =>
      _api.post('/Post/add-post-favorite', body: {'postId': postId});

  // Тугмаи «Подписаться» дар reel. Қоидаи 6: ҳар саҳифа методи худро дорад.

  /// POST /FollowingRelationShip/add-following-relation-ship?followingUserId=
  Future<void> follow(String userId) => _successInErrors(
    () => _api.post(
      '/FollowingRelationShip/add-following-relation-ship',
      query: {'followingUserId': userId},
    ),
  );

  /// DELETE /FollowingRelationShip/delete-following-relation-ship?followingUserId=
  Future<void> unfollow(String userId) => _successInErrors(
    () => _api.delete(
      '/FollowingRelationShip/delete-following-relation-ship',
      query: {'followingUserId': userId},
    ),
  );

  /// Сервер ҳангоми follow/unfollow муваффақиятро дар `errors` мефиристад:
  /// `{"data": false, "errors": ["success followed"], "statusCode": 200}`.
  /// ApiClient инро хато меҳисобад — мо «success»-ро муваффақият мешуморем.
  Future<void> _successInErrors(Future<dynamic> Function() call) async {
    try {
      await call();
    } on ApiException catch (e) {
      if (!e.message.toLowerCase().contains('success')) rethrow;
    }
  }
}
