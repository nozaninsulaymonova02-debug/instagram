// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: маълумоти пост/reels/ҳикоя барои корт дар чат (соҳиб, файл, матн, сана).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Маълумоти пост/reels/ҳикоя барои нишон додан дар чат.

class SharedContent {
  final String ownerName;
  final String ownerImage;
  final String file; // сурат ё видео
  final String caption;
  final DateTime? date;

  const SharedContent({
    required this.ownerName,
    required this.ownerImage,
    required this.file,
    this.caption = '',
    this.date,
  });

  // ▶ Видео аст (reels) ё сурат?
  bool get isVideo {
    final f = file.toLowerCase();
    return f.endsWith('.mp4') || f.endsWith('.mov') || f.endsWith('.webm');
  }

  // ▶ Аз /Post/get-post-by-id.
  /// Аз /Post/get-post-by-id ("images" — рӯйхат ё сатр).
  factory SharedContent.fromPost(Map<String, dynamic> j) {
    final imgs = j['images'];
    final file = imgs is List
        ? (imgs.isNotEmpty ? imgs.first.toString() : '')
        : (imgs?.toString() ?? '');
    return SharedContent(
      ownerName: j['userName']?.toString() ?? '',
      ownerImage: j['userImage']?.toString() ?? '',
      file: file,
      caption: (j['title'] ?? j['content'] ?? '').toString(),
      date: DateTime.tryParse(j['datePublished']?.toString() ?? ''),
    );
  }

  // ▶ Аз /Story/GetStoryById.
  /// Аз /Story/GetStoryById.
  factory SharedContent.fromStory(Map<String, dynamic> j) => SharedContent(
    ownerName: j['userName']?.toString() ?? '',
    ownerImage: j['userAvatar']?.toString() ?? '',
    file: j['fileName']?.toString() ?? '',
    date: DateTime.tryParse(j['createAt']?.toString() ?? ''),
  );
}
