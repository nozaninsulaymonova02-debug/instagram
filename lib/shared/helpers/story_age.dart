/// Story 24 соат зинда аст (мисли Instagram). Сервер кӯҳнаҳоро ҳам мефиристад.
/// Агар вақт бе минтақа ояд (UTC ё маҳаллӣ — маълум нест), ҳолати
/// мусоидтаринро мегирем. `null` — зинда ҳисоб мешавад.
bool isStoryActive(DateTime? createdAt) {
  final c = createdAt;
  if (c == null) return true;
  final asUtc = DateTime.utc(
    c.year,
    c.month,
    c.day,
    c.hour,
    c.minute,
    c.second,
  );
  final later = c.isUtc || c.isAfter(asUtc) ? c : asUtc;
  return DateTime.now().difference(later) < const Duration(hours: 24);
}

/// Синни вақти сервер (миқдори мутлақ). Сервер вақтро гоҳ бе минтақа
/// (UTC), гоҳ бо вақти маҳаллӣ медиҳад — [DateTime.tryParse] бе «Z»
/// онро ҳамчун маҳаллӣ мехонад. Ҳарду тафсирро месанҷем ва ба имрӯз
/// наздикашро мегирем, то «занги нав» ё «паёми нав» кӯҳна ҳисоб нашавад.
Duration serverAge(DateTime date, {DateTime? now}) {
  final t = now ?? DateTime.now();
  final asUtc = DateTime.utc(
    date.year,
    date.month,
    date.day,
    date.hour,
    date.minute,
    date.second,
  );
  final a = t.difference(date).abs();
  final b = t.difference(asUtc).abs();
  return a < b ? a : b;
}
