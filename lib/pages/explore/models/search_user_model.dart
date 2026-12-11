import 'package:team3/shared/helpers/json_reader.dart';

class SearchUserModel {
  SearchUserModel({
    required this.id,
    required this.userName,
    required this.fullName,
    required this.avatar,
  });

  final String id;
  final String userName;
  final String fullName;
  final String avatar;

  factory SearchUserModel.fromJson(Map<String, dynamic> json) =>
      SearchUserModel(
        id: JsonReader.string(json, const ['id', 'userId']),
        userName: JsonReader.string(json, const ['userName']),
        fullName: JsonReader.string(json, const ['fullName', 'name']),
        avatar: JsonReader.string(json, const ['avatar', 'image', 'userPhoto']),
      );
}
