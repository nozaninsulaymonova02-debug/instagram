import 'package:flutter/material.dart';
import 'package:team3/pages/profile/models/follow_user_model.dart';
import 'package:team3/pages/profile/widgets/profile_button.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Сатри корбар: avatar · username · ном · тугмаи «Подписаться/Подписки».
class FollowUserTile extends StatelessWidget {
  const FollowUserTile({
    super.key,
    required this.user,
    required this.onTap,
    this.isFollowing,
    this.busy = false,
    this.onFollow,
  });

  final FollowUserModel user;
  final VoidCallback onTap;

  /// null — тугма нишон дода намешавад (масалан, худам).
  final bool? isFollowing;
  final bool busy;
  final VoidCallback? onFollow;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.l,
        vertical: AppSizes.s,
      ),
      child: Row(
        children: [
          AvatarView(image: user.image, size: 54),
          const SizedBox(width: AppSizes.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.username.copyWith(fontSize: 14),
                ),
                if (user.fullName.isNotEmpty)
                  Text(
                    user.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.secondary,
                  ),
              ],
            ),
          ),
          if (isFollowing != null)
            SizedBox(
              width: 112,
              child: ProfileButton(
                label: isFollowing! ? 'Following' : 'Follow',
                primary: !isFollowing!,
                loading: busy,
                height: 32,
                onTap: onFollow,
              ),
            ),
        ],
      ),
    ),
  );
}
