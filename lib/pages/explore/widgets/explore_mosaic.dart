import 'package:flutter/material.dart';
import 'package:team3/pages/explore/models/explore_post_model.dart';
import 'package:team3/pages/explore/widgets/format_count.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/media_view.dart';

/// Фосилаи байни катакҳо (мисли Instagram, хеле борик).
const double exploreGap = 2;

/// Як катак: расм ё кадри аввали видео, бо нишонаҳои Instagram.
class ExploreTile extends StatelessWidget {
  const ExploreTile({super.key, required this.post, required this.onTap});

  final ExplorePostModel post;
  final ValueChanged<ExplorePostModel> onTap;

  static const List<Shadow> _shadow = [
    Shadow(color: AppColors.overlay, blurRadius: 4),
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(post),
      child: ColoredBox(
        color: AppColors.inputFill,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Видео: танҳо кадри аввал, бе овоз ва бе бозӣ.
            IgnorePointer(
              child: MediaView(
                file: post.image,
                autoPlay: false,
                interactive: false,
              ),
            ),
            if (post.isVideo)
              const Positioned(
                top: AppSizes.s,
                right: AppSizes.s,
                child: Icon(
                  AppIcons.reels,
                  color: AppColors.onDark,
                  size: 20,
                  shadows: _shadow,
                ),
              )
            else if (post.imageCount > 1)
              const Positioned(
                top: AppSizes.s,
                right: AppSizes.s,
                child: Icon(
                  Icons.collections_outlined,
                  color: AppColors.onDark,
                  size: 18,
                  shadows: _shadow,
                ),
              ),
            // Сояи поён ва 👁 шумораи тамошо — мисли Instagram.
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 48,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.transparent, AppColors.overlay],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: AppSizes.s,
              bottom: AppSizes.s,
              child: Row(
                children: [
                  const Icon(
                    AppIcons.views,
                    color: AppColors.onDark,
                    size: 15,
                    shadows: _shadow,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    formatCount(post.viewCount),
                    style: AppTextStyles.onDark.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      shadows: _shadow,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
