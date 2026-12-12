// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ПЛЕЕРИ ПАЁМИ ОВОЗӢ (▶, хат, вақт).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Паёми овозӣ: ▶ / ⏸, хати пешравӣ, вақт.
import 'dart:async';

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

  /// Ранги иконка/матн: сафед рӯи ҳубоби кабуд, вагарна матни асосӣ.
  Color get _fg => widget.mine ? ChatColors.white : ChatColors.textPrimary;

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
          style: TextStyle(color: _fg.withValues(alpha: 0.7)),
        ),
      );
    }
    final progress = _dur.inMilliseconds == 0
        ? 0.0
        : (_pos.inMilliseconds / _dur.inMilliseconds).clamp(0.0, 1.0);
    return SizedBox(
      width: 220,
      child: Row(
        children: [
          GestureDetector(
            onTap: _toggle,
            child: Icon(
              _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: _fg,
              size: 30,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 3,
                color: _fg,
                backgroundColor: _fg.withValues(alpha: 0.25),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _fmt(_playing || _pos > Duration.zero ? _pos : _dur),
            style: TextStyle(color: _fg, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
