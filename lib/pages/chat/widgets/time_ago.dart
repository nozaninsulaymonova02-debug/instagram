// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ФОРМАТИ ВАҚТ: "5 дақ", "20:47", "27 НОЯБ., 20:47".
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================

// ▶ Чанд вақт пеш (5 дақ, 2 с, 3 р).
/// "ҳозир", "5 дақ", "3 с", "2 р", "4 ҳ" (ҳафта)
String timeAgo(DateTime date) {
  final d = DateTime.now().difference(date);
  if (d.inMinutes < 1) return 'ҳозир';
  if (d.inHours < 1) return '${d.inMinutes} дақ';
  if (d.inDays < 1) return '${d.inHours} с';
  if (d.inDays < 7) return '${d.inDays} р';
  return '${d.inDays ~/ 7} ҳ';
}

// ▶ Соат:дақиқа.
/// "14:05"
String hhmm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

const _months = [
  'ЯНВ.', 'ФЕВ.', 'МАРТ', 'АПР.', 'МАЙ', 'ИЮН', //
  'ИЮЛ', 'АВГ.', 'СЕН.', 'ОКТ.', 'НОЯБ.', 'ДЕК.',
];

// ▶ Ҷудокунандаи сана дар чат.
/// Сана дар байни паёмҳо: "ИМРӮЗ, 14:05", "ДИРӮЗ, 20:47", "27 НОЯБ., 20:47".
String chatDateLabel(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'ИМРӮЗ, ${hhmm(d)}';
  if (diff == 1) return 'ДИРӮЗ, ${hhmm(d)}';
  final y = d.year == now.year ? '' : ' ${d.year}';
  return '${d.day} ${_months[d.month - 1]}$y, ${hhmm(d)}';
}
