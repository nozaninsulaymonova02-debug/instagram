import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_theme.dart';

/// Экрани пурраи ТОРИК (занг, камера, дидани акс/reel) — мисли Instagram
/// ҳатто вақте телефон равшан аст, ин саҳифаҳо сиёҳанд. Дар дохили ин
/// widget ҳамаи [AppColors] дар ҳолати торик мебошанд; баъди пӯшидан
/// ҳолати пештара барқарор мешавад ва экранҳои зер аз нав сохта мешаванд.
class DarkScope extends StatefulWidget {
  const DarkScope({super.key, required this.child});

  final Widget child;

  @override
  State<DarkScope> createState() => _DarkScopeState();
}

class _DarkScopeState extends State<DarkScope> {
  // Якчанд саҳифа як вақт зинда буда метавонад (PageView) — ҳисоб мекунем.
  static int _alive = 0;
  static bool _saved = false;

  @override
  void initState() {
    super.initState();
    if (_alive++ == 0) _saved = AppColors.isDark;
    AppColors.isDark = true;
  }

  @override
  void dispose() {
    if (--_alive == 0 && !_saved) {
      AppColors.isDark = false;
      // Пас аз пӯшидани саҳифа экранҳои зер бо рангҳои равшан аз нав сохта шаванд.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_alive > 0) return;
        final root = WidgetsBinding.instance.rootElement;
        if (root != null) _rebuildAll(root);
      });
    }
    super.dispose();
  }

  static void _rebuildAll(Element element) {
    element.markNeedsBuild();
    element.visitChildren(_rebuildAll);
  }

  @override
  Widget build(BuildContext context) =>
      Theme(data: AppTheme.main, child: widget.child);
}
