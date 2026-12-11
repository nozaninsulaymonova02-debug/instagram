import 'package:team3/pages/profile/models/follow_user_model.dart';
import 'package:team3/pages/profile/models/highlight_model.dart';
import 'package:team3/pages/profile/models/profile_model.dart';
import 'package:team3/pages/profile/models/profile_post_model.dart';
import 'package:team3/pages/profile/models/update_profile_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/token/token_storage.dart';

/// UserProfile + FollowingRelationShip + постҳои корбар + story-и нав.
class ProfileService {
  final ApiClient _api = ApiClient.instance;

  /// Сервер дар ҷавоби профил `userId` НАМЕФИРИСТАД — бе он follow ва рӯйхати
  /// подписчикҳо кор намекунанд. Id-ро худамон илова мекунем.
  static Map<String, dynamic> _withId(dynamic data, String userId) {
    final json = Map<String, dynamic>.of(JsonReader.map(data));
    final id = JsonReader.string(json, const ['userId', 'id']);
    if (id.isEmpty && userId.isNotEmpty) json['userId'] = userId;
    return json;
  }

  /// GET /UserProfile/get-my-profile — id аз токен гирифта мешавад.
  Future<ProfileModel> getMyProfile() async => ProfileModel.fromJson(
    _withId(await _api.get('/UserProfile/get-my-profile'), TokenStorage.userId),
  );

  /// GET /UserProfile/get-user-profile-by-id?id=
  Future<ProfileModel> getProfile(String userId) async => ProfileModel.fromJson(
    _withId(
      await _api.get(
        '/UserProfile/get-user-profile-by-id',
        query: {'id': userId},
      ),
      userId,
    ),
  );

  /// GET /UserProfile/get-is-follow-user-profile-by-id?followingUserId=
  Future<bool> isFollowing(String userId) async {
    final data = await _api.get(
      '/UserProfile/get-is-follow-user-profile-by-id',
      query: {'followingUserId': userId},
    );
    return data is bool
        ? data
        : JsonReader.boolean(JsonReader.map(data), const ['isSubscriber']);
  }

  /// GET /Post/get-my-posts
  Future<List<ProfilePostModel>> getMyPosts() async =>
      JsonReader.list(await _api.get('/Post/get-my-posts'))
          .map(ProfilePostModel.fromJson)
          .toList();

  /// GET /Post/get-posts?UserId= — постҳои корбари дигар.
  Future<List<ProfilePostModel>> getUserPosts(String userId) async =>
      JsonReader.list(
        await _api.get(
          '/Post/get-posts',
          query: {'UserId': userId, 'PageSize': 100},
        ),
      ).map(ProfilePostModel.fromJson).toList();

  /// POST /FollowingRelationShip/add-following-relation-ship?followingUserId=
  Future<void> follow(String userId) => _api.post(
    '/FollowingRelationShip/add-following-relation-ship',
    query: {'followingUserId': userId},
  );

  /// DELETE /FollowingRelationShip/delete-following-relation-ship?followingUserId=
  Future<void> unfollow(String userId) => _api.delete(
    '/FollowingRelationShip/delete-following-relation-ship',
    query: {'followingUserId': userId},
  );

  /// GET /FollowingRelationShip/get-subscribers?UserId= — followers.
  Future<List<FollowUserModel>> getSubscribers(String userId) async =>
      JsonReader.list(
        await _api.get(
          '/FollowingRelationShip/get-subscribers',
          query: {'UserId': userId},
        ),
      ).map(FollowUserModel.fromJson).toList();

  /// GET /FollowingRelationShip/get-subscriptions?UserId= — following.
  Future<List<FollowUserModel>> getSubscriptions(String userId) async =>
      JsonReader.list(
        await _api.get(
          '/FollowingRelationShip/get-subscriptions',
          query: {'UserId': userId},
        ),
      ).map(FollowUserModel.fromJson).toList();

  /// PUT /UserProfile/update-user-profile — JSON { about, gender }
  Future<void> updateProfile(UpdateProfileModel model) =>
      _api.put('/UserProfile/update-user-profile', body: model.toJson());

  /// PUT /UserProfile/update-user-image-profile — form-data, майдон `imageFile`.
  Future<void> updateImage(ApiFile image) => _api.multipart(
    'PUT',
    '/UserProfile/update-user-image-profile',
    files: [image],
    timeout: const Duration(minutes: 2),
  );

  /// DELETE /UserProfile/delete-user-image-profile
  Future<void> deleteImage() =>
      _api.delete('/UserProfile/delete-user-image-profile');

  /// POST /Story/AddStories — form-data `Image` (тугмаи «+» дар avatar ва «История»).
  Future<void> addStory(ApiFile image) => _api.multipart(
    'POST',
    '/Story/AddStories',
    files: [image],
    timeout: const Duration(minutes: 5),
  );

  /// GET /Story/get-my-stories — барои «Актуальное».
  Future<List<ProfileStoryModel>> getMyStories() async {
    final data = await _api.get('/Story/get-my-stories');
    final map = JsonReader.map(data);
    final list = map.containsKey('stories') ? map['stories'] : data;
    return JsonReader.list(list)
        .map(ProfileStoryModel.fromJson)
        .where((s) => s.file.isNotEmpty)
        .toList();
  }
}
