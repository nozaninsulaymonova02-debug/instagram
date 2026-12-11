import 'package:team3/shared/helpers/json_reader.dart';

/// Ҳам таърихи матн (`get-search-histories`) ва ҳам таърихи корбарон (`get-user-search-histories`).
class SearchHistoryModel {
  SearchHistoryModel({
    required this.id,
    required this.text,
    required this.userId,
  });

  final int id;
  final String text;
  final String userId;

  factory SearchHistoryModel.fromJson(Map<String, dynamic> json) =>
      SearchHistoryModel(
        id: JsonReader.integer(json, const ['id']),
        text: JsonReader.string(json, const ['text', 'userName']),
        userId: JsonReader.string(json, const ['userSearchId', 'userId']),
      );
}
