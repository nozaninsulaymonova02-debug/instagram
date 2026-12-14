/// Сервер «ҷавоб»-ро намедонад. Барои он ки ҷавоб ба ҳамон шарҳи мушаххас
/// (на ба «охирин шарҳи ҳамон ном») бипайвандад, ба матн, баъди `@ном`,
/// нишонаи НОАЁН (id-и шарҳи ҳадаф) мегузорем: `@ali⁣…⁣ салом`.
/// Дар дастгоҳҳои дигар низ ноаён аст ва ҳамон ҷавобро дуруст мепайвандад.
class ReplyMarker {
  ReplyMarker._();

  static const String _edge = '⁣';
  static const String _zero = '​';
  static const String _one = '‌';
  static final RegExp _marker = RegExp('⁣[​‌]+⁣');
  static final RegExp _mention = RegExp(r'^@[^\s@]+');

  /// `@ali салом` + 7 → `@ali<нишона> салом`. Матн бо `@ном` сар нашавад — бетағйир.
  static String attach(String text, int parentId) {
    final m = _mention.firstMatch(text);
    if (parentId <= 0) return text;
    final bits = parentId
        .toRadixString(2)
        .split('')
        .map((b) => b == '1' ? _one : _zero)
        .join();
    // Шарҳи бе ном (сервер ном намефиристад): нишона дар аввал меояд.
    final at = m?.end ?? 0;
    return '${text.substring(0, at)}$_edge$bits$_edge${text.substring(at)}';
  }

  /// id-и шарҳи ҳадаф, агар нишона бошад.
  static int? parentOf(String raw) {
    final m = _marker.firstMatch(raw);
    if (m == null) return null;
    final bits = m
        .group(0)!
        .replaceAll(_edge, '')
        .split('')
        .map((c) => c == _one ? '1' : '0')
        .join();
    return int.tryParse(bits, radix: 2);
  }

  /// Матн бе нишона (барои намоиш).
  static String strip(String raw) => raw.replaceAll(_marker, '');
}
