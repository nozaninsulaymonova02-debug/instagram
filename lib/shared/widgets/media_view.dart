import 'package:flutter/material.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/widgets/network_image_view.dart';
import 'package:team3/shared/widgets/video_view.dart';

/// Файли пост/story/reel: агар видео бошад — [VideoView], вагарна — расм.
class MediaView extends StatelessWidget {
  const MediaView({
    super.key,
    required this.file,
    this.fit = BoxFit.cover,
    this.autoPlay = true,
    this.muted = true,
    this.onVideoReady,
    this.interactive = true,
    this.onVideoTap,
  });

  final String? file;
  final BoxFit fit;
  final bool autoPlay;
  final bool muted;
  final ValueChanged<Duration>? onVideoReady;
  final bool interactive;

  /// Зарба ба видео (масалан, кушодан дар Reels). Барои расм — не.
  final VoidCallback? onVideoTap;

  @override
  Widget build(BuildContext context) {
    final name = file ?? '';
    if (ApiConfig.isVideo(name)) {
      return VideoView(
        key: ValueKey(name),
        file: name,
        fit: fit,
        autoPlay: autoPlay,
        muted: muted,
        onReady: onVideoReady,
        interactive: interactive,
        onTap: onVideoTap,
      );
    }
    return NetworkImageView(image: name, fit: fit);
  }
}
