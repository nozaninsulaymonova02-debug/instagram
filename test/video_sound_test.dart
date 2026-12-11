import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/pages/reels/services/reels_service.dart';
import 'package:team3/pages/reels/view_models/reels_view_model.dart';
import 'package:team3/shared/helpers/video_sound.dart';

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
}
