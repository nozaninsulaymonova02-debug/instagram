import 'package:flutter/material.dart';
import 'package:team3/pages/profile/view_models/promote_view_model.dart';
import 'package:team3/pages/profile/widgets/insta_sheet.dart';
import 'package:team3/pages/profile/widgets/profile_button.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/pages/profile/widgets/media_thumb.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// «Объявление»: интихоби публикация → цель → бюджет → «Продвигать».
/// Бармегардонад `true`, агар сабт шуд.
class PromoteView extends StatelessWidget {
  const PromoteView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PromoteViewModel>(
      create: PromoteViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(
          title: Text(vm.post == null ? 'Choose a post' : 'Boost'),
        ),
        body: StateView(
          viewModel: vm,
          isEmpty: vm.posts.isEmpty,
          emptyText: 'To create an ad, share a photo or video first.',
          onRetry: vm.load,
          child: vm.post == null ? _posts(vm) : _settings(context, vm),
        ),
      ),
    );
  }

  Widget _posts(PromoteViewModel vm) => GridView.builder(
    padding: const EdgeInsets.all(1),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      mainAxisSpacing: 1,
      crossAxisSpacing: 1,
      childAspectRatio: 3 / 4,
    ),
    itemCount: vm.posts.length,
    itemBuilder: (context, i) {
      final p = vm.posts[i];
      return GestureDetector(
        onTap: () => vm.choosePost(p),
        child: ColoredBox(
          color: AppColors.inputFill,
          child: MediaThumb(file: p.image),
        ),
      );
    },
  );

  Widget _settings(BuildContext context, PromoteViewModel vm) {
    final post = vm.post!;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSizes.l),
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSizes.radius),
                    child: SizedBox(
                      width: 72,
                      height: 96,
                      child: MediaThumb(file: post.image),
                    ),
                  ),
                  const SizedBox(width: AppSizes.l),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Post', style: AppTextStyles.username),
                        TextButton(
                          style: TextButton.styleFrom(padding: EdgeInsets.zero),
                          onPressed: vm.clearPost,
                          child: Text('Edit', style: AppTextStyles.link),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: AppSizes.xxl),
              Text('Goal', style: AppTextStyles.title),
              const SizedBox(height: AppSizes.xs),
              for (final g in PromoteViewModel.goals)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    g,
                    style: AppTextStyles.body.copyWith(fontSize: 16),
                  ),
                  trailing: Icon(
                    vm.goal == g
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: vm.goal == g
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  onTap: () => vm.setGoal(g),
                ),
              const Divider(height: AppSizes.xxl),
              Text('Budget and duration', style: AppTextStyles.title),
              const SizedBox(height: AppSizes.l),
              Text(
                '\$${vm.total} for ${vm.days} days',
                style: AppTextStyles.title.copyWith(fontSize: 22),
              ),
              Text(
                'Estimated reach: ${vm.reach} accounts',
                style: AppTextStyles.secondary,
              ),
              const SizedBox(height: AppSizes.l),
              Text('Daily budget: \$${vm.budget}', style: AppTextStyles.body),
              Slider(
                value: vm.budget.toDouble(),
                min: 1,
                max: 100,
                divisions: 99,
                activeColor: AppColors.primary,
                onChanged: vm.setBudget,
              ),
              Text('Duration: ${vm.days} days', style: AppTextStyles.body),
              Slider(
                value: vm.days.toDouble(),
                min: 1,
                max: 30,
                divisions: 29,
                activeColor: AppColors.primary,
                onChanged: vm.setDays,
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.l),
            child: ProfileButton(
              label: 'Boost post',
              primary: true,
              height: AppSizes.buttonHeight,
              onTap: () async {
                await vm.save();
                if (!context.mounted) return;
                showToast(context, 'Ad created');
                Navigator.pop(context, true);
              },
            ),
          ),
        ),
      ],
    );
  }
}
