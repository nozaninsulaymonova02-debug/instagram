import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';

/// Рангҳои чат (аз лоиҳаи day17 — услуби торик/dark).
/// Дар pages/chat ҳамаи рангҳо танҳо аз ҳамин ҷо гирифта мешаванд
/// (қоидаи architecture_test: дар саҳифаҳо `Colors.` ва `Color(0x..)` манъ).
class ChatColors {
  ChatColors._();

  // Асосӣ
  // Рангҳои вобаста ба мавзӯъ (сафед / сиёҳ аз рӯи телефон) — мисли Instagram,
  // аз AppColors гирифта мешаванд.
  static Color get primary => AppColors.primary; // кабуд (тугмаҳо)
  static Color get primaryDisabled => AppColors.primaryDisabled;
  static Color get link => AppColors.link;

  // Заминаҳо
  static Color get splashBackground => AppColors.background;
  static Color get background => AppColors.background;
  static Color get surface => AppColors.surface;
  static Color get tonalButton => AppColors.inputFill;

  // Майдонҳо
  static Color get border => AppColors.divider;
  static Color get divider => AppColors.divider;

  // Матн
  static Color get textPrimary => AppColors.textPrimary;
  static Color get textSecondary => AppColors.textSecondary;
  static Color get hint => AppColors.textSecondary;

  static const Color error = AppColors.error;
  static const Color success = AppColors.success;

  // Градиенти логотип (бунафш → гулобӣ → марҷонӣ)
  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFF6A5CFF), Color(0xFFC13CFF), Color(0xFFFF5E8A)],
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
  );

  // Рангҳои умумӣ (ба ҷои Colors.*)
  static const Color white = Colors.white;
  static const Color white70 = Colors.white70;
  static const Color white60 = Colors.white60;
  static const Color white54 = Colors.white54;
  static const Color white24 = Colors.white24;
  static const Color white10 = Colors.white10;
  static const Color black = Colors.black;
  static const Color black54 = Colors.black54;
  static const Color black38 = Colors.black38;
  static const Color black26 = Colors.black26;
  static const Color transparent = Colors.transparent;
  static const Color blue = Colors.blue;

  // Заметкаҳо (notes)
  static const Color noteDark = Color(0xFF16181C);
  static const Color noteHint = Color(0xFF8A8D93);

  /// Ранги матн болои заметка: фони торик → сафед, фони равшан → сиёҳ.
  static Color noteTextOn(Color bg) =>
      bg.computeLuminance() < 0.4 ? white : noteDark;
  static const Color notePink = Color(0xFFFF5E8A);
  static const Color noteGradientStart = Color(0xFFFF4D8D);
  static const Color noteGradientEnd = Color(0xFF9B4DFF);
  static const List<Color> noteColors = [
    Color(0xFF262626), // сиёҳ (мисли Instagram), матн сафед
    Color(0xFFFFFFFF),
    Color(0xFFFFE066),
    Color(0xFFB4F8C8),
    Color(0xFFA0E7FF),
    Color(0xFFD7BAFF),
    Color(0xFFFFB3C7),
  ];

  // Камера ва ҷойгиршавӣ
  static const Color cameraBackground = Color(0xFF0E1114);
  static const Color locationStart = Color(0xFF1F3B2D);
  static const Color locationEnd = Color(0xFF26415A);
}
