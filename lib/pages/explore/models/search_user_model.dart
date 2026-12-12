import 'package:team3/shared/helpers/json_reader.dart';

/// Корбар дар натиҷаи `/User/get-users` ва дар таърихи корбарон.
///
/// Ҷавоби воқеӣ: `{ id, avatar, fullName, subscribersCount, userName }`
class SearchUserModel {
  SearchUserModel({
    required this.id,
    required this.userName,
    required this.fullName,
    required this.avatar,
    required this.subscribersCount,
  });

  final String id;
  final String userName;
  final String fullName;
  final String avatar;
  final int subscribersCount;

  factory SearchUserModel.fromJson(Map<String, dynamic> json) =>
      SearchUserModel(
        id: JsonReader.string(json, const ['id', 'userId']),
        userName: JsonReader.string(json, const ['userName']),
        fullName: JsonReader.string(json, const ['fullName', 'name']).trim(),
        avatar: JsonReader.avatar(json, const ['avatar', 'image', 'userPhoto']),
        subscribersCount: JsonReader.integer(json, const ['subscribersCount']),
      );
}
