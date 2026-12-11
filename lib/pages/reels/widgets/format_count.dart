import 'package:team3/shared/helpers/count_format.dart' as shared;

/// Рақамҳо мисли Instagram-и англисӣ: 864 · 7,578 · 33.8K · 21.1M. 0 — холӣ.
String formatCount(int n) => n <= 0 ? '' : shared.formatCount(n, compact: true);
