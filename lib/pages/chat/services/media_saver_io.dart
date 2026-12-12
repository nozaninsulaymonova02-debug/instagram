// Соҳиб: Sino. Захира дар телефон/компютер (path_provider).
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Файлро захира мекунад → матн барои корбар (роҳи файл).
Future<String> saveMediaBytes(Uint8List bytes, String fileName) async {
  Directory? dir;
  if (Platform.isAndroid) {
    final list = await getExternalStorageDirectories(
      type: StorageDirectory.downloads,
    );
    dir = (list == null || list.isEmpty) ? null : list.first;
  } else if (Platform.isIOS) {
    dir = await getApplicationDocumentsDirectory();
  } else {
    dir = await getDownloadsDirectory();
  }
  dir ??= await getApplicationDocumentsDirectory();
  await dir.create(recursive: true);
  final file = File('${dir.path}${Platform.pathSeparator}$fileName');
  await file.writeAsBytes(bytes);
  return tr('Saved: ${file.path}', 'Сохранено: ${file.path}');
}
