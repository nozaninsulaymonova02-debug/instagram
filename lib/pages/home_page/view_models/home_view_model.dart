import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/pages/home_page/services/home_service.dart';
import 'package:team3/pages/home_page/services/notifications_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/storage/like_storage.dart';
import 'package:team3/shared/storage/repost_storage.dart';

class HomeViewModel extends BaseViewModel {
  HomeViewModel({HomeService? service}) : _service = service ?? HomeService();

  static const int pageSize = 10;

  final HomeService _service;
  final Set<int> _viewed = {};

  List<PostModel> posts = [];

  /// Чанд огоҳии нав (нуқтаи сурх дар ❤).
  int unreadNotifications = 0;

  /// Огоҳиҳоро аз сервер навсозӣ мекунад ва шумораи навҳоро мегирад.
  Future<void> refreshNotifications({bool fetch = true}) async {
    try {
      if (fetch) await NotificationsStore.refresh(NotificationsService());
      unreadNotifications = await NotificationsStore.unread();
      update();
    } catch (_) {}
  }

  /// `true` — касеро follow накардаем, бинобар ин ҳамаи постҳоро нишон медиҳем.
  bool isSuggested = false;

  bool hasMore = true;
  bool isLoadingMore = false;
  int _page = 1;

  /// Аз нав: саҳифаи 1 (initState ва pull-to-refresh).
  Future<void> load() => run(() async {
    _page = 1;
    isSuggested = false;
    var result = await _service.getFollowingPosts(pageSize: pageSize);
    if (result.isEmpty) {
      isSuggested = true;
      result = await _service.getSuggestedPosts(pageSize: pageSize);
    }
    _liked = await LikeStorage.ids();
    _reposted = await RepostStorage.ids();
    posts = _withLikes(result);
    hasMore = result.length == pageSize;
    refreshNotifications().ignore();
  });

  /// Вақте ба охири лента расидем.
  Future<void> loadMore() async {
    if (!hasMore || isLoadingMore || isLoading) return;
    isLoadingMore = true;
    update();
    try {
      final next = _page + 1;
      final result = isSuggested
          ? await _service.getSuggestedPosts(page: next, pageSize: pageSize)
          : await _service.getFollowingPosts(page: next, pageSize: pageSize);
      final known = posts.map((p) => p.id).toSet();
      posts.addAll(_withLikes(result.where((p) => !known.contains(p.id))));
      hasMore = result.length == pageSize;
      _page = next;
    } catch (_) {
      hasMore = false;
    } finally {
      isLoadingMore = false;
      update();
    }
  }

  /// Аввал экранро иваз мекунем, баъд ба сервер мефиристем (optimistic update).
  /// Агар сервер хато диҳад, ҳолатро бармегардонем.
  Future<void> toggleLike(PostModel post) async {
    _flipLike(post);
    try {
      await _service.likePost(post.id);
      post.isLiked ? _liked.add(post.id) : _liked.remove(post.id);
      await LikeStorage.set(post.id, post.isLiked);
    } catch (_) {
      _flipLike(post);
    }
  }

  /// id-и постҳое, ки ман like кардаам (дар дастгоҳ нигоҳ дошта мешавад).
  Set<int> _liked = {};
  Set<int> _reposted = {};

  List<PostModel> _withLikes(Iterable<PostModel> items) => [
    for (final p in items)
      p
        ..isLiked = p.isLiked || _liked.contains(p.id)
        ..isReposted = _reposted.contains(p.id),
  ];

  /// 🔁 — ҳар пост танҳо як бор; пахши дубора бекор мекунад (таби 🔁-и профил).
  Future<void> toggleRepost(PostModel post) async {
    post.isReposted = !post.isReposted;
    update();
    if (post.isReposted) {
      _reposted.add(post.id);
      await RepostStorage.add(RepostEntry(postId: post.id, files: post.images));
    } else {
      _reposted.remove(post.id);
      await RepostStorage.remove(post.id);
    }
  }

  /// Double-tap: танҳо like мекунад (unlike не), мисли Instagram.
  Future<void> likeByDoubleTap(PostModel post) async {
    if (!post.isLiked) await toggleLike(post);
  }

  Future<void> toggleFavorite(PostModel post) async {
    post.isFavorite = !post.isFavorite;
    update();
    try {
      await _service.addFavorite(post.id);
    } catch (_) {
      post.isFavorite = !post.isFavorite;
      update();
    }
  }

  /// Ҳар пост танҳо як бор ҳамчун «дидашуда» фиристода мешавад.
  void markViewed(PostModel post) {
    if (_viewed.add(post.id)) _service.viewPost(post.id).ignore();
  }

  void setCommentCount(PostModel post, int count) {
    if (post.commentCount == count) return;
    post.commentCount = count;
    update();
  }

  void _flipLike(PostModel post) {
    post.isLiked = !post.isLiked;
    post.likeCount += post.isLiked ? 1 : -1;
    if (post.likeCount < 0) post.likeCount = 0;
    update();
  }
}
