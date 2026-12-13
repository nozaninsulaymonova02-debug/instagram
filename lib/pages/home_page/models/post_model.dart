import 'package:team3/shared/helpers/json_reader.dart';

/// Пост дар лентаи Home. Майдонҳоро бо ҷавоби Swagger (`/Post/get-following-post`) муқоиса кунед.
class PostModel {
  PostModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.title,
    required this.content,
    required this.images,
    required this.likeCount,
    required this.commentCount,
    required this.isLiked,
    required this.isFavorite,
    required this.createdAt,
  });

  final int id;
  final String userId;
  final String userName;
  final String userImage;
  final String title;
  final String content;
  final List<String> images;
  int likeCount;
  int commentCount;
  bool isLiked;
  bool isFavorite;
  final DateTime? createdAt;

  /// Ман ин постро repost кардаам (дар дастгоҳ, ниг. RepostStorage).
  bool isReposted = false;

  factory PostModel.fromJson(Map<String, dynamic> json) => PostModel(
    id: JsonReader.integer(json, const ['postId', 'id']),
    userId: JsonReader.string(json, const ['userId']),
    userName: JsonReader.string(json, const ['userName']),
    userImage: JsonReader.avatar(json, const ['image']),
    title: JsonReader.string(json, const ['title']),
    content: JsonReader.string(json, const ['content']),
    images: JsonReader.strings(json, const ['images', 'files']),
    likeCount: JsonReader.integer(json, const ['postLikeCount', 'likeCount']),
    commentCount: JsonReader.integer(json, const ['commentCount', 'comments']),
    isLiked: JsonReader.boolean(json, const ['postLike', 'isLiked']),
    isFavorite: JsonReader.boolean(json, const ['postFavorite', 'isFavorite']),
    createdAt: JsonReader.date(json, const [
      'datePublished',
      'createdAt',
      'createAt',
    ]),
  );
}
