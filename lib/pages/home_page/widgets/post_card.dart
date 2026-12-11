import 'package:flutter/material.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/pages/home_page/widgets/post_actions.dart';
import 'package:team3/pages/home_page/widgets/post_header.dart';
import 'package:team3/pages/home_page/widgets/post_images.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/count_format.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Як пост дар лента — айнан тартиби Instagram:
/// сар → расм → ♡ 💬 ➤ 🔖 → «1,234 likes» → матн → «View all N comments» → «2 days ago».
class PostCard extends StatefulWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onDoubleTapLike,
    required this.onSave,
    required this.onOpenComments,
    required this.onOpenUser,
    required this.onShare,
    this.onOpenReel,
  });

  final PostModel post;
  final VoidCallback onLike;
  final VoidCallback onDoubleTapLike;
  final VoidCallback onSave;
  final VoidCallback onOpenComments;
  final VoidCallback onOpenUser;
  final VoidCallback onShare;

  /// Зарба ба видео — дар Reels кушода мешавад.
  final VoidCallback? onOpenReel;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  int _page = 0;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    const side = EdgeInsets.symmetric(horizontal: AppSizes.m + 2);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostHeader(post: post, onUserTap: widget.onOpenUser),
          PostImages(
            images: post.images,
            onDoubleTap: widget.onDoubleTapLike,
            onPageChanged: (i) => setState(() => _page = i),
            onVideoTap: widget.onOpenReel,
          ),
          PostActions(
            post: post,
            onLike: widget.onLike,
            onComment: widget.onOpenComments,
            onShare: widget.onShare,
            onSave: widget.onSave,
            pageCount: post.images.length,
            page: _page,
          ),
          if (post.likeCount > 0)
            Padding(
              padding: side,
              child: Text(
                tr(
                  '${formatCount(post.likeCount)} ${post.likeCount == 1 ? 'like' : 'likes'}',
                  'Нравится: ${formatCount(post.likeCount)}',
                ),
                style: AppTextStyles.username,
              ),
            ),
          if (post.content.isNotEmpty)
            Padding(
              padding: side.copyWith(top: AppSizes.xs),
              child: GestureDetector(
                onTap: () => setState(() => _expanded = !_expanded),
                child: _Caption(
                  userName: post.userName,
                  text: post.content,
                  expanded: _expanded,
                ),
              ),
            ),
          if (post.commentCount > 0)
            Padding(
              padding: side.copyWith(top: AppSizes.xs),
              child: GestureDetector(
                onTap: widget.onOpenComments,
                child: Text(
                  post.commentCount == 1
                      ? tr('View 1 comment', 'Посмотреть 1 комментарий')
                      : tr(
                          'View all ${formatCount(post.commentCount)} comments',
                          'Посмотреть все комментарии (${formatCount(post.commentCount)})',
                        ),
                  style: AppTextStyles.secondary,
                ),
              ),
            ),
          if (post.createdAt != null)
            Padding(
              padding: side.copyWith(top: AppSizes.xs),
              child: Text(
                timeAgoLong(post.createdAt),
                style: AppTextStyles.small,
              ),
            ),
        ],
      ),
    );
  }
}

/// «username матн... more» — то 2 сатр, зарба — пурра.
class _Caption extends StatelessWidget {
  const _Caption({
    required this.userName,
    required this.text,
    required this.expanded,
  });

  final String userName;
  final String text;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final span = TextSpan(
      children: [
        TextSpan(text: '$userName ', style: AppTextStyles.username),
        TextSpan(text: text, style: AppTextStyles.body),
      ],
    );
    if (expanded) return Text.rich(span);

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: span,
          maxLines: 2,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: constraints.maxWidth);
        if (!painter.didExceedMaxLines) return Text.rich(span);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(span, maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(tr('more', 'ещё'), style: AppTextStyles.secondary),
          ],
        );
      },
    );
  }
}
