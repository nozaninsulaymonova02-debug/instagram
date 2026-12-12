// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ИВАЗИ ФОН дар видеозанг (мисли Instagram) — пули Dart → Android.
// Кори асосӣ дар android/.../BackgroundEffects.kt: ML Kit одамро ҷудо мекунад
// ва пушти сар blur ё градиент мешавад — пеш аз фиристодан, бинобар ин
// ҳамсуҳбат (ҳатто дар барномаи дигар) ҳам фони навро мебинад.
// Танҳо Android; дар web / iOS supported = false.
// ==========================================================
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:team3/pages/chat/models/call_effect.dart';

class CallBackgroundService {
  CallBackgroundService._();

  static const _channel = MethodChannel('team3/call_background');

  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// true — татбиқ шуд.
  static Future<bool> apply(String trackId, CallBackground bg) async {
    if (!supported) return false;
    try {
      return await _channel.invokeMethod<bool>('set', {
            'trackId': trackId,
            'mode': bg.name,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }
}
