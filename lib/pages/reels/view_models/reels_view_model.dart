import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/shared/helpers/reply_marker.dart';
import 'package:team3/pages/reels/services/comment_like_storage.dart';
import 'package:team3/pages/reels/services/reels_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/storage/like_storage.dart';
import 'package:team3/shared/storage/repost_storage.dart';
import 'package:team3/shared/storage/story_seen_storage.dart';

class ReelsViewModel extends BaseViewModel {
  ReelsViewModel({ReelsService? service, this.initialPostId})
    : _service = service ?? ReelsService();

  /// Аз Home омада бошем — аз ҳамин видео сар мекунем.
  final int? initialPostId;

  final ReelsService _service;

  static const int pageSize = 10;

  List<ReelModel> reels = [];
  int current = 0;
  int _page = 1;
  bool hasMore = true;
  bool _loadingMore = false;
  final Set<int> _viewed = {};

  /// «Друзья»: танҳо reel-ҳои касоне, ки ба онҳо обуна ҳастед.
  bool friendsOnly = false;

  List<ReelModel> get shown =>
      friendsOnly ? reels.where((r) => r.isFollowing).toList() : reels;

  /// То 3 акси дӯстон барои сарлавҳа.
  List<String> get friendAvatars => reels
      .where((r) => r.isFollowing && r.userImage.isNotEmpty)
      .map((r) => r.userImage)
      .toSet()
      .take(3)
      .toList();

  void setFriendsOnly(bool value) {
    if (friendsOnly == value) return;
    friendsOnly = value;
    current = 0;
    update();
    _markViewed(0);
  }

  Future<void> load() => run(() async {
    _page = 1;
    current = 0;
    final results = await Future.wait<Object>([
      _service.getReels(page: _page, pageSize: pageSize),
      RepostStorage.ids(),
      LikeStorage.ids(),
      _service.getStoryRings().catchError((_) => <String, Set<int>>{}),
      StorySeenStorage.ids(),
      _likes.likedIds(),
    ]);
    _rings = results[3] as Map<String, Set<int>>;
    _seenStories = results[4] as Set<int>;
    final items = results[0] as List<ReelModel>;
    _reposted = results[1] as Set<int>;
    _liked = results[2] as Set<int>;
    _likedComments = results[5] as Set<int>;
    reels = _withReposts(items.where((r) => r.video.isNotEmpty));
    hasMore = items.length == pageSize;
    _page++;
    await _jumpToInitial();
    _markViewed(current);
  });

  /// Видеои Home-ро меёбем; дар рӯйхат набошад — аз сервер гирифта, аввал мегузорем.
  Future<void> _jumpToInitial() async {
    final id = initialPostId;
    if (id == null) return;
    final index = reels.indexWhere((r) => r.id == id);
    if (index >= 0) {
      current = index;
      return;
    }
    try {
      final post = await _service.getPost(id);
      if (post.video.isNotEmpty) reels = _withReposts([post]) + reels;
    } catch (_) {
      // Наёфт — аз аввали Reels.
    }
    current = 0;
  }

  /// id-и reel-ҳое, ки ман repost кардаам.
  Set<int> _reposted = {};

  /// id-и reel-ҳое, ки ман like кардаам (дар дастгоҳ нигоҳ дошта мешавад).
  Set<int> _liked = {};

  /// Кӣ story-и зинда дорад ва кадом story-ҳоро дидаам.
  Map<String, Set<int>> _rings = {};
  Set<int> _seenStories = {};

  void _applyStory(ReelModel r) {
    r.storyIds = _rings[r.userId] ?? {};
    r.storySeen = r.storyIds.every(_seenStories.contains);
  }

  /// Пас аз тамошои story: доира хокистарӣ мешавад (мисли Instagram).
  Future<void> refreshStorySeen() async {
    _seenStories = await StorySeenStorage.ids();
    reels.forEach(_applyStory);
    update();
  }

  List<ReelModel> _withReposts(Iterable<ReelModel> items) => [
    for (final r in items) _prepare(r),
  ];

  ReelModel _prepare(ReelModel r) {
    r
      ..isReposted = _reposted.contains(r.id)
      ..isLiked = r.isLiked || _liked.contains(r.id);
    for (final c in r.comments) {
      c.isLiked = _likedComments.contains(c.id);
    }
    _applyStory(r);
    return r;
  }

  final CommentLikeStorage _likes = CommentLikeStorage();

  /// id-и шарҳҳое, ки ман like кардаам.
  Set<int> _likedComments = {};

  /// ❤ дар шарҳ — пахши дубора бекор мекунад.
  Future<void> toggleCommentLike(ReelCommentModel comment) async {
    comment.isLiked = !comment.isLiked;
    update();
    // Шарҳи навам ҳанӯз id надорад (0) — танҳо дар экран.
    if (comment.id != 0) {
      await _likes.setLiked(comment.id, comment.isLiked);
    }
  }

  /// 🔁 — ҳар reel танҳо як бор; пахши дубора repost-ро бекор мекунад.
  /// Дар таби 🔁-и профил нишон дода мешавад.
  Future<void> toggleRepost(ReelModel reel) async {
    reel.isReposted = !reel.isReposted;
    update();
    if (reel.isReposted) {
      _reposted.add(reel.id);
      await RepostStorage.add(
        RepostEntry(postId: reel.id, files: [reel.video]),
      );
    } else {
      _reposted.remove(reel.id);
      await RepostStorage.remove(reel.id);
    }
  }

  Future<void> loadMore() async {
    if (!hasMore || _loadingMore || isLoading) return;
    _loadingMore = true;
    try {
      final items = await _service.getReels(page: _page, pageSize: pageSize);
      reels = [
        ...reels,
        ..._withReposts(items.where((r) => r.video.isNotEmpty)),
      ];
      hasMore = items.length == pageSize;
      _page++;
      update();
    } catch (_) {
      hasMore = false;
    } finally {
      _loadingMore = false;
    }
  }

  void onPageChanged(int index) {
    current = index;
    update();
    _markViewed(index);
    if (index >= shown.length - 3) loadMore();
  }

  /// Ҳар reel як бор ҳамчун «дида шуд» фиристода мешавад.
  void _markViewed(int index) {
    final list = shown;
    if (index >= list.length) return;
    final id = list[index].id;
    if (_viewed.add(id)) _service.view(id).ignore();
  }

  Future<void> toggleLike(ReelModel reel) async {
    void flip() {
      reel.isLiked = !reel.isLiked;
      reel.likeCount += reel.isLiked ? 1 : -1;
      update();
    }

    flip();
    try {
      await _service.like(reel.id);
      reel.isLiked ? _liked.add(reel.id) : _liked.remove(reel.id);
      await LikeStorage.set(reel.id, reel.isLiked);
    } catch (_) {
      flip(); // сервер қабул накард — бармегардонем
    }
  }

  /// Ду зарба: танҳо лайк мегузорад, бекор намекунад (мисли Instagram).
  Future<void> likeByDoubleTap(ReelModel reel) async {
    if (!reel.isLiked) await toggleLike(reel);
  }

  /// API барои бекор кардани захира endpoint надорад, бинобар ин танҳо илова.
  Future<void> addFavorite(ReelModel reel) async {
    if (reel.isFavorite) return;
    reel.isFavorite = true;
    update();
    try {
      await _service.addFavorite(reel.id);
    } catch (_) {
      reel.isFavorite = false;
      update();
    }
  }

  /// Хато бошад — матни хаторо бармегардонад (барои SnackBar), вагарна null.
  Future<String?> toggleFollow(ReelModel reel) async {
    if (reel.userId.isEmpty) return 'Follow: userId is empty';
    final was = reel.isFollowing;
    _setFollowing(reel.userId, !was);
    try {
      if (was) {
        await _service.unfollow(reel.userId);
      } else {
        await _service.follow(reel.userId);
      }
    } catch (e) {
      _setFollowing(reel.userId, was);
      return 'Follow: $e';
    }
    return null;
  }

  /// Ҳамаи reel-ҳои ҳамин муаллиф якбора иваз мешаванд.
  void _setFollowing(String userId, bool value) {
    for (final r in reels) {
      if (r.userId == userId) r.isFollowing = value;
    }
    final last = shown.length - 1;
    if (current > last) current = last < 0 ? 0 : last;
    update();
  }

  /// Хато бошад — мепартояд, то экрани шарҳ онро нишон диҳад.
  Future<void> addComment(ReelModel reel, String text) async {
    final value = text.trim();
    if (value.isEmpty) return;
    await _service.addComment(reel.id, value);
    reel.comments.insert(
      0,
      ReelCommentModel(
        id: 0,
        userName: 'You',
        userImage: '',
        text: ReplyMarker.strip(value),
        parentId: ReplyMarker.parentOf(value),
        date: DateTime.now(),
      ),
    );
    reel.commentCount++;
    update();
  }
}
