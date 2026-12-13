/// Навъи огоҳӣ.
enum NotificationKind { follow, like, comment }

/// Як огоҳӣ дар саҳифаи ❤ (Notifications).
/// Сервер endpoint-и огоҳӣ надорад — онҳо дар дастгоҳ аз рӯи тағйирот сохта мешаванд.
class NotificationModel {
  NotificationModel({
    required this.kind,
    required this.time,
    this.userId = '',
    this.userName = '',
    this.userImage = '',
    this.postId = 0,
    this.text = '',
    this.count = 1,
  });

  final NotificationKind kind;
  final DateTime time;

  /// Кӣ follow/шарҳ кард (like-ҳо ном надоранд).
  final String userId;
  final String userName;
  final String userImage;
  final int postId;

  /// Матни шарҳ.
  final String text;

  /// Чанд like-и нав.
  final int count;

  Map<String, dynamic> toJson() => {
    'k': kind.name,
    't': time.millisecondsSinceEpoch,
    'u': userId,
    'n': userName,
    'i': userImage,
    'p': postId,
    'x': text,
    'c': count,
  };

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        kind: NotificationKind.values.firstWhere(
          (k) => k.name == json['k'],
          orElse: () => NotificationKind.follow,
        ),
        time: DateTime.fromMillisecondsSinceEpoch(
          (json['t'] as num?)?.toInt() ?? 0,
        ),
        userId: '${json['u'] ?? ''}',
        userName: '${json['n'] ?? ''}',
        userImage: '${json['i'] ?? ''}',
        postId: (json['p'] as num?)?.toInt() ?? 0,
        text: '${json['x'] ?? ''}',
        count: (json['c'] as num?)?.toInt() ?? 1,
      );
}
