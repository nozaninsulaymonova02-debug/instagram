import 'package:team3/shared/helpers/json_reader.dart';

/// Ҷавоби `/UserProfile/get-my-profile` ва `get-user-profile-by-id`.
class ProfileModel {
  ProfileModel({
    required this.userId,
    required this.userName,
    required this.fullName,
    required this.about,
    required this.image,
    required this.postCount,
    required this.subscribersCount,
    required this.subscriptionsCount,
  });

  final String userId;
  final String userName;
  final String fullName;
  final String about;
  final String image;
  final int postCount;
  int subscribersCount;
  final int subscriptionsCount;

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
    userId: JsonReader.string(json, const ['userId', 'id']),
    userName: JsonReader.string(json, const ['userName']),
    fullName: JsonReader.string(json, const ['fullName', 'firstName']),
    about: JsonReader.string(json, const ['about']),
    image: JsonReader.string(json, const ['image', 'avatar']),
    postCount: JsonReader.integer(json, const ['postCount']),
    subscribersCount: JsonReader.integer(json, const ['subscribersCount']),
    subscriptionsCount: JsonReader.integer(json, const ['subscriptionsCount']),
  );
}
