import 'package:flutter/material.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/pages/explore/models/search_user_model.dart';
import 'package:team3/pages/explore/widgets/format_count.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Қатори корбар дар натиҷаҳо ва таърих: avatar, username, ном.
/// [onRemove] — «✕» дар таърих.
class SearchUserTile extends StatelessWidget {
  const SearchUserTile({
    super.key,
    required this.user,
    required this.onTap,
    this.onRemove,
  });

  final SearchUserModel user;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  String get _subtitle {
    if (user.fullName.isNotEmpty) return user.fullName;
    if (user.subscribersCount > 0) {
      return tr(
        '${formatCount(user.subscribersCount)} followers',
        '${formatCount(user.subscribersCount)} подписчиков',
      );
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = _subtitle;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.l,
          vertical: AppSizes.s,
        ),
        child: Row(
          children: [
            AvatarView(image: user.avatar, size: 48),
            const SizedBox(width: AppSizes.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.userName, style: AppTextStyles.username),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.secondary,
                    ),
                ],
              ),
            ),
            if (onRemove != null)
              IconButton(
                icon: Icon(
                  Icons.close,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                onPressed: onRemove,
              ),
          ],
        ),
      ),
    );
  }
}
