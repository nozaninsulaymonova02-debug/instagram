import 'package:team3/pages/stories/models/story_model.dart';
import 'package:team3/pages/stories/services/story_like_storage.dart';
import 'package:team3/shared/storage/story_seen_storage.dart';
import 'package:team3/pages/stories/services/story_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/token/token_storage.dart';

class StoryViewerViewModel extends BaseViewModel {
  StoryViewerViewModel(this.userId, {StoryService? service})
    : _service = service ?? StoryService();

  /// Як story чанд сония нишон дода мешавад.
  static const Duration storyDuration = Duration(seconds: 5);

  final String userId;
  final StoryService _service;

  List<StoryModel> stories = [];
  int index = 0;
  final Set<int> _liked = {};
  final Set<int> _viewed = {};

  bool get isMine => userId == TokenStorage.userId;
  StoryModel? get current => stories.isEmpty ? null : stories[index];
  bool get isLiked => current != null && _liked.contains(current!.id);

  Future<void> load() => run(() async {
    _liked
      ..clear()
      ..addAll(await StoryLikeStorage.ids());
    stories =
        (isMine
                ? await _service.getMyStories()
                : await _service.getUserStories(userId))
            .where((s) => s.isActive)
            .toList();
    index = 0;
    _markViewed();
  });

  /// `false` — stories тамом шуд (View экранро мепӯшад).
  bool next() {
    if (index >= stories.length - 1) return false;
    index++;
    _markViewed();
    update();
    return true;
  }

  /// `false` — аллакай дар аввал ҳастем.
  bool previous() {
    if (index == 0) return false;
    index--;
    update();
    return true;
  }

  /// ❤ story. Хато бошад — ❤ бармегардад ва матни хато баргардонида мешавад
  /// (View онро нишон медиҳад), вагарна null.
  Future<String?> toggleLike() async {
    final story = current;
    if (story == null) return null;
    final wasLiked = _liked.contains(story.id);
    wasLiked ? _liked.remove(story.id) : _liked.add(story.id);
    update();
    try {
      await _service.likeStory(story.id);
      await StoryLikeStorage.save(_liked);
      return null;
    } catch (e) {
      wasLiked ? _liked.add(story.id) : _liked.remove(story.id);
      update();
      return '$e';
    }
  }

  /// Ҷавоб ба соҳиби story (дар чат). Хато бошад — матни хато.
  Future<String?> reply(String text) async {
    final story = current;
    final value = text.trim();
    if (story == null || value.isEmpty) return null;
    try {
      await _service.replyToStory(
        story.userId.isNotEmpty ? story.userId : userId,
        value,
      );
      return null;
    } catch (e) {
      return '$e';
    }
  }

  /// Story-и ҳозираро нест мекунад. `false` — дигар story намонд.
  Future<bool> deleteCurrent() async {
    final story = current;
    if (story == null) return false;
    final ok = await run(() => _service.deleteStory(story.id));
    if (!ok) return true;
    stories.removeAt(index);
    if (index >= stories.length) index = stories.length - 1;
    if (index < 0) index = 0;
    update();
    return stories.isNotEmpty;
  }

  /// Story-и худамро «дида» ҳисоб намекунем.
  void _markViewed() {
    final story = current;
    if (story == null || isMine) return;
    if (_viewed.add(story.id)) {
      _service.addView(story.id).ignore();
      StorySeenStorage.add(story.id).ignore();
    }
  }
}
