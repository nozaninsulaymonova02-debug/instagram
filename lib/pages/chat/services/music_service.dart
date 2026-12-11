// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: МУСИҚӢ барои заметка.
//   - MusicTrack — як суруд (ном, иҷрокунанда, пешнамоиши 30 сония, сурат).
//   - MusicService.search — ҷустуҷӯ дар iTunes Search API (ройгон, бе калид).
//     Ба Apple танҳо матни ҷустуҷӯ фиристода мешавад.
//   - NoteMusicPlayer — навохтан/қатъ (audioplayers), як нусха барои барнома.
// Backend-и мо API барои мусиқӣ надорад.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

// ▶ ЯК СУРУД.
class MusicTrack {
  final String title;
  final String artist;
  final String? previewUrl; // null — суруде, ки корбар худаш навишт (бе аудио)
  final String? artwork;

  const MusicTrack({
    required this.title,
    this.artist = '',
    this.previewUrl,
    this.artwork,
  });

  /// "Ном — Иҷрокунанда" (барои нишон додан дар заметка).
  String get label => artist.isEmpty ? title : '$title — $artist';
}

class MusicService {
  static final _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  // ▶ ҶУСТУҶӮИ СУРУД (iTunes). Хато → рӯйхати холӣ.
  static Future<List<MusicTrack>> search(String term) async {
    if (term.trim().isEmpty) return [];
    try {
      final res = await _dio.get<String>(
        'https://itunes.apple.com/search',
        queryParameters: {
          'term': term.trim(),
          'media': 'music',
          'entity': 'song',
          'limit': 30,
        },
        options: Options(responseType: ResponseType.plain),
      );
      final j = jsonDecode(res.data ?? '{}') as Map<String, dynamic>;
      return [
        for (final r in (j['results'] as List? ?? []))
          if (r is Map && r['previewUrl'] != null)
            MusicTrack(
              title: '${r['trackName'] ?? ''}',
              artist: '${r['artistName'] ?? ''}',
              previewUrl: '${r['previewUrl']}',
              artwork: r['artworkUrl100']?.toString(),
            ),
      ];
    } catch (_) {
      return [];
    }
  }
}

// ▶ ПЛЕЕРИ МУСИҚӢ (як нусха). playing — URL-и ҳозира ё null.
class NoteMusicPlayer {
  NoteMusicPlayer._() {
    _player.onPlayerComplete.listen((_) => playing.value = null);
  }
  static final instance = NoteMusicPlayer._();

  final _player = AudioPlayer();
  final playing = ValueNotifier<String?>(null);

  // ▶ Навохтан / қатъ (агар ҳамин суруд навохта шавад).
  Future<void> toggle(String url) async {
    if (playing.value == url) return stop();
    await _player.stop();
    playing.value = url;
    try {
      await _player.play(UrlSource(url));
    } catch (_) {
      playing.value = null;
    }
  }

  Future<void> stop() async {
    playing.value = null;
    await _player.stop();
  }
}
