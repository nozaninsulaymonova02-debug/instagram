import 'package:flutter/material.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/count_format.dart';

/// ♡  💬  ➤ ······ • • ● • ······ 🔖
/// Нуқтаҳои carousel дар мобайни ҳамин сатр меистанд, мисли Instagram.
class PostActions extends StatelessWidget {
  const PostActions({
    super.key,
    required this.post,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onSave,
    this.onRepost,
    this.pageCount = 1,
    this.page = 0,
  });

  final PostModel post;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSave;

  /// null бошад — тугмаи 🔁 нест.
  final VoidCallback? onRepost;
  final int pageCount;
  final int page;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (pageCount > 1) _Dots(count: pageCount, index: page),
          Row(
            children: [
              const SizedBox(width: AppSizes.xs),
              _ActionButton(
                icon: post.isLiked ? AppIcons.liked : AppIcons.like,
                color: post.isLiked ? AppColors.like : AppColors.textPrimary,
                label: _count(post.likeCount),
                onTap: onLike,
              ),
              _ActionButton(
                icon: AppIcons.comment,
                label: _count(post.commentCount),
                onTap: onComment,
                mirror: true,
              ),
              if (onRepost != null)
                _ActionButton(
                  icon: AppIcons.repost,
                  // Repost шуд — ранг иваз намешавад (мисли Reels), танҳо шумора меояд.
                  label: post.isReposted ? '1' : '',
                  onTap: onRepost!,
                ),
              _ActionButton(icon: AppIcons.share, onTap: onShare),
              const Spacer(),
              _ActionButton(
                icon: post.isFavorite ? AppIcons.saved : AppIcons.save,
                onTap: onSave,
              ),
              const SizedBox(width: AppSizes.xs),
            ],
          ),
        ],
      ),
    );
  }
}

String _count(int n) => n > 0 ? formatCount(n, compact: true) : '';

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.onTap,
    this.color,
    this.label = '',
    this.mirror = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// null — ранги матни theme.
  final Color? color;

  /// Ҳубобчаи шарҳ дар Instagram «думча»-ро ба чап дорад.
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    final Widget glyph = Icon(
      icon,
      size: AppSizes.icon,
      color: color ?? AppColors.textPrimary,
    );
    return InkResponse(
      onTap: onTap,
      radius: 22,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.s,
          vertical: AppSizes.s,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            mirror ? Transform.flip(flipX: true, child: glyph) : glyph,
            if (label.isNotEmpty) ...[
              const SizedBox(width: 5),
              Text(
                label,
                style: AppTextStyles.username.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == index ? AppColors.primary : AppColors.storySeen,
            ),
          ),
      ],
    );
  }
}
