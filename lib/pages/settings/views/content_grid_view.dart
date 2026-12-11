import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/settings/models/settings_post_model.dart';
import 'package:team3/pages/settings/view_models/content_grid_view_model.dart';
import 'package:team3/pages/settings/widgets/content_cell.dart';
import 'package:team3/pages/settings/widgets/settings_tile.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/token/token_storage.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// «Сохраненное», «Публикации», «Reels», «Архив историй».
class ContentGridView extends StatelessWidget {
  const ContentGridView({super.key, required this.source});

  final ContentSource source;

  String get _title => switch (source) {
    ContentSource.saved => 'Сохраненное',
    ContentSource.posts => 'Публикации',
    ContentSource.reels => 'Reels',
    ContentSource.stories => 'Архив историй',
  };

  String get _empty => switch (source) {
    ContentSource.saved =>
      'Сохраняйте фото и видео, которые хотите посмотреть снова.',
    ContentSource.posts => 'Вы еще ничего не опубликовали.',
    ContentSource.reels => 'У вас пока нет видео Reels.',
    ContentSource.stories =>
      'Ваши истории будут сохраняться в архиве после того, как исчезнут.',
  };

  bool get _isStories => source == ContentSource.stories;

  void _open(BuildContext context, SettingsPostModel item) {
    if (_isStories) {
      Navigator.pushNamed(
        context,
        AppRoutes.storyViewer,
        arguments: TokenStorage.userId,
      );
    } else {
      Navigator.pushNamed(
        context,
        AppRoutes.postDetails,
        arguments: item.postId,
      );
    }
  }

  Future<void> _delete(BuildContext context, ContentGridViewModel vm) async {
    final n = vm.selected.length;
    final ok = await confirmAction(
      context,
      title: _isStories ? 'Удалить истории ($n)?' : 'Удалить публикации ($n)?',
      message: 'Это действие нельзя отменить.',
      action: 'Удалить',
    );
    if (!ok || !context.mounted) return;
    final done = await vm.deleteSelected();
    if (context.mounted) {
      showSettingsToast(context, done ? 'Удалено' : (vm.error ?? 'Ошибка'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ContentGridViewModel>(
      create: () => ContentGridViewModel(source),
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(
          title: Text(_title),
          actions: [
            if (vm.canDelete && vm.items.isNotEmpty)
              TextButton(
                onPressed: vm.toggleSelecting,
                child: Text(
                  vm.selecting ? 'Отмена' : 'Выбрать',
                  style: AppTextStyles.link.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
          ],
        ),
        body: StateView(
          viewModel: vm,
          isEmpty: vm.items.isEmpty,
          onRetry: vm.load,
          emptyText: _empty,
          child: RefreshIndicator(
            onRefresh: vm.load,
            child: CustomScrollView(
              slivers: [
                if (source == ContentSource.saved)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSizes.l,
                        AppSizes.s,
                        AppSizes.l,
                        AppSizes.m,
                      ),
                      child: Text(
                        'Видео Reels и публикации',
                        style: AppTextStyles.title,
                      ),
                    ),
                  ),
                SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 1.5,
                    crossAxisSpacing: 1.5,
                    childAspectRatio: _isStories ? 9 / 16 : 3 / 4,
                  ),
                  itemCount: vm.items.length,
                  itemBuilder: (context, i) {
                    final item = vm.items[i];
                    return ContentCell(
                      item: item,
                      showDate: _isStories,
                      selecting: vm.selecting,
                      selected: vm.selected.contains(item.id),
                      onTap: () =>
                          vm.selecting ? vm.toggle(item) : _open(context, item),
                    );
                  },
                ),
                if (_isStories)
                  const SliverToBoxAdapter(
                    child: SettingsFooter(
                      'Ваши архивированные истории недоступны для просмотра, если вы ими не поделитесь.',
                    ),
                  ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: vm.selecting
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.l),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                    ),
                    onPressed: vm.selected.isEmpty || vm.isLoading
                        ? null
                        : () => _delete(context, vm),
                    child: Text('Удалить (${vm.selected.length})'),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
