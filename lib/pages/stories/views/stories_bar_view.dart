import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/stories/view_models/stories_bar_view_model.dart';
import 'package:team3/pages/stories/widgets/story_circle.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Сатри уфуқии stories дар болои Home: аввал «Your story», баъд дигарон.
class StoriesBarView extends StatelessWidget {
  const StoriesBarView({super.key, this.createViewModel});

  /// Барои тестҳо: ViewModel бо сервери қалбакӣ.
  final StoriesBarViewModel Function()? createViewModel;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<StoriesBarViewModel>(
      create: createViewModel ?? StoriesBarViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => SizedBox(
        height: 108,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(
            AppSizes.s,
            AppSizes.xs,
            AppSizes.s,
            0,
          ),
          itemCount: vm.users.length + 1,
          separatorBuilder: (_, _) => const SizedBox(width: 2),
          itemBuilder: (context, i) {
            if (i == 0) {
              return StoryCircle(
                image: vm.myAvatar,
                label: tr('Your story', 'Ваша история'),
                labelIsSecondary: true,
                hasStory: vm.hasMyStory,
                showAdd: true,
                isLoading: vm.isUploading,
                onAdd: () => _addStory(context, vm),
                onTap: () => vm.hasMyStory
                    ? _open(context, vm, vm.myUserId)
                    : _addStory(context, vm),
              );
            }
            final user = vm.users[i - 1];
            return StoryCircle(
              image: user.userImage,
              label: user.userName,
              seen: vm.isSeen(user),
              onTap: () => _open(context, vm, user.userId),
            );
          },
        ),
      ),
    );
  }

  Future<void> _open(
    BuildContext context,
    StoriesBarViewModel vm,
    String userId,
  ) async {
    final changed = await Navigator.pushNamed(
      context,
      AppRoutes.storyViewer,
      arguments: userId,
    );
    if (userId != vm.myUserId) vm.markSeen(userId);
    // Story-и худам нест шуд — аз нав мегирем.
    if (changed == true) vm.load();
  }

  Future<void> _addStory(BuildContext context, StoriesBarViewModel vm) async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    final ok = await vm.addStory(
      ApiFile(
        field: 'Image',
        fileName: file.name,
        bytes: await file.readAsBytes(),
      ),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? tr('Story added', 'История добавлена')
              : tr(
                  'Could not upload the story. Try again.',
                  'Не удалось загрузить историю. Попробуйте снова.',
                ),
        ),
      ),
    );
  }
}
