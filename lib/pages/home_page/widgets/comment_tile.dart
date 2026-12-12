import 'package:flutter/material.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/pages/home_page/models/comment_model.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Як шарҳ мисли Instagram:
///   (avatar)  username  3h
///             матни шарҳ
///             Reply
/// Пахш карда нигоҳ доштан — нест кардан.
class CommentTile extends StatelessWidget {
  const CommentTile({
    super.key,
    required this.comment,
    this.onDelete,
    this.onUserTap,
    this.onReply,
  });

  final CommentModel comment;
  final VoidCallback? onDelete;
  final VoidCallback? onUserTap;
  final VoidCallback? onReply;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onLongPress: onDelete,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.l,
          AppSizes.s + 2,
          AppSizes.l,
          AppSizes.s,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: onUserTap,
              child: AvatarView(image: comment.userImage, size: 34),
            ),
            const SizedBox(width: AppSizes.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: GestureDetector(
                          onTap: onUserTap,
                          child: Text(
                            comment.userName,
                            style: AppTextStyles.username.copyWith(
                              fontSize: 12.5,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      if (comment.createdAt != null) ...[
                        const SizedBox(width: AppSizes.s - 2),
                        Text(
                          timeAgo(comment.createdAt),
                          style: AppTextStyles.small,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(comment.text, style: AppTextStyles.body),
                  const SizedBox(height: AppSizes.xs + 2),
                  GestureDetector(
                    onTap: onReply,
                    child: Text(
                      tr('Reply', 'Ответить'),
                      style: AppTextStyles.small.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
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
