import 'package:flutter/material.dart';
import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/storage/comment_like_storage.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Варақаи «Комментарии» аз поён, мисли Instagram.
Future<void> showReelComments(
  BuildContext context, {
  required ReelModel reel,
  required Future<void> Function(String text) onSend,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (_) => ReelCommentsSheet(reel: reel, onSend: onSend),
  );
}

class ReelCommentsSheet extends StatefulWidget {
  const ReelCommentsSheet({
    super.key,
    required this.reel,
    required this.onSend,
  });

  final ReelModel reel;
  final Future<void> Function(String text) onSend;

  @override
  State<ReelCommentsSheet> createState() => _ReelCommentsSheetState();
}

class _ReelCommentsSheetState extends State<ReelCommentsSheet> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// «Ответить» → «@username » дар майдон ва клавиатура мебарояд.
  void _reply(ReelCommentModel c) {
    final mention = '@${c.userName} ';
    _controller.value = TextEditingValue(
      text: mention,
      selection: TextSelection.collapsed(offset: mention.length),
    );
    _focus.requestFocus();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.onSend(text);
      _controller.clear();
    } catch (e) {
      _error = tr('Comment was not sent', 'Комментарий не отправлен');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final comments = widget.reel.comments;
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SizedBox(
        height: media.size.height * 0.7,
        child: Column(
          children: [
            const SizedBox(height: AppSizes.s),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.m),
              child: Text(
                tr('Comments', 'Комментарии'),
                style: AppTextStyles.title,
              ),
            ),
            Divider(height: 1, color: AppColors.divider),
            Expanded(
              child: comments.isEmpty
                  ? Center(
                      child: Text(
                        tr(
                          'No comments yet.\nStart the conversation.',
                          'Комментариев пока нет.\nНачните переписку.',
                        ),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.secondary,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: AppSizes.s),
                      itemCount: comments.length,
                      itemBuilder: (_, i) => _CommentTile(
                        comment: comments[i],
                        onReply: () => _reply(comments[i]),
                      ),
                    ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.xs),
                child: Text(
                  _error!,
                  style: AppTextStyles.caption.copyWith(color: AppColors.error),
                ),
              ),
            Divider(height: 1, color: AppColors.divider),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.l,
                vertical: AppSizes.s,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final e in ['❤️', '🙌', '🔥', '👏', '😢', '😍', '😮', '😂'])
                    GestureDetector(
                      onTap: () => _controller.text += e,
                      child: Text(e, style: const TextStyle(fontSize: 24)),
                    ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.m,
                  AppSizes.s,
                  AppSizes.s,
                  AppSizes.s,
                ),
                child: Row(
                  children: [
                    const AvatarView(image: '', size: AppSizes.avatarSmall),
                    const SizedBox(width: AppSizes.m),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focus,
                        onSubmitted: (_) => _send(),
                        style: AppTextStyles.body,
                        decoration: InputDecoration(
                          hintText: tr(
                            'What do you think of this?',
                            'Что вы думаете об этом?',
                          ),
                          hintStyle: AppTextStyles.secondary,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                      ),
                    ),
                    _sending
                        ? const Padding(
                            padding: EdgeInsets.all(AppSizes.m),
                            child: SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : TextButton(
                            onPressed: _send,
                            child: Text(
                              tr('Post', 'Опубликовать'),
                              style: AppTextStyles.link,
                            ),
                          ),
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

class _CommentTile extends StatefulWidget {
  const _CommentTile({required this.comment, required this.onReply});

  final ReelCommentModel comment;
  final VoidCallback onReply;

  @override
  State<_CommentTile> createState() => _CommentTileState();
}

class _CommentTileState extends State<_CommentTile> {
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
    final onReply = widget.onReply;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.l,
        AppSizes.s,
        AppSizes.m,
        AppSizes.s,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AvatarView(image: comment.userImage, size: 38),
          const SizedBox(width: AppSizes.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: comment.userName,
                        style: AppTextStyles.username,
                      ),
                      TextSpan(
                        text: '  ${timeAgo(comment.date)}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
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
          GestureDetector(
            onTap: _toggleLike,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSizes.m, 4, AppSizes.s, 4),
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
    );
  }
}
