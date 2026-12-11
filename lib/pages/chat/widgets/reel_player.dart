// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ПЛЕЕРИ ВИДЕО/REELS дар чат (9:16, пахш → play/pause, 🔇, хати пешрафт).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Видео/Reels дар чат: 9:16, пахш → play/pause, иконкаи садо.
// Агар файл нест шуда бошад → UnavailableBubble.
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/unavailable_bubble.dart';

class ReelPlayer extends StatefulWidget {
  final String fileName;
  final double width;
  const ReelPlayer({super.key, required this.fileName, this.width = 220});

  @override
  State<ReelPlayer> createState() => _ReelPlayerState();
}

class _ReelPlayerState extends State<ReelPlayer> {
  late final VideoPlayerController _v = VideoPlayerController.networkUrl(
    Uri.parse(ApiEndpoints.file(widget.fileName)),
  );
  bool _ready = false;
  bool _failed = false;
  bool _muted = true;

  @override
  void initState() {
    super.initState();
    _v.setLooping(true);
    _v.setVolume(0);
    _v
        .initialize()
        .then((_) {
          if (mounted) setState(() => _ready = true);
        })
        .catchError((_) {
          if (mounted) setState(() => _failed = true);
        });
    _v.addListener(_onTick);
  }

  // ▶ Навсозии хати пешрафт.
  void _onTick() {
    if (_v.value.hasError && !_failed && mounted) {
      setState(() => _failed = true);
    } else if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _v.removeListener(_onTick);
    _v.dispose();
    super.dispose();
  }

  // ▶ Play / pause.
  void _togglePlay() => _v.value.isPlaying ? _v.pause() : _v.play();

  // ▶ Овоз хомӯш/фаъол.
  void _toggleMute() {
    setState(() => _muted = !_muted);
    _v.setVolume(_muted ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return const UnavailableBubble();
    final w = widget.width;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: w,
        height: w * 16 / 9,
        color: ChatColors.black,
        child: !_ready
            ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
            : GestureDetector(
                onTap: _togglePlay,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _v.value.size.width,
                        height: _v.value.size.height,
                        child: VideoPlayer(_v),
                      ),
                    ),
                    if (!_v.value.isPlaying)
                      const Center(
                        child: Icon(
                          Icons.play_arrow_rounded,
                          size: 64,
                          color: ChatColors.white70,
                        ),
                      ),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Icon(
                        Icons.movie_outlined,
                        color: ChatColors.white.withValues(alpha: 0.9),
                        size: 20,
                      ),
                    ),
                    Positioned(
                      right: 6,
                      bottom: 10,
                      child: GestureDetector(
                        onTap: _toggleMute,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: ChatColors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _muted ? Icons.volume_off : Icons.volume_up,
                            size: 16,
                            color: ChatColors.white,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: VideoProgressIndicator(
                        _v,
                        allowScrubbing: true,
                        colors: const VideoProgressColors(
                          playedColor: ChatColors.textPrimary,
                          bufferedColor: ChatColors.white24,
                          backgroundColor: ChatColors.white10,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
