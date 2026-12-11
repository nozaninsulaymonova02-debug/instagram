import 'package:flutter/material.dart';
import 'package:team3/pages/reels/view_models/reels_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// TODO(reels): видеоро бо `video_player` дар widgets/reel_player.dart нишон диҳед.
class ReelsView extends StatelessWidget {
  const ReelsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ReelsViewModel>(
      create: ReelsViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        backgroundColor: AppColors.dark,
        body: StateView(
          viewModel: vm,
          isEmpty: vm.reels.isEmpty,
          onRetry: vm.load,
          child: PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: vm.reels.length,
            onPageChanged: vm.onPageChanged,
            itemBuilder: (context, i) {
              final reel = vm.reels[i];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Center(child: Text(reel.video, style: AppTextStyles.onDark)),
                  Positioned(
                    left: AppSizes.l,
                    bottom: AppSizes.xl,
                    child: Text(reel.userName, style: AppTextStyles.onDark),
                  ),
                  Positioned(
                    right: AppSizes.s,
                    bottom: AppSizes.xl,
                    child: IconButton(
                      icon: Icon(
                        reel.isLiked ? Icons.favorite : Icons.favorite_border,
                        color: reel.isLiked ? AppColors.like : AppColors.onDark,
                      ),
                      onPressed: () => vm.toggleLike(reel),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
