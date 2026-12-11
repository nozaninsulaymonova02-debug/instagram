// Соҳиб: Sino. Захира дар телефон/компютер (path_provider).
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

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
  return 'Захира шуд: ${file.path}';
}
