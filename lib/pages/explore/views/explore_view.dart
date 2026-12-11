import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/explore/view_models/explore_view_model.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

class ExploreView extends StatelessWidget {
  const ExploreView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ExploreViewModel>(
      create: ExploreViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(
          title: TextField(
            decoration: const InputDecoration(
              hintText: 'Search',
              prefixIcon: Icon(Icons.search),
            ),
            onSubmitted: vm.search,
          ),
        ),
        body: vm.isSearching
            ? StateView(
                viewModel: vm,
                isEmpty: vm.users.isEmpty,
                emptyText: 'Ҳеҷ кас ёфт нашуд',
                child: ListView(
                  children: [
                    for (final user in vm.users)
                      ListTile(
                        leading: AvatarView(image: user.avatar),
                        title: Text(
                          user.userName,
                          style: AppTextStyles.username,
                        ),
                        subtitle: Text(
                          user.fullName,
                          style: AppTextStyles.secondary,
                        ),
                        onTap: () {
                          vm.openUser(user);
                          Navigator.pushNamed(
                            context,
                            AppRoutes.profile,
                            arguments: user.id,
                          );
                        },
                      ),
                  ],
                ),
              )
            : StateView(
                viewModel: vm,
                isEmpty: vm.posts.isEmpty,
                onRetry: vm.load,
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
              ),
      ),
    );
  }
}
