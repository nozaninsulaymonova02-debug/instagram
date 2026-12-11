import 'package:flutter_test/flutter_test.dart';
import 'package:team3/pages/explore/models/explore_post_model.dart';
import 'package:team3/pages/explore/models/search_history_model.dart';
import 'package:team3/pages/explore/models/search_user_model.dart';
import 'package:team3/pages/explore/widgets/format_count.dart';
import 'package:team3/pages/reels/models/reel_model.dart';

/// Моделҳои Explore ва Reels бо ҷавобҳои воқеии сервер (аз Swagger гирифта шуданд).
void main() {
  group('Explore', () {
    test('ExplorePostModel: images рӯйхат аст, postView — тамошо', () {
      final post = ExplorePostModel.fromJson({
        'postId': 15,
        'images': ['2c6f87ba.mp4'],
        'postView': 17,
      });
      expect(post.id, 15);
      expect(post.image, '2c6f87ba.mp4');
      expect(post.isVideo, isTrue);
      expect(post.viewCount, 17);
    });

    test('SearchUserModel аз /User/get-users', () {
      final user = SearchUserModel.fromJson({
        'id': 'ad4c',
        'avatar': 'a.jpg',
        'fullName': 'Ali ',
        'subscribersCount': 7,
        'userName': 'akbarov',
      });
      expect(user.userName, 'akbarov');
      expect(user.fullName, 'Ali');
      expect(user.subscribersCount, 7);
    });

    test('UserHistoryModel: корбар дар калиди users аст', () {
      final item = UserHistoryModel.fromJson({
        'id': 23,
        'users': {'id': 'ad4c', 'userName': 'akbarov', 'avatar': 'a.jpg'},
      });
      expect(item.id, 23);
      expect(item.user.id, 'ad4c');
      expect(item.user.userName, 'akbarov');
    });

    test('SearchHistoryModel аз /User/get-search-histories', () {
      final item = SearchHistoryModel.fromJson({'id': 9, 'text': 'akbarov'});
      expect(item.id, 9);
      expect(item.text, 'akbarov');
    });

    test('formatCount мисли Instagram', () {
      expect(formatCount(864), '864');
      expect(formatCount(434000), '434K');
      expect(formatCount(21100000), '21.1M');
    });
  });

  group('Reels', () {
    test('ReelModel: images сатр аст, шарҳҳо ва обуна хонда мешаванд', () {
      final reel = ReelModel.fromJson({
        'userName': 'ttt',
        'isSubscriber': true,
        'userImage': 'a797.jpg',
        'images': '2c6f.mp4',
        'postId': 15,
        'userId': '20c7',
        'postLike': false,
        'postLikeCount': 3,
        'commentCount': 3,
        'comments': [
          {
            'postCommentId': 17,
            'userName': 'ibrohim',
            'userImage': '1079.png',
            'dateCommented': '2026-12-07T10:53:20.592264Z',
            'comment': 'salom',
          },
        ],
        'postView': 17,
        'postFavorite': true,
        'title': 'real',
        'content': null,
      });
      expect(reel.id, 15);
      expect(reel.video, '2c6f.mp4');
      expect(reel.isFollowing, isTrue);
      expect(reel.isFavorite, isTrue);
      expect(reel.likeCount, 3);
      expect(reel.commentCount, 3);
      expect(reel.viewCount, 17);
      expect(reel.content, 'real'); // content холӣ → title
      expect(reel.comments.single.text, 'salom');
      expect(reel.comments.single.date, isNotNull);
    });
  });
}
