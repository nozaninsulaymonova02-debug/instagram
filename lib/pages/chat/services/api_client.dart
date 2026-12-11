// Аз лоиҳаи day17 (чати Sino). Token аз TokenStorage-и ҳамин лоиҳа.
import 'package:dio/dio.dart';

import 'package:team3/shared/token/token_storage.dart';
import 'package:team3/pages/chat/services/api_endpoints.dart';
import 'package:team3/pages/chat/services/api_response.dart';

/// Як Dio барои тамоми барнома. Токенро худкор ба header илова мекунад.
class ApiClient {
  ApiClient._() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = TokenStorage.token;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._();

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      contentType: 'application/json',
      // 4xx-ро ҳамчун exception наандозем — сервер дар body хато мефиристад.
      validateStatus: (s) => s != null && s < 500,
    ),
  );

  Future<ApiResponse<T>> post<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    T Function(dynamic)? parse,
  }) => _send(() => dio.post(path, data: body, queryParameters: query), parse);

  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    T Function(dynamic)? parse,
  }) => _send(() => dio.get(path, queryParameters: query), parse);

  Future<ApiResponse<T>> put<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    T Function(dynamic)? parse,
  }) => _send(() => dio.put(path, data: body, queryParameters: query), parse);

  /// Барои endpoint-ҳое, ки файл қабул мекунанд (multipart/form-data).
  /// Мисол: postForm('/Post/add-post', FormData.fromMap({
  ///   'Title': 'Салом',
  ///   'Images': [await MultipartFile.fromFile(path)],
  /// }))
  Future<ApiResponse<T>> postForm<T>(
    String path,
    FormData form, {
    T Function(dynamic)? parse,
  }) => _send(() => dio.post(path, data: form), parse);

  Future<ApiResponse<T>> putForm<T>(
    String path,
    FormData form, {
    T Function(dynamic)? parse,
  }) => _send(() => dio.put(path, data: form), parse);

  Future<ApiResponse<T>> delete<T>(
    String path, {
    Map<String, dynamic>? query,
    T Function(dynamic)? parse,
  }) => _send(() => dio.delete(path, queryParameters: query), parse);

  Future<ApiResponse<T>> _send<T>(
    Future<Response> Function() request,
    T Function(dynamic)? parse,
  ) async {
    try {
      final res = await request();
      final body = res.data;
      if (body is Map<String, dynamic>) {
        return ApiResponse<T>.fromJson(body, parse);
      }
      if (res.statusCode == 401) {
        return ApiResponse.failure(
          'Иҷозат нест (401). Аз нав ворид шавед.',
          401,
        );
      }
      if (res.statusCode == 403) {
        return ApiResponse.failure('Ин амал барои шумо манъ аст (403)', 403);
      }
      if (res.statusCode == 404) {
        return ApiResponse.failure('Ёфт нашуд (404)', 404);
      }
      return ApiResponse.failure(
        'Ҷавоби нодуруст аз сервер',
        res.statusCode ?? 0,
      );
    } on DioException catch (e) {
      final msg = switch (e.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout => 'Вақти интизорӣ тамом шуд',
        DioExceptionType.connectionError => 'Интернет пайваст нест',
        _ => 'Хатои сервер: ${e.response?.statusCode ?? e.message}',
      };
      return ApiResponse.failure(msg, e.response?.statusCode ?? 0);
    } catch (e) {
      return ApiResponse.failure(e.toString());
    }
  }
}
