// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ПЛЕЕРИ ПАЁМИ ОВОЗӢ (▶, хат, вақт).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Паёми овозӣ: ▶ / ⏸, хати пешравӣ, вақт.
import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/i18n/app_language.dart';

class VoicePlayer extends StatefulWidget {
  final String fileName;
  final bool mine;

  /// Давомнокӣ аз нишонаи «🎤voice:<сония>» (агар браузер худаш нафаҳмад).
  final int? seconds;
  const VoicePlayer({
    super.key,
    required this.fileName,
    required this.mine,
    this.seconds,
  });

  @override
  State<VoicePlayer> createState() => _VoicePlayerState();
}

class _VoicePlayerState extends State<VoicePlayer> {
  final _player = AudioPlayer();
  final _subs = <StreamSubscription>[];
  Duration _pos = Duration.zero;
  Duration _dur = Duration.zero;
  bool _playing = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _subs.addAll([
      _player.onPositionChanged.listen((p) => setState(() => _pos = p)),
      _player.onDurationChanged.listen((d) {
        if (d > Duration.zero) setState(() => _dur = d);
      }),
      _player.onPlayerStateChanged.listen(
        (s) => setState(() => _playing = s == PlayerState.playing),
      ),
      _player.onPlayerComplete.listen(
        (_) => setState(() => _pos = Duration.zero),
      ),
    ]);
    if (widget.seconds != null && widget.seconds! > 0) {
      _dur = Duration(seconds: widget.seconds!);
    } else {
      _loadDuration();
    }
  }

  // ▶ Паёмҳои бе нишона (кӯҳна): давомнокӣ аз худи файл, то «0:00» набошад.
  //   Хато бошад — ҳеҷ чиз (плеер ҳангоми ▶ боз кӯшиш мекунад).
  Future<void> _loadDuration() async {
    try {
      await _player.setSourceUrl(ApiEndpoints.file(widget.fileName));
      final d = await _player.getDuration();
      if (mounted && d != null && d > Duration.zero) setState(() => _dur = d);
    } catch (_) {}
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  // ▶ Вақт ба шакли 0:12.
  String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  // ▶ Play / pause / resume. Бори аввал — манбаъ; баъд — аз ҳамон ҷо идома.
  bool _sourceSet = false;
  Future<void> _toggle() async {
    try {
      if (_playing) {
        await _player.pause();
      } else if (_sourceSet && _pos > Duration.zero) {
        await _player.resume();
      } else {
        await _player.play(UrlSource(ApiEndpoints.file(widget.fileName)));
        _sourceSet = true;
      }
      if (mounted && _failed) setState(() => _failed = false);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      // Пахш → боз кӯшиш.
      return GestureDetector(
        onTap: _toggle,
        child: Text(
          tr(
            '🎤 Could not play audio — tap to retry',
            '🎤 Не удалось воспроизвести — нажмите, чтобы повторить',
          ),
          style: TextStyle(color: ChatColors.white70),
        ),
      );
    }
    final progress = _dur.inMilliseconds == 0
        ? 0.0
        : (_pos.inMilliseconds / _dur.inMilliseconds).clamp(0.0, 1.0);
    // Мисли Instagram: ⏸  ▮▮▯▯▮ (мавҷ)  (0:03)
    return SizedBox(
      width: 230,
      height: 40,
      child: Row(
        children: [
          GestureDetector(
            onTap: _toggle,
            child: Icon(
              _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: ChatColors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                void seek(double dx) {
                  if (_dur == Duration.zero) return;
                  final f = (dx / box.maxWidth).clamp(0.0, 1.0);
                  final to = _dur * f;
                  setState(() => _pos = to);
                  if (_sourceSet) _player.seek(to);
                }

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => seek(d.localPosition.dx),
                  onHorizontalDragUpdate: (d) => seek(d.localPosition.dx),
                  child: CustomPaint(
                    size: Size(box.maxWidth, 32),
                    painter: _WavePainter(levels: _levels, progress: progress),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          // Вақт дар «доначаи» сафед.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: ChatColors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _fmt(_playing || _pos > Duration.zero ? _pos : _dur),
              style: const TextStyle(
                color: ChatColors.black,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ▶ Баландии сутунҳои мавҷ (0..1). Файл мавҷро намедиҳад, бинобар ин аз
  //   номи файл «тасодуфӣ», вале ҳамеша якхела барои ҳамон паём.
  late final List<double> _levels = () {
    final r = Random(widget.fileName.hashCode);
    var v = 0.3;
    return List.generate(34, (i) {
      v = (v + (r.nextDouble() - 0.5) * 0.7).clamp(0.05, 1.0);
      // Оғоз ва охир — оромтар (мисли нафас).
      final edge = (i < 3 || i > 30) ? 0.25 : 1.0;
      return v * edge;
    });
  }();
}

// ▶ Мавҷи овоз: сутунҳои мудаввар; гузашта — сафед, монда — хокистарӣ.
//   Сутуни хеле паст — нуқта (мисли Instagram).
class _WavePainter extends CustomPainter {
  final List<double> levels;
  final double progress;
  _WavePainter({required this.levels, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final n = levels.length;
    final step = size.width / n;
    final w = step * 0.55;
    final mid = size.height / 2;
    final played = Paint()..color = ChatColors.white;
    final rest = Paint()..color = ChatColors.white.withValues(alpha: 0.32);
    for (var i = 0; i < n; i++) {
      final x = i * step + step / 2;
      final h = max(w, levels[i] * size.height);
      final paint = (i + 0.5) / n <= progress ? played : rest;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, mid), width: w, height: h),
          Radius.circular(w / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.progress != progress || old.levels != levels;
}
