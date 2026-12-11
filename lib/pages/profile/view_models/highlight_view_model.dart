import 'package:team3/pages/profile/models/highlight_model.dart';
import 'package:team3/pages/profile/services/profile_service.dart';
import 'package:team3/pages/profile/services/profile_storage.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

/// «Актуальное»: интихоби stories аз архив → ном → сабт.
class HighlightViewModel extends BaseViewModel {
  HighlightViewModel({ProfileService? service, ProfileStorage? storage})
    : _service = service ?? ProfileService(),
      _storage = storage ?? ProfileStorage();

  final ProfileService _service;
  final ProfileStorage _storage;

  List<ProfileStoryModel> stories = [];
  final List<ProfileStoryModel> selected = [];

  Future<void> load() => run(() async {
    stories = await _service.getMyStories();
  });

  int indexOf(ProfileStoryModel s) => selected.indexOf(s) + 1;

  void toggle(ProfileStoryModel s) {
    selected.contains(s) ? selected.remove(s) : selected.add(s);
    update();
  }

  Future<void> save(String title) async {
    final list = await _storage.highlights();
    await _storage.saveHighlights([
      ...list,
      HighlightModel(
        id: DateTime.now().millisecondsSinceEpoch,
        title: title.trim().isEmpty ? 'Highlights' : title.trim(),
        files: [for (final s in selected) s.file],
      ),
    ]);
  }
}
