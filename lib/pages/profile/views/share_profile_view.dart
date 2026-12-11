import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team3/pages/profile/widgets/insta_sheet.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// «Поделиться профилем»: карточка бо avatar ва @username.
class ShareProfileView extends StatelessWidget {
  const ShareProfileView({
    super.key,
    required this.userName,
    required this.image,
  });

  final String userName;
  final String image;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: '@$userName'));
    if (context.mounted) showToast(context, 'Link copied');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: const CloseButton(),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.xl),
          child: Column(
            children: [
              Text(
                'Friends can follow you by finding your username.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              const SizedBox(height: AppSizes.xl),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSizes.xxl),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSizes.xl),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  children: [
                    AvatarView(image: image, size: 120, hasStory: true),
                    const SizedBox(height: AppSizes.xl),
                    ShaderMask(
                      shaderCallback: (rect) =>
                          const LinearGradient(colors: AppColors.storyGradient)
                              .createShader(rect),
                      child: Text(
                        '@${userName.toUpperCase()}',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.title.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.l),
              Container(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.m),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                ),
                child: Row(
                  children: [
                    _Action(
                      icon: Icons.share_outlined,
                      label: 'Share profile',
                      onTap: () => _copy(context),
                    ),
                    _Action(
                      icon: Icons.link,
                      label: 'Copy link',
                      onTap: () => _copy(context),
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

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.divider),
            ),
            child: Icon(icon, size: 22),
          ),
          const SizedBox(height: AppSizes.s),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    ),
  );
}
