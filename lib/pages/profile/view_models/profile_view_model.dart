import 'package:team3/pages/profile/models/profile_model.dart';
import 'package:team3/pages/profile/models/profile_post_model.dart';
import 'package:team3/pages/profile/services/profile_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/token/token_storage.dart';

class ProfileViewModel extends BaseViewModel {
  /// `userId == null` — профили худам.
  ProfileViewModel(this.userId, {ProfileService? service})
    : _service = service ?? ProfileService();

  final String? userId;
  final ProfileService _service;

  ProfileModel? profile;
  List<ProfilePostModel> posts = [];
  bool isFollowing = false;

  bool get isMine => userId == null || userId == TokenStorage.userId;

  Future<void> load() => run(() async {
    if (isMine) {
      profile = await _service.getMyProfile();
      posts = await _service.getMyPosts();
    } else {
      profile = await _service.getProfile(userId!);
      posts = await _service.getUserPosts(userId!);
      isFollowing = await _service.isFollowing(userId!);
    }
  });

  Future<void> toggleFollow() async {
    final p = profile;
    if (p == null || isMine) return;
    final ok = await run(
      () =>
          isFollowing ? _service.unfollow(p.userId) : _service.follow(p.userId),
    );
    if (ok) {
      isFollowing = !isFollowing;
      p.subscribersCount += isFollowing ? 1 : -1;
      update();
    }
  }

  // TODO(profile): ҷадвали «Saved» (getFavorites), рӯйхати followers/following.
}
