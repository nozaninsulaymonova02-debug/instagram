import 'package:flutter/material.dart';
import 'package:team3/pages/profile/view_models/profile_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';

/// Баландии сатри табҳо — ҳам widget ва ҳам delegate ҳаминро истифода мебаранд.
const double _height = 46;

/// Сатри иконаҳо: ▦ публикации · ▷ reels · ⟳ репосты · 👤 отметки.
class ProfileTabs extends StatelessWidget {
  const ProfileTabs({super.key, required this.selected, required this.onTap});

  final ProfileTab selected;
  final ValueChanged<ProfileTab> onTap;

  static const _icons = {
    ProfileTab.posts: AppIcons.grid,
    ProfileTab.reels: AppIcons.reels,
    ProfileTab.reposts: AppIcons.repost,
    ProfileTab.tagged: AppIcons.tagged,
  };

  @override
  Widget build(BuildContext context) => Container(
    height: _height,
    decoration: BoxDecoration(
      color: AppColors.background,
      border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
    ),
    child: Row(
      children: [
        for (final tab in ProfileTab.values)
          Expanded(
            child: InkResponse(
              onTap: () => onTap(tab),
              child: SizedBox(
                height: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      _icons[tab],
                      size: 26,
                      color: tab == selected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                    if (tab == selected)
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 0,
                        child: SizedBox(
                          height: 1.5,
                          child: ColoredBox(color: AppColors.textPrimary),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Барои `SliverPersistentHeader` — табҳо ҳангоми scroll дар боло мечаспанд.
class ProfileTabsDelegate extends SliverPersistentHeaderDelegate {
  ProfileTabsDelegate({required this.selected, required this.onTap});

  final ProfileTab selected;
  final ValueChanged<ProfileTab> onTap;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) =>
      ProfileTabs(selected: selected, onTap: onTap);

  @override
  bool shouldRebuild(ProfileTabsDelegate old) => old.selected != selected;
}
