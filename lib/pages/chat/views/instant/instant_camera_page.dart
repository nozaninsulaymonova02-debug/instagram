// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: АКСИ ФАВРӢ — КАМЕРА (танҳо телефон).
// Боло: X | сарлавҳа | ⊞ таърих. Мобайн: камера (2 бор пахш → имзо).
// Поён: 🔦 фонарик | ⚪ акс гирифтан | 🔄 камераи пеш/пушт | "Дӯстон ⌄".
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// "Акси фаврии нав" (танҳо телефон):
//  - X | сарлавҳа | ⊞ таърих
//  - камера дар шакли квадрати мудаввар; ду бор пахш → "ИЛОВАИ ИМЗО..."
//  - 🔦 фонарик | ⚪ тугмаи акс | 🔄 камераи пеш/пушт
//  - "Дӯстон ⌄" → интихоби аудитория
// Акс ба чати ҳар як гиранда фиристода мешавад ва 24 соат намоён аст.
import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/snack.dart';
import 'package:team3/pages/chat/view_models/chat_controller.dart';
import 'package:team3/pages/chat/services/chat_service.dart';
import 'package:team3/pages/chat/models/chat_models.dart';
import 'package:team3/pages/chat/models/note_data.dart';
import 'package:team3/pages/chat/widgets/audience_sheet.dart';
import 'package:team3/pages/chat/views/instant/instant_archive_page.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/design/dark_scope.dart';

// ▶ САҲИФАИ КАМЕРА.
/// Камераи фаврӣ танҳо дар телефон (Android / iOS).
bool get instantCameraAvailable =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

class InstantCameraPage extends StatefulWidget {
  const InstantCameraPage({super.key});

  @override
  State<InstantCameraPage> createState() => _InstantCameraPageState();
}

class _InstantCameraPageState extends State<InstantCameraPage>
    with WidgetsBindingObserver {
  final _c = ChatController.instance;
  final _service = ChatService();
  final _caption = TextEditingController();
  final _captionFocus = FocusNode();

  List<CameraDescription> _cameras = [];
  CameraController? _cam;
  int _camIndex = 0;
  bool _torch = false;
  bool _showCaption = false;
  bool _busy = false;
  // Акси гирифташуда барои аниматсия (пас аз анҷом — null).
  Uint8List? _flyPhoto;
  int _flyKey = 0;
  String? _error;
  Audience _audience = Audience.friends;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
    // Акс ба номи аккаунти ҳозира (на аккаунти пешина) фиристода шавад.
    _c.ensureAccount();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cam?.dispose();
    _caption.dispose();
    _captionFocus.dispose();
    super.dispose();
  }

  // ▶ Вақте барнома пинҳон/боз мешавад — камера хомӯш/фаъол.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cam = _cam;
    if (cam == null || !cam.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      cam.dispose();
      _cam = null;
    } else if (state == AppLifecycleState.resumed) {
      _open(_camIndex);
    }
  }

  // ▶ Рӯйхати камераҳоро мегирад ва аввалиро мекушояд.
  Future<void> _init() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _error = tr('No camera found', 'Камера не найдена'));
        return;
      }
      final back = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      await _open(back < 0 ? 0 : back);
    } catch (e) {
      setState(
        () => _error = tr(
          'Could not open the camera: $e',
          'Не удалось открыть камеру: $e',
        ),
      );
    }
  }

  // ▶ Камераи муайянро мекушояд.
  Future<void> _open(int index) async {
    final old = _cam;
    setState(() {
      _cam = null;
      _torch = false;
    });
    await old?.dispose();
    final cam = CameraController(
      _cameras[index],
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await cam.initialize();
      await cam.setFlashMode(FlashMode.off);
    } catch (e) {
      if (mounted)
        setState(
          () => _error = tr(
            'Could not open the camera: $e',
            'Не удалось открыть камеру: $e',
          ),
        );
      return;
    }
    if (!mounted) {
      await cam.dispose();
      return;
    }
    setState(() {
      _cam = cam;
      _camIndex = index;
      _error = null;
    });
  }

  // ▶ Камераи пеш аст? (фонарик нест)
  bool get _isFront =>
      _cameras.isNotEmpty &&
      _cameras[_camIndex].lensDirection == CameraLensDirection.front;

  // ▶ Тугмаи 🔄: пеш ↔ пушт.
  /// 🔄 Камераи пеш ↔ пушт.
  Future<void> _switchCamera() async {
    if (_cameras.length < 2 || _busy) return;
    final want = _isFront
        ? CameraLensDirection.back
        : CameraLensDirection.front;
    var next = _cameras.indexWhere((c) => c.lensDirection == want);
    if (next < 0) next = (_camIndex + 1) % _cameras.length;
    await _open(next);
  }

  // ▶ Тугмаи 🔦: фонарик.
  /// 🔦 Фонарик (дар камераи пеш фонарик нест).
  Future<void> _toggleTorch() async {
    final cam = _cam;
    if (cam == null || _isFront) {
      showSnack(
        context,
        tr('The front camera has no flash', 'У фронтальной камеры нет вспышки'),
        error: true,
      );
      return;
    }
    try {
      await cam.setFlashMode(_torch ? FlashMode.off : FlashMode.torch);
      setState(() => _torch = !_torch);
    } catch (_) {
      if (mounted)
        showSnack(
          context,
          tr('Flash is not working', 'Вспышка не работает'),
          error: true,
        );
    }
  }

  // ▶ Тугмаи ⚪: акс → ба ҳар гиранда фиристода мешавад + таърих.
  /// ⚪ Акс гирифтан ва фиристодан.
  //   Танҳо худи акс аниматсия мешавад (_FlyingPhoto); камера ва тугмаҳо
  //   ҷой иваз намекунанд; фиристодан дар пасзамина (_sendInstant).
  Future<void> _shoot() async {
    final cam = _cam;
    if (cam == null || _busy || !cam.value.isInitialized) return;
    setState(() => _busy = true);
    Uint8List bytes;
    try {
      final file = await cam.takePicture();
      if (_torch) {
        await cam.setFlashMode(FlashMode.off);
        _torch = false;
      }
      bytes = await file.readAsBytes();
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showSnack(context, tr('Error: $e', 'Ошибка: $e'), error: true);
      }
      return;
    }
    final caption = _caption.text;
    setState(() {
      _busy = false;
      _flyPhoto = bytes;
      _flyKey++;
      _caption.clear();
      _showCaption = false;
    });
    unawaited(_sendInstant(bytes, caption, _audience));
  }

  // ▶ ФИРИСТОДАН ДАР ПАСЗАМИНА: ба ҳар гиранда + таърих.
  Future<void> _sendInstant(
    Uint8List bytes,
    String captionText,
    Audience audience,
  ) async {
    try {
      final users = await _c.recipients(audience);
      if (users.isEmpty) {
        if (mounted) {
          showSnack(
            context,
            audience == Audience.friends
                ? tr(
                    'No one yet: message someone or follow people',
                    'Пока никого: напишите кому-нибудь или подпишитесь',
                  )
                : tr(
                    'Your close friends list is empty',
                    'Список близких друзей пуст',
                  ),
            error: true,
          );
        }
        return;
      }
      final text = ChatMessage.encodeInstant(captionText);
      final name = 'instant_${DateTime.now().millisecondsSinceEpoch}.jpg';
      var sent = 0;
      String? savedFile;
      for (final u in users) {
        final chat = await _service.createChat(u.id);
        if (!chat.isSuccess || chat.data == null) continue;
        final res = await _service.sendFileBytes(
          chat.data!,
          bytes,
          name,
          text: text,
        );
        if (!res.isSuccess) continue;
        sent++;
        // Номи файл дар сервер — барои таърих.
        if (savedFile == null) {
          final msgs = await _service.getMessages(chat.data!);
          for (final m in msgs.data ?? <ChatMessage>[]) {
            if (m.messageId == res.data) savedFile = m.file;
          }
        }
      }
      if (savedFile != null) {
        await _c.addInstantToHistory({
          'file': savedFile,
          'caption': captionText.trim(),
          'date': DateTime.now().toIso8601String(),
          'sentTo': sent,
          'audience': audience.name,
        });
      }
      await _c.refresh();
      if (!mounted) return;
      showSnack(
        context,
        tr(
          'Instant photo sent to $sent people ⚡',
          'Моментальное фото отправлено: $sent ⚡',
        ),
        error: sent == 0,
      );
    } catch (e) {
      if (mounted)
        showSnack(context, tr('Error: $e', 'Ошибка: $e'), error: true);
    }
  }

  // ▶ 2 бор пахш: майдони имзо.
  void _onDoubleTap() {
    setState(() => _showCaption = true);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _captionFocus.requestFocus(),
    );
  }

  // ▶ ТАРҲИ ЭКРАН.
  @override
  Widget build(BuildContext context) {
    return DarkScope(
      child: Scaffold(
        backgroundColor: ChatColors.black,
        body: SafeArea(
          child: Column(
            children: [
              // X | сарлавҳа | ⊞
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, size: 28),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      tr('New instant photo', 'Новое моментальное фото'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ChatColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: tr('History', 'История'),
                    icon: const Icon(Icons.grid_view_outlined, size: 26),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const InstantArchivePage(),
                      ),
                    ),
                  ),
                ],
              ),
              // Камера
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 24,
                  ),
                  child: GestureDetector(
                    onDoubleTap: _onDoubleTap,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(64),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(color: ChatColors.cameraBackground),
                          if (_cam != null && _cam!.value.isInitialized)
                            FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: _cam!.value.previewSize?.height ?? 1,
                                height: _cam!.value.previewSize?.width ?? 1,
                                child: CameraPreview(_cam!),
                              ),
                            )
                          else if (_error != null)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: ChatColors.white70,
                                  ),
                                ),
                              ),
                            )
                          else
                            const Center(child: CircularProgressIndicator()),
                          if (_showCaption || _caption.text.isNotEmpty)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: TextField(
                                  controller: _caption,
                                  focusNode: _captionFocus,
                                  textAlign: TextAlign.center,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  maxLength: 60,
                                  maxLines: 3,
                                  minLines: 1,
                                  onChanged: (_) => setState(() {}),
                                  onSubmitted: (_) =>
                                      setState(() => _showCaption = false),
                                  style: const TextStyle(
                                    color: ChatColors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    shadows: [
                                      Shadow(
                                        blurRadius: 8,
                                        color: ChatColors.black54,
                                      ),
                                    ],
                                  ),
                                  decoration: InputDecoration(
                                    hintText: tr(
                                      'ADD A CAPTION...',
                                      'ДОБАВЬТЕ ПОДПИСЬ...',
                                    ),
                                    hintStyle: TextStyle(
                                      color: ChatColors.white60,
                                    ),
                                    counterText: '',
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                  ),
                                ),
                              ),
                            )
                          else
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 20,
                              child: Text(
                                tr(
                                  'Double tap — caption',
                                  'Нажмите дважды — подпись',
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: ChatColors.white54,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          // ▶ Танҳо акс: дурахш → хурд шуда ба ⊞ (боло-рост) мепарад.
                          if (_flyPhoto != null)
                            _FlyingPhoto(
                              key: ValueKey(_flyKey),
                              bytes: _flyPhoto!,
                              onDone: () => setState(() => _flyPhoto = null),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // 🔦 ⚪ 🔄
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _round(
                    icon: _torch ? Icons.flashlight_on : Icons.flashlight_off,
                    active: _torch,
                    onTap: _toggleTorch,
                  ),
                  GestureDetector(
                    onTap: _shoot,
                    child: Container(
                      width: 86,
                      height: 86,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: ChatColors.white, width: 4),
                      ),
                      padding: const EdgeInsets.all(5),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _busy ? ChatColors.white54 : ChatColors.white,
                        ),
                      ),
                    ),
                  ),
                  _round(
                    icon: Icons.cameraswitch_outlined,
                    onTap: _switchCamera,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Дӯстон ⌄
              GestureDetector(
                onTap: () async {
                  final a = await showAudienceSheet(context, _audience);
                  if (a != null) setState(() => _audience = a);
                },
                child: Container(
                  padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
                  decoration: BoxDecoration(
                    color: ChatColors.surface,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: _audience == Audience.friends
                            ? ChatColors.primary
                            : ChatColors.success,
                        child: Icon(
                          _audience == Audience.friends
                              ? Icons.group
                              : Icons.star,
                          size: 18,
                          color: ChatColors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _audience == Audience.friends
                            ? tr('Friends', 'Друзья')
                            : tr('Close friends', 'Близкие друзья'),
                        style: const TextStyle(
                          color: ChatColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Icon(Icons.expand_more, color: ChatColors.white),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ▶ Тугмаи мудаввари хурд (🔦, 🔄).
  Widget _round({
    required IconData icon,
    required VoidCallback onTap,
    bool active = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? ChatColors.white : ChatColors.surface,
        ),
        child: Icon(icon, color: active ? ChatColors.black : ChatColors.white),
      ),
    );
  }
}

// ▶ АНИМАЦИЯИ АКС (танҳо ҳамин ҳаракат мекунад):
//   0–15% дурахши сафед; баъд акс хурд шуда, каме чарх зада, ба боло-рост
//   (тугмаи ⊞ — таърих) мепарад ва нопадид мешавад.
class _FlyingPhoto extends StatelessWidget {
  final Uint8List bytes;
  final VoidCallback onDone;
  const _FlyingPhoto({super.key, required this.bytes, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 950),
        curve: Curves.easeInOutCubic,
        onEnd: onDone,
        builder: (context, t, _) {
          final flash = t < 0.15 ? (1 - t / 0.15) * 0.8 : 0.0;
          final fly = t < 0.25 ? 0.0 : (t - 0.25) / 0.75;
          return LayoutBuilder(
            builder: (_, box) => Stack(
              fit: StackFit.expand,
              children: [
                Transform.translate(
                  offset: Offset(
                    box.maxWidth * 0.42 * fly,
                    -box.maxHeight * 0.55 * fly,
                  ),
                  child: Transform.rotate(
                    angle: 0.25 * fly,
                    child: Transform.scale(
                      scale: 1 - 0.85 * fly,
                      child: Opacity(
                        opacity: fly > 0.85 ? (1 - fly) / 0.15 : 1,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(64),
                          child: Image.memory(bytes, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                  ),
                ),
                if (flash > 0)
                  Container(color: ChatColors.white.withValues(alpha: flash)),
              ],
            ),
          );
        },
      ),
    );
  }
}
