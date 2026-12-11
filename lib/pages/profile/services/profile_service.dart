import 'package:team3/pages/profile/models/follow_user_model.dart';
import 'package:team3/pages/profile/models/profile_model.dart';
import 'package:team3/pages/profile/models/profile_post_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// UserProfile (хондан) + FollowingRelationShip + постҳои корбар.
class ProfileService {
  final ApiClient _api = ApiClient.instance;

  /// GET /UserProfile/get-my-profile
  Future<ProfileModel> getMyProfile() async => ProfileModel.fromJson(
    JsonReader.map(await _api.get('/UserProfile/get-my-profile')),
  );

  /// GET /UserProfile/get-user-profile-by-id?id=
  Future<ProfileModel> getProfile(String userId) async => ProfileModel.fromJson(
    JsonReader.map(
      await _api.get(
        '/UserProfile/get-user-profile-by-id',
        query: {'id': userId},
      ),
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
          query: {'UserId': userId, 'PageSize': 50},
        ),
      ).map(ProfilePostModel.fromJson).toList();

  /// GET /UserProfile/get-post-favorites — «Saved».
  Future<List<ProfilePostModel>> getFavorites({
    int page = 1,
    int pageSize = 30,
  }) async => JsonReader.list(
    await _api.get(
      '/UserProfile/get-post-favorites',
      query: {'PageNumber': page, 'PageSize': pageSize},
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
}
