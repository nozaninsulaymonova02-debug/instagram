import 'package:flutter/material.dart';
import 'package:team3/shared/helpers/reply_marker.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/home_page/models/comment_model.dart';
import 'package:team3/pages/home_page/view_models/post_details_view_model.dart';
import 'package:team3/pages/home_page/widgets/comment_input.dart';
import 'package:team3/pages/home_page/widgets/comment_tile.dart';
import 'package:team3/pages/home_page/widgets/post_actions.dart';
import 'package:team3/pages/home_page/widgets/post_header.dart';
import 'package:team3/pages/home_page/widgets/post_images.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/share_sheet.dart';
import 'package:team3/shared/widgets/state_view.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Пост + шарҳҳо. Аргумент: `postId` (int).
/// Агар пост нест шавад, бо `pop(true)` мепӯшад — Home лентаро нав мекунад.
class PostDetailsView extends StatefulWidget {
  const PostDetailsView({super.key, required this.postId});

  final int postId;

  @override
  State<PostDetailsView> createState() => _PostDetailsViewState();
}

class _PostDetailsViewState extends State<PostDetailsView> {
  final _input = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// «Ответить» → «@username » дар майдон ва клавиатура мебарояд.
  CommentModel? _replyTarget;

  void _reply(CommentModel c) {
    _replyTarget = c;
    final mention = c.userName.isEmpty ? '' : '@${c.userName} ';
    _input.value = TextEditingValue(
      text: mention,
      selection: TextSelection.collapsed(offset: mention.length),
    );
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PostDetailsViewModel>(
      create: () => PostDetailsViewModel(widget.postId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        final post = vm.post;
        return Scaffold(
          appBar: AppBar(title: Text(tr('Post', 'Публикация'))),
          body: StateView(
            viewModel: vm,
            isEmpty: post == null,
            onRetry: vm.load,
            child: post == null
                ? const SizedBox.shrink()
                : Column(
                    children: [
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.textPrimary,
                          onRefresh: vm.load,
                          child: ListView(
                            children: [
                              PostHeader(
                                post: post,
                                onUserTap: () =>
                                    _openUser(context, post.userId),
                                onMore: vm.isMine
                                    ? () => _showPostMenu(context, vm)
                                    : null,
                              ),
                              PostImages(
                                images: post.images,
                                onDoubleTap: vm.likeByDoubleTap,
                              ),
                              PostActions(
                                post: post,
                                onLike: vm.toggleLike,
                                onComment: () {},
                                onShare: () =>
                                    showShareSheet(context, postId: post.id),
                                onSave: vm.toggleFavorite,
                              ),
                              _Info(vm: vm),
                              const Divider(height: AppSizes.xl),
                              if (vm.comments.isEmpty)
                                Padding(
                                  padding: EdgeInsets.all(AppSizes.xl),
                                  child: Column(
                                    children: [
                                      Text(
                                        tr(
                                          'No comments yet',
                                          'Комментариев пока нет',
                                        ),
                                        style: AppTextStyles.title,
                                      ),
                                      SizedBox(height: AppSizes.xs),
                                      Text(
                                        tr(
                                          'Start the conversation.',
                                          'Начните переписку.',
                                        ),
                                        style: AppTextStyles.secondary,
                                      ),
                                    ],
                                  ),
                                ),
                              for (final c in vm.comments)
                                CommentTile(
                                  comment: c,
                                  onUserTap: () => _openUser(context, c.userId),
                                  onReply: () => _reply(c),
                                  onDelete: vm.canDelete(c)
                                      ? () => _confirmDeleteComment(
                                          context,
                                          vm,
                                          c,
                                        )
                                      : null,
                                ),
                              const SizedBox(height: AppSizes.l),
                            ],
                          ),
                        ),
                      ),
                      CommentInput(
                        onSend: (text) async {
                          final target = _replyTarget;
                          final ok = await vm.addComment(
                            target == null
                                ? text
                                : ReplyMarker.attach(text, target.id),
                          );
                          if (ok) _replyTarget = null;
                          return ok;
                        },
                        isSending: vm.isSending,
                        controller: _input,
                        focusNode: _focus,
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  void _openUser(BuildContext context, String userId) {
    if (userId.isEmpty) return;
    Navigator.pushNamed(context, AppRoutes.profile, arguments: userId);
  }

  Future<void> _showPostMenu(
    BuildContext context,
    PostDetailsViewModel vm,
  ) async {
    final delete = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListTile(
          leading: const Icon(AppIcons.delete, color: AppColors.error),
          title: Text(
            tr('Delete', 'Удалить'),
            style: AppTextStyles.body.copyWith(color: AppColors.error),
          ),
          onTap: () => Navigator.pop(sheet, true),
        ),
      ),
    );
    if (delete != true || !context.mounted) return;

    final sure = await _confirm(
      context,
      tr('Delete post?', 'Удалить публикацию?'),
      tr(
        'This post cannot be restored.',
        'Эту публикацию нельзя восстановить.',
      ),
    );
    if (!sure || !context.mounted) return;
    if (await vm.deletePost() && context.mounted) {
      Navigator.pop(context, true);
    } else if (context.mounted && vm.error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(vm.error!)));
    }
  }

  Future<void> _confirmDeleteComment(
    BuildContext context,
    PostDetailsViewModel vm,
    CommentModel c,
  ) async {
    if (await _confirm(
      context,
      tr('Delete comment?', 'Удалить комментарий?'),
      c.text,
    )) {
      await vm.deleteComment(c);
    }
  }

  Future<bool> _confirm(BuildContext context, String title, String text) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title, style: AppTextStyles.title),
        content: Text(text, style: AppTextStyles.secondary),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(tr('Cancel', 'Отмена'), style: AppTextStyles.body),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(
              tr('Delete', 'Удалить'),
              style: AppTextStyles.link.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

/// Like-ҳо, матни пост ва вақт.
class _Info extends StatelessWidget {
  const _Info({required this.vm});

  final PostDetailsViewModel vm;

  @override
  Widget build(BuildContext context) {
    final post = vm.post!;
    const side = EdgeInsets.symmetric(horizontal: AppSizes.m + 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (post.likeCount > 0)
          Padding(
            padding: side,
            child: Text(
              post.likeCount == 1 ? '1 like' : '${post.likeCount} likes',
              style: AppTextStyles.username,
            ),
          ),
        if (post.content.isNotEmpty)
          Padding(
            padding: side.copyWith(top: AppSizes.xs),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${post.userName} ',
                    style: AppTextStyles.username,
                  ),
                  TextSpan(text: post.content, style: AppTextStyles.body),
                ],
              ),
            ),
          ),
        if (post.createdAt != null)
          Padding(
            padding: side.copyWith(top: AppSizes.xs),
            child: Text(
              timeAgoLong(post.createdAt),
              style: AppTextStyles.caption,
            ),
          ),
      ],
    );
  }
}
