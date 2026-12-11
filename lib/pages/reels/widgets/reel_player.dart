import 'package:flutter/material.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/helpers/video_sound.dart';
import 'package:video_player/video_player.dart';

/// Видеои як reel.
///
/// - Танҳо вақте [isActive] ва таби Reels намоён аст, бозӣ мекунад.
///   Таби дигар интихоб шавад (`Visibility.of` → false) ё саҳифаи дигар
///   болояш кушода шавад — видео ва овоз қатъ мешаванд.
/// - Як зарба — овоз, нигоҳ доштан — таваққуф, ду зарба — [onDoubleTap] (лайк).
class ReelPlayer extends StatefulWidget {
  const ReelPlayer({
    super.key,
    required this.file,
    required this.isActive,
    required this.onDoubleTap,
  });

  final String file;
  final bool isActive;
  final VoidCallback onDoubleTap;

  @override
  State<ReelPlayer> createState() => _ReelPlayerState();
}

class _ReelPlayerState extends State<ReelPlayer>
    with SingleTickerProviderStateMixin {
  VideoPlayerController? _controller;
  bool _failed = false;
  bool _opening = false;
  bool _tabVisible = true;

  /// Овоз — ҳолати умумии app ([VideoSound]), мисли Instagram.
  bool get _muted => VideoSound.muted.value;

  /// Reels бори аввал кушода шуд — бо овоз (мисли Instagram).
  static bool _firstOpen = true;

  IconData? _flash;

  late final AnimationController _heart = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  bool get _shouldPlay => widget.isActive && _tabVisible;

  @override
  void initState() {
    super.initState();
    VideoSound.muted.addListener(_applySound);
  }

  void _applySound() => _controller?.setVolume(_muted ? 0 : 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // IndexedStack-и менюи поён таби пинҳонро TickerMode хомӯш НАМЕКУНАД —
    // танҳо Visibility.of(context) false мешавад. Саҳифаи дигар болои Reels
    // кушода шавад (профил, чат) — route дигар current нест.
    _tabVisible =
        TickerMode.valuesOf(context).enabled &&
        Visibility.of(context) &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    _sync();
  }

  @override
  void didUpdateWidget(ReelPlayer old) {
    super.didUpdateWidget(old);
    _sync();
  }

  /// Видеоро мекушояд, бозӣ мекунад ё қатъ мекунад — аз рӯи ҳолат.
  void _sync() {
    if (_shouldPlay) {
      if (_controller == null) {
        _open();
      } else if (!_controller!.value.isPlaying) {
        _controller!.play();
      }
    } else if (!widget.isActive) {
      // Reel аз экран рафт — хотираро озод мекунем.
      _close();
    } else {
      _controller?.pause();
    }
  }

  Future<void> _open() async {
    if (_opening) return;
    _opening = true;
    for (final url in ApiConfig.mediaCandidates(widget.file)) {
      final controller = VideoPlayerController.networkUrl(Uri.parse(url));
      try {
        await controller.initialize();
        if (!mounted || !widget.isActive) {
          await controller.dispose();
          _opening = false;
          return;
        }
        ApiConfig.rememberWorking(url);
        if (_firstOpen) {
          _firstOpen = false;
          VideoSound.muted.value = false;
        }
        await controller.setLooping(true);
        await controller.setVolume(_muted ? 0 : 1);
        if (_shouldPlay) await controller.play();
        setState(() => _controller = controller);
        _opening = false;
        return;
      } catch (_) {
        await controller.dispose();
      }
    }
    _opening = false;
    if (mounted) setState(() => _failed = true);
  }

  void _close() {
    final c = _controller;
    _controller = null;
    c?.dispose();
  }

  @override
  void dispose() {
    VideoSound.muted.removeListener(_applySound);
    _close();
    _heart.dispose();
    super.dispose();
  }

  void _showFlash(IconData icon) {
    setState(() => _flash = icon);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted && _flash == icon) setState(() => _flash = null);
    });
  }

  void _toggleMute() {
    VideoSound.toggle();
    _showFlash(_muted ? Icons.volume_off : Icons.volume_up);
  }

  void _doubleTap() {
    _heart.forward(from: 0);
    widget.onDoubleTap();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggleMute,
      onDoubleTap: _doubleTap,
      onLongPressStart: (_) => c?.pause(),
      onLongPressEnd: (_) {
        if (_shouldPlay) c?.play();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(
            // Атрофи видеои уфуқӣ — ҳамон ранги заминаи Reels.
            color: AppColors.background,
            child: c == null
                ? Center(
                    child: _failed
                        ? const Icon(
                            Icons.videocam_off_outlined,
                            color: AppColors.onDark,
                            size: 40,
                          )
                        : const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onDark,
                          ),
                  )
                : FittedBox(
                    // Амудӣ — тамоми экран; уфуқӣ — дар мобайн (мисли Instagram).
                    fit: c.value.size.width > c.value.size.height
                        ? BoxFit.contain
                        : BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: c.value.size.width,
                      height: c.value.size.height,
                      child: VideoPlayer(c),
                    ),
                  ),
          ),
          if (_flash != null)
            Center(
              child: Container(
                padding: const EdgeInsets.all(AppSizes.l),
                decoration: const BoxDecoration(
                  color: AppColors.overlay,
                  shape: BoxShape.circle,
                ),
                child: Icon(_flash, color: AppColors.onDark, size: 32),
              ),
            ),
          IgnorePointer(
            child: Center(
              child: AnimatedBuilder(
                animation: _heart,
                builder: (_, _) {
                  final t = _heart.value;
                  if (t == 0 || t == 1) return const SizedBox.shrink();
                  final scale = t < 0.3 ? t / 0.3 * 1.2 : 1.2 - (t - 0.3) * 0.3;
                  return Opacity(
                    opacity: t < 0.7 ? 1 : (1 - t) / 0.3,
                    child: Transform.scale(
                      scale: scale,
                      child: const Icon(
                        Icons.favorite,
                        color: AppColors.onDark,
                        size: 110,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (c != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 2,
              child: VideoProgressIndicator(
                c,
                allowScrubbing: true,
                padding: EdgeInsets.zero,
                colors: const VideoProgressColors(
                  playedColor: AppColors.onDark,
                  bufferedColor: AppColors.overlay,
                  backgroundColor: AppColors.transparent,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
