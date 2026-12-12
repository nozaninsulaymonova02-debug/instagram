import 'package:team3/shared/helpers/json_reader.dart';

class CommentModel {
  CommentModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.text,
    required this.createdAt,
  });

  final int id;
  final String userId;
  final String userName;
  final String userImage;
  final String text;
  final DateTime? createdAt;

  factory CommentModel.fromJson(Map<String, dynamic> json) => CommentModel(
    id: JsonReader.integer(json, const ['postCommentId', 'commentId', 'id']),
    userId: JsonReader.string(json, const ['userId']),
    userName: JsonReader.string(json, const ['userName']),
    userImage: JsonReader.avatar(json),
    text: JsonReader.string(json, const ['comment', 'text']),
    createdAt: JsonReader.date(json, const ['dateCommented', 'createdAt']),
  );
}
