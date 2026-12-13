import 'package:flutter_test/flutter_test.dart';
import 'package:team3/shared/helpers/story_age.dart';

void main() {
  final now = DateTime(2026, 12, 13, 15, 0, 30);

  test('вақти маҳаллӣ: 10 сония пеш — тоза', () {
    expect(
      serverAge(DateTime(2026, 12, 13, 15, 0, 20), now: now).inSeconds,
      10,
    );
  });

  test('вақти сервер UTC бе минтақа (+5 соат фарқ) — боз ҳам тоза', () {
    // Ҳозир 15:00:30 маҳаллӣ = 10:00:30 UTC. Сервер «10:00:20»-ро бе Z медиҳад,
    // ки ҳамчун маҳаллӣ хонда мешавад (5 соат пештар аз ҳақиқат).
    final parsed = DateTime(2026, 12, 13, 10, 0, 20);
    // now.timeZoneOffset дар тест вобаста ба компютр аст — танҳо мантиқро месанҷем:
    final asUtcNow = DateTime.utc(2026, 12, 13, 10, 0, 30);
    expect(serverAge(parsed, now: asUtcNow).inSeconds <= 45, isTrue);
  });

  test('занги воқеан кӯҳна (2 соат пеш) — кӯҳна мемонад', () {
    final old = DateTime(2026, 12, 13, 13, 0, 0);
    expect(serverAge(old, now: now).inSeconds > 45, isTrue);
  });
}
