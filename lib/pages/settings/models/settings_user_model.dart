import 'package:team3/shared/helpers/json_reader.dart';

/// Корбар дар «Близкие друзья», «Заблокированные», «Избранное», «Скрытые».
class SettingsUserModel {
  const SettingsUserModel({
    required this.userId,
    required this.userName,
    required this.fullName,
    required this.image,
  });

  final String userId;
  final String userName;
  final String fullName;
  final String image;

  /// Аз ҷавоби `get-subscribers` / `get-subscriptions`.
  factory SettingsUserModel.fromApi(Map<String, dynamic> json) {
    final short = JsonReader.map(json['userShortInfo']);
    final source = short.isEmpty ? json : short;
    return SettingsUserModel(
      userId: JsonReader.string(source, const ['userId', 'id']),
      userName: JsonReader.string(source, const ['userName']),
      fullName: JsonReader.string(source, const ['fullName', 'name']),
      image: JsonReader.avatar(source, const ['userPhoto', 'image', 'avatar']),
    );
  }

  /// Барои нигоҳ доштан дар телефон.
  factory SettingsUserModel.fromJson(Map<String, dynamic> json) =>
      SettingsUserModel(
        userId: JsonReader.string(json, const ['userId']),
        userName: JsonReader.string(json, const ['userName']),
        fullName: JsonReader.string(json, const ['fullName']),
        image: JsonReader.string(json, const ['image']),
      );

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'userName': userName,
    'fullName': fullName,
    'image': image,
  };
}
