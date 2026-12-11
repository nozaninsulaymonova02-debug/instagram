import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/api/api_exception.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/token/token_storage.dart';

/// Ягона роҳ ба сервер. Ҳеҷ саҳифа `package:http`-ро бевосита истифода намебарад.
///
/// Ҳар метод `data`-и ҷавобро бармегардонад (сервер ҳамеша
/// `{ "data": ..., "errors": [...], "statusCode": 200 }` мефиристад).
/// Агар хато бошад, [ApiException] мепартояд.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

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
    return _execute(request);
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

  Future<dynamic> _execute(http.BaseRequest request) async {
    try {
      final streamed = await _http.send(request).timeout(ApiConfig.timeout);
      return _handle(await http.Response.fromStream(streamed));
    } on TimeoutException {
      throw const ApiException('Сервер ҷавоб надод. Боз кӯшиш кунед.');
    } on http.ClientException {
      throw const ApiException('Интернет нест ё сервер дастрас нест.');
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
      throw const ApiException('Аввал ворид шавед (401).', statusCode: 401);
    }

    final httpOk = response.statusCode >= 200 && response.statusCode < 300;

    if (decoded is Map<String, dynamic>) {
      final errors = decoded['errors'];
      final code = decoded['statusCode'];
      final bodyOk = code is! int || code < 400;
      final hasErrors = errors is List && errors.isNotEmpty;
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
        'Хатои сервер (${response.statusCode}).',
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
    return 'Хатои сервер ($httpCode).';
  }
}
