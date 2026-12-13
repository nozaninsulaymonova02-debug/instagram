// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ЭФФЕКТҲОИ ВИДЕОЗАНГ (мисли Instagram).
//  Филтрҳо (ранг): Ч/С, сепия, гарм, хунук, винтаж.
//  Эмодзи: ❤️ 😂 🔥 🎉 ❄️ ⭐ — аз боло ба поён мерезанд.
// Эффект ба видео «сӯзонда» намешавад: интихоби ман бо сигнали пинҳон
// «📞call:<id>:fx:<ном>» ба ҳамсуҳбат меравад ва ӯ ҳамонро болои видеои ман мебинад.
// ==========================================================

import 'package:team3/shared/i18n/app_language.dart';

enum CallEffect {
  none('No effect', '🚫'),
  bw(
    'B&W',
    '⚫',
    matrix: [
      0.33, 0.59, 0.11, 0, 0, //
      0.33, 0.59, 0.11, 0, 0,
      0.33, 0.59, 0.11, 0, 0,
      0, 0, 0, 1, 0,
    ],
  ),
  sepia(
    'Sepia',
    '🟤',
    matrix: [
      0.39, 0.77, 0.19, 0, 0, //
      0.35, 0.69, 0.17, 0, 0,
      0.27, 0.53, 0.13, 0, 0,
      0, 0, 0, 1, 0,
    ],
  ),
  warm(
    'Warm',
    '🌅',
    matrix: [
      1.15, 0, 0, 0, 12, //
      0, 1.02, 0, 0, 4,
      0, 0, 0.85, 0, -8,
      0, 0, 0, 1, 0,
    ],
  ),
  cool(
    'Cool',
    '🧊',
    matrix: [
      0.88, 0, 0, 0, -6, //
      0, 1.0, 0, 0, 2,
      0, 0, 1.2, 0, 14,
      0, 0, 0, 1, 0,
    ],
  ),
  vintage(
    'Vintage',
    '📼',
    matrix: [
      0.9, 0.5, 0.1, 0, -20, //
      0.3, 0.8, 0.1, 0, -10,
      0.2, 0.3, 0.5, 0, 0,
      0, 0, 0, 1, 0,
    ],
  ),
  hearts('Hearts', '❤️', rain: ['❤️', '💖', '💕']),
  laugh('Laugh', '😂', rain: ['😂', '🤣', '😆']),
  fire('Fire', '🔥', rain: ['🔥', '💥']),
  party('Party', '🎉', rain: ['🎉', '🎊', '🥳', '✨']),
  snow('Snow', '❄️', rain: ['❄️', '⛄', '❅']),
  stars('Stars', '⭐', rain: ['⭐', '🌟', '✨']);

  final String label;
  final String icon;

  /// Матритсаи 4×5 барои ColorFilter.matrix (null — бе филтр).
  final List<double>? matrix;

  /// Эмодзиҳое, ки мерезанд (холӣ — не).
  final List<String> rain;

  const CallEffect(this.label, this.icon, {this.matrix, this.rain = const []});

  /// Номи намоишӣ (EN/RU).
  String get title => tr(label, _ru[label] ?? label);

  static const _ru = {
    'No effect': 'Без эффекта',
    'B&W': 'Ч/Б',
    'Sepia': 'Сепия',
    'Warm': 'Тёплый',
    'Cool': 'Холодный',
    'Vintage': 'Винтаж',
    'Hearts': 'Сердца',
    'Laugh': 'Смех',
    'Fire': 'Огонь',
    'Party': 'Праздник',
    'Snow': 'Снег',
    'Stars': 'Звёзды',
  };

  static CallEffect byName(String name) => CallEffect.values.firstWhere(
    (e) => e.name == name,
    orElse: () => CallEffect.none,
  );
}

/// ФОН (пушти сар) — дар худи видео иваз мешавад (Android, ML Kit).
/// Ном (name) ба коди Kotlin мувофиқ аст: BackgroundEffects.kt.
enum CallBackground {
  none('No background', '🚫'),
  blur('Blur', '🌫️'),
  dark('Dark', '🌑'),
  sunset('Sunset', '🌇'),
  ocean('Ocean', '🌊'),
  purple('Neon', '🔮'),
  forest('Forest', '🌲');

  final String label;
  final String icon;
  const CallBackground(this.label, this.icon);

  /// Номи намоишӣ (EN/RU).
  String get title => tr(label, _ru[label] ?? label);

  static const _ru = {
    'No background': 'Без фона',
    'Blur': 'Размытие',
    'Dark': 'Тёмный',
    'Sunset': 'Закат',
    'Ocean': 'Океан',
    'Neon': 'Неон',
    'Forest': 'Лес',
  };
}
