import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/settings/models/settings_config.dart';
import 'package:team3/pages/settings/view_models/content_grid_view_model.dart';
import 'package:team3/pages/settings/view_models/settings_view_model.dart';
import 'package:team3/pages/settings/views/account_center_view.dart';
import 'package:team3/pages/settings/views/choice_settings_view.dart';
import 'package:team3/pages/settings/views/content_grid_view.dart';
import 'package:team3/pages/settings/views/dark_mode_view.dart';
import 'package:team3/pages/settings/views/hidden_words_view.dart';
import 'package:team3/pages/settings/views/info_view.dart';
import 'package:team3/pages/settings/views/language_view.dart';
import 'package:team3/pages/settings/views/toggle_settings_view.dart';
import 'package:team3/pages/settings/views/user_pick_view.dart';
import 'package:team3/pages/settings/views/your_activity_view.dart';
import 'package:team3/pages/settings/widgets/settings_tile.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/design/app_theme_mode.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/token/token_storage.dart';

/// «Настройки и действия» — мисли Instagram.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<SettingsViewModel>(
      create: SettingsViewModel.new,
      onReady: (vm) => vm.loadSummary(),
      builder: (context, vm) {
        final sections = _sections(context, vm);
        final visible = [
          for (final s in sections)
            (s.$1, s.$2.where((i) => vm.matches(i.title)).toList()),
        ].where((s) => s.$2.isNotEmpty).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Настройки и действия')),
          body: ListView(
            children: [
              SettingsSearchField(onChanged: vm.search),
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0) const SettingsGap(),
                SettingsHeader(visible[i].$1),
                for (final item in visible[i].$2)
                  SettingsTile(
                    icon: item.icon,
                    title: item.title,
                    subtitle: item.subtitle,
                    value: item.value,
                    onTap: () => _open(context, vm, item),
                  ),
              ],
              if (vm.matches('Выйти') || vm.matches('Добавить профиль')) ...[
                const SettingsGap(),
                const SettingsHeader('Вход'),
                _TextAction(
                  text: 'Добавить профиль',
                  color: AppColors.primary,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.login),
                ),
                _TextAction(
                  text: 'Выйти',
                  color: AppColors.error,
                  onTap: () => _logout(context, vm),
                ),
              ],
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Future<void> _open(
    BuildContext context,
    SettingsViewModel vm,
    _Item item,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => item.page()),
    );
    vm.loadSummary();
  }

  Future<void> _logout(BuildContext context, SettingsViewModel vm) async {
    final ok = await confirmAction(
      context,
      title: 'Выйти из аккаунта?',
      action: 'Выйти',
    );
    if (!ok || !context.mounted) return;
    if (await vm.logout() && context.mounted) {
      // Агар аккаунти дигар монда бошад — ба он мегузарем (Sino: ивази аккаунт).
      Navigator.pushNamedAndRemoveUntil(
        context,
        TokenStorage.isLoggedIn ? AppRoutes.shell : AppRoutes.login,
        (_) => false,
      );
    }
  }

  static String? _count(int n) => n == 0 ? null : '$n';

  List<(String, List<_Item>)> _sections(
    BuildContext context,
    SettingsViewModel vm,
  ) => [
    (
      'Ваш аккаунт',
      [
        _Item(
          icon: AppIcons.profile,
          title: 'Центр аккаунтов',
          subtitle: 'Пароль, безопасность, личные данные',
          page: () => const AccountCenterView(),
        ),
      ],
    ),
    (
      'Как вы используете Instagram',
      [
        _Item(
          icon: AppIcons.save,
          title: 'Сохраненное',
          page: () => const ContentGridView(source: ContentSource.saved),
        ),
        _Item(
          icon: Icons.history,
          title: 'Архив',
          page: () => const ContentGridView(source: ContentSource.stories),
        ),
        _Item(
          icon: Icons.monitor_heart_outlined,
          title: 'Ваши действия',
          page: () => const YourActivityView(),
        ),
        _Item(
          icon: Icons.notifications_none,
          title: 'Уведомления',
          page: () =>
              const ToggleSettingsView(config: SettingsConfig.notifications),
        ),
        _Item(
          icon: Icons.access_time,
          title: 'Управление временем',
          page: () =>
              const ChoiceSettingsView(config: SettingsConfig.timeLimit),
        ),
      ],
    ),
    (
      'Кто может видеть ваш контент',
      [
        _Item(
          icon: AppIcons.lock,
          title: 'Конфиденциальность профиля',
          value: vm.isPrivate ? 'Закрытый' : 'Доступен всем',
          page: () => const ToggleSettingsView(config: SettingsConfig.privacy),
        ),
        _Item(
          icon: Icons.stars_outlined,
          title: 'Близкие друзья',
          value: _count(vm.closeFriends),
          page: () => const UserPickView(
            title: 'Близкие друзья',
            storageKey: SettingsKeys.closeFriends,
            description: 'Мы не отправляем уведомления об изменениях, которые вы вносите в список "Близкие друзья".',
          ),
        ),
        _Item(
          icon: Icons.sync_alt,
          title: 'Перекрестная публикация',
          page: () =>
              const ToggleSettingsView(config: MoreSettingsConfig.crossPosting),
        ),
        _Item(
          icon: Icons.block,
          title: 'Заблокированные',
          value: _count(vm.blocked),
          page: () => const BlockedView(storageKey: SettingsKeys.blocked),
        ),
        _Item(
          icon: Icons.history_toggle_off,
          title: 'Скрыть историю и прямой эфир',
          page: () => const UserPickView(
            title: 'Скрыть историю и прямой эфир',
            storageKey: MoreSettingsConfig.hideStory,
            description:
                'Эти люди не будут видеть ваши истории и прямые эфиры.',
          ),
        ),
        _Item(
          icon: Icons.history_toggle_off,
          title: 'История, прямой эфир и местоположение',
          page: () =>
              const ToggleSettingsView(config: SettingsConfig.storyLive),
        ),
        _Item(
          icon: Icons.people_outline,
          title: 'Действия в ленте друзей',
          page: () =>
              const ChoiceSettingsView(config: SettingsConfig.friendsFeed),
        ),
      ],
    ),
    (
      'Как другие могут взаимодействовать с вами',
      [
        _Item(
          icon: AppIcons.share,
          title: 'Сообщения и ответы на истории',
          page: () => const ChoiceSettingsView(config: SettingsConfig.messages),
        ),
        _Item(
          icon: Icons.alternate_email,
          title: 'Метки и упоминания',
          page: () => const ChoiceSettingsView(config: SettingsConfig.mentions),
        ),
        _Item(
          icon: AppIcons.comment,
          title: 'Комментарии',
          page: () => const ToggleSettingsView(config: SettingsConfig.comments),
        ),
        _Item(
          icon: AppIcons.repost,
          title: 'Настройки репостов и ремиксов',
          page: () =>
              const ToggleSettingsView(config: MoreSettingsConfig.sharing),
        ),
        _Item(
          icon: Icons.person_off_outlined,
          title: 'Ограниченные аккаунты',
          page: () => const UserPickView(
            title: 'Ограниченные аккаунты',
            storageKey: MoreSettingsConfig.restricted,
            description: 'Комментарии этих людей к вашим публикациям будут видны только им. Они не узнают об ограничении.',
          ),
        ),
        _Item(
          icon: Icons.error_outline,
          title: 'Ограничение взаимодействий',
          value: vm.limitsOn ? 'Вкл.' : 'Выкл.',
          page: () => const ToggleSettingsView(config: SettingsConfig.limits),
        ),
        _Item(
          icon: Icons.text_fields,
          title: 'Скрытые слова',
          page: () => const HiddenWordsView(),
        ),
      ],
    ),
    (
      'Что вы видите',
      [
        _Item(
          icon: Icons.star_border,
          title: 'Избранное',
          value: '${vm.favorites}',
          page: () => const UserPickView(
            title: 'Избранное',
            storageKey: SettingsKeys.favorites,
            description:
                'Публикации аккаунтов из избранного показываются выше в ленте.',
          ),
        ),
        _Item(
          icon: Icons.notifications_off_outlined,
          title: 'Аккаунты в беззвучном режиме',
          value: '${vm.muted}',
          page: () => const UserPickView(
            title: 'Аккаунты в беззвучном режиме',
            storageKey: SettingsKeys.muted,
            description: 'Вы не будете видеть публикации и истории этих аккаунтов. Они не узнают об этом.',
          ),
        ),
        _Item(
          icon: Icons.auto_awesome_outlined,
          title: 'Рекомендуемый контент',
          page: () =>
              const ToggleSettingsView(config: MoreSettingsConfig.suggested),
        ),
        _Item(
          icon: Icons.heart_broken_outlined,
          title: 'Число отметок "Нравится" и репостов',
          page: () =>
              const ToggleSettingsView(config: SettingsConfig.likeCounts),
        ),
      ],
    ),
    (
      'Ваше приложение и медиафайлы',
      [
        _Item(
          icon: Icons.phone_android,
          title: 'Разрешения устройства',
          page: () =>
              const ToggleSettingsView(config: MoreSettingsConfig.permissions),
        ),
        _Item(
          icon: Icons.download_outlined,
          title: 'Архивирование и скачивание',
          page: () =>
              const ToggleSettingsView(config: SettingsConfig.archiving),
        ),
        _Item(
          icon: Icons.dark_mode_outlined,
          title: tr('Dark mode', 'Тёмная тема'),
          value: AppThemeStore.mode.value.label,
          page: () => const DarkModeView(),
        ),
        _Item(
          icon: Icons.language,
          title: tr('Language', 'Язык'),
          value: AppLanguageStore.current.label,
          page: () => const LanguageView(),
        ),
        _Item(
          icon: Icons.accessibility_new,
          title: 'Специальные возможности',
          page: () => const ToggleSettingsView(
            config: MoreSettingsConfig.accessibility,
          ),
        ),
        _Item(
          icon: Icons.signal_cellular_alt,
          title: 'Использование данных и качество медиафайлов',
          page: () =>
              const ToggleSettingsView(config: SettingsConfig.dataUsage),
        ),
      ],
    ),
    (
      'Для семей',
      [
        _Item(
          icon: Icons.family_restroom,
          title: 'Родительский контроль',
          page: () => const InfoView(
            title: 'Родительский контроль',
            icon: Icons.family_restroom,
            heading: 'Инструменты для родителей',
            text: 'Родители и подростки могут вместе настроить время в Instagram, ограничения на сообщения и видимость профиля.',
          ),
        ),
      ],
    ),
    (
      'Дополнительная информация и поддержка',
      [
        _Item(
          icon: Icons.support_outlined,
          title: 'Помощь',
          page: () => const InfoView(
            title: 'Помощь',
            icon: Icons.support_outlined,
            heading: 'Справочный центр',
            text:
                'Если что-то не работает, проверьте подключение к интернету и войдите в аккаунт заново. '
                'Изменить фото, биографию и пол можно в разделе «Редактировать профиль», пароль — в «Центр аккаунтов».',
          ),
        ),
        _Item(
          icon: Icons.shield_outlined,
          title: 'Центр конфиденциальности',
          page: () => const InfoView(
            title: 'Центр конфиденциальности',
            icon: Icons.shield_outlined,
            heading: 'Ваша конфиденциальность',
            text: 'Управляйте тем, кто видит ваш контент, в разделах «Конфиденциальность профиля», «Близкие друзья» и «Заблокированные».',
          ),
        ),
        _Item(
          icon: Icons.person_outline,
          title: 'Статус аккаунта',
          page: () => const InfoView(
            title: 'Статус аккаунта',
            icon: Icons.verified_user_outlined,
            heading: 'С вашим профилем все в порядке',
            text: 'Нарушений не обнаружено. Спасибо, что соблюдаете правила.',
          ),
        ),
        _Item(
          icon: Icons.info_outline,
          title: 'Информация',
          page: () => const InfoView(
            title: 'Информация',
            icon: AppIcons.camera,
            heading: 'Instagram',
            text: 'Версия 1.0.0',
          ),
        ),
      ],
    ),
  ];
}

class _Item {
  const _Item({
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget Function() page;
}

class _TextAction extends StatelessWidget {
  const _TextAction({
    required this.text,
    required this.color,
    required this.onTap,
  });

  final String text;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: AppTextStyles.body.copyWith(fontSize: 16, color: color),
        ),
      ),
    ),
  );
}
