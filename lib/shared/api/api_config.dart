/// Танзимоти сервер. Танҳо Team lead иваз мекунад.
class ApiConfig {
  ApiConfig._();

  /// Сервери Instagram (Swagger: /swagger/index.html).
  static const String baseUrl = 'http://31.222.229.253:8003';

  static const Duration timeout = Duration(seconds: 20);

  /// Папкаҳое, ки сервер метавонад файлҳоро аз онҳо диҳад.
  /// Аввалин суроғае, ки кор кард, дар хотир мемонад ва баъд аввал ҳамон санҷида мешавад.
  static const List<String> _mediaFolders = [
    'images',
    'uploads',
    'Images',
    'files',
    '',
  ];
  static String? _workingFolder;

  static const Set<String> _videoExtensions = {
    'mp4',
    'mov',
    'm4v',
    'webm',
    '3gp',
    'avi',
    'mkv',
  };

  /// Суроғаи асосии файл (аввалин вариант).
  static String imageUrl(String? fileName) {
    final list = mediaCandidates(fileName);
    return list.isEmpty ? '' : list.first;
  }

  /// Ҳамаи суроғаҳои имконпазир барои файл — ба навбат санҷида мешаванд.
  static List<String> mediaCandidates(String? fileName) {
    final name = (fileName ?? '').trim();
    if (name.isEmpty) return const [];
    if (name.startsWith('http')) return [name];
    var clean = name.replaceAll(r'\', '/');
    if (clean.startsWith('/')) clean = clean.substring(1);
    final folders = [
      ?_workingFolder,
      ..._mediaFolders.where((f) => f != _workingFolder),
    ];
    return [
      // Аллакай бо папка (`images/a.jpg`) — аввал ҳамон тавр.
      if (clean.contains('/')) '$baseUrl/$clean',
      for (final f in folders)
        f.isEmpty ? '$baseUrl/$clean' : '$baseUrl/$f/$clean',
    ].toSet().toList();
  }

  /// Вақте суроға кор кард — папкаашро дар хотир нигоҳ медорем.
  static void rememberWorking(String url) {
    if (_workingFolder != null || !url.startsWith(baseUrl)) return;
    final path = url.substring(baseUrl.length + 1);
    final slash = path.lastIndexOf('/');
    _workingFolder = slash < 0 ? '' : path.substring(0, slash);
  }

  static bool isVideo(String? fileName) {
    final name = (fileName ?? '').toLowerCase().split('?').first;
    final dot = name.lastIndexOf('.');
    return dot >= 0 && _videoExtensions.contains(name.substring(dot + 1));
  }
}
