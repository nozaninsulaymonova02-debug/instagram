// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ВИДЕОИ ОДДӢ ДАР ЧАТ (на reels — бе нишони 🎬).
//  ChatVideoThumb — дар ҳубоб: кадри аввал + ▶ дар мобайн + давомнокӣ.
//  openChatVideo  — пахш → тамоми экран, заминаи сиёҳ:
//    ✕ пӯшидан · ⬇ сабт · видео (пахш → pause/play) · хати пешрафт · 🔊.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ ВИДЕО ДАР ҲУБОБ: кадри аввал + ▶; пахш → тамоми экран.
class ChatVideoThumb extends StatefulWidget {
  final String fileName;
  final VoidCallback? onSave;

  /// ✈ дар паҳлӯ — фиристодан ба чати дигар.
  final VoidCallback? onForward;

  /// Паёми ман? (тугмаи ✈ — чап; вагарна рост)
  final bool mine;
  const ChatVideoThumb({
    super.key,
    required this.fileName,
    this.onSave,
    this.onForward,
    this.mine = false,
  });

  @override
  State<ChatVideoThumb> createState() => _ChatVideoThumbState();
}

class _ChatVideoThumbState extends State<ChatVideoThumb> {
  late final VideoPlayerController _v = VideoPlayerController.networkUrl(
    Uri.parse(ApiEndpoints.file(widget.fileName)),
  );
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _v.setVolume(0);
    _v
        .initialize()
        .then((_) {
          if (mounted) setState(() => _ready = true);
        })
        .catchError((_) {
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void dispose() {
    _v.dispose();
    super.dispose();
  }

  String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  // ▶ ТАРҲ (мисли корти reels, вале бе нишони reels):
  //   видео тамоми кортро мегирад (220×360), ▶ дар мобайн, вақт дар поён-чап;
  //   дар паҳлӯ (✈) — фиристодан ба чати дигар.
  @override
  Widget build(BuildContext context) {
    final card = MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () =>
            openChatVideo(context, widget.fileName, onSave: widget.onSave),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            width: 220,
            height: 360,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(color: ChatColors.splashBackground),
                if (_ready)
                  FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: _v.value.size.width,
                      height: _v.value.size.height,
                      child: VideoPlayer(_v),
                    ),
                  ),
                if (_failed)
                  const Center(
                    child: Icon(
                      Icons.videocam_off_outlined,
                      color: ChatColors.hint,
                    ),
                  )
                else
                  const Center(
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 64,
                      color: ChatColors.white,
                      shadows: [Shadow(blurRadius: 8)],
                    ),
                  ),
                if (_ready)
                  Positioned(
                    left: 10,
                    bottom: 8,
                    child: Text(
                      _fmt(_v.value.duration),
                      style: const TextStyle(
                        color: ChatColors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        shadows: [Shadow(blurRadius: 4)],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (widget.onForward == null) return card;
    final send = Material(
      color: ChatColors.tonalButton,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: widget.onForward,
        child: Tooltip(
          message: tr('Send', 'Отправить'),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              Icons.send_outlined,
              color: ChatColors.textPrimary,
              size: 20,
            ),
          ),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: widget.mine
          // Flexible — дар экрани танг корт хурд мешавад (бе overflow).
          ? [send, const SizedBox(width: 8), Flexible(child: card)]
          : [Flexible(child: card), const SizedBox(width: 8), send],
    );
  }
}

// ▶ ТАМОМИ ЭКРАН (заминаи сиёҳ).
Future<void> openChatVideo(
  BuildContext context,
  String fileName, {
  VoidCallback? onSave,
}) {
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder(
      opaque: true,
      barrierColor: ChatColors.splashBackground,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) =>
          _ChatVideoPage(fileName: fileName, onSave: onSave),
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );
}

class _ChatVideoPage extends StatefulWidget {
  final String fileName;
  final VoidCallback? onSave;
  const _ChatVideoPage({required this.fileName, this.onSave});

  @override
  State<_ChatVideoPage> createState() => _ChatVideoPageState();
}

class _ChatVideoPageState extends State<_ChatVideoPage> {
  late final VideoPlayerController _v = VideoPlayerController.networkUrl(
    Uri.parse(ApiEndpoints.file(widget.fileName)),
  );
  bool _ready = false;
  bool _failed = false;
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    _v.addListener(_tick);
    _v
        .initialize()
        .then((_) async {
          await _v.play();
          if (mounted) setState(() => _ready = true);
        })
        .catchError((_) {
          if (mounted) setState(() => _failed = true);
        });
  }

  void _tick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _v.removeListener(_tick);
    _v.dispose();
    super.dispose();
  }

  // ▶ Pause / play (охирин → аз аввал).
  void _toggle() {
    if (!_ready) return;
    final v = _v.value;
    if (v.isPlaying) {
      _v.pause();
    } else {
      if (v.position >= v.duration) _v.seekTo(Duration.zero);
      _v.play();
    }
  }

  String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final v = _v.value;
    return Scaffold(
      backgroundColor: ChatColors.splashBackground,
      body: SafeArea(
        child: Stack(
          children: [
            // Видео дар мобайн
            Positioned.fill(
              child: GestureDetector(
                onTap: _toggle,
                child: Container(
                  color: ChatColors.splashBackground,
                  alignment: Alignment.center,
                  child: _failed
                      ? Text(
                          tr(
                            'Could not open the video',
                            'Не удалось открыть видео',
                          ),
                          style: TextStyle(color: ChatColors.textSecondary),
                        )
                      : !_ready
                      ? const CircularProgressIndicator(strokeWidth: 2)
                      : AspectRatio(
                          aspectRatio: v.aspectRatio,
                          child: VideoPlayer(_v),
                        ),
                ),
              ),
            ),
            if (_ready && !v.isPlaying)
              const IgnorePointer(
                child: Center(
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: ChatColors.white,
                    size: 84,
                  ),
                ),
              ),
            // Боло: ✕ ва ⬇
            Positioned(
              left: 4,
              right: 4,
              top: 4,
              child: Row(
                children: [
                  IconButton(
                    tooltip: tr('Close', 'Закрыть'),
                    icon: const Icon(Icons.close, color: ChatColors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  if (widget.onSave != null)
                    IconButton(
                      tooltip: tr('Save', 'Сохранить'),
                      icon: const Icon(
                        Icons.download_rounded,
                        color: ChatColors.white,
                      ),
                      onPressed: widget.onSave,
                    ),
                ],
              ),
            ),
            // Поён: вақт · хати пешрафт · 🔊
            if (_ready)
              Positioned(
                left: 12,
                right: 4,
                bottom: 8,
                child: Row(
                  children: [
                    Text(
                      _fmt(v.position),
                      style: const TextStyle(
                        color: ChatColors.white,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: VideoProgressIndicator(
                        _v,
                        allowScrubbing: true,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        colors: VideoProgressColors(
                          playedColor: ChatColors.white,
                          bufferedColor: ChatColors.white.withValues(
                            alpha: 0.35,
                          ),
                          backgroundColor: ChatColors.white.withValues(
                            alpha: 0.15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _fmt(v.duration),
                      style: const TextStyle(
                        color: ChatColors.white,
                        fontSize: 12,
                      ),
                    ),
                    IconButton(
                      tooltip: _muted
                          ? tr('Sound on', 'Со звуком')
                          : tr('Muted', 'Без звука'),
                      icon: Icon(
                        _muted
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        color: ChatColors.white,
                      ),
                      onPressed: () {
                        setState(() => _muted = !_muted);
                        _v.setVolume(_muted ? 0 : 1);
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
