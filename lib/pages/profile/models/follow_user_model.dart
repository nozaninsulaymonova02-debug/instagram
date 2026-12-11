import 'package:team3/shared/helpers/json_reader.dart';

/// Як нафар дар рӯйхати followers / following.
class FollowUserModel {
  FollowUserModel({
    required this.userId,
    required this.userName,
    required this.image,
  });

  final String userId;
  final String userName;
  final String image;

  factory FollowUserModel.fromJson(Map<String, dynamic> json) {
    final short = JsonReader.map(json['userShortInfo']);
    final source = short.isEmpty ? json : short;
    return FollowUserModel(
      userId: JsonReader.string(source, const ['userId', 'id']),
      userName: JsonReader.string(source, const ['userName']),
      image: JsonReader.string(source, const ['userPhoto', 'image', 'avatar']),
    );
  }
}
