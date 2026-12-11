import 'package:team3/pages/profile/models/picked_media_model.dart';
import 'package:team3/pages/profile/services/profile_storage.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

/// Галереяи сиёҳ: «Недавние», «Выбрать», «Черновики», REELS/ПУБЛИКАЦИЯ/ИСТОРИЯ.
class GalleryViewModel extends BaseViewModel {
  GalleryViewModel(this.mode, {ProfileStorage? storage})
    : _storage = storage ?? ProfileStorage();

  final ProfileStorage _storage;

  CreateMode mode;
  List<PickedMediaModel> _recent = [];
  List<PostDraftModel> drafts = [];
  bool multiSelect = false;
  final List<PickedMediaModel> selected = [];

  /// Reels — танҳо видео, История — танҳо расм, Публикация — ҳарду.
  List<PickedMediaModel> get recent => switch (mode) {
    CreateMode.reel => _recent.where((m) => m.isVideo).toList(),
    CreateMode.story => _recent.where((m) => !m.isVideo).toList(),
    CreateMode.post => _recent,
  };

  bool get canMultiSelect => mode == CreateMode.post;

  String get title => switch (mode) {
    CreateMode.reel => 'New reel',
    CreateMode.post => 'New post',
    CreateMode.story => 'Add to story',
  };

  Future<void> load() async {
    _recent = await _storage.recentMedia();
    drafts = await _storage.drafts();
    update();
  }

  void setMode(CreateMode value) {
    mode = value;
    multiSelect = false;
    selected.clear();
    update();
  }

  void toggleMultiSelect() {
    multiSelect = !multiSelect;
    selected.clear();
    update();
  }

  /// Рақами интихоб (1, 2, 3...) ё 0.
  int indexOf(PickedMediaModel m) => selected.indexOf(m) + 1;

  void toggle(PickedMediaModel m) {
    if (selected.contains(m)) {
      selected.remove(m);
    } else if (selected.length < 10) {
      selected.add(m);
    }
    update();
  }

  /// Медиаи нав аз галерея/камера → ба «Недавние».
  Future<void> remember(List<PickedMediaModel> media) async {
    await _storage.addRecent(media);
    await load();
  }

  Future<void> deleteDraft(PostDraftModel draft) async {
    await _storage.removeDraft(draft);
    await load();
  }
}
