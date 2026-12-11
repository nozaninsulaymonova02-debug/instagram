import 'package:flutter/material.dart';
import 'package:team3/pages/settings/models/settings_config.dart';
import 'package:team3/pages/settings/view_models/content_grid_view_model.dart';
import 'package:team3/pages/settings/views/choice_settings_view.dart';
import 'package:team3/pages/settings/views/content_grid_view.dart';
import 'package:team3/pages/settings/views/recent_searches_view.dart';
import 'package:team3/pages/settings/widgets/settings_tile.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';

/// «Ваши действия».
class YourActivityView extends StatelessWidget {
  const YourActivityView({super.key});

  void _push(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ваши действия')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.xxl,
              AppSizes.l,
              AppSizes.xxl,
              AppSizes.s,
            ),
            child: Column(
              children: [
                Text(
                  'Управляйте всеми действиями в одном разделе',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title.copyWith(fontSize: 22),
                ),
                const SizedBox(height: AppSizes.s),
                Text(
                  'Просматривайте свой контент и действия, а также управляйте ими.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.secondary,
                ),
              ],
            ),
          ),
          const SettingsHeader('Удаленный и архивированный контент'),
          SettingsTile(
            icon: Icons.history,
            title: 'Архив',
            onTap: () => _push(
              context,
              const ContentGridView(source: ContentSource.stories),
            ),
          ),
          const SettingsGap(),
          const SettingsHeader('Опубликованный контент'),
          SettingsTile(
            icon: Icons.grid_on,
            title: 'Публикации',
            onTap: () => _push(
              context,
              const ContentGridView(source: ContentSource.posts),
            ),
          ),
          SettingsTile(
            icon: Icons.slow_motion_video_outlined,
            title: 'Reels',
            onTap: () => _push(
              context,
              const ContentGridView(source: ContentSource.reels),
            ),
          ),
          const SettingsGap(),
          const SettingsHeader('Как вы используете Instagram'),
          SettingsTile(
            icon: Icons.access_time,
            title: 'Управление временем',
            onTap: () => _push(
              context,
              const ChoiceSettingsView(config: SettingsConfig.timeLimit),
            ),
          ),
          SettingsTile(
            icon: Icons.search,
            title: 'Недавние поисковые запросы',
            onTap: () => _push(context, const RecentSearchesView()),
          ),
        ],
      ),
    );
  }
}
