// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МАЪЛУМОТИ ПУРРАИ ПОСТ/REELS барои плеери калон дар чат
// (вақте reels-и фиристодашударо пахш мекунед).
// Соҳиб, файл, матн, лайкҳо (ман лайк кардам?), сабт, шарҳҳо.
// Номи майдонҳо дар сервер гоҳ фарқ мекунанд — бинобар ин якчанд калид санҷида мешавад.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================

// ▶ ЯК ШАРҲ.
class ReelComment {
  final int id;
  final String userId;
  final String userName;
  final String userImage;
  final String text;
  final DateTime? date;

  const ReelComment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.text,
    this.date,
  });

  ReelComment withUser(String name, String image) => ReelComment(
    id: id,
    userId: userId,
    userName: name,
    userImage: userImage.isEmpty ? image : userImage,
    text: text,
    date: date,
  );

  // Ҷавоб ба шарҳ дар сервер нест — мисли саҳифаи асосӣ «@username матн».
  static final _mention = RegExp(r'^@(\S+)\s*');

  /// Ба кӣ ҷавоб аст («@ali салом» → «ali»), ё null.
  String? get replyToName => _mention.firstMatch(text)?.group(1);

  factory ReelComment.fromJson(Map<String, dynamic> j) => ReelComment(
    id: _int(j, const ['postCommentId', 'commentId', 'id']),
    userId: _str(j, const ['userId']),
    userName: _str(j, const ['userName']),
    userImage: _str(j, const ['userImage', 'userAvatar', 'avatar']),
    text: _str(j, const ['comment', 'text']),
    date: DateTime.tryParse(
      _str(j, const ['dateCommented', 'createdAt', 'date']),
    )?.toLocal(),
  );
}

// ▶ ШОХАИ ШАРҲ: шарҳи асосӣ + ҷавобҳояш (мисли Instagram).
class CommentThread {
  final ReelComment root;
  final List<ReelComment> replies = [];
  CommentThread(this.root);

  // ▶ Шарҳҳоро ба шохаҳо ҷудо мекунад: «@name …» — ҷавоб ба охирин шарҳи
  //   name (ё ба шохаи ҷавоби ӯ). Агар name ёфт нашавад — шарҳи асосӣ.
  static List<CommentThread> build(List<ReelComment> all) {
    final sorted = [...all]
      ..sort((a, b) {
        final da = a.date, db = b.date;
        if (da != null && db != null) return da.compareTo(db);
        return a.id.compareTo(b.id);
      });
    final threads = <CommentThread>[];
    final byAuthor = <String, CommentThread>{}; // охирин шохаи ҳар муаллиф
    for (final c in sorted) {
      final to = c.replyToName?.toLowerCase();
      final parent = to == null ? null : byAuthor[to];
      final CommentThread t;
      if (parent != null) {
        parent.replies.add(c);
        t = parent;
      } else {
        t = CommentThread(c);
        threads.add(t);
      }
      if (c.userName.isNotEmpty) byAuthor[c.userName.toLowerCase()] = t;
    }
    return threads;
  }
}

// ▶ ПОСТ / REELS.
class ReelDetails {
  final int postId;
  final String userId;
  final String userName;
  final String userImage;
  final String file;
  final String caption;
  int likeCount;
  bool isLiked;
  bool isFavorite;
  final int viewCount;
  final List<ReelComment> comments;

  ReelDetails({
    required this.postId,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.file,
    required this.caption,
    required this.likeCount,
    required this.isLiked,
    required this.isFavorite,
    required this.viewCount,
    required this.comments,
  });

  // ▶ Видео аст ё сурат?
  bool get isVideo {
    final f = file.toLowerCase();
    return f.endsWith('.mp4') || f.endsWith('.mov') || f.endsWith('.webm');
  }

  // ▶ JSON аз /Post/get-post-by-id → ReelDetails.
  factory ReelDetails.fromJson(Map<String, dynamic> j, int fallbackId) {
    final imgs = j['images'] ?? j['files'];
    var file = '';
    if (imgs is List && imgs.isNotEmpty) {
      final first = imgs.first;
      file = first is Map
          ? (first['fileName'] ?? first['images'] ?? first['path'] ?? '')
                .toString()
          : first.toString();
    } else if (imgs is String) {
      file = imgs;
    }
    final title = _str(j, const ['title']);
    final content = _str(j, const ['content']);
    final rawComments = j['comments'] ?? j['postComments'];
    final comments = <ReelComment>[
      if (rawComments is List)
        for (final c in rawComments)
          if (c is Map) ReelComment.fromJson(c.cast<String, dynamic>()),
    ];
    return ReelDetails(
      postId: _int(j, const ['postId', 'id']) == 0
          ? fallbackId
          : _int(j, const ['postId', 'id']),
      userId: _str(j, const ['userId']),
      userName: _str(j, const ['userName']),
      userImage: _str(j, const ['userImage', 'userAvatar', 'avatar']),
      file: file,
      caption: [title, content].where((s) => s.isNotEmpty).join('\n'),
      likeCount: _int(j, const ['postLikeCount', 'likeCount', 'likes']),
      isLiked: _bool(j, const ['postLike', 'isLiked', 'liked']),
      isFavorite: _bool(j, const ['postFavorite', 'isFavorite', 'favorite']),
      viewCount: _int(j, const ['postView', 'viewCount', 'views']),
      comments: comments,
    );
  }
}

// ▶ Ёрдамчиҳо: аввалин калиде, ки дар JSON ҳаст.
dynamic _first(Map<String, dynamic> j, List<String> keys) {
  for (final k in keys) {
    if (j[k] != null) return j[k];
  }
  return null;
}

String _str(Map<String, dynamic> j, List<String> keys) =>
    _first(j, keys)?.toString() ?? '';

int _int(Map<String, dynamic> j, List<String> keys) {
  final v = _first(j, keys);
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is List) return v.length;
  return int.tryParse('${v ?? ''}') ?? 0;
}

bool _bool(Map<String, dynamic> j, List<String> keys) {
  final v = _first(j, keys);
  if (v is bool) return v;
  if (v is num) return v != 0;
  return '$v'.toLowerCase() == 'true';
}
