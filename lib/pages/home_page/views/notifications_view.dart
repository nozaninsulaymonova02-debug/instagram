import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/home_page/models/notification_model.dart';
import 'package:team3/pages/home_page/view_models/notifications_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/time_ago.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// ❤ дар боло — «Notifications»: follow-и нав, like ва шарҳҳои постҳои ман.
class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key, this.createViewModel});

  final NotificationsViewModel Function()? createViewModel;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<NotificationsViewModel>(
      create: createViewModel ?? NotificationsViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(
          title: Text(
            tr('Notifications', 'Уведомления'),
            style: AppTextStyles.title,
          ),
        ),
        body: RefreshIndicator(
          color: AppColors.textPrimary,
          onRefresh: vm.load,
          child: vm.items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 120),
                    Icon(AppIcons.like, size: 56, color: AppColors.textPrimary),
                    const SizedBox(height: AppSizes.l),
                    Text(
                      vm.isLoading
                          ? tr('Loading…', 'Загрузка…')
                          : tr(
                              'Activity on your posts',
                              'Активность в ваших публикациях',
                            ),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: AppSizes.s),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        tr(
                          'When someone follows you, likes or comments on your posts, you will see it here.',
                          'Когда кто-то подпишется на вас, поставит лайк или оставит комментарий, вы увидите это здесь.',
                        ),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.secondary,
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: vm.items.length,
                  itemBuilder: (context, i) => _Tile(item: vm.items[i]),
                ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.item});

  final NotificationModel item;

  String get _message {
    switch (item.kind) {
      case NotificationKind.follow:
        return tr('started following you.', 'подписался(-ась) на вас.');
      case NotificationKind.like:
        return item.count == 1
            ? tr(
                '1 new like on your post.',
                '1 новый лайк на вашей публикации.',
              )
            : tr(
                '${item.count} new likes on your post.',
                '${item.count} новых лайков на вашей публикации.',
              );
      case NotificationKind.comment:
        if (item.userName.isEmpty) {
          return tr(
            '${item.count} new comments on your post.',
            '${item.count} новых комментариев к вашей публикации.',
          );
        }
        return tr(
          'commented: ${item.text}',
          'прокомментировал(-а): ${item.text}',
        );
    }
  }

  void _open(BuildContext context) {
    if (item.kind == NotificationKind.follow) {
      if (item.userId.isEmpty) return;
      Navigator.pushNamed(context, AppRoutes.profile, arguments: item.userId);
    } else if (item.postId != 0) {
      Navigator.pushNamed(
        context,
        AppRoutes.postDetails,
        arguments: item.postId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final named = item.userName.isNotEmpty;
    return InkWell(
      onTap: () => _open(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.l,
          vertical: AppSizes.m,
        ),
        child: Row(
          children: [
            if (named)
              AvatarView(image: item.userImage, size: 44)
            else
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.inputFill,
                ),
                child: Icon(
                  item.kind == NotificationKind.like
                      ? AppIcons.liked
                      : AppIcons.comment,
                  size: 22,
                  color: item.kind == NotificationKind.like
                      ? AppColors.like
                      : AppColors.textPrimary,
                ),
              ),
            const SizedBox(width: AppSizes.m),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    if (named)
                      TextSpan(
                        text: '${item.userName} ',
                        style: AppTextStyles.username,
                      ),
                    TextSpan(text: _message, style: AppTextStyles.body),
                    TextSpan(
                      text: '  ${timeAgo(item.time)}',
                      style: AppTextStyles.secondary,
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
