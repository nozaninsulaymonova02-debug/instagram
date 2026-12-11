// Соҳиб: Nozanin (Team Lead). Ҳамаи команда истифода мебарад, вале танҳо Team Lead тағйир медиҳад.
/// Танҳо суроғаи сервер. Endpoint-ҳои ҳар feature дар файли
/// `features/<feature>/data/<feature>_api.dart`-и худашон ҳастанд.
/// Swagger: http://31.222.229.253:8003/swagger/index.html
class ApiEndpoints {
  static const String baseUrl = 'http://31.222.229.253:8003';

  /// Суратҳо/видеоҳо: `/images/<fileName>`
  static String file(String? fileName) =>
      (fileName == null || fileName.isEmpty) ? '' : '$baseUrl/images/$fileName';
}
