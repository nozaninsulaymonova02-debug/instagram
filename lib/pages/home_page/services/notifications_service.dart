import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/pages/home_page/models/notification_model.dart';
import 'package:team3/pages/home_page/models/post_details_model.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/pages/home_page/services/post_details_service.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Касе, ки маро follow кардааст.
class FollowerRef {
  const FollowerRef({
    required this.userId,
    required this.userName,
    required this.image,
  });

  final String userId;
  final String userName;
  final String image;
}

/// Endpoint-ҳои огоҳӣ (аз ҷониби сервер ягон endpoint-и «Notifications» нест).
class NotificationsService {
  final ApiClient _api = ApiClient.instance;
  final PostDetailsService _details = PostDetailsService();

  /// GET /FollowingRelationShip/get-subscribers?UserId= — маро кӣ follow кардааст.
  Future<List<FollowerRef>> followers(String me) async {
    final data = await _api.get(
      '/FollowingRelationShip/get-subscribers',
      query: {'UserId': me},
    );
    return [
      for (final json in JsonReader.list(data))
        () {
          final short = JsonReader.map(json['userShortInfo']);
          final s = short.isEmpty ? json : short;
          return FollowerRef(
            userId: JsonReader.string(s, const ['userId', 'id']),
            userName: JsonReader.string(s, const ['userName']),
            image: JsonReader.avatar(s, const ['userPhoto', 'image', 'avatar']),
          );
        }(),
    ];
  }

  /// GET /Post/get-my-posts
  Future<List<PostModel>> myPosts() async =>
      JsonReader.list(await _api.get('/Post/get-my-posts'))
          .map(PostModel.fromJson)
          .toList();

  /// GET /Post/get-post-by-id — барои муаллифони шарҳҳои нав.
  Future<PostDetailsModel> post(int id) => _details.getPost(id);
}

/// Огоҳиҳоро дар дастгоҳ нигоҳ медорад ва аз рӯи тағйирот нав месозад:
///  • follow-и нав — рӯйхати followers бо рӯйхати пештара муқоиса мешавад;
///  • like/шарҳи нав — шумораи like/шарҳҳои постҳои ман бо пештара муқоиса мешавад.
/// Бори аввал — танҳо «сатҳи аввала» гирифта мешавад (огоҳии кӯҳна нест).
class NotificationsStore {
  NotificationsStore._();

  static const int _limit = 100;

  static String _k(String name) => 'notif.$name.${TokenStorage.userId}';

  /// Огоҳиҳои нигоҳдошташуда, навтарин аввал.
  static Future<List<NotificationModel>> items() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(
        _k('items'),
      );
      if (raw == null || raw.isEmpty) return [];
      return [
        for (final j in jsonDecode(raw) as List)
          NotificationModel.fromJson(Map<String, dynamic>.from(j as Map)),
      ];
    } catch (_) {
      return [];
    }
  }

  /// Чанд огоҳии дидашуда нест.
  static Future<int> unread() async {
    try {
      final seen =
          (await SharedPreferences.getInstance()).getInt(_k('seen')) ?? 0;
      return (await items())
          .where((n) => n.time.millisecondsSinceEpoch > seen)
          .length;
    } catch (_) {
      return 0;
    }
  }

  /// Саҳифа кушода шуд — ҳама дидашуда.
  static Future<void> markSeen() async {
    try {
      await (await SharedPreferences.getInstance()).setInt(
        _k('seen'),
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (_) {}
  }

  /// Аз сервер навсозӣ мекунад. Хато → оромона (огоҳии кӯҳна мемонад).
  static Future<void> refresh(NotificationsService service) async {
    final me = TokenStorage.userId;
    if (me.isEmpty) return;
    final fresh = <NotificationModel>[];
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();

    try {
      final followers = await service.followers(me);
      final known = prefs.getStringList(_k('followers'));
      if (known != null) {
        for (final f in followers) {
          if (f.userId.isNotEmpty && !known.contains(f.userId)) {
            fresh.add(
              NotificationModel(
                kind: NotificationKind.follow,
                time: now,
                userId: f.userId,
                userName: f.userName,
                userImage: f.image,
              ),
            );
          }
        }
      }
      await prefs.setStringList(_k('followers'), [
        for (final f in followers)
          if (f.userId.isNotEmpty) f.userId,
      ]);
    } catch (_) {}

    try {
      final posts = await service.myPosts();
      final rawCounts = prefs.getString(_k('counts'));
      final known = rawCounts == null
          ? null
          : Map<String, dynamic>.from(jsonDecode(rawCounts) as Map);
      final counts = <String, dynamic>{};
      for (final p in posts) {
        counts['${p.id}'] = {'l': p.likeCount, 'c': p.commentCount};
        final old = known?['${p.id}'];
        if (old == null) continue;
        final dl = p.likeCount - ((old['l'] as num?)?.toInt() ?? 0);
        final dc = p.commentCount - ((old['c'] as num?)?.toInt() ?? 0);
        if (dl > 0) {
          fresh.add(
            NotificationModel(
              kind: NotificationKind.like,
              time: now,
              postId: p.id,
              count: dl,
            ),
          );
        }
        if (dc > 0) fresh.addAll(await _newComments(service, p, dc, me, now));
      }
      await prefs.setString(_k('counts'), jsonEncode(counts));
    } catch (_) {}

    if (fresh.isEmpty) return;
    final all = [...fresh, ...await items()];
    await prefs.setString(
      _k('items'),
      jsonEncode([for (final n in all.take(_limit)) n.toJson()]),
    );
  }

  /// Шарҳҳои нав: муаллифон аз худи пост гирифта мешаванд.
  static Future<List<NotificationModel>> _newComments(
    NotificationsService service,
    PostModel post,
    int count,
    String me,
    DateTime now,
  ) async {
    try {
      final details = await service.post(post.id);
      final latest = [...details.comments]
        ..sort((a, b) => b.id.compareTo(a.id));
      return [
        for (final c in latest.take(count))
          if (c.userId != me)
            NotificationModel(
              kind: NotificationKind.comment,
              time: now,
              userId: c.userId,
              userName: c.userName,
              userImage: c.userImage,
              postId: post.id,
              text: c.text,
            ),
      ];
    } catch (_) {
      return [
        NotificationModel(
          kind: NotificationKind.comment,
          time: now,
          postId: post.id,
          count: count,
        ),
      ];
    }
  }
}
