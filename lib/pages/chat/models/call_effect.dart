// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ЭФФЕКТҲОИ ВИДЕОЗАНГ (мисли Instagram).
//  Филтрҳо (ранг): Ч/С, сепия, гарм, хунук, винтаж.
//  Эмодзи: ❤️ 😂 🔥 🎉 ❄️ ⭐ — аз боло ба поён мерезанд.
// Эффект ба видео «сӯзонда» намешавад: интихоби ман бо сигнали пинҳон
// «📞call:<id>:fx:<ном>» ба ҳамсуҳбат меравад ва ӯ ҳамонро болои видеои ман мебинад.
// ==========================================================

enum CallEffect {
  none('Бе эффект', '🚫'),
  bw(
    'Ч/С',
    '⚫',
    matrix: [
      0.33, 0.59, 0.11, 0, 0, //
      0.33, 0.59, 0.11, 0, 0,
      0.33, 0.59, 0.11, 0, 0,
      0, 0, 0, 1, 0,
    ],
  ),
  sepia(
    'Сепия',
    '🟤',
    matrix: [
      0.39, 0.77, 0.19, 0, 0, //
      0.35, 0.69, 0.17, 0, 0,
      0.27, 0.53, 0.13, 0, 0,
      0, 0, 0, 1, 0,
    ],
  ),
  warm(
    'Гарм',
    '🌅',
    matrix: [
      1.15, 0, 0, 0, 12, //
      0, 1.02, 0, 0, 4,
      0, 0, 0.85, 0, -8,
      0, 0, 0, 1, 0,
    ],
  ),
  cool(
    'Хунук',
    '🧊',
    matrix: [
      0.88, 0, 0, 0, -6, //
      0, 1.0, 0, 0, 2,
      0, 0, 1.2, 0, 14,
      0, 0, 0, 1, 0,
    ],
  ),
  vintage(
    'Винтаж',
    '📼',
    matrix: [
      0.9, 0.5, 0.1, 0, -20, //
      0.3, 0.8, 0.1, 0, -10,
      0.2, 0.3, 0.5, 0, 0,
      0, 0, 0, 1, 0,
    ],
  ),
  hearts('Дилҳо', '❤️', rain: ['❤️', '💖', '💕']),
  laugh('Ханда', '😂', rain: ['😂', '🤣', '😆']),
  fire('Оташ', '🔥', rain: ['🔥', '💥']),
  party('Ҷашн', '🎉', rain: ['🎉', '🎊', '🥳', '✨']),
  snow('Барф', '❄️', rain: ['❄️', '⛄', '❅']),
  stars('Ситораҳо', '⭐', rain: ['⭐', '🌟', '✨']);

  final String label;
  final String icon;

  /// Матритсаи 4×5 барои ColorFilter.matrix (null — бе филтр).
  final List<double>? matrix;

  /// Эмодзиҳое, ки мерезанд (холӣ — не).
  final List<String> rain;

  const CallEffect(this.label, this.icon, {this.matrix, this.rain = const []});

  static CallEffect byName(String name) => CallEffect.values.firstWhere(
    (e) => e.name == name,
    orElse: () => CallEffect.none,
  );
}

/// ФОН (пушти сар) — дар худи видео иваз мешавад (Android, ML Kit).
/// Ном (name) ба коди Kotlin мувофиқ аст: BackgroundEffects.kt.
enum CallBackground {
  none('Бе фон', '🚫'),
  blur('Хира', '🌫️'),
  dark('Торик', '🌑'),
  sunset('Ғуруб', '🌇'),
  ocean('Уқёнус', '🌊'),
  purple('Неон', '🔮'),
  forest('Ҷангал', '🌲');

  final String label;
  final String icon;
  const CallBackground(this.label, this.icon);
}
