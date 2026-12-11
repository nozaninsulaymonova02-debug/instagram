import 'package:team3/pages/explore/models/explore_post_model.dart';
import 'package:team3/pages/explore/models/search_user_model.dart';
import 'package:team3/pages/explore/services/explore_service.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';

class ExploreViewModel extends BaseViewModel {
  ExploreViewModel({ExploreService? service})
    : _service = service ?? ExploreService();

  final ExploreService _service;

  List<ExplorePostModel> posts = [];
  List<SearchUserModel> users = [];
  String query = '';

  bool get isSearching => query.isNotEmpty;

  Future<void> load() => run(() async {
    posts = await _service.getPosts();
  });

  Future<void> search(String text) async {
    query = text.trim();
    if (query.isEmpty) {
      users = [];
      update();
      return;
    }
    await run(() async {
      users = await _service.searchUsers(query);
    });
  }

  /// Вақте корбарро аз натиҷа интихоб кард — ба таърих илова мекунем.
  Future<void> openUser(SearchUserModel user) =>
      _service.addUserSearchHistory(user.id);

  // TODO(explore): нишон додани таърих вақте майдон холӣ аст, нест кардани таърих, debounce.
}
