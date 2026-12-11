import 'package:flutter/material.dart';
import 'package:team3/pages/profile/models/highlight_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/pages/profile/widgets/media_thumb.dart';

/// «Ваша панель» — статистикаи аккаунт аз маълумоти профил.
class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.followers,
    required this.following,
    required this.posts,
    required this.reels,
    this.promotions = const [],
  });

  final int followers;
  final int following;
  final int posts;
  final int reels;
  final List<PromotionModel> promotions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Professional dashboard'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.l),
        children: [
          Text('Overview', style: AppTextStyles.title.copyWith(fontSize: 20)),
          const SizedBox(height: AppSizes.m),
          Row(
            children: [
              _Tile(title: 'Followers', value: followers),
              const SizedBox(width: AppSizes.s),
              _Tile(title: 'Following', value: following),
            ],
          ),
          const SizedBox(height: AppSizes.s),
          Row(
            children: [
              _Tile(title: 'Posts', value: posts),
              const SizedBox(width: AppSizes.s),
              _Tile(title: 'Reels', value: reels),
            ],
          ),
          const SizedBox(height: AppSizes.xl),
          Text('Ads', style: AppTextStyles.title.copyWith(fontSize: 20)),
          const SizedBox(height: AppSizes.s),
          if (promotions.isEmpty)
            Text(
              'You have no ads yet. Tap «+» → «Ad».',
              style: AppTextStyles.secondary,
            ),
          for (final p in promotions.reversed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.radius),
                child: SizedBox.square(
                  dimension: 48,
                  child: MediaThumb(file: p.image),
                ),
              ),
              title: Text(p.goal, style: AppTextStyles.body),
              subtitle: Text(
                '\$${p.total} · ${p.days} days · ${p.isActive ? 'Active' : 'Completed'}',
                style: AppTextStyles.secondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.title, required this.value});

  final String title;
  final int value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(AppSizes.l),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.secondary),
          const SizedBox(height: AppSizes.xs),
          Text('$value', style: AppTextStyles.title.copyWith(fontSize: 26)),
        ],
      ),
    ),
  );
}
