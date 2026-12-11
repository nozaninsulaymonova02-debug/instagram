import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Settings → Language: рӯйхати забонҳо бо ✓, мисли Instagram.
class LanguageView extends StatefulWidget {
  const LanguageView({super.key});

  @override
  State<LanguageView> createState() => _LanguageViewState();
}

class _LanguageViewState extends State<LanguageView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Language', 'Язык'))),
      body: ListView(
        children: [
          for (final language in AppLanguage.values)
            ListTile(
              title: Text(language.label, style: AppTextStyles.body),
              trailing: language == AppLanguageStore.current
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () async {
                await AppLanguageStore.set(language);
                if (mounted) setState(() {});
              },
            ),
        ],
      ),
    );
  }
}
