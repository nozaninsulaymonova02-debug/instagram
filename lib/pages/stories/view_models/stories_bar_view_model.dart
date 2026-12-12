import 'package:team3/pages/stories/models/story_model.dart';
import 'package:team3/pages/stories/models/story_user_model.dart';
import 'package:team3/shared/storage/story_seen_storage.dart';
import 'package:team3/pages/stories/services/story_service.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/token/token_storage.dart';

class StoriesBarViewModel extends BaseViewModel {
  StoriesBarViewModel({StoryService? service})
    : _service = service ?? StoryService();

  final StoryService _service;

  /// Stories-и дигарон (бе ман).
  List<StoryUserModel> users = [];
  List<StoryModel> myStories = [];
  bool isUploading = false;

  /// Story-ҳои дидашуда (аз хотираи дастгоҳ — баъд аз restart ҳам мемонанд).
  final Set<int> _seenStories = {};

  /// Корбароне, ки story-ҳояшон дар ҷавоб наомадаанд, вале кушода шуданд.
  final Set<String> _seenUsers = {};

  String get myUserId => TokenStorage.userId;
  bool get hasMyStory => myStories.isNotEmpty;
  String get myAvatar => myStories.isEmpty ? '' : myStories.first.userAvatar;

  /// Ҳамаи story-ҳои корбар дида шудаанд → ҳалқа хокистарӣ.
  bool isSeen(StoryUserModel user) => user.stories.isEmpty
      ? _seenUsers.contains(user.userId)
      : user.stories.every((s) => _seenStories.contains(s.id));

  Future<void> load() => run(() async {
    _seenStories.addAll(await StorySeenStorage.ids());
    final results = await Future.wait([
      _service.getStories(),
      _service.getMyStories().catchError((_) => <StoryModel>[]),
    ]);
    final all = results[0] as List<StoryUserModel>;
    myStories = (results[1] as List<StoryModel>)
        .where((s) => s.isActive)
        .toList();
    users =
        [
            for (final u in all)
              // Ҳамаи story-ҳояш кӯҳна шудаанд — доираро нишон намедиҳем.
              if (u.userId != myUserId && !_allExpired(u)) _active(u),
          ]
          // Дидашудаҳо ба охир.
          ..sort((a, b) => (isSeen(a) ? 1 : 0).compareTo(isSeen(b) ? 1 : 0));
  });

  bool _allExpired(StoryUserModel u) =>
      u.stories.isNotEmpty && !u.stories.any((s) => s.isActive);

  /// Танҳо story-ҳои 24 соати охир — ҳамонҳое, ки viewer нишон медиҳад.
  StoryUserModel _active(StoryUserModel u) => StoryUserModel(
    userId: u.userId,
    userName: u.userName,
    userImage: u.userImage,
    stories: u.stories.where((s) => s.isActive).toList(),
  );

  /// Пас аз бастани story: дидашудаҳоро аз хотира мегирем ва тартиб медиҳем.
  Future<void> markSeen(String userId) async {
    _seenUsers.add(userId);
    _seenStories.addAll(await StorySeenStorage.ids());
    users.sort((a, b) => (isSeen(a) ? 1 : 0).compareTo(isSeen(b) ? 1 : 0));
    update();
  }

  /// POST /Story/AddStories. `true` — бор шуд.
  Future<bool> addStory(ApiFile image) async {
    isUploading = true;
    update();
    try {
      await _service.addStory(image);
      myStories = await _service.getMyStories();
      return true;
    } catch (_) {
      return false;
    } finally {
      isUploading = false;
      update();
    }
  }
}
