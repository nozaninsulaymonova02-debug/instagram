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

  /// Сервер «ҷавоб» надорад: ҷавоб — шарҳе, ки бо `@ном` сар мешавад.
  bool get isReply => RegExp(r'^@[^\s@]+').hasMatch(text);

  /// Номи касе, ки ба ӯ ҷавоб медиҳанд (`@ali салом` → `ali`).
  String get mention {
    if (!isReply) return '';
    final end = text.indexOf(' ');
    return text.substring(1, end < 0 ? text.length : end);
  }

  factory CommentModel.fromJson(Map<String, dynamic> json) => CommentModel(
    id: JsonReader.integer(json, const ['postCommentId', 'commentId', 'id']),
    userId: JsonReader.string(json, const ['userId']),
    userName: JsonReader.string(json, const ['userName']),
    userImage: JsonReader.avatar(json),
    text: JsonReader.string(json, const ['comment', 'text']),
    createdAt: JsonReader.date(json, const ['dateCommented', 'createdAt']),
  );
}
