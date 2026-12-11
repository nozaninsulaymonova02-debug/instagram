// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: як СТОРИС (барои ҳалқа дар аватарҳои чат ва нигоҳи кӯтоҳ).
// Ҷавоби /Story/get-stories ду шакл дошта метавонад:
//   1) рӯйхати сторисҳо: [{ id, fileName, createAt, userId, userAvatar, ... }]
//   2) рӯйхати корбарон бо сторисҳо: [{ userId, userName, stories: [...] }]
// parseStories ҳар дуро мефаҳмад.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================

// ▶ ЯК СТОРИС.
class StoryItem {
  final int id;
  final String userId;
  final String userName;
  final String file;
  final DateTime createdAt;

  const StoryItem({
    required this.id,
    required this.userId,
    required this.userName,
    required this.file,
    required this.createdAt,
  });

  static const lifetime = Duration(hours: 24);

  // ▶ Сторис 24 соат зинда аст.
  bool get isActive => DateTime.now().difference(createdAt) < lifetime;

  bool get isVideo {
    final f = file.toLowerCase();
    return f.endsWith('.mp4') || f.endsWith('.mov') || f.endsWith('.webm');
  }

  static StoryItem? _one(Map j, {String? userId, String? userName}) {
    final id = int.tryParse('${j['id'] ?? j['storyId'] ?? ''}');
    final file = (j['fileName'] ?? j['image'] ?? '').toString();
    final uid = (j['userId'] ?? userId ?? '').toString();
    if (id == null || uid.isEmpty || file.isEmpty) return null;
    return StoryItem(
      id: id,
      userId: uid,
      userName: (j['userName'] ?? userName ?? '').toString(),
      file: file,
      createdAt:
          DateTime.tryParse('${j['createAt'] ?? j['createdAt'] ?? ''}')
              ?.toLocal() ??
          DateTime.now(),
    );
  }

  // ▶ Ҷавоби серверро ба рӯйхати сторисҳо табдил медиҳад (ҳар ду шакл).
  static List<StoryItem> parseStories(dynamic data) {
    final out = <StoryItem>[];
    if (data is! List) return out;
    for (final e in data) {
      if (e is! Map) continue;
      final nested = e['stories'] ?? e['userStories'];
      if (nested is List) {
        final uid = (e['userId'] ?? e['id'] ?? '').toString();
        final name = (e['userName'] ?? '').toString();
        for (final s in nested) {
          if (s is Map) {
            final st = _one(s, userId: uid, userName: name);
            if (st != null) out.add(st);
          }
        }
      } else {
        final st = _one(e);
        if (st != null) out.add(st);
      }
    }
    return out;
  }
}
