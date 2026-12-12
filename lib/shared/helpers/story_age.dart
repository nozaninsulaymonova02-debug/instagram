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
