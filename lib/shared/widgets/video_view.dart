import 'dart:async';

import 'package:flutter/material.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/helpers/video_sound.dart';
import 'package:video_player/video_player.dart';

/// Видео аз сервер: худ ба худ, бе овоз, такроршаванда (мисли лентаи Instagram).
/// Зарба — видео stop мешавад ва дар мобайн иконаи ▶ пайдо мешавад; боз зарба — давом.
/// Тугмаи 🔇 (поён, рост) — овоз. Ангуштро нигоҳ дорӣ — таваққуф то сар додан.
///
/// Танҳо вақте бозӣ мекунад, ки дар экран намоён аст. Худ ба худ stop мешавад, агар:
/// - аз экран берун шуд (scroll, PageView);
/// - таби дигар интихоб шуд (IndexedStack → Visibility.of == false);
/// - саҳифаи дигар болояш кушода шуд (масалан чат, профил).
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
    this.tapToPause = true,
    this.onTap,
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

  /// `true` (пешфарз) — зарба видеоро pause/play мекунад; `false` — овозро.
  final bool tapToPause;

  /// Агар дода шавад — зарба инро иҷро мекунад (масалан, кушодан дар Reels).
  final VoidCallback? onTap;

  @override
  State<VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<VideoView> {
  VideoPlayerController? _controller;
  bool _failed = false;

  /// `muted: false` — ҳамеша бо овоз; вагарна ҳолати умумии [VideoSound].
  bool get _muted => widget.muted && VideoSound.muted.value;

  /// Корбар худаш таваққуф кард — худ ба худ давом намедиҳем.
  bool _pausedByUser = false;

  /// Таб фаъол ва саҳифа дар боло аст.
  bool _active = true;
  Timer? _visibilityTimer;

  @override
  void initState() {
    super.initState();
    VideoSound.muted.addListener(_applySound);
    _open(ApiConfig.mediaCandidates(widget.file));
    // Ҳолати намоён буданро ҳар 300ms месанҷем (scroll, PageView ва ғ.).
    _visibilityTimer = Timer.periodic(
      const Duration(milliseconds: 300),
      (_) => _sync(),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    // IndexedStack-и менюи поён таби пинҳонро TickerMode хомӯш НАМЕКУНАД —
    // танҳо Visibility.of(context) false мешавад (бе ин видео ва овози Home
    // дар табҳои дигар давом мекард).
    _active =
        TickerMode.valuesOf(context).enabled &&
        Visibility.of(context) &&
        (route?.isCurrent ?? true);
    _sync();
  }

  /// Чанд қисми видео дар экран аст (0..1).
  double _visibleFraction() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return 0;
    final area = box.size.width * box.size.height;
    if (area == 0) return 0;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    final seen = rect.intersect(screen);
    if (seen.width <= 0 || seen.height <= 0) return 0;
    return (seen.width * seen.height) / area;
  }

  /// Play ё pause вобаста ба намоён будан.
  void _sync() {
    final c = _controller;
    if (!mounted || c == null || !c.value.isInitialized) return;
    final shouldPlay = _active && !_pausedByUser && _visibleFraction() >= 0.5;
    if (shouldPlay && !c.value.isPlaying) {
      c.play();
      setState(() {});
    } else if (!shouldPlay && c.value.isPlaying) {
      c.pause();
      setState(() {});
    }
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
        _pausedByUser = !widget.autoPlay;
        setState(() => _controller = controller);
        _sync();
        widget.onReady?.call(controller.value.duration);
        return;
      } catch (_) {
        await controller.dispose();
      }
    }
    if (mounted) setState(() => _failed = true);
  }

  /// Овози умумӣ иваз шуд (тугмаи 🔇 ё тугмаҳои овози телефон).
  void _applySound() {
    _controller?.setVolume(_muted ? 0 : 1);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    VideoSound.muted.removeListener(_applySound);
    _visibilityTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  /// Аввал play/pause (async), баъд setState — дар дохили setState Future набошад.
  Future<void> _togglePlay() async {
    final c = _controller;
    if (c == null) return;
    if (c.value.isPlaying) {
      _pausedByUser = true;
      await c.pause();
    } else {
      _pausedByUser = false;
      await c.play();
    }
    if (mounted) setState(() {});
  }

  void _hold(bool down) {
    final c = _controller;
    if (c == null) return;
    _pausedByUser = down;
    down ? c.pause() : c.play();
    setState(() {});
  }

  void _toggleMute() => VideoSound.toggle();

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
      onTap: !widget.interactive
          ? null
          : widget.onTap ?? (widget.tapToPause ? _togglePlay : _toggleMute),
      // Ангуштро нигоҳ дорӣ — таваққуф, сар диҳӣ — давом.
      onLongPressStart: widget.interactive ? (_) => _hold(true) : null,
      onLongPressEnd: widget.interactive ? (_) => _hold(false) : null,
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
            if (widget.interactive && _pausedByUser && !c.value.isPlaying)
              const Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.overlayStrong,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(AppSizes.l),
                    child: Icon(
                      AppIcons.play,
                      size: 40,
                      color: AppColors.onDark,
                    ),
                  ),
                ),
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
