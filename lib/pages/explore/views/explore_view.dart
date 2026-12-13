import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/explore/models/explore_post_model.dart';
import 'package:team3/pages/explore/models/search_user_model.dart';
import 'package:team3/pages/explore/view_models/explore_view_model.dart';
import 'package:team3/pages/explore/widgets/explore_mosaic.dart';
import 'package:team3/pages/explore/widgets/search_user_tile.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/loading_view.dart';
import 'package:team3/shared/widgets/state_view.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Explore мисли Instagram: сатри «Поиск», мозаикаи постҳо,
/// ҷустуҷӯи корбарон ва таърихи ҷустуҷӯ.
class ExploreView extends StatelessWidget {
  const ExploreView({super.key, this.createViewModel});

  /// Барои тестҳо/скриншотҳо.
  final ExploreViewModel Function()? createViewModel;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ExploreViewModel>(
      create: createViewModel ?? ExploreViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _SearchBar(vm: vm),
              if (!vm.isSearchMode) _FilterChips(vm: vm),
              Expanded(
                child: vm.isSearchMode
                    ? _SearchResults(vm: vm)
                    : _ExploreGrid(vm: vm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatefulWidget {
  const _SearchBar({required this.vm});

  final ExploreViewModel vm;

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus) widget.vm.enterSearch();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _cancel() {
    _controller.clear();
    _focus.unfocus();
    widget.vm.cancelSearch();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    // Матн аз таърих интихоб шуд — ба майдон менависем.
    if (vm.query.isNotEmpty && _controller.text.trim() != vm.query) {
      _controller.value = TextEditingValue(
        text: vm.query,
        selection: TextSelection.collapsed(offset: vm.query.length),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.m,
        AppSizes.s,
        AppSizes.m,
        AppSizes.s,
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.only(left: AppSizes.l),
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Icon(AppIcons.search, size: 22, color: AppColors.textPrimary),
                  const SizedBox(width: AppSizes.m),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focus,
                      onChanged: vm.onQueryChanged,
                      onSubmitted: vm.submitQuery,
                      textInputAction: TextInputAction.search,
                      style: AppTextStyles.body.copyWith(fontSize: 16),
                      decoration: InputDecoration(
                        hintText: tr('Search', 'Поиск'),
                        hintStyle: AppTextStyles.secondary.copyWith(
                          fontSize: 16,
                        ),
                        isDense: true,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                  if (vm.query.isNotEmpty)
                    IconButton(
                      icon: Icon(
                        AppIcons.close,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () {
                        _controller.clear();
                        vm.onQueryChanged('');
                      },
                    ),
                ],
              ),
            ),
          ),
          if (vm.isSearchMode)
            GestureDetector(
              onTap: _cancel,
              child: Padding(
                padding: const EdgeInsets.only(left: AppSizes.m),
                child: Text(
                  tr('Cancel', 'Отмена'),
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(left: AppSizes.m),
              child: GestureDetector(
                // Филтр: Photos ↔ Videos ↔ For you.
                onTap: () => vm.setFilter(
                  (vm.filter + 1) % ExploreViewModel.filters.length,
                ),
                child: const Icon(AppIcons.filter, size: 30),
              ),
            ),
        ],
      ),
    );
  }
}

/// Chips мисли Instagram: «For you» · ➕ · «Photos» · «Videos».
class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.vm});

  final ExploreViewModel vm;

  @override
  Widget build(BuildContext context) {
    Widget chip(Widget child, {bool selected = false, VoidCallback? onTap}) {
      return Padding(
        padding: const EdgeInsets.only(right: AppSizes.s),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.inputFill : AppColors.transparent,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? AppColors.inputFill : AppColors.storySeen,
              ),
            ),
            child: child,
          ),
        ),
      );
    }

    final label = AppTextStyles.body.copyWith(fontWeight: FontWeight.w600);
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          AppSizes.m,
          AppSizes.xs,
          AppSizes.m,
          AppSizes.s,
        ),
        children: [
          chip(
            Text(ExploreViewModel.filters[0], style: label),
            selected: vm.filter == 0,
            onTap: () => vm.setFilter(0),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSizes.s),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.storySeen),
              ),
              child: const Icon(AppIcons.plus, size: 20),
            ),
          ),
          for (var i = 1; i < ExploreViewModel.filters.length; i++)
            chip(
              Text(ExploreViewModel.filters[i], style: label),
              selected: vm.filter == i,
              onTap: () => vm.setFilter(i),
            ),
        ],
      ),
    );
  }
}

class _ExploreGrid extends StatefulWidget {
  const _ExploreGrid({required this.vm});

  final ExploreViewModel vm;

  @override
  State<_ExploreGrid> createState() => _ExploreGridState();
}

class _ExploreGridState extends State<_ExploreGrid> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 400) {
        widget.vm.loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _open(ExplorePostModel post) {
    Navigator.pushNamed(context, AppRoutes.postDetails, arguments: post.id);
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final shown = vm.shownPosts;
    final hasFooter = vm.isLoadingMore || vm.loadMoreError != null;
    return StateView(
      viewModel: vm,
      isEmpty: vm.posts.isEmpty,
      onRetry: vm.load,
      emptyText: tr('No posts yet', 'Публикаций пока нет'),
      child: RefreshIndicator(
        color: AppColors.textPrimary,
        onRefresh: vm.load,
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Мисли Instagram-и нав: 3 сутун, катакҳои баланд (3:4).
            SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: exploreGap,
                crossAxisSpacing: exploreGap,
                childAspectRatio: 3 / 4,
              ),
              itemCount: shown.length,
              itemBuilder: (context, i) =>
                  ExploreTile(post: shown[i], onTap: _open),
            ),
            if (hasFooter)
              SliverToBoxAdapter(
                child: vm.loadMoreError != null
                    ? Padding(
                        padding: const EdgeInsets.all(AppSizes.l),
                        child: Column(
                          children: [
                            Text(
                              vm.loadMoreError!,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.secondary,
                            ),
                            TextButton(
                              onPressed: vm.retryLoadMore,
                              child: Text(
                                tr('Retry', 'Повторить'),
                                style: AppTextStyles.link,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const Padding(
                        padding: EdgeInsets.all(AppSizes.l),
                        child: LoadingView(),
                      ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 96)),
          ],
        ),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.vm});

  final ExploreViewModel vm;

  void _openUser(BuildContext context, SearchUserModel user) {
    vm.openUser(user);
    Navigator.pushNamed(context, AppRoutes.profile, arguments: user.id);
  }

  @override
  Widget build(BuildContext context) {
    // Майдон холӣ — таърихи ҷустуҷӯ («Недавнее»).
    if (vm.query.isEmpty) return _history(context);

    if (vm.isSearchingUsers && vm.users.isEmpty) return const LoadingView();
    if (vm.users.isEmpty) {
      return Center(
        child: Text(
          tr('No results found', 'Ничего не найдено'),
          style: AppTextStyles.secondary,
        ),
      );
    }
    return ListView(
      children: [
        for (final user in vm.users)
          SearchUserTile(user: user, onTap: () => _openUser(context, user)),
      ],
    );
  }

  Widget _history(BuildContext context) {
    if (!vm.hasHistory) return const SizedBox.shrink();
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.l,
            AppSizes.s,
            AppSizes.s,
            AppSizes.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  tr('Recent', 'Недавнее'),
                  style: AppTextStyles.title,
                ),
              ),
              TextButton(
                onPressed: vm.clearHistory,
                child: Text(
                  tr('Clear all', 'Очистить всё'),
                  style: AppTextStyles.link,
                ),
              ),
            ],
          ),
        ),
        for (final item in vm.userHistory)
          SearchUserTile(
            user: item.user,
            onTap: () => _openUser(context, item.user),
            onRemove: () => vm.removeUserHistory(item),
          ),
        for (final item in vm.textHistory)
          ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.divider),
              ),
              child: Icon(Icons.search, color: AppColors.textPrimary),
            ),
            title: Text(item.text, style: AppTextStyles.body),
            trailing: IconButton(
              icon: Icon(Icons.close, size: 20, color: AppColors.textSecondary),
              onPressed: () => vm.removeTextHistory(item),
            ),
            onTap: () => vm.onQueryChanged(item.text),
          ),
      ],
    );
  }
}
