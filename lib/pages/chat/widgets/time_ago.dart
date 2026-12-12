import 'package:team3/shared/i18n/app_language.dart';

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
  if (d.inMinutes < 1) return tr('now', 'сейчас');
  if (d.inHours < 1) return tr('${d.inMinutes}m', '${d.inMinutes} мин.');
  if (d.inDays < 1) return tr('${d.inHours}h', '${d.inHours} ч.');
  if (d.inDays < 7) return tr('${d.inDays}d', '${d.inDays} дн.');
  return tr('${d.inDays ~/ 7}w', '${d.inDays ~/ 7} нед.');
}

// ▶ Соат:дақиқа.
/// "14:05"
String hhmm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

List<String> get _months => tr(
  'JAN FEB MAR APR MAY JUN JUL AUG SEP OCT NOV DEC',
  'ЯНВ. ФЕВ. МАРТА АПР. МАЯ ИЮНЯ ИЮЛЯ АВГ. СЕН. ОКТ. НОЯБ. ДЕК.',
).split(' ');

// ▶ Ҷудокунандаи сана дар чат.
/// Сана дар байни паёмҳо: "ИМРӮЗ, 14:05", "ДИРӮЗ, 20:47", "27 НОЯБ., 20:47".
String chatDateLabel(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return tr('TODAY, ${hhmm(d)}', 'СЕГОДНЯ, ${hhmm(d)}');
  if (diff == 1) return tr('YESTERDAY, ${hhmm(d)}', 'ВЧЕРА, ${hhmm(d)}');
  final y = d.year == now.year ? '' : ' ${d.year}';
  return '${d.day} ${_months[d.month - 1]}$y, ${hhmm(d)}';
}
