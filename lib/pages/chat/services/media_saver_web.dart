// Соҳиб: Sino. Захира дар web: Blob → <a download> → браузер боргирӣ мекунад.
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:team3/shared/i18n/app_language.dart';

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> parts);
}

/// Файлро боргирӣ мекунад → матн барои корбар.
Future<String> saveMediaBytes(Uint8List bytes, String fileName) async {
  final blob = _Blob(<JSAny>[bytes.toJS].toJS);
  final urlApi = globalContext.getProperty<JSObject>('URL'.toJS);
  final url = urlApi.callMethod<JSString>('createObjectURL'.toJS, blob);
  final doc = globalContext.getProperty<JSObject>('document'.toJS);
  final a = doc.callMethod<JSObject>('createElement'.toJS, 'a'.toJS);
  a.setProperty('href'.toJS, url);
  a.setProperty('download'.toJS, fileName.toJS);
  doc.getProperty<JSObject>('body'.toJS).callMethod('appendChild'.toJS, a);
  a.callMethod('click'.toJS);
  a.callMethod('remove'.toJS);
  // Каме интизор, то браузер боргириро сар кунад.
  await Future<void>.delayed(const Duration(seconds: 2));
  urlApi.callMethod('revokeObjectURL'.toJS, url);
  return tr('Downloaded', 'Загружено');
}
