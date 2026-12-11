import 'package:team3/shared/helpers/json_reader.dart';

class ReelModel {
  ReelModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.content,
    required this.video,
    required this.likeCount,
    required this.commentCount,
    required this.isLiked,
  });

  final int id;
  final String userId;
  final String userName;
  final String userImage;
  final String content;

  /// Номи файли видео (бо [ApiConfig.imageUrl] суроға месозед).
  final String video;
  int likeCount;
  final int commentCount;
  bool isLiked;

  factory ReelModel.fromJson(Map<String, dynamic> json) {
    final files = JsonReader.strings(json, const ['images', 'files']);
    return ReelModel(
      id: JsonReader.integer(json, const ['postId', 'id']),
      userId: JsonReader.string(json, const ['userId']),
      userName: JsonReader.string(json, const ['userName']),
      userImage: JsonReader.string(json, const ['userImage', 'userAvatar']),
      content: JsonReader.string(json, const ['content', 'title']),
      video: files.isEmpty ? '' : files.first,
      likeCount: JsonReader.integer(json, const ['postLikeCount', 'likeCount']),
      commentCount: JsonReader.integer(json, const [
        'commentCount',
        'comments',
      ]),
      isLiked: JsonReader.boolean(json, const ['postLike', 'isLiked']),
    );
  }
}
