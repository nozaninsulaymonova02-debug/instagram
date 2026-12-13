import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/home_page/models/comment_model.dart';
import 'package:team3/pages/home_page/view_models/post_details_view_model.dart';
import 'package:team3/pages/home_page/widgets/comment_input.dart';
import 'package:team3/pages/home_page/widgets/comment_tile.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/error_view.dart';
import 'package:team3/shared/widgets/media_view.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Шарҳҳо мисли Instagram: дар боло худи пост (расм/видео) хурд мешавад,
/// дар поён панели шарҳҳо. Панелро болову поён кашидан мумкин; поён кашӣ — пўшида мешавад.
/// Шумораи нави шарҳҳоро бармегардонад (ё null, агар бор нашуда бошад).
Future<int?> showCommentsSheet(
  BuildContext context,
  int postId, {
  String? media,
  String? userName,
  PostDetailsViewModel Function()? createViewModel,
}) async {
  int? latestCount;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    barrierColor: AppColors.background,
    elevation: 0,
    builder: (_) => CommentsSheet(
      postId: postId,
      media: media,
      userName: userName,
      createViewModel: createViewModel,
      onCount: (n) => latestCount = n,
    ),
  );
  return latestCount;
}

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({
    super.key,
    required this.postId,
    this.media,
    this.userName,
    this.createViewModel,
    this.onCount,
  });

  final int postId;

  /// Файли пост, ки дар боло нишон дода мешавад.
  final String? media;

  /// Барои «Add a comment for username».
  final String? userName;
  final PostDetailsViewModel Function()? createViewModel;

  /// Шумораи ҳозираи шарҳҳо (барои навсозии «View all N comments» дар лента).
  final ValueChanged<int>? onCount;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  static const double _initial = 0.62;

  final _input = TextEditingController();
  final _focus = FocusNode();
  double _extent = _initial;

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// «Reply» → «@username » дар майдон ва клавиатура мебарояд.
  void _reply(CommentModel c) {
    final mention = '@${c.userName} ';
    _input.value = TextEditingValue(
      text: mention,
      selection: TextSelection.collapsed(offset: mention.length),
    );
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return ViewModelBuilder<PostDetailsViewModel>(
      create:
          widget.createViewModel ?? () => PostDetailsViewModel(widget.postId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) {
        if (vm.post != null) widget.onCount?.call(vm.comments.length);
        return Padding(
          // Вақте клавиатура мебарояд, ҳама болотар меравад.
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              final mediaHeight = box.maxHeight * (1 - _extent) - topInset;
              return Stack(
                children: [
                  // Пост дар боло — зарба пўшида мекунад.
                  Positioned(
                    top: topInset,
                    left: 0,
                    right: 0,
                    height: mediaHeight.clamp(0, box.maxHeight),
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: (widget.media ?? '').isEmpty || mediaHeight < 80
                          ? const SizedBox.expand()
                          : Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSizes.s,
                              ),
                              child: MediaView(
                                file: widget.media,
                                fit: BoxFit.contain,
                              ),
                            ),
                    ),
                  ),
                  NotificationListener<DraggableScrollableNotification>(
                    onNotification: (n) {
                      setState(() => _extent = n.extent);
                      return false;
                    },
                    child: DraggableScrollableSheet(
                      initialChildSize: _initial,
                      minChildSize: 0.35,
                      maxChildSize: 1,
                      snap: true,
                      snapSizes: const [_initial],
                      builder: (context, scroll) => DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(AppSizes.radiusLarge + 8),
                          ),
                        ),
                        child: Column(
                          children: [
                            _Handle(),
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSizes.m,
                              ),
                              child: Text(
                                tr('Comments', 'Комментарии'),
                                style: AppTextStyles.title,
                              ),
                            ),
                            Divider(
                              height: 0.5,
                              thickness: 0.5,
                              color: AppColors.divider,
                            ),
                            Expanded(child: _list(context, vm, scroll)),
                            CommentInput(
                              onSend: vm.addComment,
                              isSending: vm.isSending,
                              controller: _input,
                              focusNode: _focus,
                              hint: tr(
                                'What do you think of this?',
                                'Что вы думаете об этом?',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _list(
    BuildContext context,
    PostDetailsViewModel vm,
    ScrollController scroll,
  ) {
    if (vm.post == null && vm.isLoading) {
      return _CommentsSkeleton(scroll: scroll);
    }
    if (vm.post == null && vm.error != null) {
      return ErrorView(message: vm.error!, onRetry: vm.load);
    }
    if (vm.comments.isEmpty) {
      return ListView(
        controller: scroll,
        children: [
          SizedBox(height: AppSizes.xxl),
          Text(
            tr('No comments yet', 'Комментариев пока нет'),
            style: AppTextStyles.title,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSizes.xs),
          Text(
            tr('Start the conversation.', 'Начните переписку.'),
            style: AppTextStyles.secondary,
            textAlign: TextAlign.center,
          ),
        ],
      );
    }
    return ListView.builder(
      controller: scroll,
      padding: const EdgeInsets.only(top: AppSizes.xs),
      itemCount: vm.comments.length,
      itemBuilder: (context, i) {
        final c = vm.comments[i];
        return CommentTile(
          comment: c,
          onUserTap: () => _openUser(context, c),
          onReply: () => _reply(c),
          onDelete: vm.canDelete(c)
              ? () => _confirmDelete(context, vm, c)
              : null,
        );
      },
    );
  }

  void _openUser(BuildContext context, CommentModel c) {
    if (c.userId.isEmpty) return;
    Navigator.pop(context);
    Navigator.pushNamed(context, AppRoutes.profile, arguments: c.userId);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    PostDetailsViewModel vm,
    CommentModel c,
  ) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(
          tr('Delete comment?', 'Удалить комментарий?'),
          style: AppTextStyles.title,
        ),
        content: Text(c.text, style: AppTextStyles.secondary),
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
    if (sure == true) await vm.deleteComment(c);
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 4,
    margin: const EdgeInsets.symmetric(vertical: AppSizes.m),
    decoration: BoxDecoration(
      color: AppColors.storySeen,
      borderRadius: BorderRadius.circular(2),
    ),
  );
}

/// Ҳангоми боркунӣ — хокистарии «мижа-мижа» мисли Instagram.
class _CommentsSkeleton extends StatefulWidget {
  const _CommentsSkeleton({required this.scroll});

  final ScrollController scroll;

  @override
  State<_CommentsSkeleton> createState() => _CommentsSkeletonState();
}

class _CommentsSkeletonState extends State<_CommentsSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Widget _bar(double width) => Container(
    width: width,
    height: 12,
    decoration: BoxDecoration(
      color: AppColors.inputFill,
      borderRadius: BorderRadius.circular(6),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(_pulse),
      child: ListView.builder(
        controller: widget.scroll,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.l,
            AppSizes.m,
            AppSizes.l,
            AppSizes.l,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.inputFill,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSizes.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bar(120),
                    const SizedBox(height: AppSizes.s),
                    LayoutBuilder(
                      builder: (context, c) => _bar(c.maxWidth * 0.85),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
