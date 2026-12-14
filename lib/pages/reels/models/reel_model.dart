import 'package:team3/shared/helpers/json_reader.dart';
import 'package:team3/shared/helpers/reply_marker.dart';

/// Як reel аз `/Post/get-reels`.
///
/// Ҷавоби воқеӣ (санҷида шуд):
/// `{ postId, userId, userName, userImage, isSubscriber,
///    images: "x.mp4", postLike, postLikeCount, commentCount,
///    comments: [...], postView, postFavorite, title, content, datePublished }`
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
    required this.viewCount,
    required this.isLiked,
    required this.isFavorite,
    required this.isFollowing,
    required this.comments,
    this.date,
  });

  final int id;

  /// Санаи нашр (`datePublished`) — «19 hours ago» дар варақаи шарҳҳо.
  final DateTime? date;
  final String userId;
  final String userName;
  final String userImage;
  final String content;

  /// Номи файли видео (бо [ApiConfig.mediaCandidates] суроға месозед).
  final String video;
  final int viewCount;

  // Тағйирёбанда — ViewModel онҳоро пас аз амал иваз мекунад.
  int likeCount;
  int commentCount;
  bool isLiked;
  bool isFavorite;
  bool isFollowing;

  /// Ман ин reel-ро repost кардаам (дар дастгоҳ, ниг. RepostStorage).
  bool isReposted = false;

  /// Story-ҳои зиндаи муаллиф (24 соат) — доира дар atrofi расм.
  Set<int> storyIds = {};

  /// Ҳамаи story-ҳои муаллифро дидаам — доира хокистарӣ.
  bool storySeen = false;

  bool get hasStory => storyIds.isNotEmpty;
  final List<ReelCommentModel> comments;

  factory ReelModel.fromJson(Map<String, dynamic> json) {
    final files = JsonReader.strings(json, const ['images', 'files']);
    final comments = JsonReader.list(json['comments'])
        .map(ReelCommentModel.fromJson)
        .toList();
    final content = JsonReader.string(json, const ['content']);
    return ReelModel(
      id: JsonReader.integer(json, const ['postId', 'id']),
      userId: JsonReader.string(json, const ['userId']),
      userName: JsonReader.string(json, const ['userName']),
      userImage: JsonReader.avatar(json),
      content: content.isNotEmpty
          ? content
          : JsonReader.string(json, const ['title']),
      video: files.isEmpty ? '' : files.first,
      likeCount: JsonReader.integer(json, const ['postLikeCount', 'likeCount']),
      commentCount: json['commentCount'] != null
          ? JsonReader.integer(json, const ['commentCount'])
          : comments.length,
      viewCount: JsonReader.integer(json, const ['postView', 'viewCount']),
      isLiked: JsonReader.boolean(json, const ['postLike', 'isLiked']),
      isFavorite: JsonReader.boolean(json, const ['postFavorite']),
      isFollowing: JsonReader.boolean(json, const ['isSubscriber']),
      comments: comments,
      date: JsonReader.date(json, const ['datePublished']),
    );
  }
}

/// Шарҳ дар reel: `{ postCommentId, userId, userName, userImage, dateCommented, comment }`.
class ReelCommentModel {
  ReelCommentModel({
    required this.id,
    required this.userName,
    required this.userImage,
    required this.text,
    required this.date,
    this.parentId,
  });

  final int id;
  final String userName;
  final String userImage;
  final String text;
  final DateTime? date;

  /// id-и шарҳе, ки ба он ҷавоб дода шудааст (нишонаи ноаён дар матн).
  final int? parentId;

  /// Like-и ман (дар дастгоҳ, ниг. CommentLikeStorage).
  bool isLiked = false;

  /// Сервер шумораи like-и шарҳро намедиҳад — танҳо like-и худам (0 ё 1).
  int get likeCount => isLiked ? 1 : 0;

  /// Агар матн бо `@ном` сар шавад — ин ҷавоб ба он кас аст.
  bool get isReply => RegExp(r'^@[^\s@]+').hasMatch(text);

  /// Номи касе, ки ба ӯ ҷавоб медиҳанд (`@ali салом` → `ali`).
  String get mention {
    if (!isReply) return '';
    final end = text.indexOf(' ');
    return text.substring(1, end < 0 ? text.length : end);
  }

  factory ReelCommentModel.fromJson(Map<String, dynamic> json) =>
      ReelCommentModel(
        id: JsonReader.integer(json, const ['postCommentId', 'id']),
        userName: JsonReader.string(json, const ['userName']),
        userImage: JsonReader.avatar(json),
        text: ReplyMarker.strip(
          JsonReader.string(json, const ['comment', 'text']),
        ),
        date: JsonReader.date(json, const ['dateCommented']),
        parentId: ReplyMarker.parentOf(
          JsonReader.string(json, const ['comment', 'text']),
        ),
      );
}
