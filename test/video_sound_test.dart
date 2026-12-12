import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/pages/reels/services/reels_service.dart';
import 'package:team3/pages/reels/view_models/reels_view_model.dart';
import 'package:team3/shared/helpers/video_sound.dart';
import 'package:team3/shared/storage/story_seen_storage.dart';

ReelModel _reel(int id) => ReelModel(
  id: id,
  userId: 'u$id',
  userName: 'user$id',
  userImage: '',
  content: '',
  video: 'v$id.mp4',
  likeCount: 0,
  commentCount: 0,
  viewCount: 0,
  isLiked: false,
  isFavorite: false,
  isFollowing: false,
  comments: const [],
);

class _FakeReels extends ReelsService {
  @override
  Future<List<ReelModel>> getReels({int page = 1, int pageSize = 10}) async => [
    _reel(1),
    _reel(2),
    _reel(3),
  ];

  @override
  Future<ReelModel> getPost(int id) async => _reel(id);

  @override
  Future<void> view(int postId) async {}

  @override
  Future<void> like(int postId) async {}

  /// u2 story дорад (id 5).
  @override
  Future<Map<String, Set<int>>> getStoryRings() async => {
    'u2': {5},
  };
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('тугмаи овози телефон видеоро бо овоз мекунад', (tester) async {
    VideoSound.init();
    VideoSound.muted.value = true;
    await tester.sendKeyEvent(LogicalKeyboardKey.audioVolumeUp);
    expect(VideoSound.muted.value, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.audioVolumeMute);
    expect(VideoSound.muted.value, isTrue);
  });

  test('Reels аз видеои Home сар мекунад', () async {
    final vm = ReelsViewModel(service: _FakeReels(), initialPostId: 3);
    await vm.load();
    expect(vm.current, 2);

    // Дар рӯйхат набошад — аз сервер гирифта, аввал гузошта мешавад.
    final other = ReelsViewModel(service: _FakeReels(), initialPostId: 9);
    await other.load();
    expect(other.current, 0);
    expect(other.shown.first.id, 9);
  });

  test('like-и reel баъд аз бозгашт ҳам мемонад', () async {
    final vm = ReelsViewModel(service: _FakeReels());
    await vm.load();
    await vm.toggleLike(vm.shown[1]);

    final again = ReelsViewModel(service: _FakeReels());
    await again.load();
    expect(again.shown[1].isLiked, isTrue);
    expect(again.shown[0].isLiked, isFalse);

    await again.toggleLike(again.shown[1]);
    final third = ReelsViewModel(service: _FakeReels());
    await third.load();
    expect(third.shown[1].isLiked, isFalse);
  });

  test(
    'Reels: доираи story танҳо агар story бошад, дидашуда — хокистарӣ',
    () async {
      final vm = ReelsViewModel(service: _FakeReels());
      await vm.load();
      expect(vm.shown[0].hasStory, isFalse);
      expect(vm.shown[1].hasStory, isTrue);
      expect(vm.shown[1].storySeen, isFalse);

      await StorySeenStorage.add(5);
      await vm.refreshStorySeen();
      expect(vm.shown[1].storySeen, isTrue);
    },
  );
}
