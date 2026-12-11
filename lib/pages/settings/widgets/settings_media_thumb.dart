import 'package:flutter/material.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/widgets/network_image_view.dart';
import 'package:video_player/video_player.dart';

/// Катаки хурди grid (настройки) барои файли сервер — мисли Instagram кадри аввали видеоро нишон медиҳад.
///
/// Барои он ки интернет ва телефон суст нашаванд:
/// * видеоҳо ба навбат, ЯК-ЯК бор мешаванд (на ҳамааш якбора);
/// * видео бозӣ намекунад ва овоз надорад — танҳо кадри аввал;
/// * катаке, ки аз экран берун шуд, видеояшро фавран озод мекунад.
class SettingsMediaThumb extends StatelessWidget {
  const SettingsMediaThumb({
    super.key,
    required this.file,
    this.fit = BoxFit.cover,
  });

  final String? file;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final name = file ?? '';
    if (ApiConfig.isVideo(name)) {
      return _VideoFrame(key: ValueKey(name), file: name, fit: fit);
    }
    return NetworkImageView(image: name, fit: fit);
  }
}

class _VideoFrame extends StatefulWidget {
  const _VideoFrame({super.key, required this.file, required this.fit});

  final String file;
  final BoxFit fit;

  @override
  State<_VideoFrame> createState() => _VideoFrameState();
}

class _VideoFrameState extends State<_VideoFrame> {
  /// Навбати умумӣ — дар як вақт танҳо як видео бор мешавад.
  static Future<void> _queue = Future.value();

  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    _queue = _queue.then((_) => _load()).catchError((_) {});
  }

  Future<void> _load() async {
    for (final url in ApiConfig.mediaCandidates(widget.file)) {
      if (!mounted) return; // аз экран рафт — бор кардан лозим нест
      final c = VideoPlayerController.networkUrl(Uri.parse(url));
      try {
        await c.initialize().timeout(const Duration(seconds: 20));
        await c.setVolume(0);
        await c.pause();
        if (!mounted) {
          await c.dispose();
          return;
        }
        ApiConfig.rememberWorking(url);
        setState(() => _controller = c);
        return;
      } catch (_) {
        await c.dispose();
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      return ColoredBox(color: AppColors.inputFill);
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
