import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/profile/models/follow_user_model.dart';
import 'package:team3/pages/profile/view_models/follow_list_view_model.dart';
import 'package:team3/pages/profile/widgets/follow_user_tile.dart';
import 'package:team3/pages/profile/widgets/insta_sheet.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// «подписчики» ва «подписки» — ду таб, мисли Instagram.
class FollowListView extends StatelessWidget {
  const FollowListView({
    super.key,
    required this.userId,
    required this.userName,
    required this.initialTab,
    required this.followersCount,
    required this.followingCount,
  });

  final String userId;
  final String userName;

  /// 0 — подписчики, 1 — подписки.
  final int initialTab;
  final int followersCount;
  final int followingCount;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<FollowListViewModel>(
      create: () => FollowListViewModel(userId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        final loaded = vm.followers.isNotEmpty || vm.following.isNotEmpty;
        final followers = loaded ? vm.followers.length : followersCount;
        final following = loaded ? vm.following.length : followingCount;
        return DefaultTabController(
          length: 2,
          initialIndex: initialTab,
          child: Scaffold(
            appBar: AppBar(
              title: Text(userName),
              bottom: TabBar(
                labelColor: AppColors.textPrimary,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.textPrimary,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: AppColors.divider,
                labelStyle: AppTextStyles.username.copyWith(fontSize: 14),
                tabs: [
                  Tab(text: '$followers followers'),
                  Tab(text: '$following following'),
                ],
              ),
            ),
            body: StateView(
              viewModel: vm,
              isEmpty: !loaded && vm.isLoading,
              onRetry: vm.load,
              child: TabBarView(
                children: [
                  _List(vm: vm, users: vm.followers, empty: 'No followers'),
                  _List(vm: vm, users: vm.following, empty: 'No following'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.vm, required this.users, required this.empty});

  final FollowListViewModel vm;
  final List<FollowUserModel> users;
  final String empty;

  @override
  Widget build(BuildContext context) {
    final list = vm.filter(users);
    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.l),
            child: TextField(
              onChanged: vm.search,
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.inputFill,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.m),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.m),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          if (vm.error != null && users.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSizes.l),
              child: Text(
                vm.error!,
                style: AppTextStyles.secondary.copyWith(color: AppColors.error),
              ),
            ),
          if (list.isEmpty && !vm.isLoading)
            Padding(
              padding: const EdgeInsets.all(AppSizes.xxl),
              child: Center(child: Text(empty, style: AppTextStyles.secondary)),
            ),
          for (final user in list)
            FollowUserTile(
              user: user,
              isFollowing: user.userId == vm.myId ? null : vm.isFollowing(user),
              busy: vm.isBusy(user),
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.profile,
                arguments: user.userId,
              ),
              onFollow: () async {
                final ok = await vm.toggleFollow(user);
                if (!ok && context.mounted && vm.error != null) {
                  showToast(context, vm.error!);
                }
              },
            ),
        ],
      ),
    );
  }
}
