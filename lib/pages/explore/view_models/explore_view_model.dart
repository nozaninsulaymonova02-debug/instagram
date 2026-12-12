import 'dart:async';

import 'package:team3/pages/explore/models/explore_post_model.dart';
import 'package:team3/pages/explore/models/search_history_model.dart';
import 'package:team3/pages/explore/models/search_user_model.dart';
import 'package:team3/pages/explore/services/explore_service.dart';
import 'package:team3/shared/api/api_exception.dart';
import 'package:team3/shared/mvvm/base_view_model.dart';
import 'package:team3/shared/i18n/app_language.dart';

class ExploreViewModel extends BaseViewModel {
  ExploreViewModel({ExploreService? service})
    : _service = service ?? ExploreService();

  final ExploreService _service;

  static const int pageSize = 30;

  // ---- Grid ----
  List<ExplorePostModel> posts = [];

  /// Chips-и боло: «For you» (ҳама), «Photos», «Videos».
  static List<String> get filters => [
    tr('For you', 'Для вас'),
    tr('Photos', 'Фото'),
    tr('Videos', 'Видео'),
  ];
  int filter = 0;

  /// Постҳое, ки бо филтри интихобшуда нишон дода мешаванд.
  List<ExplorePostModel> get shownPosts => switch (filter) {
    1 => posts.where((p) => !p.isVideo).toList(),
    2 => posts.where((p) => p.isVideo).toList(),
    _ => posts,
  };

  void setFilter(int value) {
    if (filter == value) return;
    filter = value;
    update();
  }

  int _page = 1;
  bool hasMore = true;
  bool isLoadingMore = false;

  /// Саҳифаи навбатӣ бор нашуд — дар поёни grid тугмаи «Такрор» нишон дода мешавад.
  String? loadMoreError;

  // ---- Ҷустуҷӯ ----
  /// Майдони ҷустуҷӯ фаъол аст (тугмаи «Отмена» нишон дода мешавад).
  bool isSearchMode = false;
  String query = '';
  List<SearchUserModel> users = [];
  bool isSearchingUsers = false;
  Timer? _debounce;

  // ---- Таърих ----
  List<UserHistoryModel> userHistory = [];
  List<SearchHistoryModel> textHistory = [];

  bool get hasHistory => userHistory.isNotEmpty || textHistory.isNotEmpty;

  /// Grid-ро аз саҳифаи 1 бор мекунад.
  Future<void> load() => run(() async {
    _page = 1;
    loadMoreError = null;
    final items = await _service.getPosts(page: _page, pageSize: pageSize);
    posts = items.where((p) => p.image.isNotEmpty).toList();
    hasMore = items.length == pageSize;
    _page++;
  });

  /// Саҳифаи навбатӣ, вақте корбар ба поён расид.
  Future<void> loadMore() async {
    if (!hasMore || isLoadingMore || isLoading || loadMoreError != null) {
      return;
    }
    isLoadingMore = true;
    update();
    try {
      final items = await _service.getPosts(page: _page, pageSize: pageSize);
      posts = [...posts, ...items.where((p) => p.image.isNotEmpty)];
      hasMore = items.length == pageSize;
      _page++;
    } on ApiException catch (e) {
      // Хато grid-и мавҷударо вайрон намекунад — танҳо поён «Такрор».
      loadMoreError = e.message;
    } catch (e) {
      loadMoreError = tr('Error: $e', 'Ошибка: $e');
    } finally {
      isLoadingMore = false;
      update();
    }
  }

  /// Тугмаи «Такрор» дар поёни grid.
  Future<void> retryLoadMore() {
    loadMoreError = null;
    return loadMore();
  }

  // ---- Ҷустуҷӯ ----

  void enterSearch() {
    if (isSearchMode) return;
    isSearchMode = true;
    update();
    loadHistory();
  }

  void cancelSearch() {
    _debounce?.cancel();
    isSearchMode = false;
    query = '';
    users = [];
    isSearchingUsers = false;
    update();
  }

  /// Ҳар ҳарф — бо таъхири кӯтоҳ, то сервер аз ҳад зиёд дархост нагирад.
  void onQueryChanged(String text) {
    query = text.trim();
    _debounce?.cancel();
    if (query.isEmpty) {
      users = [];
      isSearchingUsers = false;
      update();
      return;
    }
    isSearchingUsers = true;
    update();
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(query));
  }

  Future<void> _search(String text) async {
    try {
      final result = await _service.searchUsers(text);
      if (text != query) return; // корбар аллакай чизи дигар навишт
      users = result;
    } catch (_) {
      users = [];
    } finally {
      if (text == query) {
        isSearchingUsers = false;
        update();
      }
    }
  }

  /// Enter дар клавиатура — матнро ба таърих илова мекунем.
  Future<void> submitQuery(String text) async {
    final value = text.trim();
    if (value.isEmpty) return;
    onQueryChanged(value);
    await _ignoreErrors(() => _service.addSearchHistory(value));
  }

  /// Корбарро интихоб кард — ба таърих илова мекунем.
  Future<void> openUser(SearchUserModel user) =>
      _ignoreErrors(() => _service.addUserSearchHistory(user.id));

  // ---- Таърих ----

  Future<void> loadHistory() async {
    try {
      final results = await Future.wait([
        _service.getUserSearchHistories(),
        _service.getSearchHistories(),
      ]);
      userHistory = results[0] as List<UserHistoryModel>;
      textHistory = (results[1] as List<SearchHistoryModel>)
          .where((h) => h.text.isNotEmpty)
          .toList();
    } catch (_) {
      // Таърих набошад ҳам, ҷустуҷӯ кор мекунад.
    }
    update();
  }

  Future<void> removeUserHistory(UserHistoryModel item) async {
    userHistory = userHistory.where((h) => h.id != item.id).toList();
    update();
    await _ignoreErrors(() => _service.deleteUserSearchHistory(item.id));
  }

  Future<void> removeTextHistory(SearchHistoryModel item) async {
    textHistory = textHistory.where((h) => h.id != item.id).toList();
    update();
    await _ignoreErrors(() => _service.deleteSearchHistory(item.id));
  }

  Future<void> clearHistory() async {
    userHistory = [];
    textHistory = [];
    update();
    await _ignoreErrors(() async {
      await _service.deleteUserSearchHistories();
      await _service.deleteSearchHistories();
    });
  }

  Future<void> _ignoreErrors(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {}
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
