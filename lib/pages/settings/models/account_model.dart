import 'package:team3/shared/helpers/json_reader.dart';

/// Маълумоти шахсӣ аз `/UserProfile/get-my-profile` (барои «Центр аккаунтов»).
class AccountModel {
  const AccountModel({
    required this.userName,
    required this.fullName,
    required this.image,
    required this.gender,
    required this.email,
  });

  final String userName;
  final String fullName;
  final String image;
  final String gender;
  final String email;

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    final g = '${json['gender'] ?? ''}'.toLowerCase();
    return AccountModel(
      userName: JsonReader.string(json, const ['userName']),
      fullName: JsonReader.string(json, const ['fullName', 'firstName']),
      image: JsonReader.avatar(json, const ['image', 'avatar', 'userPhoto']),
      gender: switch (g) {
        '0' || 'male' => 'Мужской',
        '1' || 'female' => 'Женский',
        _ => '',
      },
      email: JsonReader.string(json, const ['email']),
    );
  }
}
