// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: СУРАТ БО КАМЕРА барои web ва компютер (Chrome, Windows).
// (Дар телефон камераи системавӣ — image_picker — истифода мешавад.)
// Мобайн: тасвири камера. Поён: ⚪ акс гирифтан | 🔄 камераи дигар.
// Пас аз акс: пешнамоиш → "Аз нав" ё "Фиристодан".
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/shared/i18n/app_language.dart';
import 'package:team3/shared/design/dark_scope.dart';

// ▶ Камераро мекушояд; акси гирифташударо бармегардонад (ё null).
Future<XFile?> openCameraCapture(BuildContext context) => Navigator.of(context)
    .push<XFile>(MaterialPageRoute(builder: (_) => const CameraCapturePage()));

class CameraCapturePage extends StatefulWidget {
  const CameraCapturePage({super.key});

  @override
  State<CameraCapturePage> createState() => _CameraCapturePageState();
}

class _CameraCapturePageState extends State<CameraCapturePage> {
  List<CameraDescription> _cams = [];
  CameraController? _ctrl;
  int _index = 0;
  XFile? _shot;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  // ▶ Рӯйхати камераҳо → аввалинро мекушояд.
  Future<void> _init() async {
    try {
      _cams = await availableCameras();
      if (_cams.isEmpty) {
        setState(() => _error = tr('No camera found', 'Камера не найдена'));
        return;
      }
      await _open(0);
    } catch (e) {
      setState(
        () => _error = tr(
          'Could not open the camera. Check the browser permission.\n$e',
          'Не удалось открыть камеру. Проверьте разрешение в браузере.\n$e',
        ),
      );
    }
  }

  // ▶ Камераи [i]-ро мекушояд.
  Future<void> _open(int i) async {
    final old = _ctrl;
    setState(() => _ctrl = null);
    await old?.dispose();
    final c = CameraController(
      _cams[i],
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() {
        _index = i;
        _ctrl = c;
        _error = null;
      });
    } catch (e) {
      await c.dispose();
      if (mounted)
        setState(
          () => _error = tr(
            'Could not open the camera: $e',
            'Не удалось открыть камеру: $e',
          ),
        );
    }
  }

  // ▶ Тугмаи ⚪: акс.
  Future<void> _take() async {
    final c = _ctrl;
    if (c == null || _busy) return;
    setState(() => _busy = true);
    try {
      final f = await c.takePicture();
      if (mounted) setState(() => _shot = f);
    } catch (e) {
      if (mounted)
        setState(
          () => _error = tr(
            'Could not take a photo: $e',
            'Не удалось сделать фото: $e',
          ),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shot = _shot;
    return DarkScope(
      child: Scaffold(
        backgroundColor: ChatColors.black,
        appBar: AppBar(
          backgroundColor: ChatColors.black,
          title: Text(tr('Camera', 'Камера')),
        ),
        body: Column(
          children: [
            Expanded(
              child: Center(
                child: _error != null
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: ChatColors.textSecondary),
                        ),
                      )
                    : shot != null
                    // Пешнамоиши акс (web: blob URL, компютер: файл).
                    ? FutureBuilder(
                        future: shot.readAsBytes(),
                        builder: (_, s) => s.hasData
                            ? Image.memory(s.data!, fit: BoxFit.contain)
                            : const CircularProgressIndicator(),
                      )
                    : _ctrl == null
                    ? const CircularProgressIndicator()
                    : AspectRatio(
                        aspectRatio: _ctrl!.value.aspectRatio,
                        child: CameraPreview(_ctrl!),
                      ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: shot != null
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          TextButton.icon(
                            onPressed: () => setState(() => _shot = null),
                            icon: const Icon(
                              Icons.refresh,
                              color: ChatColors.white,
                            ),
                            label: Text(
                              tr('Retake', 'Переснять'),
                              style: TextStyle(color: ChatColors.white),
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: () => Navigator.pop(context, shot),
                            style: FilledButton.styleFrom(
                              backgroundColor: ChatColors.primary,
                              shape: const StadiumBorder(),
                            ),
                            icon: const Icon(
                              Icons.send,
                              color: ChatColors.white,
                            ),
                            label: Text(
                              tr('Send', 'Отправить'),
                              style: TextStyle(color: ChatColors.white),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(width: 56),
                          const SizedBox(width: 24),
                          GestureDetector(
                            onTap: _take,
                            child: Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: ChatColors.white,
                                  width: 4,
                                ),
                              ),
                              padding: const EdgeInsets.all(4),
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _busy
                                      ? ChatColors.white54
                                      : ChatColors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 24),
                          SizedBox(
                            width: 56,
                            child: _cams.length > 1
                                ? IconButton(
                                    tooltip: tr(
                                      'Switch camera',
                                      'Сменить камеру',
                                    ),
                                    icon: const Icon(
                                      Icons.cameraswitch_outlined,
                                      color: ChatColors.white,
                                      size: 30,
                                    ),
                                    onPressed: () =>
                                        _open((_index + 1) % _cams.length),
                                  )
                                : null,
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
