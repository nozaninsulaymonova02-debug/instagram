import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/reels/models/reel_model.dart';
import 'package:team3/pages/reels/view_models/reels_view_model.dart';
import 'package:team3/pages/reels/widgets/new_reel_sheet.dart';
import 'package:team3/pages/reels/widgets/reel_comments_sheet.dart';
import 'package:team3/pages/reels/widgets/reel_item.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/share_sheet.dart';
import 'package:team3/shared/widgets/state_view.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Reels мисли Instagram: лентаи амудӣ дар тамоми экран, видео худ ба худ бозӣ мекунад.
class ReelsView extends StatelessWidget {
  const ReelsView({super.key, this.createViewModel, this.initialPostId});

  /// Аз Home: аз ҳамин видео сар мекунем.
  final int? initialPostId;

  /// Барои тестҳо/скриншотҳо.
  final ReelsViewModel Function()? createViewModel;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ReelsViewModel>(
      create:
          createViewModel ?? () => ReelsViewModel(initialPostId: initialPostId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        // Заминаи тира мисли Instagram (на сиёҳи пурра).
        backgroundColor: AppColors.background,
        // Дар Reels майдони матн нест — клавиатура набояд видеоро фишурд.
        resizeToAvoidBottomInset: false,
        // StackFit.expand: Stack тамоми экранро мегирад, на баландии сарлавҳаро
        // (вагарна видео дар рахи 56px-и боло мемонд).
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Reel болои менюи поён тамом мешавад, на дар зери он
            // (менюи шинокунанда баландии худро ба padding.bottom илова мекунад).
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: MediaQuery.paddingOf(context).bottom,
              child: StateView(
                viewModel: vm,
                isEmpty: vm.shown.isEmpty,
                onRetry: vm.load,
                emptyText: vm.friendsOnly
                    ? tr(
                        'No reels from friends yet',
                        'От друзей пока нет Reels',
                      )
                    : tr('No reels yet', 'Reels пока нет'),
                // Иваз шудани «Reels / Друзья» лентаро аз аввал сар мекунад.
                child: _ReelsPager(key: ValueKey(vm.friendsOnly), vm: vm),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(bottom: false, child: _ReelsHeader(vm: vm)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReelsHeader extends StatelessWidget {
  const _ReelsHeader({required this.vm});

  final ReelsViewModel vm;

  @override
  Widget build(BuildContext context) {
    TextStyle tab(bool active) => AppTextStyles.title.copyWith(
      fontSize: 20,
      color: active ? AppColors.onDark : AppColors.storySeen,
    );
    final avatars = vm.friendAvatars;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.s, AppSizes.s, AppSizes.s, 0),
      child: Row(
        children: [
          // Аз Home кушода шуда бошад — тирчаи «бозгашт», вагарна «＋».
          if (Navigator.canPop(context))
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                AppIcons.back,
                color: AppColors.onDark,
                size: 28,
              ),
            )
          else
            IconButton(
              onPressed: () async {
                if (await showNewReelSheet(context)) vm.load();
              },
              icon: const Icon(
                AppIcons.plus,
                color: AppColors.onDark,
                size: 30,
              ),
            ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => vm.setFriendsOnly(false),
                  child: Row(
                    children: [
                      Text('Reels', style: tab(!vm.friendsOnly)),
                      const SizedBox(width: 4),
                      Icon(
                        AppIcons.chevronDown,
                        size: 13,
                        color: !vm.friendsOnly
                            ? AppColors.onDark
                            : AppColors.storySeen,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.l),
                GestureDetector(
                  onTap: () => vm.setFriendsOnly(true),
                  child: Row(
                    children: [
                      Text(tr('Friends', 'Друзья'), style: tab(vm.friendsOnly)),
                      const SizedBox(width: AppSizes.s),
                      _StackedAvatars(images: avatars),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Филтр: «Reels» ↔ «Friends» (мисли тугмаи ⚙ дар Instagram).
          IconButton(
            onPressed: () => vm.setFriendsOnly(!vm.friendsOnly),
            icon: const Icon(
              AppIcons.filter,
              color: AppColors.onDark,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }
}

/// Аксҳои дӯстон болои ҳамдигар, мисли Instagram.
class _StackedAvatars extends StatelessWidget {
  const _StackedAvatars({required this.images});

  final List<String> images;

  static const double _size = 24;
  static const double _step = 14;

  @override
  Widget build(BuildContext context) {
    final items = images.isEmpty ? const [''] : images;
    return SizedBox(
      width: _size + _step * (items.length - 1),
      height: _size,
      child: Stack(
        children: [
          for (var i = 0; i < items.length; i++)
            Positioned(
              left: _step * i,
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.dark,
                ),
                padding: const EdgeInsets.all(1.5),
                child: AvatarView(image: items[i], size: _size - 3),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReelsPager extends StatefulWidget {
  const _ReelsPager({super.key, required this.vm});

  final ReelsViewModel vm;

  @override
  State<_ReelsPager> createState() => _ReelsPagerState();
}

class _ReelsPagerState extends State<_ReelsPager> {
  late final _pages = PageController(initialPage: widget.vm.current);
  final _focus = FocusNode(debugLabel: 'reels');
  bool _animating = false;
  bool _visible = false;

  ReelsViewModel get vm => widget.vm;

  /// Вақте таби Reels кушода мешавад, фокусро мегирем, то тирчаҳои ↑↓ фавран
  /// кор кунанд (на майдони ҷустуҷӯи Explore).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible =
        TickerMode.valuesOf(context).enabled && Visibility.of(context);
    if (visible && !_visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
    _visible = visible;
  }

  @override
  void dispose() {
    _pages.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Чархаки муш / клавиатура дар компютер: маҳз як reel пеш ё қафо.
  Future<void> _goTo(int index) async {
    if (_animating || index < 0 || index >= vm.shown.length) return;
    _animating = true;
    await _pages.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
    _animating = false;
  }

  void _onWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (e) {
      final dy = (e as PointerScrollEvent).scrollDelta.dy;
      if (dy.abs() >= 1) _goTo(vm.current + (dy > 0 ? 1 : -1));
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _goTo(vm.current + 1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _goTo(vm.current - 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// ✈ — reel ба чат меравад. Варақи умумии `shared/share_sheet.dart` (Sino):
  /// чат онро ҳамчун видео нишон медиҳад, на линк.
  void _share(ReelModel reel) =>
      showShareSheet(context, postId: reel.id, reel: true);

  @override
  Widget build(BuildContext context) {
    final reels = vm.shown;
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Listener(
        onPointerSignal: _onWheel,
        child: PageView.builder(
          controller: _pages,
          scrollDirection: Axis.vertical,
          itemCount: reels.length,
          onPageChanged: vm.onPageChanged,
          itemBuilder: (context, i) {
            final reel = reels[i];
            // Ҳамин амалҳо ҳам дар reel, ҳам дар варақаи шарҳҳо.
            final actions = ReelSheetActions(
              onLike: () => vm.toggleLike(reel),
              onSave: () => vm.addFavorite(reel),
              onFollow: () async {
                final error = await vm.toggleFollow(reel);
                if (error != null && context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(error)));
                }
              },
              onShare: () => _share(reel),
              onRepost: () => vm.toggleRepost(reel),
              // Story дошта бошад — аввал story (мисли Instagram), вагарна профил.
              onOpenProfile: () async {
                if (!reel.hasStory) {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.profile,
                    arguments: reel.userId,
                  );
                  return;
                }
                await Navigator.pushNamed(
                  context,
                  AppRoutes.storyViewer,
                  arguments: reel.userId,
                );
                await vm.refreshStorySeen();
              },
            );
            final item = ReelItem(
              key: ValueKey(reel.id),
              reel: reel,
              isActive: i == vm.current,
              onLike: actions.onLike,
              onDoubleTapLike: () => vm.likeByDoubleTap(reel),
              onSave: actions.onSave,
              onFollow: actions.onFollow,
              onShare: actions.onShare,
              onRepost: actions.onRepost,
              onComments: () => showReelComments(
                context,
                reel: reel,
                onSend: (text) => vm.addComment(reel, text),
                onLike: vm.toggleCommentLike,
                actions: actions,
              ),
              onOpenProfile: actions.onOpenProfile,
            );
            // Телефон (экрани амудӣ) — тамоми паҳно, мисли барномаи Instagram.
            // Компютер (экрани уфуқӣ) — сутуни 9:16 дар марказ, мисли instagram.com.
            return LayoutBuilder(
              builder: (context, box) {
                if (box.maxWidth <= box.maxHeight) return item;
                final width = box.maxHeight * 9 / 16;
                return Center(
                  child: SizedBox(width: width, child: item),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
