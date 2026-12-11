import 'package:team3/pages/stories/models/story_model.dart';
import 'package:team3/pages/stories/models/story_user_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Ҳамаи endpoint-ҳои Story (TEAM_GUIDE.md, қисми 5).
/// Диққат: номҳо гуногун навишта шудаанд (`get-stories`, вале `LikeStory`, `AddStories`) — айнан нависед.
class StoryService {
  final ApiClient _api = ApiClient.instance;

  /// GET /Story/get-stories
  Future<List<StoryUserModel>> getStories() async {
    final data = await _api.get('/Story/get-stories');
    return StoryUserModel.parseList(data);
  }

  /// GET /Story/get-user-stories/{userId} — userId дар худи path аст, на дар query.
  Future<List<StoryModel>> getUserStories(String userId) async {
    final data = await _api.get('/Story/get-user-stories/$userId');
    final map = JsonReader.map(data);
    final list = map.containsKey('stories') ? map['stories'] : data;
    return JsonReader.list(list).map(StoryModel.fromJson).toList();
  }

  /// GET /Story/get-my-stories
  Future<List<StoryModel>> getMyStories() async {
    final data = await _api.get('/Story/get-my-stories');
    final map = JsonReader.map(data);
    final list = map.containsKey('stories') ? map['stories'] : data;
    return JsonReader.list(list).map(StoryModel.fromJson).toList();
  }

  /// GET /Story/GetStoryById?id=
  Future<StoryModel> getStoryById(int id) async {
    final data = await _api.get('/Story/GetStoryById', query: {'id': id});
    return StoryModel.fromJson(JsonReader.map(data));
  }

  /// POST /Story/LikeStory?storyId=
  Future<void> likeStory(int storyId) =>
      _api.post('/Story/LikeStory', query: {'storyId': storyId});

  /// Ҷавоб ё emoji ба story — мисли Instagram ба чат бо соҳиби story меравад.
  /// POST /Chat/create-chat?receiverUserId= (агар чат бошад — ҳамон chatId),
  /// баъд PUT /Chat/send-message (form-data: ChatId, MessageText).
  Future<void> replyToStory(String userId, String text) async {
    final data = await _api.post(
      '/Chat/create-chat',
      query: {'receiverUserId': userId},
    );
    final chatId = data is int ? data : int.tryParse('$data') ?? 0;
    await _api.multipart(
      'PUT',
      '/Chat/send-message',
      fields: {'ChatId': chatId, 'MessageText': text},
      files: const [],
    );
  }

  /// POST /Story/add-story-view?StoryId= (S-и калон!)
  Future<void> addView(int storyId) =>
      _api.post('/Story/add-story-view', query: {'StoryId': storyId});

  /// POST /Story/AddStories — form-data `Image`, ихтиёрӣ `PostId` дар query.
  Future<void> addStory(ApiFile image, {int? postId}) => _api.multipart(
    'POST',
    '/Story/AddStories',
    query: {'PostId': postId},
    files: [image],
  );

  /// DELETE /Story/DeleteStory?id=
  Future<void> deleteStory(int id) =>
      _api.delete('/Story/DeleteStory', query: {'id': id});
}
