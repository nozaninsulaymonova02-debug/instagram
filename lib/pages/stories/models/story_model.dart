import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/helpers/story_age.dart';

/// Аз схемаи Swagger `GetStoryDto`:
/// id, fileName, postId, createAt, userId, userAvatar, viewerDto{userName,name,viewCount,viewLike}.
class StoryModel {
  StoryModel({
    required this.id,
    required this.fileName,
    required this.postId,
    required this.createdAt,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.viewCount,
    required this.likeCount,
  });

  final int id;
  final String fileName;
  final int postId;
  final DateTime? createdAt;
  final String userId;
  final String userName;
  final String userAvatar;
  final int viewCount;
  final int likeCount;

  /// Story 24 соат зинда аст (мисли Instagram) — кӯҳнаҳоро нишон намедиҳем.
  bool get isActive => isStoryActive(createdAt);

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    final viewer = JsonReader.map(json['viewerDto']);
    final name = JsonReader.string(json, const ['userName', 'name']);
    return StoryModel(
      id: JsonReader.integer(json, const ['id', 'storyId']),
      fileName: JsonReader.string(json, const ['fileName', 'image', 'file']),
      postId: JsonReader.integer(json, const ['postId']),
      createdAt: JsonReader.date(json, const ['createAt', 'createdAt']),
      userId: JsonReader.string(json, const ['userId']),
      userName: name.isNotEmpty
          ? name
          : JsonReader.string(viewer, const ['userName', 'name']),
      userAvatar: JsonReader.avatar(json).isNotEmpty
          ? JsonReader.avatar(json)
          : JsonReader.avatar(viewer),
      viewCount: JsonReader.integer(viewer, const ['viewCount']),
      likeCount: JsonReader.integer(viewer, const ['viewLike']),
    );
  }
}
