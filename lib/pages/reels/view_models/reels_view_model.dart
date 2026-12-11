import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/pages/reels/services/reels_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class ReelsViewModel extends BaseViewModel {
  ReelsViewModel({ReelsService? service})
    : _service = service ?? ReelsService();

  final ReelsService _service;

  List<ReelModel> reels = [];

  Future<void> load() => run(() async {
    reels = await _service.getReels();
  });

  void onPageChanged(int index) {
    if (index < reels.length) _service.view(reels[index].id).ignore();
  }

  Future<void> toggleLike(ReelModel reel) async {
    reel.isLiked = !reel.isLiked;
    reel.likeCount += reel.isLiked ? 1 : -1;
    update();
    await _service.like(reel.id);
  }

  // TODO(reels): loadMore, comments bottom sheet, favorite.
}
