import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/widgets/media_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';

/// Расм/видеоҳои пост. Якчанд бошад — варақ задан ва «2/5» дар кунҷ.
/// Double-tap — дили калон ва like. Саҳифаи ҳозира ба [onPageChanged] меравад
/// (нуқтаҳо дар PostActions нишон дода мешаванд).
class PostImages extends StatefulWidget {
  const PostImages({
    super.key,
    required this.images,
    required this.onDoubleTap,
    this.onPageChanged,
    this.onVideoTap,
  });

  final List<String> images;
  final VoidCallback onDoubleTap;
  final ValueChanged<int>? onPageChanged;

  /// Зарба ба видео — кушодан дар Reels.
  final VoidCallback? onVideoTap;

  @override
  State<PostImages> createState() => _PostImagesState();
}

class _PostImagesState extends State<PostImages>
    with SingleTickerProviderStateMixin {
  int _index = 0;

  late final AnimationController _heart = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  @override
  void dispose() {
    _heart.dispose();
    super.dispose();
  }

  void _onDoubleTap() {
    widget.onDoubleTap();
    _heart.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    return GestureDetector(
      onDoubleTap: _onDoubleTap,
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (images.isEmpty)
              const NetworkImageView(image: null)
            else
              PageView.builder(
                itemCount: images.length,
                onPageChanged: (i) {
                  setState(() => _index = i);
                  widget.onPageChanged?.call(i);
                },
                itemBuilder: (_, i) =>
                    MediaView(file: images[i], onVideoTap: widget.onVideoTap),
              ),
            if (images.length > 1)
              Positioned(
                top: AppSizes.m,
                right: AppSizes.m,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.s,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.overlayStrong,
                    borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
                  ),
                  child: Text(
                    '${_index + 1}/${images.length}',
                    style: AppTextStyles.small.copyWith(
                      color: AppColors.onDark,
                    ),
                  ),
                ),
              ),
            Center(child: _BigHeart(animation: _heart)),
          ],
        ),
      ),
    );
  }
}

/// Дили сафеди калон: «мепарад», каме меларзад ва нопадид мешавад.
class _BigHeart extends StatelessWidget {
  const _BigHeart({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        if (t == 0 || t == 1) return const SizedBox.shrink();
        final scale = t < 0.25
            ? Curves.easeOutBack.transform(t / 0.25)
            : (t < 0.75 ? 1.0 : 1 - (t - 0.75) / 0.25 * 0.3);
        final opacity = t < 0.75 ? 1.0 : 1 - (t - 0.75) / 0.25;
        return Opacity(
          opacity: opacity.clamp(0, 1),
          child: Transform.scale(
            scale: scale,
            child: const Icon(
              AppIcons.liked,
              color: AppColors.onDark,
              size: 96,
              shadows: [Shadow(color: AppColors.overlay, blurRadius: 18)],
            ),
          ),
        );
      },
    );
  }
}
