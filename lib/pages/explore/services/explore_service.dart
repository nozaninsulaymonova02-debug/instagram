import 'package:team3/pages/explore/models/explore_post_model.dart';
import 'package:team3/pages/explore/models/search_history_model.dart';
import 'package:team3/pages/explore/models/search_user_model.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/helpers/json_reader.dart';

/// Explore grid + ҷустуҷӯ + ҳамаи 8 endpoint-и таърихи ҷустуҷӯ.
class ExploreService {
  final ApiClient _api = ApiClient.instance;

  /// GET /Post/get-posts — ҳамаи постҳо барои grid.
  Future<List<ExplorePostModel>> getPosts({
    int page = 1,
    int pageSize = 30,
  }) async {
    final data = await _api.get(
      '/Post/get-posts',
      query: {'PageNumber': page, 'PageSize': pageSize},
    );
    return JsonReader.list(data).map(ExplorePostModel.fromJson).toList();
  }

  /// GET /User/get-users?UserName=
  Future<List<SearchUserModel>> searchUsers(String userName) async {
    final data = await _api.get(
      '/User/get-users',
      query: {'UserName': userName, 'PageSize': 30},
    );
    return JsonReader.list(data).map(SearchUserModel.fromJson).toList();
  }

  // ---- Таърихи матн ----
  /// POST /User/add-search-history?Text=
  Future<void> addSearchHistory(String text) =>
      _api.post('/User/add-search-history', query: {'Text': text});

  /// GET /User/get-search-histories
  Future<List<SearchHistoryModel>> getSearchHistories() async {
    final data = await _api.get('/User/get-search-histories');
    return JsonReader.list(data).map(SearchHistoryModel.fromJson).toList();
  }

  /// DELETE /User/delete-search-history?id=
  Future<void> deleteSearchHistory(int id) =>
      _api.delete('/User/delete-search-history', query: {'id': id});

  /// DELETE /User/delete-search-histories — ҳамаашро тоза мекунад.
  Future<void> deleteSearchHistories() =>
      _api.delete('/User/delete-search-histories');

  // ---- Таърихи корбарон ----
  /// POST /User/add-user-search-history?UserSearchId=
  Future<void> addUserSearchHistory(String userId) => _api.post(
    '/User/add-user-search-history',
    query: {'UserSearchId': userId},
  );

  /// GET /User/get-user-search-histories
  Future<List<SearchHistoryModel>> getUserSearchHistories() async {
    final data = await _api.get('/User/get-user-search-histories');
    return JsonReader.list(data).map(SearchHistoryModel.fromJson).toList();
  }

  /// DELETE /User/delete-user-search-history?id=
  Future<void> deleteUserSearchHistory(int id) =>
      _api.delete('/User/delete-user-search-history', query: {'id': id});

  /// DELETE /User/delete-user-search-histories
  Future<void> deleteUserSearchHistories() =>
      _api.delete('/User/delete-user-search-histories');
}
