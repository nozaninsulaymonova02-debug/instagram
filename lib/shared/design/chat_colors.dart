import 'package:flutter/material.dart';

/// Рангҳои чат (аз лоиҳаи day17 — услуби торик/dark).
/// Дар pages/chat ҳамаи рангҳо танҳо аз ҳамин ҷо гирифта мешаванд
/// (қоидаи architecture_test: дар саҳифаҳо `Colors.` ва `Color(0x..)` манъ).
class ChatColors {
  ChatColors._();

  // Асосӣ
  static const Color primary = Color(0xFF3D7BFF); // кабуд (тугмаҳо)
  static const Color primaryDisabled = Color(0xFF1C3566);
  static const Color link = Color(0xFF5B9BFF);

  // Заминаҳо
  static const Color splashBackground = Color(0xFF0C1014);
  static const Color background = Color(0xFF17191D);
  static const Color surface = Color(0xFF202327);
  static const Color tonalButton = Color(0xFF26292E);

  // Майдонҳо
  static const Color border = Color(0xFF41454B);
  static const Color divider = Color(0xFF2E3136);

  // Матн
  static const Color textPrimary = Color(0xFFF2F3F5);
  static const Color textSecondary = Color(0xFFA6A9AF);
  static const Color hint = Color(0xFF8A8D93);

  static const Color error = Color(0xFFFF5C5C);
  static const Color success = Color(0xFF2EB67D);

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
