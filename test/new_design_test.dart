import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/pages/home_page/services/home_service.dart';
import 'package:team3/pages/home_page/view_models/home_view_model.dart';
import 'package:team3/shared/storage/comment_like_storage.dart';
import 'package:team3/shared/storage/repost_storage.dart';

class _Home extends HomeService {
  @override
  Future<List<PostModel>> getFollowingPosts({int page = 1, int pageSize = 10}) async => [
    PostModel(
      id: 5, userId: 'u', userName: 'n', userImage: '', title: '', content: '',
      images: ['a.mp4'], likeCount: 0, commentCount: 0,
      isLiked: false, isFavorite: false, createdAt: null,
    ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Like-и шарҳ дар дастгоҳ нигоҳ дошта мешавад', () async {
    SharedPreferences.setMockInitialValues({});
    CommentLikeStorage.resetForTest();
    expect(await CommentLikeStorage.toggle(7), isTrue);
    expect(CommentLikeStorage.has(7), isTrue);
    CommentLikeStorage.resetForTest();
    expect((await CommentLikeStorage.load()).contains(7), isTrue);
    expect(await CommentLikeStorage.toggle(7), isFalse);
    expect(CommentLikeStorage.has(7), isFalse);
  });

  test('Home: repost нигоҳ дошта мешавад ва бекор мешавад', () async {
    SharedPreferences.setMockInitialValues({});
    final vm = HomeViewModel(service: _Home());
    await vm.load();
    final post = vm.posts.first;
    await vm.toggleRepost(post);
    expect(post.isReposted, isTrue);
    expect(await RepostStorage.ids(), {5});

    final again = HomeViewModel(service: _Home());
    await again.load();
    expect(again.posts.first.isReposted, isTrue);

    await again.toggleRepost(again.posts.first);
    expect(await RepostStorage.ids(), isEmpty);
  });
}
