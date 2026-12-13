import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/pages/home_page/models/comment_model.dart';
import 'package:team3/pages/home_page/models/notification_model.dart';
import 'package:team3/pages/home_page/models/post_details_model.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/pages/home_page/services/notifications_service.dart';
import 'package:team3/shared/token/token_storage.dart';

class _Fake extends NotificationsService {
  List<FollowerRef> followersNow = [];
  int likes = 0;
  int commentCount = 0;
  List<CommentModel> comments = [];

  @override
  Future<List<FollowerRef>> followers(String me) async => followersNow;

  @override
  Future<List<PostModel>> myPosts() async => [
    PostModel(
      id: 9, userId: 'me', userName: 'me', userImage: '', title: '', content: '',
      images: const [], likeCount: likes, commentCount: commentCount,
      isLiked: false, isFavorite: false, createdAt: null,
    ),
  ];

  @override
  Future<PostDetailsModel> post(int id) async => PostDetailsModel(
    post: (await myPosts()).first,
    comments: comments,
  );
}

String _jwt(String id) {
  String b(Map m) => base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${b({'alg': 'none'})}.${b({'sid': id})}.x';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Огоҳӣ: follow, like ва шарҳи нав; бори аввал огоҳии кӯҳна нест', () async {
    SharedPreferences.setMockInitialValues({});
    await TokenStorage.save(_jwt('me'));
    final api = _Fake()
      ..followersNow = const [FollowerRef(userId: 'a', userName: 'ali', image: '')];

    await NotificationsStore.refresh(api);
    expect(await NotificationsStore.items(), isEmpty);

    api
      ..followersNow = const [
        FollowerRef(userId: 'a', userName: 'ali', image: ''),
        FollowerRef(userId: 'b', userName: 'bob', image: ''),
      ]
      ..likes = 3
      ..commentCount = 1
      ..comments = [
        CommentModel(
          id: 1, userId: 'c', userName: 'cat', userImage: '',
          text: 'nice', createdAt: null,
        ),
      ];
    await NotificationsStore.refresh(api);

    final items = await NotificationsStore.items();
    expect(items.map((n) => n.kind), containsAll(NotificationKind.values));
    expect(items.firstWhere((n) => n.kind == NotificationKind.follow).userName, 'bob');
    expect(items.firstWhere((n) => n.kind == NotificationKind.like).count, 3);
    expect(items.firstWhere((n) => n.kind == NotificationKind.comment).text, 'nice');
    expect(await NotificationsStore.unread(), 3);

    await NotificationsStore.markSeen();
    expect(await NotificationsStore.unread(), 0);

    // Дубора бе тағйирот — огоҳии нав нест.
    await NotificationsStore.refresh(api);
    expect((await NotificationsStore.items()).length, 3);
  });
}
