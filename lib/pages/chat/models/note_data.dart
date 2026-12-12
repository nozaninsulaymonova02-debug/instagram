// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: модели ЗАМЕТКА (матн, ранг, мусиқӣ, ҷой, стикер, аудитория, вақт).
// Заметка 24 соат зинда аст ва дар дастгоҳ нигоҳ дошта мешавад.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Заметка: матни кӯтоҳ + ранг + мусиқӣ + ҷой + стикер. 24 соат намоён аст.
import 'dart:convert';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:flutter/material.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ Ба кӣ намоён: дӯстон ё дӯстони наздик.
enum Audience { friends, closeFriends }

extension AudienceLabel on Audience {
  String get label => this == Audience.friends
      ? tr('friends', 'друзья')
      : tr('close friends', 'близкие друзья');
}

// ▶ ЗАМЕТКА.
class NoteData {
  final String text;
  final int colorIndex;
  final String? music;
  final String? musicUrl; // пешнамоиши 30 сония (iTunes) — барои навохтан
  final String? musicArt; // сурати албом
  final String? place;
  final String? sticker;
  final Audience audience;
  final DateTime createdAt;

  static const lifetime = Duration(hours: 24);

  /// Рангҳои ҳубобча (🎨).
  static const colors = ChatColors.noteColors;

  const NoteData({
    required this.text,
    this.colorIndex = 0,
    this.music,
    this.musicUrl,
    this.musicArt,
    this.place,
    this.sticker,
    this.audience = Audience.friends,
    required this.createdAt,
  });

  // ▶ Заметка холӣ нест, агар матн, мусиқӣ ё стикер бошад.
  bool get isEmpty =>
      text.trim().isEmpty && (music ?? '').isEmpty && (sticker ?? '').isEmpty;

  Color get color => colors[colorIndex % colors.length];

  // ▶ Оё 24 соат гузашт?
  bool get isExpired => DateTime.now().isAfter(createdAt.add(lifetime));

  NoteData copyWith({
    String? text,
    int? colorIndex,
    String? music,
    String? place,
    String? sticker,
    Audience? audience,
    bool clearMusic = false,
    bool clearPlace = false,
    bool clearSticker = false,
  }) => NoteData(
    text: text ?? this.text,
    colorIndex: colorIndex ?? this.colorIndex,
    music: clearMusic ? null : (music ?? this.music),
    musicUrl: clearMusic ? null : musicUrl,
    musicArt: clearMusic ? null : musicArt,
    place: clearPlace ? null : (place ?? this.place),
    sticker: clearSticker ? null : (sticker ?? this.sticker),
    audience: audience ?? this.audience,
    createdAt: createdAt,
  );

  // ▶ Барои сабт дар дастгоҳ.
  String toJson() => jsonEncode({
    'text': text,
    'color': colorIndex,
    'music': music,
    'musicUrl': musicUrl,
    'musicArt': musicArt,
    'place': place,
    'sticker': sticker,
    'audience': audience.name,
    'createdAt': createdAt.toIso8601String(),
  });

  // ▶ Аз хотираи дастгоҳ.
  static NoteData? fromJson(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return NoteData(
        // `t` — формати кӯтоҳи барномаҳои дигар (`[[note]]{"t":"..."}`).
        text: (j['text'] ?? j['t'])?.toString() ?? '',
        colorIndex: j['color'] as int? ?? 0,
        music: j['music'] as String?,
        musicUrl: j['musicUrl'] as String?,
        musicArt: j['musicArt'] as String?,
        place: j['place'] as String?,
        sticker: j['sticker'] as String?,
        audience: j['audience'] == 'closeFriends'
            ? Audience.closeFriends
            : Audience.friends,
        createdAt:
            DateTime.tryParse(j['createdAt']?.toString() ?? '') ??
            DateTime.now(),
      );
    } catch (_) {
      // Формати кӯҳна: танҳо матн.
      return NoteData(text: raw, createdAt: DateTime.now());
    }
  }
}
