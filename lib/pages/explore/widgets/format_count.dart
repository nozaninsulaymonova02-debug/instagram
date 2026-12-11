import 'package:team3/shared/helpers/count_format.dart' as shared;

/// Рақамҳо мисли Instagram-и англисӣ: 864 · 7,578 · 434K · 21.1M.
/// (Ҳамон қоидаи `shared/helpers/count_format.dart`, то дар ҳама ҷо якхела бошад.)
String formatCount(int n) => shared.formatCount(n, compact: true);
