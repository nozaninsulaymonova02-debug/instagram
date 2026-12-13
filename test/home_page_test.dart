import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/pages/home_page/services/home_service.dart';
import 'package:team3/pages/home_page/view_models/home_view_model.dart';
import 'package:team3/pages/home_page/widgets/post_card.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_theme.dart';

PostModel post(int id, {bool liked = false, int likes = 0}) =>
    PostModel.fromJson({
      'postId': id,
      'userId': 'u$id',
      'userName': 'user$id',
      'content': 'caption $id',
      'images': ['a$id.jpg', 'b$id.jpg'],
      'postLikeCount': likes,
      'commentCount': 3,
      'postLike': liked,
    });

/// Сервери қалбакӣ — бе интернет.
class FakeHomeService extends HomeService {
  FakeHomeService({
    this.following = const [],
    this.all = const [],
    this.failLike = false,
  });

  final List<PostModel> following;
  final List<PostModel> all;
  final bool failLike;
  int likeCalls = 0;

  List<PostModel> _page(List<PostModel> src, int page, int size) =>
      src.skip((page - 1) * size).take(size).toList();

  @override
  Future<List<PostModel>> getFollowingPosts({
    int page = 1,
    int pageSize = 10,
  }) async => _page(following, page, pageSize);

  @override
  Future<List<PostModel>> getSuggestedPosts({
    int page = 1,
    int pageSize = 10,
  }) async => _page(all, page, pageSize);

  @override
  Future<void> likePost(int postId) async {
    likeCalls++;
    if (failLike) throw Exception('network');
  }

  @override
  Future<void> addFavorite(int postId) async {}

  @override
  Future<void> viewPost(int postId) async {}
}

void main() {
  test('Лента: following, саҳифабандӣ ва охир', () async {
    final service = FakeHomeService(
      following: [for (var i = 1; i <= 15; i++) post(i)],
    );
    final vm = HomeViewModel(service: service);

    await vm.load();
    expect(vm.posts.length, 10);
    expect(vm.isSuggested, isFalse);
    expect(vm.hasMore, isTrue);

    await vm.loadMore();
    expect(vm.posts.length, 15);
    expect(vm.hasMore, isFalse);
  });

  test('Агар касеро follow накарда бошем — Suggested posts', () async {
    final vm = HomeViewModel(service: FakeHomeService(all: [post(1), post(2)]));
    await vm.load();
    expect(vm.isSuggested, isTrue);
    expect(vm.posts.length, 2);
  });

  test('Like: зуд иваз мешавад, хато бошад бармегардад', () async {
    final ok = HomeViewModel(
      service: FakeHomeService(following: [post(1, likes: 5)]),
    );
    await ok.load();
    await ok.toggleLike(ok.posts.first);
    expect(ok.posts.first.isLiked, isTrue);
    expect(ok.posts.first.likeCount, 6);

    final bad = HomeViewModel(
      service: FakeHomeService(following: [post(1, likes: 5)], failLike: true),
    );
    await bad.load();
    await bad.toggleLike(bad.posts.first);
    expect(bad.posts.first.isLiked, isFalse);
    expect(bad.posts.first.likeCount, 5);
  });

  test('Double-tap unlike намекунад', () async {
    final service = FakeHomeService(
      following: [post(1, liked: true, likes: 2)],
    );
    final vm = HomeViewModel(service: service);
    await vm.load();
    await vm.likeByDoubleTap(vm.posts.first);
    expect(vm.posts.first.isLiked, isTrue);
    expect(service.likeCalls, 0);
  });

  testWidgets('PostCard нишон медиҳад ва тугмаҳо кор мекунанд', (tester) async {
    var liked = 0;
    var comments = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.main,
        home: Scaffold(
          body: SingleChildScrollView(
            child: PostCard(
              post: post(7, likes: 12),
              onLike: () => liked++,
              onDoubleTapLike: () {},
              onSave: () {},
              onOpenComments: () => comments++,
              onOpenUser: () {},
              onShare: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('user7'), findsWidgets);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('View all 3 comments'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(AppIcons.like));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.like));
    await tester.ensureVisible(find.text('View all 3 comments'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View all 3 comments'));
    expect(liked, 1);
    expect(comments, 1);
  });
}
