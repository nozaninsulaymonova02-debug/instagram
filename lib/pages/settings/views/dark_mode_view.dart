import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/design/app_theme_mode.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Settings → Dark mode: On · Off · System default (мисли Instagram).
class DarkModeView extends StatelessWidget {
  const DarkModeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeMode>(
      valueListenable: AppThemeStore.mode,
      builder: (context, current, _) => Scaffold(
        appBar: AppBar(title: Text(tr('Dark mode', 'Тёмная тема'))),
        body: ListView(
          children: [
            for (final mode in [
              AppThemeMode.dark,
              AppThemeMode.light,
              AppThemeMode.system,
            ])
              ListTile(
                title: Text(mode.label, style: AppTextStyles.body),
                subtitle: mode == AppThemeMode.system
                    ? Text(
                        tr(
                          "We'll adjust your appearance based on your device's system settings.",
                          'Оформление будет меняться в зависимости от настроек устройства.',
                        ),
                        style: AppTextStyles.secondary,
                      )
                    : null,
                trailing: Icon(
                  mode == current
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: mode == current
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
                onTap: () => AppThemeStore.set(mode),
              ),
          ],
        ),
      ),
    );
  }
}
