import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/home_page/models/post_model.dart';
import 'package:team3/pages/home_page/view_models/home_view_model.dart';
import 'package:team3/pages/home_page/views/notifications_view.dart';
import 'package:team3/pages/home_page/widgets/comments_sheet.dart';
import 'package:team3/pages/home_page/widgets/post_card.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/share_sheet.dart';
import 'package:team3/shared/widgets/error_view.dart';
import 'package:team3/shared/widgets/loading_view.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Лентаи асосӣ. [header] — сатри stories, ки `navigation/main_shell.dart` медиҳад
/// (Home папкаи stories-ро import намекунад).
class HomeView extends StatefulWidget {
  const HomeView({super.key, this.header, this.createViewModel});

  final Widget? header;

  /// Барои тестҳо: ViewModel бо сервери қалбакӣ.
  final HomeViewModel Function()? createViewModel;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Вақте ба 600px пеш аз охир расидем — саҳифаи навбатӣ.
  bool _onScroll(ScrollNotification n, HomeViewModel vm) {
    if (n.metrics.extentAfter < 600) vm.loadMore();
    return false;
  }

  /// 💬 — панели шарҳҳо аз поён (мисли Instagram). Баъд шумораи шарҳҳоро нав мекунем.
  Future<void> _openComments(PostModel post, HomeViewModel vm) async {
    final count = await showCommentsSheet(
      context,
      post.id,
      media: post.images.isEmpty ? null : post.images.first,
      userName: post.userName,
    );
    if (count != null) vm.setCommentCount(post, count);
  }

  void _openUser(PostModel post) =>
      Navigator.pushNamed(context, AppRoutes.profile, arguments: post.userId);

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<HomeViewModel>(
      create: widget.createViewModel ?? HomeViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(
          toolbarHeight: 56,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.add, size: 32),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.newPost),
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Instagram', style: AppTextStyles.logo),
              const SizedBox(width: 4),
              const Icon(AppIcons.chevronDown, size: 14),
            ],
          ),
          actions: [
            IconButton(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(AppIcons.like, size: AppSizes.icon + 3),
                  if (vm.unreadNotifications > 0)
                    Positioned(
                      top: 0,
                      right: -1,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.like,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsView()),
                );
                vm.refreshNotifications(fetch: false);
              },
            ),
            const SizedBox(width: AppSizes.xs),
          ],
        ),
        body: RefreshIndicator(
          color: AppColors.textPrimary,
          onRefresh: vm.load,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => _onScroll(n, vm),
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (widget.header != null)
                  SliverToBoxAdapter(child: widget.header),
                ..._feed(vm),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _feed(HomeViewModel vm) {
    if (vm.posts.isEmpty) {
      final Widget state = vm.isLoading
          ? const LoadingView()
          : vm.error != null
          ? ErrorView(message: vm.error!, onRetry: vm.load)
          : const _EmptyFeed();
      return [SliverFillRemaining(hasScrollBody: false, child: state)];
    }

    return [
      if (vm.isSuggested)
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSizes.m + 2,
              AppSizes.l,
              AppSizes.m,
              AppSizes.xs,
            ),
            child: Text(
              tr('Suggested posts', 'Рекомендуемые публикации'),
              style: AppTextStyles.title,
            ),
          ),
        ),
      SliverList.builder(
        itemCount: vm.posts.length,
        itemBuilder: (context, i) {
          final post = vm.posts[i];
          vm.markViewed(post);
          return PostCard(
            post: post,
            onLike: () => vm.toggleLike(post),
            onDoubleTapLike: () => vm.likeByDoubleTap(post),
            onSave: () => vm.toggleFavorite(post),
            onOpenComments: () => _openComments(post, vm),
            onOpenUser: () => _openUser(post),
            onShare: () => showShareSheet(context, postId: post.id),
            onRepost: () => vm.toggleRepost(post),
            onOpenReel: () => Navigator.pushNamed(
              context,
              AppRoutes.reels,
              arguments: post.id,
            ),
          );
        },
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.l),
          child: vm.isLoadingMore
              ? const LoadingView()
              : vm.hasMore
              ? const SizedBox.shrink()
              : const _AllCaughtUp(),
        ),
      ),
    ];
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(AppSizes.xxl),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(AppIcons.camera, size: 64, color: AppColors.textPrimary),
        SizedBox(height: AppSizes.l),
        Text(
          tr('Welcome to Instagram', 'Добро пожаловать в Instagram'),
          style: AppTextStyles.title,
        ),
        SizedBox(height: AppSizes.s),
        Text(
          tr(
            'Follow people to see their posts here.',
            'Подпишитесь на людей, чтобы видеть их публикации здесь.',
          ),
          style: AppTextStyles.secondary,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

class _AllCaughtUp extends StatelessWidget {
  const _AllCaughtUp();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(AppIcons.done, size: 44, color: AppColors.primary),
      SizedBox(height: AppSizes.s),
      Text("You're all caught up", style: AppTextStyles.username),
    ],
  );
}
