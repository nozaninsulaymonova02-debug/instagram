import 'package:team3/shared/i18n/app_language.dart';

// Соҳиб: Nozanin (Team Lead). Ҳамаи команда истифода мебарад, вале танҳо Team Lead тағйир медиҳад.
/// Шакли умумии ҷавоби сервер:
///   оддӣ:          { data, errors, statusCode }
///   саҳифабандӣ:   { pageNumber, pageSize, totalPage, totalRecord, data: [...], errors, statusCode }
class ApiResponse<T> {
  final T? data;
  final List<String> errors;
  final int statusCode;

  /// Майдонҳои пагинатсия (агар бошанд).
  final int? pageNumber;
  final int? totalPage;
  final int? totalRecord;

  ApiResponse({
    this.data,
    this.errors = const [],
    required this.statusCode,
    this.pageNumber,
    this.totalPage,
    this.totalRecord,
  });

  // Танҳо statusCode-ро месанҷем: баъзе endpoint-ҳо (масалан follow) ҳангоми
  // муваффақият ҳам дар errors матн мефиристанд: ["success followed"].
  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  bool get hasNextPage =>
      pageNumber != null && totalPage != null && pageNumber! < totalPage!;

  String get errorMessage => errors.isNotEmpty
      ? errors.join('\n')
      : tr('Unknown error', 'Неизвестная ошибка');

  factory ApiResponse.fromJson(
    Map<String, dynamic> json, [
    T Function(dynamic)? parse,
  ]) {
    final raw = json['data'];
    return ApiResponse<T>(
      data: raw == null ? null : (parse != null ? parse(raw) : raw as T),
      errors:
          (json['errors'] as List?)?.map((e) => e.toString()).toList() ?? [],
      statusCode: json['statusCode'] as int? ?? 0,
      pageNumber: json['pageNumber'] as int?,
      totalPage: json['totalPage'] as int?,
      totalRecord: json['totalRecord'] as int?,
    );
  }

  factory ApiResponse.failure(String message, [int code = 0]) =>
      ApiResponse<T>(errors: [message], statusCode: code);
}
