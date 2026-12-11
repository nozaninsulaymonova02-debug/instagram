import 'package:flutter/material.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:video_player/video_player.dart';

/// Видео аз сервер: худ ба худ, бе овоз, такроршаванда (мисли лентаи Instagram).
/// Зарба — таваққуф/давом, тугмаи 🔇 — овоз.
class VideoView extends StatefulWidget {
  const VideoView({
    super.key,
    required this.file,
    this.fit = BoxFit.cover,
    this.autoPlay = true,
    this.muted = true,
    this.looping = true,
    this.onReady,
    this.interactive = true,
  });

  final String file;
  final BoxFit fit;
  final bool autoPlay;
  final bool muted;
  final bool looping;

  /// Вақте видео тайёр шуд — дарозии он (барои таймери story).
  final ValueChanged<Duration>? onReady;

  ///  — зарба ва тугмаи овоз нест (масалан дар story, ки зарба барои гузариш аст).
  final bool interactive;

  @override
  State<VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<VideoView> {
  VideoPlayerController? _controller;
  bool _failed = false;
  late bool _muted = widget.muted;

  @override
  void initState() {
    super.initState();
    _open(ApiConfig.mediaCandidates(widget.file));
  }

  /// Суроғаҳоро ба навбат месанҷем, то яке кор кунад.
  Future<void> _open(List<String> urls) async {
    for (final url in urls) {
      final controller = VideoPlayerController.networkUrl(Uri.parse(url));
      try {
        await controller.initialize();
        if (!mounted) {
          await controller.dispose();
          return;
        }
        ApiConfig.rememberWorking(url);
        await controller.setLooping(widget.looping);
        await controller.setVolume(_muted ? 0 : 1);
        if (widget.autoPlay) await controller.play();
        setState(() => _controller = controller);
        widget.onReady?.call(controller.value.duration);
        return;
      } catch (_) {
        await controller.dispose();
      }
    }
    if (mounted) setState(() => _failed = true);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlay() {
    final c = _controller;
    if (c == null) return;
    setState(() => c.value.isPlaying ? c.pause() : c.play());
  }

  void _toggleMute() {
    final c = _controller;
    if (c == null) return;
    setState(() => _muted = !_muted);
    c.setVolume(_muted ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    if (c == null) {
      return ColoredBox(
        color: AppColors.dark,
        child: Center(
          child: _failed
              ? const Icon(Icons.videocam_off_outlined, color: AppColors.onDark)
              : const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.onDark,
                ),
        ),
      );
    }

    return GestureDetector(
      onTap: widget.interactive ? _togglePlay : null,
      child: ColoredBox(
        color: AppColors.dark,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FittedBox(
              fit: widget.fit,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: c.value.size.width,
                height: c.value.size.height,
                child: VideoPlayer(c),
              ),
            ),
            if (widget.interactive && !c.value.isPlaying)
              const Center(
                child: Icon(AppIcons.play, size: 64, color: AppColors.onDark),
              ),
            if (widget.interactive)
              Positioned(
                right: AppSizes.m,
                bottom: AppSizes.m,
                child: GestureDetector(
                  onTap: _toggleMute,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppColors.overlay,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _muted ? AppIcons.muted : AppIcons.unmuted,
                      size: 16,
                      color: AppColors.onDark,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
