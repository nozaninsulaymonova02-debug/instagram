import 'package:flutter/material.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/pages/home_page/models/comment_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/storage/comment_like_storage.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Як шарҳ мисли Instagram:
///   (avatar)  username  3h                          ♡
///             матни шарҳ                            1
///             Reply
/// Пахш карда нигоҳ доштан — нест кардан. ♡ дар дастгоҳ нигоҳ дошта мешавад.
class CommentTile extends StatefulWidget {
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
  State<CommentTile> createState() => _CommentTileState();
}

class _CommentTileState extends State<CommentTile> {
  late bool _liked = CommentLikeStorage.has(widget.comment.id);

  @override
  void initState() {
    super.initState();
    CommentLikeStorage.load().then((set) {
      if (mounted && set.contains(widget.comment.id) != _liked) {
        setState(() => _liked = !_liked);
      }
    });
  }

  Future<void> _toggleLike() async {
    setState(() => _liked = !_liked);
    _liked = await CommentLikeStorage.toggle(widget.comment.id);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final comment = widget.comment;
    return InkWell(
      onLongPress: widget.onDelete,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.l,
          AppSizes.s + 2,
          AppSizes.m,
          AppSizes.s,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: widget.onUserTap,
              child: AvatarView(image: comment.userImage, size: 38),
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
                          onTap: widget.onUserTap,
                          child: Text(
                            comment.userName,
                            style: AppTextStyles.username.copyWith(
                              fontSize: 13.5,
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
                  const SizedBox(height: AppSizes.s),
                  GestureDetector(
                    onTap: widget.onReply,
                    behavior: HitTestBehavior.opaque,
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
            GestureDetector(
              onTap: _toggleLike,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.m,
                  4,
                  AppSizes.s,
                  4,
                ),
                child: Column(
                  children: [
                    Icon(
                      _liked ? AppIcons.liked : AppIcons.like,
                      size: 22,
                      color: _liked ? AppColors.like : AppColors.textSecondary,
                    ),
                    if (_liked) Text('1', style: AppTextStyles.small),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
