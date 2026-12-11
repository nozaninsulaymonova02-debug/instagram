import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/widgets/network_image_view.dart';

/// Расми корбар. `hasStory: true` — ҳалқаи рангаи story.
class AvatarView extends StatelessWidget {
  const AvatarView({
    super.key,
    required this.image,
    this.size = AppSizes.avatarMedium,
    this.hasStory = false,
    this.storySeen = false,
  });

  /// Номи файл аз сервер ё суроғаи пурра.
  final String? image;
  final double size;
  final bool hasStory;
  final bool storySeen;

  @override
  Widget build(BuildContext context) {
    final hasImage = (image ?? '').isNotEmpty;
    final circle = ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: hasImage
            ? NetworkImageView(image: image, placeholderIcon: null)
            : ColoredBox(
                color: AppColors.avatarFill,
                child: Icon(
                  Icons.person,
                  size: size * 0.62,
                  color: AppColors.avatarIcon,
                ),
              ),
      ),
    );
    if (!hasStory) {
      return DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.divider, width: 0.5),
        ),
        child: circle,
      );
    }

    return Container(
      padding: EdgeInsets.all(storySeen ? 1 : AppSizes.storyRing),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: storySeen ? AppColors.storySeen : null,
        gradient: storySeen
            ? null
            : const LinearGradient(
                colors: AppColors.storyGradient,
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.storyRing),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.background,
        ),
        child: circle,
      ),
    );
  }
}
