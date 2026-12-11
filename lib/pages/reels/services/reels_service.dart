import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/helpers/json_reader.dart';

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
}
