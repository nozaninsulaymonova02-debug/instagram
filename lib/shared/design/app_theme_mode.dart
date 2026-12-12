import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Settings → Dark mode, мисли Instagram: аз телефон (System default), ҳамеша
/// сафед (Off) ё ҳамеша сиёҳ (On). Дар телефон нигоҳ дошта мешавад.
enum AppThemeMode {
  system,
  light,
  dark;

  String get label => switch (this) {
    AppThemeMode.system => tr('System default', 'Как в системе'),
    AppThemeMode.light => tr('Off', 'Выкл.'),
    AppThemeMode.dark => tr('On', 'Вкл.'),
  };
}

class AppThemeStore {
  AppThemeStore._();

  static const String _key = 'app_theme_mode';

  /// Интихоби ҳозира. Вақте иваз шавад — `main.dart` рангҳоро нав мекунад.
  /// Пешфарз — аз телефон: сафед, вақте телефон торик аст — сиёҳ (мисли Instagram).
  static final ValueNotifier<AppThemeMode> mode = ValueNotifier(
    AppThemeMode.system,
  );

  /// Дар `main()` як бор, пеш аз `runApp`.
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    mode.value = AppThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => AppThemeMode.system,
    );
  }

  static Future<void> set(AppThemeMode value) async {
    mode.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, value.name);
  }
}
