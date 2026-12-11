// Соҳиб: Sino. Огоҳиҳои браузер тавассути Notification API (dart:js_interop).
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('Notification')
extension type _Notification._(JSObject _) implements JSObject {
  external factory _Notification(String title, _Options options);
  external static String get permission;
  external static JSPromise<JSString> requestPermission();
  external set onclick(JSFunction? f);
  external void close();
}

extension type _Options._(JSObject _) implements JSObject {
  external factory _Options({String body, String tag, String icon});
}

@JS('document')
external JSObject get _document;

@JS('window.focus')
external void _focusWindow();

class WebNotifier {
  static String? _baseTitle;

  // ▶ Браузер Notification-ро медонад?
  static bool get supported => globalContext.has('Notification');

  // ▶ 'granted' | 'denied' | 'default'
  static String get permission =>
      supported ? _Notification.permission : 'denied';

  // ▶ Иҷозат мепурсад (беҳтар — пас аз пахши корбар).
  static Future<bool> requestPermission() async {
    if (!supported) return false;
    if (permission != 'default') return permission == 'granted';
    try {
      final r = await _Notification.requestPermission().toDart;
      return r.toDart == 'granted';
    } catch (_) {
      return false;
    }
  }

  // ▶ Таб ҳоло дар экран аст?
  static bool get pageVisible {
    final hidden = _document.getProperty<JSAny?>('hidden'.toJS);
    return !(hidden.isA<JSBoolean>() && (hidden as JSBoolean).toDart);
  }

  // ▶ ОГОҲӢ НИШОН МЕДИҲАД. [tag] — як огоҳӣ барои ҳар чат (кӯҳна иваз мешавад).
  static void show(String title, String body, {String? tag}) {
    if (!supported || permission != 'granted') return;
    try {
      final n = _Notification(
        title,
        _Options(body: body, tag: tag ?? '', icon: 'icons/Icon-192.png'),
      );
      n.onclick = (() {
        _focusWindow();
        n.close();
      }).toJS;
    } catch (_) {}
  }

  // ▶ Агар ҳанӯз напурсида бошем — иҷозат мепурсад (пас аз пахши корбар).
  static void askOnce() {
    if (supported && permission == 'default') requestPermission();
  }

  // ▶ "(3) Instagram" дар сарлавҳаи таб.
  static void setBadge(int count) {
    final current = _document.getProperty<JSString>('title'.toJS).toDart;
    _baseTitle ??= current.replaceFirst(RegExp(r'^\(\d+\+?\)\s*'), '');
    final title = count > 0
        ? '(${count > 99 ? '99+' : count}) $_baseTitle'
        : _baseTitle!;
    if (title != current) _document.setProperty('title'.toJS, title.toJS);
  }
}
