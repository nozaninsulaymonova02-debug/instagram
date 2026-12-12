import 'package:team3/pages/home_page/models/comment_model.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/pages/home_page/services/post_details_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/storage/like_storage.dart';
import 'package:team3/shared/token/token_storage.dart';

class PostDetailsViewModel extends BaseViewModel {
  PostDetailsViewModel(this.postId, {PostDetailsService? service})
    : _service = service ?? PostDetailsService();

  final int postId;
  final PostDetailsService _service;

  PostModel? post;
  List<CommentModel> comments = [];
  bool isSending = false;

  bool get isMine => post != null && post!.userId == TokenStorage.userId;

  /// Шарҳро муаллифи шарҳ ё соҳиби пост нест карда метавонад.
  bool canDelete(CommentModel c) => isMine || c.userId == TokenStorage.userId;

  Future<void> load() => run(() async {
    final details = await _service.getPost(postId);
    final liked = await LikeStorage.ids();
    post = details.post
      ..isLiked = details.post.isLiked || liked.contains(postId);
    comments = details.comments;
  });

  Future<void> toggleLike() async {
    final p = post;
    if (p == null) return;
    _flipLike(p);
    try {
      await _service.likePost(p.id);
      await LikeStorage.set(p.id, p.isLiked);
    } catch (_) {
      _flipLike(p);
    }
  }

  Future<void> likeByDoubleTap() async {
    if (post != null && !post!.isLiked) await toggleLike();
  }

  Future<void> toggleFavorite() async {
    final p = post;
    if (p == null) return;
    p.isFavorite = !p.isFavorite;
    update();
    try {
      await _service.addFavorite(p.id);
    } catch (_) {
      p.isFavorite = !p.isFavorite;
      update();
    }
  }

  /// `true` — агар фиристода шуд (View майдонро тоза мекунад).
  Future<bool> addComment(String text) async {
    final value = text.trim();
    if (value.isEmpty || isSending) return false;
    isSending = true;
    update();
    try {
      await _service.addComment(postId, value);
      final details = await _service.getPost(postId);
      final wasLiked = post?.isLiked ?? false;
      post = details.post..isLiked = details.post.isLiked || wasLiked;
      comments = details.comments;
      return true;
    } catch (_) {
      return false;
    } finally {
      isSending = false;
      update();
    }
  }

  Future<void> deleteComment(CommentModel comment) async {
    final index = comments.indexOf(comment);
    if (index < 0) return;
    comments.removeAt(index);
    update();
    try {
      await _service.deleteComment(comment.id);
    } catch (_) {
      comments.insert(index, comment);
      update();
    }
  }

  /// `true` — нест шуд (View саҳифаро мепӯшад ва Home навсозӣ мешавад).
  Future<bool> deletePost() => run(() => _service.deletePost(postId));

  void _flipLike(PostModel p) {
    p.isLiked = !p.isLiked;
    p.likeCount += p.isLiked ? 1 : -1;
    if (p.likeCount < 0) p.likeCount = 0;
    update();
  }
}
