// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ЯК ПАЁМ (/Chat/get-chat-by-id).
// Реаксия = паёми махсуси «💟react:<id>:<emoji>» (isReaction, reactionTarget, reactionEmoji).
// isImage — сурат аз рӯи васеъшавии файл; preview() — матн барои рӯйхати чатҳо.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:team3/shared/helpers/json_reader.dart';

/// Як паём аз `/Chat/get-chat-by-id`.
///
/// Сервер реаксия надорад, бинобар ин реаксия ҳамчун паёми махсус фиристода
/// мешавад: `💟react:<messageId>:<emoji>`. Чунин паём дар чат ҳамчун ҳубоб
/// нишон дода намешавад, балки дар зери паёми [reactionTarget] меистад.
class MessageModel {
  MessageModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.text,
    required this.file,
    required this.sentAt,
  });

  static const String reactionMark = '💟react:';

  final int id;
  final String userId;
  final String userName;
  final String userImage;
  final String text;
  final String file;
  final DateTime? sentAt;

  // ▶ JSON → паём.
  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
    id: JsonReader.integer(json, const ['messageId', 'id']),
    userId: JsonReader.string(json, const ['userId', 'sendUserId']),
    userName: JsonReader.string(json, const ['userName']),
    userImage: JsonReader.string(json, const ['userImage']),
    text: JsonReader.string(json, const ['messageText', 'text']),
    file: JsonReader.string(json, const ['file', 'fileName']),
    sentAt: JsonReader.date(json, const [
      'sendMassageDate',
      'sendMessageDate',
      'createdAt',
    ])?.toLocal(),
  );

  // ▶ Матни реаксия: «💟react:<id>:<emoji>».
  static String encodeReaction(int messageId, String emoji) =>
      '$reactionMark$messageId:$emoji';

  // ▶ Ин паём реаксия аст?
  bool get isReaction => text.startsWith(reactionMark);

  /// Ба кадом паём реаксия гузошта шуд.
  int? get reactionTarget {
    if (!isReaction) return null;
    final rest = text.substring(reactionMark.length);
    return int.tryParse(rest.split(':').first);
  }

  String get reactionEmoji {
    if (!isReaction) return '';
    final rest = text.substring(reactionMark.length);
    final i = rest.indexOf(':');
    return i < 0 ? '' : rest.substring(i + 1).trim();
  }

  bool get hasFile => file.isNotEmpty;

  /// Сурат аз рӯи васеъшавии файл.
  // ▶ Файл сурат аст?
  bool get isImage {
    final f = file.toLowerCase();
    return const [
      '.jpg',
      '.jpeg',
      '.png',
      '.gif',
      '.webp',
      '.bmp',
    ].any(f.endsWith);
  }

  /// Матн барои рӯйхати чатҳо.
  // ▶ Матни кӯтоҳ барои рӯйхати чатҳо.
  String preview({required bool mine}) {
    final who = mine ? 'Шумо: ' : '';
    if (isReaction) {
      return mine
          ? 'Шумо $reactionEmoji гузоштед'
          : 'Ба паёми шумо $reactionEmoji гузошт';
    }
    if (hasFile && text.isEmpty) {
      return isImage ? '$whoСурат 📷' : '$whoФайл 📎';
    }
    return '$who$text';
  }
}
