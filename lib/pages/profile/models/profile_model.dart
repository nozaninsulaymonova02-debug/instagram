import 'package:team3/shared/helpers/json_reader.dart';

/// Ҷавоби `/UserProfile/get-my-profile` ва `get-user-profile-by-id`.
class ProfileModel {
  ProfileModel({
    required this.userId,
    required this.userName,
    required this.fullName,
    required this.about,
    required this.image,
    required this.gender,
    required this.postCount,
    required this.subscribersCount,
    required this.subscriptionsCount,
  });

  final String userId;
  final String userName;
  final String fullName;
  final String about;
  final String image;

  /// 0 — мард, 1 — зан, null — маълум нест.
  final int? gender;
  final int postCount;
  int subscribersCount;
  int subscriptionsCount;

  ProfileModel copyWith({String? about, String? image, int? gender}) =>
      ProfileModel(
        userId: userId,
        userName: userName,
        fullName: fullName,
        about: about ?? this.about,
        image: image ?? this.image,
        gender: gender ?? this.gender,
        postCount: postCount,
        subscribersCount: subscribersCount,
        subscriptionsCount: subscriptionsCount,
      );

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final first = JsonReader.string(json, const ['fullName', 'firstName']);
    final last = JsonReader.string(json, const ['lastName']);
    return ProfileModel(
      userId: JsonReader.string(json, const ['userId', 'id']),
      userName: JsonReader.string(json, const ['userName']),
      fullName: [first, last].where((s) => s.isNotEmpty).join(' '),
      about: JsonReader.string(json, const ['about']),
      image: JsonReader.avatar(json, const ['image', 'avatar', 'userPhoto']),
      gender: parseGender(json['gender']),
      postCount: JsonReader.integer(json, const ['postCount']),
      subscribersCount: JsonReader.integer(json, const ['subscribersCount']),
      subscriptionsCount: JsonReader.integer(json, const [
        'subscriptionsCount',
      ]),
    );
  }

  /// Сервер gender-ро ҳам рақам (0/1) ва ҳам матн ("Male") фиристода метавонад.
  static int? parseGender(dynamic value) {
    if (value is int) return value;
    final text = '${value ?? ''}'.toLowerCase();
    if (text == '0' || text == 'male') return 0;
    if (text == '1' || text == 'female') return 1;
    return null;
  }
}
