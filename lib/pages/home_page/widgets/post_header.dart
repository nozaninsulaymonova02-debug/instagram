import 'package:flutter/material.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Сарлавҳа болои худи расм/видео (Instagram-и нав):
/// avatar · ном · «♫ Original audio» · ☰.
class PostOverlayHeader extends StatelessWidget {
  const PostOverlayHeader({
    super.key,
    required this.post,
    this.onUserTap,
    this.onMore,
  });

  final PostModel post;
  final VoidCallback? onUserTap;
  final VoidCallback? onMore;

  static const _shadow = [
    Shadow(color: AppColors.overlayStrong, blurRadius: 6),
  ];

  @override
  Widget build(BuildContext context) {
    final isVideo =
        post.images.isNotEmpty && ApiConfig.isVideo(post.images.first);
    final sub = isVideo
        ? '♫ ${post.userName} · ${tr('Original audio', 'Оригинальный звук')}'
        : post.title;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.overlay, AppColors.transparent],
        ),
      ),
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            const SizedBox(width: AppSizes.m),
            GestureDetector(
              onTap: onUserTap,
              child: AvatarView(image: post.userImage, size: 40),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: onUserTap,
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.onDark.copyWith(
                        fontWeight: FontWeight.w600,
                        shadows: _shadow,
                      ),
                    ),
                    if (sub.isNotEmpty)
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.onDark.copyWith(
                          fontSize: 13,
                          shadows: _shadow,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            IconButton(
              onPressed: onMore ?? () {},
              icon: const Icon(
                AppIcons.moreLines,
                color: AppColors.onDark,
                size: 28,
                shadows: _shadow,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Сари пост: avatar · username (зераш title) · «⋯».
class PostHeader extends StatelessWidget {
  const PostHeader({
    super.key,
    required this.post,
    this.onUserTap,
    this.onMore,
  });

  final PostModel post;
  final VoidCallback? onUserTap;

  /// «⋯». Агар null бошад — тугма хира, вале ҷояш мемонад (мисли Instagram).
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          const SizedBox(width: AppSizes.m),
          GestureDetector(
            onTap: onUserTap,
            child: AvatarView(
              image: post.userImage,
              size: AppSizes.avatarSmall,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: onUserTap,
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.userName,
                    style: AppTextStyles.username,
                    maxLines: 1,
                  ),
                  if (post.title.isNotEmpty)
                    Text(post.title, style: AppTextStyles.small, maxLines: 1),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: onMore ?? () {},
            icon: const Icon(AppIcons.more, size: 22),
          ),
          const SizedBox(width: AppSizes.xs),
        ],
      ),
    );
  }
}
