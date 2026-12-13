import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/profile/models/banner_model.dart';
import 'package:team3/pages/profile/models/highlight_model.dart';
import 'package:team3/pages/profile/models/picked_media_model.dart';
import 'package:team3/pages/profile/models/profile_model.dart';
import 'package:team3/pages/profile/view_models/profile_view_model.dart';
import 'package:team3/pages/profile/views/dashboard_view.dart';
import 'package:team3/pages/profile/views/edit_profile_pages.dart';
import 'package:team3/pages/profile/views/edit_profile_view.dart';
import 'package:team3/pages/profile/views/follow_list_view.dart';
import 'package:team3/pages/profile/views/highlight_view.dart';
import 'package:team3/pages/profile/views/new_post_view.dart';
import 'package:team3/pages/profile/views/profile_feed_view.dart';
import 'package:team3/pages/profile/views/promote_view.dart';
import 'package:team3/pages/profile/views/share_profile_view.dart';
import 'package:team3/pages/profile/widgets/insta_sheet.dart';
import 'package:team3/pages/profile/widgets/media_picker.dart';
import 'package:team3/pages/profile/widgets/profile_button.dart';
import 'package:team3/pages/profile/widgets/profile_grid.dart';
import 'package:team3/pages/profile/widgets/profile_header.dart';
import 'package:team3/pages/profile/widgets/profile_tabs.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/storage/my_note_storage.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/loading_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// Аргумент: `userId` (String) ё null — профили худам.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key, this.userId, this.createViewModel});

  final String? userId;

  /// Барои тестҳо/скриншотҳо.
  final ProfileViewModel Function()? createViewModel;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ProfileViewModel>(
      create: createViewModel ?? () => ProfileViewModel(userId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) => _ProfileScaffold(vm: vm),
    );
  }
}

class _ProfileScaffold extends StatelessWidget {
  const _ProfileScaffold({required this.vm});

  final ProfileViewModel vm;

  bool _canPop(BuildContext context) => ModalRoute.of(context)?.canPop ?? false;

  /// «+» — менюи «Создать»: Видео Reels · Публикация · История · Instants ·
  /// Актуальное · Объявление — мисли Instagram.
  Future<void> _openCreate(BuildContext context) async {
    final item = await showInstaSheet<String>(
      context,
      title: tr('Create', tr('Create', 'Создать')),
      items: [
        SheetItem(
          value: 'reel',
          title: 'Reel',
          icon: AppIcons.reels,
        ),
        SheetItem(
          value: 'post',
          title: tr('Post', 'Публикация'),
          icon: AppIcons.grid,
        ),
        SheetItem(
          value: 'story',
          title: tr('Story', 'История'),
          icon: AppIcons.plusCircle,
        ),
        SheetItem(
          value: 'instants',
          title: 'Instants',
          icon: Icons.flash_on_outlined,
        ),
        SheetItem(
          value: 'highlight',
          title: tr('Highlights', 'Актуальное'),
          icon: AppIcons.like,
        ),
        SheetItem(
          value: 'ad',
          title: tr('Promotion', 'Объявление'),
          icon: Icons.trending_up,
        ),
      ],
    );
    if (!context.mounted || item == null) return;
    switch (item) {
      case 'reel':
        await _openNewPost(context, CreateMode.reel);
      case 'post':
        await _openNewPost(context, CreateMode.post);
      case 'story':
        await _openNewPost(context, CreateMode.story);
      case 'instants':
        await _instants(context);
      case 'highlight':
        await _newHighlight(context);
      case 'ad':
        final done = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => const PromoteView()),
        );
        if (done == true) vm.loadLocal();
    }
  }

  void _openDashboard(BuildContext context, ProfileModel p) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => DashboardView(
        followers: p.subscribersCount,
        following: p.subscriptionsCount,
        posts: vm.postCount,
        reels: vm.reels.length,
        promotions: vm.promotions,
      ),
    ),
  );

  /// «Instants» — расм аз камера фавран ба история.
  Future<void> _instants(BuildContext context) async {
    final file = await MediaPicker.image('Image', camera: true);
    if (file == null || !context.mounted) return;
    showToast(context, 'Публикация…');
    final ok = await vm.addStory(file);
    if (context.mounted) {
      showToast(
        context,
        ok ? 'Instants опубликован' : (vm.error ?? 'Не удалось опубликовать'),
      );
    }
  }

  Future<void> _newHighlight(BuildContext context) async {
    final done = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const HighlightCreateView()),
    );
    if (done == true) vm.loadLocal();
  }

  Future<void> _deleteHighlight(BuildContext context, HighlightModel h) async {
    final delete = await showInstaSheet<bool>(
      context,
      title: h.title,
      items: const [
        SheetItem(
          value: true,
          title: 'Удалить из актуального',
          icon: Icons.delete_outline,
          danger: true,
        ),
      ],
    );
    if (delete == true) await vm.deleteHighlight(h);
  }

  Future<void> _showContact(BuildContext context) async {
    final e = vm.extras;
    if (!e.hasContact) {
      // Ҳанӯз рақам/почта нест — саҳифаи «Контактная информация» барои илова.
      final changed = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => BannersScreen(profile: vm.profile, contactOnly: true),
        ),
      );
      if (changed == true) await vm.loadLocal();
      return;
    }
    // Instagram: «Контакты» → «Позвонить» (рақам) · «Электронный адрес».
    final value = await showInstaSheet<String>(
      context,
      title: 'Контакты',
      items: [
        if (e.phone.isNotEmpty)
          SheetItem(value: e.phone, title: 'Позвонить', subtitle: e.phone),
        SheetItem(
          value: e.email,
          title: 'Электронный адрес',
          subtitle: e.email.isNotEmpty
              ? e.email
              : 'Запросить электронный адрес',
        ),
      ],
    );
    if (value == null) return;
    if (value.isEmpty) {
      // Почта нест — илова кардан дар «Баннеры».
      if (context.mounted) await _openBanners(context);
      return;
    }
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) {
      showToast(
        context,
        value == e.phone ? 'Номер скопирован' : 'Адрес скопирован',
      );
    }
  }

  /// Чипи баннер: матнашро нишон медиҳад; пахш — нусха мегирад.
  Future<void> _showBanner(BuildContext context, BannerKind kind) async {
    final value = vm.extras.banner(kind);
    final copy = await showInstaSheet<bool>(
      context,
      title: kind.title,
      items: [SheetItem(value: true, title: value, icon: Icons.copy)],
    );
    if (copy != true) return;
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) showToast(context, 'Скопировано');
  }

  /// «Заметка...» → ҳамон муҳаррири заметкаи Чат. Пас аз сабт заметка
  /// ҳам дар Профил ва ҳам дар Чат намоён мешавад.
  Future<void> _openNote(BuildContext context) async {
    final open = MyNoteStorage.openEditor;
    if (open == null) {
      showToast(context, 'Заметки сейчас недоступны');
      return;
    }
    await open(context);
    await MyNoteStorage.refresh();
  }

  /// «+ Добавить» → «Баннеры».
  Future<void> _openBanners(BuildContext context) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => BannersScreen(profile: vm.profile)),
    );
    if (changed == true) await vm.loadLocal();
  }

  Future<void> _openNewPost(BuildContext context, CreateMode mode) async {
    final posted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => NewPostView(mode: mode)),
    );
    if (posted == true) {
      vm.load();
      if (context.mounted) {
        showToast(context, switch (mode) {
          CreateMode.reel => 'Видео Reels опубликовано',
          CreateMode.post => 'Публикация опубликована',
          CreateMode.story => 'История опубликована',
        });
      }
    }
  }

  Future<void> _openAccounts(BuildContext context, ProfileModel p) async {
    final add = await showInstaSheet<bool>(
      context,
      items: [
        SheetItem(value: false, title: p.userName, icon: Icons.check_circle),
        const SheetItem(
          value: true,
          title: 'Добавить аккаунт Instagram',
          icon: Icons.add,
        ),
      ],
    );
    if (add == true && context.mounted) {
      Navigator.pushNamed(context, AppRoutes.login);
    }
  }

  Future<void> _openOtherMenu(BuildContext context, ProfileModel p) async {
    final copy = await showInstaSheet<bool>(
      context,
      items: const [
        SheetItem(
          value: true,
          title: 'Копировать имя пользователя',
          icon: Icons.link,
        ),
      ],
    );
    if (copy == true) {
      await Clipboard.setData(ClipboardData(text: '@${p.userName}'));
      if (context.mounted) showToast(context, 'Скопировано');
    }
  }

  Future<void> _openFollowList(BuildContext context, int tab) async {
    final p = vm.profile;
    if (p == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FollowListView(
          userId: p.userId,
          userName: p.userName,
          initialTab: tab,
          followersCount: p.subscribersCount,
          followingCount: p.subscriptionsCount,
        ),
      ),
    );
    vm.load();
  }

  Future<void> _openEdit(BuildContext context) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditProfileView(profile: vm.profile)),
    );
    if (changed == true) {
      vm.imageChanged();
      vm.load();
    }
  }

  Future<void> _toggleFollow(BuildContext context) async {
    final ok = await vm.toggleFollow();
    if (!ok && context.mounted && vm.error != null) {
      showToast(context, vm.error!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = vm.profile;
    final canPop = _canPop(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: canPop
            ? const BackButton()
            : (vm.isMine
                  ? IconButton(
                      icon: const Icon(AppIcons.plus, size: 30),
                      onPressed: () => _openCreate(context),
                    )
                  : null),
        centerTitle: true,
        title: GestureDetector(
          onTap: p == null || !vm.isMine
              ? null
              : () => _openAccounts(context, p),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  vm.displayUserName,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (vm.isMine && p != null) ...[
                const SizedBox(width: 4),
                const Icon(AppIcons.chevronDown, size: 18),
              ],
            ],
          ),
        ),
        actions: [
          if (vm.isMine) ...[
            IconButton(
              icon: const Icon(AppIcons.threads, size: 26),
              onPressed: () => showToast(context, 'Threads'),
            ),
            IconButton(
              icon: const Icon(AppIcons.menu, size: 28),
              onPressed: () async {
                await Navigator.pushNamed(context, AppRoutes.settings);
                vm.load();
              },
            ),
          ] else if (p != null)
            IconButton(
              icon: const Icon(AppIcons.more),
              onPressed: () => _openOtherMenu(context, p),
            ),
        ],
      ),
      body: StateView(
        viewModel: vm,
        isEmpty: p == null,
        onRetry: vm.load,
        child: p == null
            ? const SizedBox.shrink()
            : RefreshIndicator(
                onRefresh: vm.load,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: ProfileHeader(
                        profile: p,
                        avatar: vm.avatar,
                        postCount: vm.postCount,
                        isMine: vm.isMine,
                        aboutExpanded: vm.aboutExpanded,
                        onExpandAbout: vm.expandAbout,
                        onFollowers: () => _openFollowList(context, 0),
                        onFollowing: () => _openFollowList(context, 1),
                        onAddStory: () =>
                            _openNewPost(context, CreateMode.story),
                        displayName: vm.displayName,
                        extras: vm.extras,
                        onContact: () => _showContact(context),
                        onBanner: (k) => _showBanner(context, k),
                        onNote: () => _openNote(context),
                        onAddBanner: vm.isMine
                            ? () => _openBanners(context)
                            : null,
                        onAvatarTap: () => _showAvatar(context, vm.avatar),
                      ),
                    ),
                    if (vm.isMine)
                      SliverToBoxAdapter(child: _dashboardCard(context, p)),
                    SliverToBoxAdapter(child: _buttons(context, p)),
                    // «Актуальное»: «Добавить» (+) ва актуальныеҳо — зери тугмаҳо.
                    SliverToBoxAdapter(
                      child: ProfileHighlights(
                        highlights: vm.highlights,
                        onAdd: vm.isMine ? () => _newHighlight(context) : null,
                        onTap: (h) => Navigator.push(
                          context,
                          MaterialPageRoute(
                            fullscreenDialog: true,
                            builder: (_) => HighlightPlayerView(highlight: h),
                          ),
                        ),
                        onLongPress: vm.isMine
                            ? (h) => _deleteHighlight(context, h)
                            : null,
                      ),
                    ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSizes.s),
                    ),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: ProfileTabsDelegate(
                        selected: vm.tab,
                        onTap: vm.selectTab,
                      ),
                    ),
                    ..._content(context),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buttons(BuildContext context, ProfileModel p) {
    final List<Widget> children = vm.isMine
        ? [
            Expanded(
              child: ProfileButton(
                label: tr('Edit profile', 'Редактировать профиль'),
                height: 40,
                onTap: () => _openEdit(context),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ProfileButton(
                label: tr('Share profile', 'Поделиться профилем'),
                height: 40,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ShareProfileView(userName: p.userName, image: p.image),
                  ),
                ),
              ),
            ),
          ]
        : [
            Expanded(
              child: ProfileButton(
                label: vm.isFollowing ? tr('Following', 'Подписки') : tr('Follow', 'Подписаться'),
                icon: vm.isFollowing ? Icons.keyboard_arrow_down : null,
                primary: !vm.isFollowing,
                loading: vm.isLoading,
                onTap: () => _toggleFollow(context),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ProfileButton(
                label: tr('Message', 'Сообщение'),
                onTap: () => Navigator.pushNamed(context, AppRoutes.chats),
              ),
            ),
          ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.l, AppSizes.m, AppSizes.l, 0),
      child: Row(children: children),
    );
  }

  /// «Ваша панель» — корти хокистарӣ болои тугмаҳо.
  Widget _dashboardCard(BuildContext context, ProfileModel p) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSizes.l, AppSizes.l, AppSizes.l, 0),
    child: Material(
      color: AppColors.inputFill,
      borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        onTap: () => _openDashboard(context, p),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.l,
            vertical: AppSizes.m,
          ),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Your dashboard', 'Ваша панель'),
                  style: AppTextStyles.username.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  tr('${p.subscribersCount} followers · ${vm.postCount} posts', '${p.subscribersCount} подписчиков · ${vm.postCount} публикаций'),
                  style: AppTextStyles.secondary.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _content(BuildContext context) {
    final posts = vm.visiblePosts;
    if (posts.isNotEmpty) {
      return [
        ProfileGrid(
          posts: posts,
          // Ҳамаи постҳои ҳамин таб — боло-поён варақ задан (мисли Reels).
          onTap: (post) => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProfileFeedView(
                posts: posts,
                initialIndex: posts.indexOf(post),
                title: switch (vm.tab) {
                  ProfileTab.posts => tr('Posts', 'Публикации'),
                  ProfileTab.reels => tr('Reels', 'Видео Reels'),
                  ProfileTab.reposts => tr('Reposts', 'Репосты'),
                  ProfileTab.tagged => tr('Tagged', 'Отметки'),
                },
                userName: vm.displayUserName,
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSizes.xxl)),
      ];
    }
    if (vm.isLoading) {
      return const [
        SliverToBoxAdapter(child: SizedBox(height: 200, child: LoadingView())),
      ];
    }
    final mine = vm.isMine;
    final empty = switch (vm.tab) {
      ProfileTab.posts => ProfileEmptyTab(
        icon: AppIcons.camera,
        title: mine ? tr('Create your first post', 'Создайте свою первую публикацию') : tr('No posts yet', 'Публикаций пока нет'),
        subtitle: mine ? tr('Share your point of view.', 'Наполните это пространство.') : null,
      ),
      ProfileTab.reels => ProfileEmptyTab(
        icon: AppIcons.reels,
        title: mine ? tr('Create your first reel', 'Создайте первое видео Reels') : tr('No reels yet', 'Видео Reels пока нет'),
        subtitle: mine ? tr('Share your point of view.', 'Наполните это пространство.') : null,
      ),
      ProfileTab.reposts => ProfileEmptyTab(
        icon: AppIcons.repost,
        title: tr('No reposts yet', 'Репостов пока нет'),
        subtitle: mine
            ? tr('Posts and reels you reposted will show up here.', 'Здесь будут публикации и видео Reels, которыми вы поделились.')
            : null,
      ),
      ProfileTab.tagged => ProfileEmptyTab(
        icon: AppIcons.tagged,
        title: mine ? tr('Photos and videos of you', 'Фото и видео с вами') : tr('No tags yet', 'Отметок пока нет'),
        subtitle: mine
            ? tr('Photos and videos you are tagged in will show up here.', 'Здесь появятся фото и видео, на которых вас отметили.')
            : null,
      ),
    };
    return [
      SliverToBoxAdapter(
        child: Column(
          children: [
            empty,
            if (mine &&
                vm.tab != ProfileTab.tagged &&
                vm.tab != ProfileTab.reposts)
              SizedBox(
                width: 120,
                child: ProfileButton(
                  label: tr('Create', 'Создать'),
                  primary: true,
                  height: 40,
                  onTap: () => _openNewPost(
                    context,
                    vm.tab == ProfileTab.reels
                        ? CreateMode.reel
                        : CreateMode.post,
                  ),
                ),
              ),
          ],
        ),
      ),
    ];
  }

  /// Мисли Instagram: расми профил калон дар мобайни экран (зарба — пӯшидан).
  void _showAvatar(BuildContext context, String? image) {
    if ((image ?? '').isEmpty) return;
    final size = MediaQuery.sizeOf(context).shortestSide * 0.72;
    showDialog<void>(
      context: context,
      barrierColor: AppColors.overlayStrong,
      builder: (dialogContext) => GestureDetector(
        onTap: () => Navigator.pop(dialogContext),
        child: Center(
          child: AvatarView(image: image, size: size),
        ),
      ),
    );
  }
}
