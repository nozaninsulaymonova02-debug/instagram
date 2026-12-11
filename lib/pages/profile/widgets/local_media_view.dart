import 'dart:io';

import 'package:flutter/material.dart';
import 'package:team3/pages/profile/models/picked_media_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:video_player/video_player.dart';

/// Расм ё видео аз файли телефон.
/// Видео: `play: false` — катаки сиёҳ бо ▶ (барои grid), `play: true` — бозӣ дар давр.
class LocalMediaView extends StatefulWidget {
  const LocalMediaView({
    super.key,
    required this.media,
    this.fit = BoxFit.cover,
    this.play = false,
  });

  final PickedMediaModel media;
  final BoxFit fit;
  final bool play;

  @override
  State<LocalMediaView> createState() => _LocalMediaViewState();
}

class _LocalMediaViewState extends State<LocalMediaView> {
  VideoPlayerController? _video;

  @override
  void initState() {
    super.initState();
    // Дар grid видеоро бор намекунем: ҳар VideoPlayer декодери телефонро
    // банд мекунад ва бисёр будани онҳо телефонро суст мекунад.
    if (widget.media.isVideo && widget.play) _init();
  }

  Future<void> _init() async {
    final c = VideoPlayerController.file(File(widget.media.path));
    _video = c;
    try {
      await c.initialize();
      await c.setVolume(widget.play ? 1 : 0);
      if (widget.play) {
        await c.setLooping(true);
        await c.play();
      }
    } catch (_) {
      // Файл вайрон — танҳо иконаро нишон медиҳем.
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.media.isVideo) {
      return Image.file(
        File(widget.media.path),
        fit: widget.fit,
        cacheWidth: widget.play ? null : 400,
        errorBuilder: (_, _, _) => const _Broken(),
      );
    }
    final c = _video;
    if (c == null || !c.value.isInitialized) {
      return const ColoredBox(
        color: AppColors.dark,
        child: Center(
          child: Icon(Icons.play_arrow, color: AppColors.onDark, size: 32),
        ),
      );
    }
    return ClipRect(
      child: FittedBox(
        fit: widget.fit,
        child: SizedBox(
          width: c.value.size.width,
          height: c.value.size.height,
          child: VideoPlayer(c),
        ),
      ),
    );
  }
}

class _Broken extends StatelessWidget {
  const _Broken();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.inputFill,
    child: Center(
      child: Icon(Icons.broken_image_outlined, color: AppColors.textSecondary),
    ),
  );
}
