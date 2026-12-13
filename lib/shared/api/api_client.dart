import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/api/api_exception.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/token/token_storage.dart';
import 'package:team3/shared/i18n/app_language.dart';

/// Ягона роҳ ба сервер. Ҳеҷ саҳифа `package:http`-ро бевосита истифода намебарад.
///
/// Ҳар метод `data`-и ҷавобро бармегардонад (сервер ҳамеша
/// `{ "data": ..., "errors": [...], "statusCode": 200 }` мефиристад).
/// Агар хато бошад, [ApiException] мепартояд.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  /// Вақте сервер 401 медиҳад (token кӯҳна): token пок мешавад ва ин даъват
  /// мешавад. Дар `main.dart` — гузариш ба экрани Login.
  static void Function()? onUnauthorized;
  static bool _handling401 = false;

  Future<void> _unauthorized() async {
    // Агар якчанд дархост якбора 401 гиранд — танҳо як бор.
    if (_handling401 || !TokenStorage.isLoggedIn) return;
    _handling401 = true;
    try {
      await TokenStorage.clear();
      onUnauthorized?.call();
    } finally {
      _handling401 = false;
    }
  }

  final http.Client _http = http.Client();

  Future<dynamic> get(String path, {Map<String, Object?>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(
    String path, {
    Map<String, Object?>? query,
    Object? body,
  }) => _send('POST', path, query: query, body: body);

  Future<dynamic> put(
    String path, {
    Map<String, Object?>? query,
    Object? body,
  }) => _send('PUT', path, query: query, body: body);

  Future<dynamic> delete(
    String path, {
    Map<String, Object?>? query,
    Object? body,
  }) => _send('DELETE', path, query: query, body: body);

  /// Барои endpoint-ҳое, ки дар Swagger `multipart/form-data` доранд.
  Future<dynamic> multipart(
    String method,
    String path, {
    Map<String, Object?>? query,
    Map<String, Object?> fields = const {},
    List<ApiFile> files = const [],
    Duration? timeout,
  }) async {
    final request = http.MultipartRequest(method, _uri(path, query));
    request.headers.addAll(_headers());
    fields.forEach((key, value) {
      if (value != null) request.fields[key] = value.toString();
    });
    for (final file in files) {
      request.files.add(
        http.MultipartFile.fromBytes(
          file.field,
          file.bytes,
          filename: file.fileName,
        ),
      );
    }
    return _execute(request, timeout: timeout);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
  }) {
    final request = http.Request(method, _uri(path, query));
    request.headers.addAll(_headers());
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    return _execute(request);
  }

  /// `timeout` — барои файлҳои калон (видео) метавонад аз [ApiConfig.timeout] зиёд бошад.
  Future<dynamic> _execute(
    http.BaseRequest request, {
    Duration? timeout,
  }) async {
    try {
      final streamed = await _http
          .send(request)
          .timeout(timeout ?? ApiConfig.timeout);
      return _handle(await http.Response.fromStream(streamed));
    } on TimeoutException {
      throw ApiException(
        tr(
          'The server did not respond. Try again.',
          'Сервер не отвечает. Попробуйте снова.',
        ),
      );
    } on http.ClientException {
      throw ApiException(
        tr('No internet or the server is unavailable.', 'Нет интернета или сервер недоступен.'),
      );
    }
  }

  Uri _uri(String path, Map<String, Object?>? query) {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    final params = <String, String>{
      for (final entry in (query ?? const {}).entries)
        if (entry.value != null && entry.value.toString().isNotEmpty)
          entry.key: entry.value.toString(),
    };
    return params.isEmpty ? uri : uri.replace(queryParameters: params);
  }

  Map<String, String> _headers() => {
    'Accept': 'application/json',
    if (TokenStorage.isLoggedIn)
      'Authorization': 'Bearer ${TokenStorage.token}',
  };

  /// Танҳо дар debug: ҷавоби серверро дар терминал чоп мекунад,
  /// то номи майдонҳоро бо Model муқоиса кунед. Дар release чизе чоп намешавад.
  void _log(http.Response response) {
    if (!kDebugMode) return;
    final request = response.request;
    final body = utf8.decode(response.bodyBytes, allowMalformed: true);
    final short = body.length > 1500 ? '${body.substring(0, 1500)}…' : body;
    debugPrint(
      'API ${request?.method} ${request?.url} → ${response.statusCode}',
    );
    debugPrint(short);
  }

  dynamic _handle(http.Response response) {
    _log(response);
    dynamic decoded;
    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        decoded = response.body;
      }
    }

    if (response.statusCode == 401) {
      // Пароли нодуруст дар /Account/login ҳам 401 аст — он logout нест.
      final path = response.request?.url.path ?? '';
      if (!path.startsWith('/Account/')) _unauthorized();
      throw ApiException(
        tr('Please sign in first (401).', 'Сначала войдите в аккаунт (401).'),
        statusCode: 401,
      );
    }

    final httpOk = response.statusCode >= 200 && response.statusCode < 300;

    if (decoded is Map<String, dynamic>) {
      final errors = decoded['errors'];
      final code = decoded['statusCode'];
      final bodyOk = code is! int || code < 400;
      // Сервер баъзан муваффақиятро дар `errors` мефиристад, масалан follow:
      // `{"data": false, "errors": ["success followed"], "statusCode": 200}`.
      // Инро хато намешуморем.
      final onlySuccess =
          errors is List &&
          errors.isNotEmpty &&
          // Танҳо матне, ки бо «success» сар мешавад («Unsuccessful» — хато).
          errors.every((e) => '$e'.trim().toLowerCase().startsWith('success'));
      final hasErrors = errors is List && errors.isNotEmpty && !onlySuccess;
      if (!httpOk || !bodyOk || hasErrors) {
        throw ApiException(
          _message(decoded, response.statusCode),
          statusCode: code is int ? code : response.statusCode,
        );
      }
      return decoded.containsKey('data') ? decoded['data'] : decoded;
    }

    if (!httpOk) {
      throw ApiException(
        tr('Server error (${response.statusCode}).', 'Ошибка сервера (${response.statusCode}).'),
        statusCode: response.statusCode,
      );
    }
    return decoded;
  }

  /// Хатоҳо ду шакл доранд:
  /// 1) `errors: ["..."]` — хатои худи сервер;
  /// 2) `errors: { "Password": ["..."] }` — хатои санҷиши ASP.NET (validation).
  String _message(Map<String, dynamic> body, int httpCode) {
    final errors = body['errors'];
    if (errors is List && errors.isNotEmpty) return errors.join('\n');
    if (errors is Map && errors.isNotEmpty) {
      return errors.values.expand((v) => v is List ? v : [v]).join('\n');
    }
    final title = body['title'];
    if (title is String && title.isNotEmpty) return title;
    return tr('Server error ($httpCode).', 'Ошибка сервера ($httpCode).');
  }
}
