// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: НАВЪИ ФАЙЛ АЗ МУҲТАВОИ ОН (на аз ном).
// Сервер номи файлро ба GUID иваз мекунад ва баъзан бе васеъшавӣ нигоҳ медорад,
// бинобар ин овоз ё видео метавонист ҳамчун «сурат» намоён шавад.
// Ин ҷо аввали файл (то 64 байт) хонда мешавад ва аз «имзо»-и он навъ муайян:
//   JPEG FFD8 · PNG 89 50 4E 47 · GIF · WEBP/WAV (RIFF) · MP4/M4A (ftyp)
//   OGG (OggS) · MP3 (ID3 / FF Fx) · WebM/MKV (1A 45 DF A3).
// Натиҷа барои ҳар файл як бор ҳисоб шуда, дар хотира нигоҳ дошта мешавад.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'package:dio/dio.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/pages/chat/models/chat_models.dart';

class MediaSniffer {
  MediaSniffer._();

  static final Map<String, Future<MessageKind?>> _cache = {};

  // ▶ НАВЪИ ФАЙЛ (null — муайян нашуд, навъи пештара мемонад).
  static Future<MessageKind?> kindOf(String fileName) =>
      _cache.putIfAbsent(fileName, () => _sniff(fileName));

  static Future<MessageKind?> _sniff(String fileName) async {
    try {
      final res = await Dio().get<List<int>>(
        ApiEndpoints.file(fileName),
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Range': 'bytes=0-63'},
          validateStatus: (s) => s != null && s < 400,
        ),
      );
      final b = res.data ?? const <int>[];
      final byHeader = _fromContentType(res.headers.value('content-type'));
      final k = _fromBytes(b) ?? byHeader;
      // Барои ҳама ҷо (рӯйхат, медиа, ҳубоб) — ChatMessage.kind инро мебинад.
      if (k != null) ChatMessage.kindOverrides[fileName] = k;
      return k;
    } catch (_) {
      return null;
    }
  }

  static MessageKind? _fromContentType(String? ct) {
    final c = (ct ?? '').toLowerCase();
    if (c.startsWith('image/')) return MessageKind.image;
    if (c.startsWith('video/')) return MessageKind.video;
    if (c.startsWith('audio/')) return MessageKind.voice;
    return null;
  }

  // ▶ «ИМЗО»-И ФАЙЛ → навъ.
  static MessageKind? _fromBytes(List<int> b) {
    bool at(int i, List<int> sig) {
      if (b.length < i + sig.length) return false;
      for (var k = 0; k < sig.length; k++) {
        if (b[i + k] != sig[k]) return false;
      }
      return true;
    }

    String ascii(int i, int n) =>
        b.length < i + n ? '' : String.fromCharCodes(b.sublist(i, i + n));

    if (at(0, [0xFF, 0xD8, 0xFF])) return MessageKind.image; // JPEG
    if (at(0, [0x89, 0x50, 0x4E, 0x47])) return MessageKind.image; // PNG
    if (ascii(0, 3) == 'GIF') return MessageKind.image;
    if (ascii(0, 4) == 'RIFF') {
      final t = ascii(8, 4);
      if (t == 'WEBP') return MessageKind.image;
      if (t == 'WAVE') return MessageKind.voice;
      if (t == 'AVI ') return MessageKind.video;
    }
    if (ascii(4, 4) == 'ftyp') {
      // M4A/AAC — овоз; дигар (isom, mp42, qt …) — видео.
      final brand = ascii(8, 4);
      if (brand.startsWith('M4A') || brand.startsWith('M4B')) {
        return MessageKind.voice;
      }
      if (brand == 'heic' || brand == 'heix' || brand == 'mif1') {
        return MessageKind.image;
      }
      return MessageKind.video;
    }
    if (ascii(0, 4) == 'OggS') return MessageKind.voice;
    if (ascii(0, 3) == 'ID3') return MessageKind.voice; // MP3
    if (b.length > 1 && b[0] == 0xFF && (b[1] & 0xE0) == 0xE0) {
      return MessageKind.voice; // MP3/AAC frame
    }
    if (at(0, [0x1A, 0x45, 0xDF, 0xA3])) return MessageKind.video; // WebM
    return null;
  }
}
