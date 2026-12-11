import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Овози ҳамаи видеоҳо — як ҳолат барои тамоми app (мисли Instagram):
/// дар як видео овозро кушоӣ — дар ҳамааш кушода мешавад.
///
/// Тугмаҳои овози телефон (＋/－) овозро худ ба худ мекушоянд.
/// Худи баланд/паст кардани овозро система мекунад — мо халал намерасонем.
class VideoSound {
  VideoSound._();

  /// `true` — бе овоз. Аввал бо овоз (хоҳиши Team lead).
  static final ValueNotifier<bool> muted = ValueNotifier(false);

  static bool _started = false;

  /// Дар `main()` як бор даъват мешавад.
  static void init() {
    if (_started) return;
    _started = true;
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  static bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.audioVolumeUp ||
        key == LogicalKeyboardKey.audioVolumeDown) {
      muted.value = false;
    } else if (key == LogicalKeyboardKey.audioVolumeMute) {
      muted.value = true;
    }
    // false — то система овози телефонро ҳам иваз кунад.
    return false;
  }

  static void toggle() => muted.value = !muted.value;
}
