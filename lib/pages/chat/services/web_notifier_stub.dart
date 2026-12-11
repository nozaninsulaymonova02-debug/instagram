// Соҳиб: Sino. Барои телефон/компютер: огоҳиҳои браузер нестанд.
class WebNotifier {
  static bool get supported => false;
  static String get permission => 'denied';
  static Future<bool> requestPermission() async => false;
  static bool get pageVisible => true;
  static void show(String title, String body, {String? tag}) {}
  static void setBadge(int count) {}
  static void askOnce() {}
}
