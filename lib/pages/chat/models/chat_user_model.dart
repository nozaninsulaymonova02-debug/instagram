import 'package:team3/shared/helpers/json_reader.dart';

/// Корбар дар ҷустуҷӯи «Паёми нав» (`/User/get-users`).
class ChatUserModel {
  const ChatUserModel({
    required this.id,
    required this.userName,
    required this.fullName,
    required this.image,
  });

  final String id;
  final String userName;
  final String fullName;
  final String image;

  factory ChatUserModel.fromJson(Map<String, dynamic> json) => ChatUserModel(
    id: JsonReader.string(json, const ['id', 'userId']),
    userName: JsonReader.string(json, const ['userName']),
    fullName: JsonReader.string(json, const ['fullName']),
    image: JsonReader.string(json, const ['avatar', 'image', 'userImage']),
  );
}
