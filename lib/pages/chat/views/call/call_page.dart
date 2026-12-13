// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ЭКРАНИ ЗАНГ (овозӣ ва видео), мисли Instagram.
//  Занги даромада: аватар, ном, «Видеозанг…» → 🟢 Қабул / 🔴 Рад.
//  Ҳангоми гап: видеои ӯ дар тамоми экран, видеои ман дар кунҷ (кашидан мумкин),
//   поён: 🎤 микрофон · 🎥 камера · 🔄 камераи пеш/ақиб · 🔊 · 🔴 тамом.
//  ↙ (боло-чап) — хурд кардан: ба чат бармегардед, видео дар кунҷи чат мемонад
//   (CallMiniView), пахш → боз калон.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'dart:ui' show ImageFilter;

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:flutter/material.dart';

import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/shared/design/dark_scope.dart';
import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/view_models/call_controller.dart';
import 'package:team3/pages/chat/models/call_effect.dart';
import 'package:team3/pages/chat/widgets/call_effect_layer.dart';
import 'package:team3/pages/chat/widgets/user_avatar.dart';
import 'package:team3/shared/i18n/app_language.dart';

// ▶ ЭКРАНИ ЗАНГРО МЕКУШОЯД (агар аллакай кушода набошад).
Future<void> openCallPage(BuildContext context) async {
  if (CallPage.isOpen) return;
  CallPage.isOpen = true; // то ду бор кушода нашавад
  CallController.instance.setMinimized(false);
  await Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, _, _) => const CallPage(),
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );
}

// ▶ ГӮШ ДОДАН БА ЗАНГИ ДАРОМАДА: дар виҷетҳое, ки ҳамеша дар экрананд
//   (ChatNavIcon, ChatBadgeIcon). Занг омад → экрани занг кушода мешавад.
mixin IncomingCallListener<T extends StatefulWidget> on State<T> {
  final _calls = CallController.instance;

  @override
  void initState() {
    super.initState();
    _calls
      ..startListening()
      ..addListener(_onCall);
  }

  @override
  void dispose() {
    _calls.removeListener(_onCall);
    super.dispose();
  }

  void _onCall() {
    if (mounted && _calls.state == CallState.incoming && !CallPage.isOpen) {
      openCallPage(context);
    }
  }
}

class CallPage extends StatefulWidget {
  const CallPage({super.key});

  static bool isOpen = false;

  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> {
  final _call = CallController.instance;
  Offset _pip = const Offset(16, 80);

  @override
  void initState() {
    super.initState();
    CallPage.isOpen = true;
    _call.addListener(_onChange);
  }

  @override
  void dispose() {
    CallPage.isOpen = false;
    _call.removeListener(_onChange);
    super.dispose();
  }

  // ▶ Занг тамом шуд → экран пӯшида мешавад.
  void _onChange() {
    if (!mounted) return;
    if (!_call.busy) {
      Navigator.of(context).maybePop();
    } else {
      setState(() {});
    }
  }

  // ▶ Хурд кардан → бозгашт ба чат.
  void _minimize() {
    _call.setMinimized(true);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final c = _call;
    final user = c.chat?.other;
    final showRemoteVideo =
        c.video && c.hasRemoteVideo && c.state == CallState.active;
    // DarkScope (Нозанин): дар реҷаи равшан ҳам сиёҳ мемонад.
    return DarkScope(
      child: Scaffold(
        backgroundColor: ChatColors.splashBackground,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Видеои ӯ (ё аватари калон)
            if (showRemoteVideo)
              CallEffectLayer(
                effect: c.peerEffect,
                child: RTCVideoView(
                  c.remoteRenderer,
                  objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                ),
              )
            else
              _avatarBackground(user?.image ?? ''),
            // Овози ӯ (дар занги овозӣ видео нест, вале renderer овозро мебарад)
            if (!showRemoteVideo)
              Offstage(child: RTCVideoView(c.remoteRenderer)),
            // Ном ва ҳолат
            SafeArea(
              child: Column(
                children: [
                  Row(
                    children: [
                      if (c.state != CallState.incoming)
                        IconButton(
                          tooltip: tr(
                            'Minimize (back to chat)',
                            'Свернуть (назад в чат)',
                          ),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: ChatColors.white,
                            size: 34,
                          ),
                          onPressed: _minimize,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (!showRemoteVideo) ...[
                    const SizedBox(height: 40),
                    // Аватари калон; то пайвастшавӣ — ҳалқаҳои «нафасгиранда».
                    _PulsingAvatar(
                      image: user?.image ?? '',
                      pulse: c.state != CallState.active,
                    ),
                    const SizedBox(height: 24),
                  ],
                  Text(
                    user?.userName ?? '',
                    style: const TextStyle(
                      color: ChatColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (c.localServer)
                    Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Text(
                        tr('📡 local server', '📡 локальный сервер'),
                        style: TextStyle(
                          color: ChatColors.success,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  Text(
                    c.state == CallState.active
                        ? c.durationText
                        : c.status.isEmpty
                        ? (c.video
                              ? tr('Video call', 'Видеозвонок')
                              : tr('Audio call', 'Аудиозвонок'))
                        : c.status,
                    style: TextStyle(
                      color: ChatColors.white,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            // Видеои ман дар кунҷ (кашидан мумкин)
            if (c.video && c.state != CallState.incoming && !c.camOff)
              Positioned(
                left: _pip.dx,
                top: _pip.dy,
                child: GestureDetector(
                  onPanUpdate: (d) => setState(() => _pip += d.delta),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 110,
                      height: 160,
                      child: CallEffectLayer(
                        effect: c.myEffect,
                        emojiSize: 16,
                        child: RTCVideoView(
                          c.localRenderer,
                          mirror: true,
                          objectFit:
                              RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            // Тугмаҳо
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: c.state == CallState.incoming
                      ? _incomingButtons()
                      : _activeButtons(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ▶ ЗАМИНАИ ХИРА аз сурати ӯ (blur + торикӣ), мисли Instagram.
  Widget _avatarBackground(String image) => Stack(
    fit: StackFit.expand,
    children: [
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ChatColors.white, ChatColors.white54, ChatColors.white70],
          ),
        ),
      ),
      if (image.isNotEmpty)
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: Image.network(
            ApiEndpoints.file(image),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ChatColors.black.withValues(alpha: 0.10),
              ChatColors.black.withValues(alpha: 0.35),
            ],
          ),
        ),
      ),
    ],
  );

  // ▶ 🟢 Қабул · 🔴 Рад.
  Widget _incomingButtons() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      _round(
        icon: Icons.call_end_rounded,
        color: ChatColors.error,
        label: tr('Decline', 'Отклонить'),
        onTap: _call.decline,
        size: 70,
      ),
      _round(
        icon: _call.video ? Icons.videocam_rounded : Icons.call_rounded,
        color: ChatColors.success,
        label: tr('Accept', 'Принять'),
        onTap: _call.accept,
        size: 70,
      ),
    ],
  );

  // ▶ Панели хокистарии поён (мисли Instagram): 🎥 🎤 🔊 🔴.
  Widget _activeButtons() {
    final c = _call;
    Widget icon(IconData data, VoidCallback onTap, {bool on = false}) =>
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            width: 56,
            height: 56,
            child: Icon(
              data,
              size: 28,
              color: ChatColors.white.withValues(alpha: on ? 1 : 0.85),
            ),
          ),
        );
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: ChatColors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (c.video)
            icon(
              c.camOff ? Icons.videocam_off_outlined : Icons.videocam_outlined,
              c.toggleCam,
              on: !c.camOff,
            ),
          icon(
            c.micOff ? Icons.mic_off_outlined : Icons.mic_none_rounded,
            c.toggleMic,
            on: !c.micOff,
          ),
          if (c.video) icon(Icons.cameraswitch_outlined, c.switchCamera),
          if (c.video)
            icon(
              Icons.auto_awesome_outlined,
              () => showCallEffectsSheet(
                context,
                current: c.myEffect,
                onPick: c.setEffect,
                background: c.backgroundSupported ? c.myBackground : null,
                onBackground: c.setBackground,
              ),
              on:
                  c.myEffect != CallEffect.none ||
                  c.myBackground != CallBackground.none,
            ),
          icon(
            c.speakerOn ? Icons.volume_up_outlined : Icons.volume_off_outlined,
            c.toggleSpeaker,
            on: c.speakerOn,
          ),
          GestureDetector(
            onTap: () => c.hangUp(),
            child: Container(
              width: 64,
              height: 56,
              decoration: BoxDecoration(
                color: ChatColors.error,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.call_end_rounded,
                color: ChatColors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _round({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
    Color iconColor = ChatColors.white,
    double size = 58,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: color,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, color: iconColor, size: size * 0.45),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: ChatColors.white, fontSize: 12),
        ),
      ],
    );
  }
}

// ▶ ЗАНГИ ХУРД ДАР КУНҶИ ЧАТ (вақте экрани занг хурд шудааст).
//   Видеои ӯ (ё аватар) + вақт; пахш → экрани пурра; 🔴 → тамом.
class CallMiniView extends StatelessWidget {
  const CallMiniView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = CallController.instance;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        if (!c.busy || !c.minimized) return const SizedBox.shrink();
        final video = c.video && c.hasRemoteVideo;
        return GestureDetector(
          onTap: () => openCallPage(context),
          child: Container(
            width: 120,
            height: video ? 170 : 64,
            decoration: BoxDecoration(
              color: ChatColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ChatColors.success, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (video)
                  RTCVideoView(
                    c.remoteRenderer,
                    objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                  )
                else
                  Row(
                    children: [
                      const SizedBox(width: 8),
                      UserAvatar(image: c.chat?.other.image ?? '', size: 36),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          c.state == CallState.active
                              ? c.durationText
                              : c.status,
                          style: const TextStyle(
                            color: ChatColors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                Positioned(
                  right: 4,
                  top: 4,
                  child: GestureDetector(
                    onTap: () => c.hangUp(),
                    child: const CircleAvatar(
                      radius: 13,
                      backgroundColor: ChatColors.error,
                      child: Icon(
                        Icons.call_end_rounded,
                        size: 15,
                        color: ChatColors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ▶ АВАТАРИ КАЛОН бо ҳалқаҳои «нафасгиранда» (ҳангоми занг то пайвастшавӣ).
class _PulsingAvatar extends StatefulWidget {
  final String image;
  final bool pulse;
  const _PulsingAvatar({required this.image, required this.pulse});

  @override
  State<_PulsingAvatar> createState() => _PulsingAvatarState();
}

class _PulsingAvatarState extends State<_PulsingAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const size = 166.0;
    return SizedBox(
      width: size * 1.3,
      height: size * 1.3,
      child: AnimatedBuilder(
        animation: _a,
        builder: (_, child) => Stack(
          alignment: Alignment.center,
          children: [
            if (widget.pulse)
              for (final shift in const [0.0, 0.5])
                () {
                  final t = (_a.value + shift) % 1.0;
                  return Opacity(
                    opacity: (1 - t) * 0.35,
                    child: Container(
                      width: size * (1 + t * 0.85),
                      height: size * (1 + t * 0.85),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: ChatColors.white,
                      ),
                    ),
                  );
                }(),
            child!,
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ChatColors.white.withValues(alpha: 0.24),
          ),
          child: UserAvatar(image: widget.image, size: size),
        ),
      ),
    );
  }
}
