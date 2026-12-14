import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/helpers/reply_marker.dart';

class CommentModel {
  CommentModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.text,
    required this.createdAt,
    this.parentId,
  });

  final int id;
  final String userId;
  final String userName;
  final String userImage;
  final String text;
  final DateTime? createdAt;

  /// id-и шарҳе, ки ба он ҷавоб дода шудааст (нишонаи ноаён дар матн).
  final int? parentId;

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
    text: ReplyMarker.strip(
      JsonReader.string(json, const ['comment', 'text']),
    ),
    createdAt: JsonReader.date(json, const ['dateCommented', 'createdAt']),
    parentId: ReplyMarker.parentOf(
      JsonReader.string(json, const ['comment', 'text']),
    ),
  );
}
