import 'package:flutter/painting.dart';

/// ЯГОНА палитраи лоиҳа — мисли Instagram: сафед, ва сиёҳ вақте телефон dark аст.
/// Рангҳои `get` аз [isDark] вобастаанд (дар `const` истифода намешаванд);
/// рангҳои `const` (бренд, reels/stories) ҳамеша якхелаанд. Дар `lib/pages/` `Colors.*` ва `Color(0x...)` манъ аст
/// (test/architecture_test.dart месанҷад). Ранги нав лозим шуд — ба Team lead гӯед.
class AppColors {
  AppColors._();

  /// Theme-и телефон (dark/light). Танҳо `AppTheme`/`main.dart` иваз мекунад.
  static bool isDark = false;

  // Асос
  static Color get background =>
      isDark ? const Color(0xFF0C1014) : const Color(0xFFFFFFFF);
  static Color get surface =>
      isDark ? const Color(0xFF1C2127) : const Color(0xFFFFFFFF);
  static Color get inputFill =>
      isDark ? const Color(0xFF25292E) : const Color(0xFFEFEFEF);
  static Color get divider =>
      isDark ? const Color(0xFF2B3036) : const Color(0xFFDBDBDB);

  // Матн
  static Color get textPrimary =>
      isDark ? const Color(0xFFF5F5F5) : const Color(0xFF000000);
  static Color get textSecondary =>
      isDark ? const Color(0xFFA8A8A8) : const Color(0xFF737373);
  static Color get link =>
      isDark ? const Color(0xFFE0F1FF) : const Color(0xFF00376B);

  // Тугмаҳо ва амалҳо
  static const Color primary = Color(0xFF4A5DF9);

  /// Матни кабуд: «Requests», «Follow» ва ғ.
  static Color get accent =>
      isDark ? const Color(0xFF708DFF) : const Color(0xFF4A5DF9);
  /// Кабуди равшани Instagram барои @ном ва #тег дар шарҳҳо.
  static Color get mention =>
      isDark ? const Color(0xFF4DB5FF) : const Color(0xFF0095F6);
  static Color get primaryDisabled =>
      isDark ? const Color(0xFF2E3A8C) : const Color(0xFFB2BBF9);
  static const Color like = Color(0xFFFF3040);
  static const Color error = Color(0xFFED4956);
  static const Color success = Color(0xFF58C322);

  // Chat
  static const Color bubbleMine = Color(0xFF4A5DF9);
  static Color get bubbleOther =>
      isDark ? const Color(0xFF25292E) : const Color(0xFFEFEFEF);

  // Stories ва Reels (дар заминаи сиёҳ)
  static const Color dark = Color(0xFF000000);
  static const Color onDark = Color(0xFFFFFFFF);
  static const Color overlay = Color(0x66000000);
  static const Color overlayStrong = Color(0xB3000000);

  /// Хати борики хокистарӣ дар заминаи сиёҳ (майдони «Send message» дар story).
  static const Color onDarkBorder = Color(0x80FFFFFF);
  static Color get storySeen =>
      isDark ? const Color(0xFF3A3F45) : const Color(0xFFC7C7C7);

  /// Расми холии корбар (доира бо одамча).
  static const Color avatarFill = Color(0xFFE6E6E6);
  static const Color avatarIcon = Color(0xFF8E949B);
  static const List<Color> storyGradient = [
    Color(0xFFFEDA75),
    Color(0xFFFA7E1E),
    Color(0xFFD62976),
    Color(0xFF962FBF),
    Color(0xFF4F5BD5),
  ];

  static const Color transparent = Color(0x00000000);
}
