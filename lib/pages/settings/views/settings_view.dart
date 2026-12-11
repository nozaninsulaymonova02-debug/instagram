import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/settings/view_models/settings_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';

/// TODO(settings): экранҳои Edit profile ва Change password дар views/ созед.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<SettingsViewModel>(
      create: SettingsViewModel.new,
      builder: (context, vm) => Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: ListView(
          children: [
            const ListTile(
              leading: Icon(Icons.person_outline),
              title: Text('Edit profile', style: AppTextStyles.body),
            ),
            const ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text('Change password', style: AppTextStyles.body),
            ),
            if (vm.error != null)
              ListTile(
                title: Text(
                  vm.error!,
                  style: AppTextStyles.secondary.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: Text(
                'Log out',
                style: AppTextStyles.body.copyWith(color: AppColors.error),
              ),
              onTap: () async {
                if (await vm.logout() && context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (_) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
