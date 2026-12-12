import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/shared/api/api_client.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_theme.dart';
import 'package:team3/shared/design/app_theme_mode.dart';
import 'package:team3/shared/helpers/video_sound.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Барои гузариш ба Login аз ҷое, ки `context` нест (ҷавоби 401).
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TokenStorage.init();
  await AppLanguageStore.init();
  await AppThemeStore.init();
  VideoSound.init();
  // Token кӯҳна шуд (401) → ба аккаунти дигар ё ба экрани Login.
  ApiClient.onUnauthorized = () =>
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        TokenStorage.isLoggedIn ? AppRoutes.shell : AppRoutes.login,
        (_) => false,
      );
  runApp(const InstagramApp());
}

/// Ранг: Settings → Dark mode (On / Off / System default).
/// System default — аз theme-и телефон (дар компютер — аз theme-и Windows/браузер).
/// Иваз шавад — барнома фавран иваз мешавад.
class InstagramApp extends StatefulWidget {
  const InstagramApp({super.key});
 
  @override
  State<InstagramApp> createState() => _InstagramAppState();
}

class _InstagramAppState extends State<InstagramApp>
    with WidgetsBindingObserver {
  bool get _isDark => switch (AppThemeStore.mode.value) {
    AppThemeMode.dark => true,
    AppThemeMode.light => false,
    AppThemeMode.system =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppThemeStore.mode.addListener(_applyTheme);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AppThemeStore.mode.removeListener(_applyTheme);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => _applyTheme();

  void _applyTheme() {
    // Рангҳои AppColors `get` ҳастанд — ҳамаи экранҳоро аз нав месозем,
    // саҳифаҳои кушода ҷояшон мемонанд.
    setState(() => AppColors.isDark = _isDark);
    final root = WidgetsBinding.instance.rootElement;
    if (root != null) _rebuildAll(root);
  }

  static void _rebuildAll(Element element) {
    element.markNeedsBuild();
    element.visitChildren(_rebuildAll);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Instagram',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.of(dark: _isDark),
      initialRoute: TokenStorage.isLoggedIn ? AppRoutes.shell : AppRoutes.login,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
