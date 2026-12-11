import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/settings/models/settings_user_model.dart';
import 'package:team3/pages/settings/view_models/user_pick_view_model.dart';
import 'package:team3/pages/settings/widgets/settings_tile.dart';
import 'package:team3/pages/settings/widgets/settings_user_tile.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/loading_view.dart';

/// «Близкие друзья», «Избранное», «Скрытые»: рӯйхат бо checkbox,
/// боло — интихобшудагон ва «Очистить все», поён — «Рекомендации».
class UserPickView extends StatelessWidget {
  const UserPickView({
    super.key,
    required this.title,
    required this.storageKey,
    required this.description,
  });

  final String title;
  final String storageKey;
  final String description;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<UserPickViewModel>(
      create: () => UserPickViewModel(storageKey),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        final selected = vm.filter(vm.selected);
        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSizes.s),
                child: IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  icon: const Icon(Icons.check, color: AppColors.onDark),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
          body: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.xl,
                  AppSizes.s,
                  AppSizes.xl,
                  AppSizes.s,
                ),
                child: Text(
                  description,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.secondary.copyWith(fontSize: 13),
                ),
              ),
              SettingsSearchField(onChanged: vm.search),
              const Divider(),
              if (vm.selected.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.l,
                    AppSizes.m,
                    AppSizes.s,
                    0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _people(vm.selected.length),
                          style: AppTextStyles.body.copyWith(fontSize: 16),
                        ),
                      ),
                      TextButton(
                        onPressed: vm.clear,
                        child: const Text('Очистить все'),
                      ),
                    ],
                  ),
                ),
                for (final u in selected) _tile(context, vm, u),
              ],
              const SettingsHeader('Рекомендации'),
              if (vm.isLoading && vm.people.isEmpty)
                const SizedBox(height: 120, child: LoadingView())
              else if (vm.error != null && vm.people.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSizes.l),
                  child: Text(
                    vm.error!,
                    style: AppTextStyles.secondary.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                )
              else if (vm.suggestions.isEmpty)
                Padding(
                  padding: EdgeInsets.all(AppSizes.l),
                  child: Text(
                    'Подпишитесь на людей, чтобы добавить их сюда.',
                    style: AppTextStyles.secondary,
                  ),
                ),
              for (final u in vm.suggestions) _tile(context, vm, u),
            ],
          ),
        );
      },
    );
  }

  Widget _tile(
    BuildContext context,
    UserPickViewModel vm,
    SettingsUserModel u,
  ) => SettingsUserTile(
    user: u,
    onTap: () => vm.toggle(u),
    trailing: Checkbox(
      value: vm.isSelected(u),
      onChanged: (_) => vm.toggle(u),
      activeColor: AppColors.textPrimary,
      side: BorderSide(color: AppColors.textSecondary, width: 1.5),
    ),
  );

  static String _people(int n) {
    final mod10 = n % 10;
    final mod100 = n % 100;
    final word = (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14))
        ? 'человека'
        : 'человек';
    return '$n $word';
  }
}

/// «Заблокированные»: рӯйхат бо тугмаи «Разблокировать» ва «+» барои илова.
class BlockedView extends StatelessWidget {
  const BlockedView({super.key, required this.storageKey});

  final String storageKey;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<UserPickViewModel>(
      create: () => UserPickViewModel(storageKey),
      onReady: (vm) => vm.loadSelected(),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(
          title: const Text('Заблокированные профили'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add, size: 28),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserPickView(
                      title: 'Заблокировать',
                      storageKey: storageKey,
                      description: 'Заблокированные люди не смогут найти ваш профиль, публикации или истории.',
                    ),
                  ),
                );
                vm.loadSelected();
              },
            ),
          ],
        ),
        body: vm.selected.isEmpty
            ? Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.xxl),
                  child: Text(
                    'Вы никого не заблокировали.\nНажмите «+», чтобы заблокировать аккаунт.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.secondary,
                  ),
                ),
              )
            : ListView(
                children: [
                  for (final u in vm.selected)
                    SettingsUserTile(
                      user: u,
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.profile,
                        arguments: u.userId,
                      ),
                      trailing: SizedBox(
                        height: 34,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 34),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.l,
                            ),
                          ),
                          onPressed: () => vm.toggle(u),
                          child: const Text('Разблокировать'),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
