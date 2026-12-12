import 'package:team3/shared/helpers/json_reader.dart';

/// Як нафар дар рӯйхати followers / following.
class FollowUserModel {
  FollowUserModel({
    required this.userId,
    required this.userName,
    required this.fullName,
    required this.image,
  });

  final String userId;
  final String userName;
  final String fullName;
  final String image;

  factory FollowUserModel.fromJson(Map<String, dynamic> json) {
    final short = JsonReader.map(json['userShortInfo']);
    final source = short.isEmpty ? json : short;
    return FollowUserModel(
      userId: JsonReader.string(source, const ['userId', 'id']),
      userName: JsonReader.string(source, const ['userName']),
      fullName: JsonReader.string(source, const ['fullName', 'name']),
      image: JsonReader.avatar(source, const ['userPhoto', 'image', 'avatar']),
    );
  }
}
