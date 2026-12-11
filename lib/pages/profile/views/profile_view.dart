import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/profile/view_models/profile_view_model.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// Аргумент: `userId` (String) ё null — профили худам.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key, this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ProfileViewModel>(
      create: () => ProfileViewModel(userId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        final p = vm.profile;
        return Scaffold(
          appBar: AppBar(
            title: Text(p?.userName ?? ''),
            actions: [
              if (vm.isMine) ...[
                IconButton(
                  icon: const Icon(Icons.add_box_outlined),
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.newPost),
                ),
                IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.settings),
                ),
              ],
            ],
          ),
          body: StateView(
            viewModel: vm,
            isEmpty: p == null,
            onRetry: vm.load,
            child: RefreshIndicator(
              onRefresh: vm.load,
              child: ListView(
                children: [
                  if (p != null)
                    Padding(
                      padding: const EdgeInsets.all(AppSizes.l),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AvatarView(
                                image: p.image,
                                size: AppSizes.avatarProfile,
                              ),
                              Expanded(child: _Counter('posts', p.postCount)),
                              Expanded(
                                child: _Counter(
                                  'followers',
                                  p.subscribersCount,
                                ),
                              ),
                              Expanded(
                                child: _Counter(
                                  'following',
                                  p.subscriptionsCount,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSizes.m),
                          Text(p.fullName, style: AppTextStyles.username),
                          Text(p.about, style: AppTextStyles.body),
                          const SizedBox(height: AppSizes.m),
                          if (!vm.isMine)
                            ElevatedButton(
                              onPressed: vm.toggleFollow,
                              child: Text(
                                vm.isFollowing ? 'Following' : 'Follow',
                              ),
                            ),
                        ],
                      ),
                    ),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: AppSizes.xs / 2,
                          crossAxisSpacing: AppSizes.xs / 2,
                        ),
                    itemCount: vm.posts.length,
                    itemBuilder: (context, i) => GestureDetector(
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.postDetails,
                        arguments: vm.posts[i].id,
                      ),
                      child: NetworkImageView(image: vm.posts[i].image),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter(this.label, this.value);

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('$value', style: AppTextStyles.count),
      Text(label, style: AppTextStyles.body),
    ],
  );
}
