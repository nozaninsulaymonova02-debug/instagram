import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Забонҳои барнома. Забони нав лозим шуд — инҷо илова кунед ва дар [tr]
/// параметри нав (масалан `tg`) гузоред.
enum AppLanguage {
  en('English'),
  ru('Русский');

  const AppLanguage(this.label);

  /// Номи забон бо худи ҳамон забон (мисли Instagram).
  final String label;
}

/// Забони ҳозира: интихоб дар Settings → Language, дар телефон нигоҳ дошта мешавад.
/// Бори аввал — аз забони телефон (русӣ бошад — русӣ, вагарна англисӣ).
class AppLanguageStore {
  AppLanguageStore._();

  static const String _key = 'app_language';

  static AppLanguage current = AppLanguage.en;

  /// Дар `main()` як бор, пеш аз `runApp`.
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    final device = PlatformDispatcher.instance.locale.languageCode;
    current = AppLanguage.values.firstWhere(
      (l) => l.name == (saved ?? device),
      orElse: () => AppLanguage.en,
    );
  }

  /// Забонро иваз мекунад ва ҳамаи экранҳоро аз нав месозад
  /// (саҳифаҳои кушода ҷояшон мемонанд).
  static Future<void> set(AppLanguage language) async {
    if (language == current) return;
    current = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, language.name);
    final root = WidgetsBinding.instance.rootElement;
    if (root != null) _rebuild(root);
  }

  static void _rebuild(Element element) {
    element.markNeedsBuild();
    element.visitChildren(_rebuild);
  }
}

/// Матн бо забони интихобшуда. Ҳарду вариант дар ҳамон ҷо навишта мешаванд:
///
/// ```dart
/// Text(tr('Edit profile', 'Редактировать профиль'))
/// ```
///
/// Агар тарҷума дода нашуда бошад — матни англисӣ.
String tr(String en, [String? ru]) => switch (AppLanguageStore.current) {
  AppLanguage.en => en,
  AppLanguage.ru => ru ?? en,
};
